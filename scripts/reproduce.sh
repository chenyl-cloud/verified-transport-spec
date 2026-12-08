#!/usr/bin/env bash
# Verify the release and reproduce the development and holdout results.
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
parent=${1:-.cache/reproduction}
sha256sum -c --quiet RELEASE.sha256
mkdir -p -- "$parent"
out=$(mktemp -d "$(realpath "$parent")/run.XXXXXXXX")
run="$out/evaluation"
printf 'Reproduction output: %s\n' "$out"
bash scripts/replay-holdout.sh "$run"

archived=experiments/holdout
python3 "$archived/score.py" "$out/scores" --run "$run"
for name in claims.md cases.md scores.json; do
  cmp "$out/scores/$name" "$archived/results/$name"
done
printf 'Reproduced the development audits, holdout evidence, judgments, and scores.\n'
