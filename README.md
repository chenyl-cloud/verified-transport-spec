# Verified Transport Specification

A Lean 4 specification and a holdout study for one-step, one-dimensional periodic advection. The study evaluates whether numerical checks and formal verification can identify changes to transport speed, periodic indexing, and declared shape properties.

[中文概览](README.zh-CN.md) · [Specification](docs/specification.md) · [Methods](docs/methods.md) · [Results](docs/results.md) · [Reproduction](docs/reproduction.md)

## Scope

The grid is uniform and periodic with at least three cells. The advection velocity is positive and constant, and the rational Courant number lies in [0, 1]. The common requirements are mass conservation, constant preservation, and correct one-step transport. The last requirement combines a state-independent three-point representation with the correct signed first moment. Nonnegativity, the discrete maximum principle, and total variation diminishing behavior apply according to the declaration for each implementation. [Mathematical specification](docs/specification.md)

## Holdout results

The benchmark contains four valid and eight faulty implementations. Of the 72 case–property pairs, 48 satisfy their declared properties, 15 violate them, and 9 are outside the applicability of the benchmark.

| Method | Faulty cases detected | Valid cases rejected | Violated properties refuted | Satisfied properties proved |
|---|---:|---:|---:|---:|
| Fixed examples | 7/8 | 0/4 | 13/15 | 0/48 |
| Seeded randomized tests | 8/8 | 0/4 | 15/15 | 0/48 |
| Exact checks on smooth-wave inputs | 8/8 | 0/4 | 12/15 | 0/48 |
| Combined numerical tests | 8/8 | 0/4 | 15/15 | 0/48 |
| Lean kernel | 8/8 | 0/4 | 15/15 | 48/48 |

The combined numerical tests found every labeled fault in this benchmark. Lean additionally established all 48 satisfied properties over their declared domains. The fixed examples missed a state-dependent fault that the first signed randomized input exposed. [Case results](experiments/holdout/results/cases.md) · [Property results and witnesses](experiments/holdout/results/claims.md)

## Reproduce the results

The reference environment is Ubuntu 22.04 x86-64, Lean 4.19.0, and Python 3.10.12. Set up Elan and the pinned dependencies, then run the following command from a checkout of the [versioned artifact](https://github.com/chenyl-cloud/verified-transport-spec/releases/tag/v1.0.2). [Setup and verification commands](docs/reproduction.md)

```bash
bash scripts/reproduce.sh
```

This command verifies the artifact manifest, compiles the development theorems and holdout certificates in fresh directories, replays the synthetic inputs, and recomputes the scores. It compares exact rational outputs and judgments with the archive and checks floating-point trajectory diagnostics using documented tolerances. [Evidence format](docs/reproduction.md#evidence-format)

| Component | Entry point |
|---|---|
| Executable update and specification | [Transport/](Transport/) |
| Development examples and axiom audit | [experiments/development/](experiments/development/) |
| Holdout implementations, labels, evidence, and results | [experiments/holdout/](experiments/holdout/) |
| Study provenance and independent verification | [Verification record](docs/verification.md) |
| Versions and citation metadata | [Changelog](CHANGELOG.md) · [CITATION.cff](CITATION.cff) |


## Verification coverage

The automated replay rebuilds the Lean development and holdout modules and recomputes the scores. The judgment and rational output comparisons are exact. The reproduction guide specifies tolerances for continuous trajectory diagnostics. [Reproduction](docs/reproduction.md)

## Citation and reuse

Cite the [exact release](https://github.com/chenyl-cloud/verified-transport-spec/releases/tag/v1.0.2) using the [citation metadata](CITATION.cff). See the [software and research artifact notices](NOTICE.md) for source attribution and applicable licenses.
