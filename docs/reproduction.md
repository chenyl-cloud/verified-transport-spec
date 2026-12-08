# Reproduction guide

## Reference environment

Use Linux x86-64 or WSL with Bash, Git, GNU coreutils, GNU time, gzip, Python 3.10, and Elan. The reference replay ran on Ubuntu 22.04 with Python 3.10.12. The checkout selects Lean 4.19.0 with Elan. Lake reads the exact dependency revisions from the committed manifest. [Toolchain specification](../lean-toolchain) · [Dependency lock](../lake-manifest.json) · [Elan installation](https://github.com/leanprover/elan)

```bash
git clone https://github.com/chenyl-cloud/verified-transport-spec.git
cd verified-transport-spec
git checkout v1.0.1
sha256sum -c --quiet RELEASE.sha256
lake exe cache get Mathlib.Data.ZMod.Basic Mathlib.Algebra.Order.Field.Rat \
  Mathlib.Algebra.BigOperators.Ring.Finset Mathlib.Algebra.Order.BigOperators.Group.Finset \
  Mathlib.Tactic.Ring Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.LinearCombination
bash scripts/reproduce.sh
```

Dependency preparation downloads the pinned source and compiled mathlib objects. The replay checks the compiler revision and the dependency worktrees. It rebuilds this project's Lean modules in a fresh directory, audits the development and holdout theorems, runs all numerical suites, and compares judgments and scores. By default it writes into `.cache/reproduction/`. Pass an optional output parent as the first argument to use a different directory. Benchmark timings depend on the host. [Replay entry point](../scripts/reproduce.sh) · [Artifact manifest](../RELEASE.sha256)

## Evidence format

The three numerical suites share the following conventions. Every request begins with an identifier, a case ordinal, the cell count, the Courant numerator and denominator, the step count, and the state denominator. The remaining space-separated fields are the cell numerators. The output contains the same identifier and two tab-separated fields for the first and final states, with comma-separated rational values. An equals sign in the last field indicates that the first state is also the final state. [Lean driver](../experiments/holdout/Driver.lean) · [Numerical driver](../experiments/holdout/numerical.py)

| Artifact | Contents |
|---|---|
| inputs.txt.gz and outputs.tsv.gz | Paired synthetic requests and exact output states |
| cells.json | Check count, verdict, and first counterexample per property |
| waves.json | Binary64 errors, orders, phase, and empirical diagnostic flags for 144 trajectories |
| judgments/ | Combined case decisions and 288 method–case–property records before scoring |
| results/ | Case and property tables, convergence readings, and machine-readable scores |
| evidence/formal/ | Kernel axiom report and the reference proof timings |

The replay compares the decompressed request and exact output bytes, proof audit, judgments, and scores. Continuous floating-point trajectory fields use relative tolerance 10⁻¹⁰ and absolute tolerance 10⁻¹². Case identifiers, grid sizes, and empirical decisions must agree exactly. Replayed convergence readings use the values computed on that replay. [Comparison script](../scripts/compare-wave-metrics.py) · [Archived evidence](../experiments/holdout/evidence/)

To recompute the tables from the archived judgments without running Lean, use:

```bash
python3 experiments/holdout/score.py .cache/rescored
```
