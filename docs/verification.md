# Scientific provenance and verification

The original study recorded the judgments for four methods and 72 case–property pairs before accessing the reference labels. The study archive retains the judgment and scoring revisions and the corresponding content digests. The current release carries the archived observations and reference classifications in a documented repository structure. The independently prepared reference labels are distributed as structured data. [Provenance metadata](provenance.json) · [Reference data](../experiments/holdout/reference/labels.json)

## Independent verification

- The development source was recompiled in a fresh directory. The executable examples and the axiom report matched the archived output. The independent namespace audit inspected 102 non-internal constants. It also checked a pulse crossing the periodic seam and an input containing both signs. [Development examples](../experiments/development/Examples.lean) · [Development audit](../experiments/development/evidence/axioms.log)
- The holdout tests, Lean certificates, and scoring were independently replayed. A namespace-wide audit inspected 298 non-internal constants, and the 63 claim certificates were kernel theorems. Their transitive axiom dependencies were limited to propext, Classical.choice, and Quot.sound. [Holdout certificates](../experiments/holdout/HoldoutCertificates.lean) · [Holdout audit](../experiments/holdout/evidence/formal/certificates.log)
- Independent inspection paired all 5,088 numerical requests with their outputs, covering 13,008 whole-grid updates. It reproduced the case and property scores and checked the remote response, signed-state fault, and undershoot cases. [Evaluation results](results.md) · [Counterexample sources](reference-labels.md)

The study scored the reference document whose SHA-256 matched the original reference manifest. The current manifest provides integrity checks for the published files, including the structured reference data. [Artifact manifest](../RELEASE.sha256)

## Release verification

The release replay checks the locked dependency revisions and regenerates the Lean and numerical evidence. The rational outputs, method judgments, and scores are checked exactly. Binary64 trajectory fields use tolerances defined in the reproduction guide. [Reproduction procedure](reproduction.md)
