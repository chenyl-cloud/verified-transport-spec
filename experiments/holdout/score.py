"""Score holdout judgments against the independently prepared reference labels."""
import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

from blind import ALL, aggregate, require
from numerical import CASES, METHODS, PROPS, applicable, dump

EXPERIMENT = Path(__file__).resolve().parent
ORDER = [*METHODS, "ordinary", "lean"]
PROPERTY_NAMES = {
    "Mass": "Mass conservation",
    "Constant": "Constant preservation",
    "Speed": "Transport speed",
    "Nonnegative": "Nonnegativity",
    "Maximum": "Maximum principle",
    "TVD": "Total variation",
}


def reference_labels():
    data = (EXPERIMENT / "reference/labels.json").read_bytes()
    labels = json.loads(data)
    require(set(labels) == set(CASES), "reference cases")
    branches, cells = {}, {}
    for h in CASES:
        row = labels[h]
        branches[h] = row["verdict"]
        require(set(row["properties"]) == set(PROPS), (h, "reference properties"))
        for p in PROPS:
            label = row["properties"][p]
            expected = {"P", "R"} if applicable(h, p) else {"NA"}
            require(label in expected, (h, p, label))
            cells[h, p] = label
        require(aggregate([cells[h, p] for p in PROPS]) == branches[h], h)
    return branches, cells, hashlib.sha256(data).hexdigest()


def fraction(n, d):
    return {"numerator": n, "denominator": d, "ratio": n / d if d else None}


def metrics(truth, decisions, screening=False):
    require(set(truth) == set(decisions), "scoring keys")
    result = {}
    counts = {}
    for label in ("P", "R"):
        c = Counter(decisions[k] for k, t in truth.items() if t == label)
        require(set(c) <= {"P", "R", "U"}, c)
        counts[label] = {v: c[v] for v in ("P", "R", "U")}
        d = sum(c.values())
        result["valid_coverage" if label == "P" else "fault_coverage"] = fraction(c["P"] + c["R"], d)
        result["false_rejection" if label == "P" else "false_admission"] = fraction(c["R"] if label == "P" else c["P"], d)
        if screening:
            result["screen_false_rejection" if label == "P" else "screen_false_admission"] = fraction(
                c["R"] if label == "P" else d - c["R"], d)
    result["counts_by_truth"] = counts
    result["out_of_scope"] = sum(t == "NA" for t in truth.values())
    return result


def score(run, out):
    branch_truth, cell_truth, reference_sha256 = reference_labels()
    frozen = json.loads((run / "judgments/cells.json").read_text())
    frozen_branches = json.loads((run / "judgments/branches.json").read_text())
    require(len(frozen_branches) == len(CASES) and {row["case"] for row in frozen_branches} == set(CASES),
            "case judgment coverage")
    rows = {(r["case"], r["property"], r["method"]): r for r in frozen}
    require(len(rows) == len(frozen) == len(cell_truth) * len(ALL), "blind coverage")
    judgments = {m: {} for m in ORDER}
    branches = {m: {} for m in ORDER}
    report = ["# Property-level results", "",
              "P denotes proved, R refuted, U undetermined, and NA out of scope. Numerical entries report the number of property checks and the first counterexample when present. Request identifiers match the compressed inputs and outputs. Lean entries identify declarations in [HoldoutCertificates.lean](../HoldoutCertificates.lean).", "",
              "| Case | Property | Reference | Fixed | Random | Grid refinement | Lean |",
              "|---|---|---|---|---|---|---|"]
    for key, truth in cell_truth.items():
        h, p = key
        labels = []
        for m in ALL:
            row = rows[h, p, m]
            v = row["verdict"]
            require((truth == "NA") == (v == "NA"), (key, m))
            judgments[m][key] = v
            if v == "NA":
                labels.append("NA")
            elif m == "lean":
                labels.append(v + " · " + row["theorem"].split(".")[-1])
            else:
                obs = str(row["observations"])
                labels.append(v + " · n=" + obs + (" · " + row["first"]["input"] if v == "R" else ""))
        sampled = [judgments[m][key] for m in METHODS]
        judgments["ordinary"][key] = "NA" if all(v == "NA" for v in sampled) else aggregate(sampled)
        report.append("| " + " | ".join([h, PROPERTY_NAMES[p], truth] + labels) + " |")
    for r in frozen_branches:
        h = r["case"]
        for m in ORDER:
            derived = aggregate([judgments[m][h, p] for p in PROPS])
            require(derived == r[m], ("frozen branch mismatch", h, m))
            branches[m][h] = derived
    def table_row(h):
        return "| " + " | ".join([h, branch_truth[h], *[branches[m][h] for m in ORDER]]) + " |"
    branch_table = ["# Case-level results", "",
                    "| Case | Reference | Fixed | Random | Grid refinement | Combined tests | Lean |",
                    "|---|---|---|---|---|---|---|", *map(table_row, CASES)]
    result = dict(reference_labels_sha256=reference_sha256, branches={}, properties={})
    for m in ORDER:
        result["branches"][m] = metrics(branch_truth, branches[m], m != "lean")
        result["properties"][m] = metrics(cell_truth, judgments[m], m != "lean")
    wave = json.loads((run / "evidence/wave/waves.json").read_text())
    finest = [r for r in wave if r["N"] == 128]
    require(len(finest) == 4 * len(CASES), "wave group count")
    warnings = {h: sum(not r["group_diagnostic_pass"] for r in finest if r["case"] == h) for h in CASES}
    valid = [h for h in CASES if branch_truth[h] == "P"]
    faults = [h for h in CASES if branch_truth[h] == "R"]
    result["empirical_wave"] = dict(group_warnings=warnings, groups=len(finest),
                                    flagged_groups=sum(warnings.values()),
                                    faults_without_warning=fraction(sum(warnings[h] == 0 for h in faults), len(faults)),
                                    valid_with_warning=fraction(sum(warnings[h] > 0 for h in valid), len(valid)))
    wave_table = ["# Smooth-wave convergence", "",
                  "Each row contains the cell-centre L2 errors, the orders on adjacent grid pairs, and the fundamental phase error on the finest grid in radians. The [trajectory data](../evidence/wave/waves.json) also include L1 and L∞ errors and the fundamental amplitude.", "",
                  "| Case | ν | Initial state | L2 (32) | L2 (64) | L2 (128) | Order 32→64 | Order 64→128 | Phase error (128) | Diagnostic |",
                  "|---|---|---|---:|---:|---:|---:|---:|---:|---|"]
    def fmt(x):
        return "undefined" if x is None else f"{x:.6g}"
    for fine in finest:
        h, nu, profile = fine["case"], fine["nu"], fine["profile"]
        grid = sorted((r for r in wave if (r["case"], r["nu"], r["profile"]) == (h, nu, profile)),
                      key=lambda r: r["N"])
        require([r["N"] for r in grid] == [32, 64, 128], (h, nu, profile))
        values = [r["L2"] for r in grid] + [r["order_from_coarse"] for r in grid[1:]] + [fine["phase_error_rad"]]
        label = "Pass" if fine["group_diagnostic_pass"] else "Flag"
        wave_table.append("| " + " | ".join([h, nu, "sin" if profile == "wave0" else "1+sin",
                                            *map(fmt, values), label]) + " |")
    out.mkdir(parents=True, exist_ok=True)
    (out / "claims.md").write_text("\n".join(report) + "\n")
    (out / "cases.md").write_text("\n".join(branch_table) + "\n")
    (out / "wave-convergence.md").write_text("\n".join(wave_table) + "\n")
    dump(out / "scores.json", result)
    for m in ORDER:
        print(m, "branches", result["branches"][m]["counts_by_truth"],
              "properties", result["properties"][m]["counts_by_truth"])
    print(f"Reference labels SHA-256 {reference_sha256}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    parser.add_argument("--run", type=Path, default=EXPERIMENT,
                        help="directory containing judgments/ and evidence/")
    args = parser.parse_args()
    score(args.run, args.output)
