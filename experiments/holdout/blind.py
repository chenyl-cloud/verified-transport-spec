"""Assemble judgments from property applicability, numerical evidence, and kernel reports."""
import argparse
import json
import re
from pathlib import Path

from numerical import APPLICABILITY, CASES, METHODS, PROPS, dump

ROOT = Path(__file__).resolve().parent
ALL = [*METHODS, "lean"]


def require(test, message):
    if not test:
        raise ValueError(message)


def declarations():
    require(set(APPLICABILITY) == set(CASES), "case applicability coverage")
    declared = {}
    for h in CASES:
        entries = APPLICABILITY[h]
        require(set(entries) == set(PROPS), (h, "property applicability coverage"))
        for prop in PROPS:
            required = entries[prop]
            require(isinstance(required, bool), (h, prop))
            declared[h, prop] = required
    return declared


def certified(log_path, declared):
    source = (ROOT / "HoldoutCertificates.lean").read_text()
    signature = r"^theorem (cert_(H\d\d)_(\w+)) : (¬ )?Claim \.(H\d\d) \.(\w+) :=$"
    rows = {}
    expected = set()
    for name, h, prop, neg, h2, p2 in re.findall(signature, source, re.M):
        key = h, prop
        require(key == (h2, p2) and declared[key] and key not in rows, name)
        rows[key] = dict(case=h, property=prop, method="lean", verdict="R" if neg else "P",
                         theorem="Transport.Blind." + name)
        expected.add(name)
    require(set(rows) == {key for key, yes in declared.items() if yes}, "certificate coverage")
    prints = re.findall(r"^#print axioms (\w+)$", source, re.M)
    require(len(prints) == len(expected) and set(prints) == expected, "audit directive coverage")
    allowed = {"propext", "Classical.choice", "Quot.sound"}
    audited = {}
    for line in log_path.read_text().splitlines():
        match = re.fullmatch(r"'Transport\.Blind\.(\w+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", line)
        require(match, line)
        name, axioms = match.groups()
        deps = [s.strip() for s in (axioms or "").split(",") if s.strip()]
        require(set(deps) <= allowed and name not in audited, (name, deps))
        audited[name] = deps
    require(set(audited) == expected, "kernel report coverage")
    for row in rows.values():
        row["axioms"] = audited[row["theorem"].split(".")[-1]]
    return rows


def aggregate(values):
    active = [s for s in values if s != "NA"]
    require(active, "empty branch")
    if "R" in active:
        return "R"
    return "P" if all(s == "P" for s in active) else "U"


def build(raw, out):
    declared = declarations()
    formal = certified(raw / "formal/certificates.log", declared)
    by_method = {}
    for method in METHODS:
        rows = json.loads((raw / method / "cells.json").read_text())
        table = {}
        for row in rows:
            key = row["case"], row["property"]
            require(key in declared and key not in table and row["method"] == method, key)
            failures, count = row["failures"], row["observations"]
            require(0 <= failures <= count and (row["first"] is not None) == (failures > 0), key)
            require(declared[key] or count == 0, key)
            expected = ("R" if failures else "U") if declared[key] else "NA"
            require(row["verdict"] == expected, (key, row["verdict"], expected))
            table[key] = row
        require(set(table) == set(declared), method)
        by_method[method] = table
    cells, branches = [], []
    header = ["# Holdout judgments before scoring", "",
              "P denotes proved, R refuted, U undetermined, and NA out of scope. The case and property identify the row. The companion [JSON](cells.json) records observation counts, witness identifiers, and certificate names.", "",
              "| Case | Property | Fixed | Random | Grid refinement | Lean |", "|---|---|---|---|---|---|"]
    for h in CASES:
        statuses = {m: [] for m in ALL}
        for p in PROPS:
            key = h, p
            variants = [by_method[m][key] for m in METHODS]
            variants.append(formal.get(key, dict(case=h, property=p, method="lean", verdict="NA")))
            cells.extend(variants)
            for row in variants:
                statuses[row["method"]].append(row["verdict"])
            header.append("| " + " | ".join([h, p] + [r["verdict"] for r in variants]) + " |")
        branch = {m: aggregate(v) for m, v in statuses.items()}
        branch["ordinary"] = aggregate([branch[m] for m in METHODS])
        branches.append(dict(case=h, **branch))
    out.mkdir(parents=True, exist_ok=True)
    dump(out / "cells.json", cells)
    dump(out / "branches.json", branches)
    (out / "table.md").write_text("\n".join(header) + "\n")
    print(f"{len(declared)} declared cells x {len(ALL)} methods = {len(cells)}; "
          f"{len(formal)} audited certificates, {sum(not d for d in declared.values())} exemptions per method.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("raw", type=Path)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    build(args.raw, args.out)
