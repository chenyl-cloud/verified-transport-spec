# Contributing

Report reproducibility issues with the release tag or Git revision, operating system, Lean and Python versions, the replay command, and the first mismatching output. For a numerical discrepancy, include the request identifier and property name from the [property table](experiments/holdout/results/claims.md).

Run `bash scripts/reproduce.sh` before proposing a change. Keep the mathematical specification, evaluation code, and generated evidence aligned. Record any changed inputs, applicable claims, or evaluation criteria in the method documentation and changelog. Version changes to the holdout cases or reference labels, with a record of their provenance. [Reproduction](docs/reproduction.md) · [Methods](docs/methods.md)

## Reproducibility reports

Use the [reproducibility issue form](https://github.com/chenyl-cloud/verified-transport-spec/issues/new?template=reproduction.yml) and identify the version, environment, commands, and first discrepant result. Preserve the inputs and outputs of the published study when proposing a new analysis.
