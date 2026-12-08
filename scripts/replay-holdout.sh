#!/usr/bin/env bash
# Replay the numerical and formal holdout evaluations in a new output directory.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-4}
out=$(realpath "${1:?usage: replay-holdout.sh NEW_OUTPUT_DIRECTORY}")
mkdir -- "$out"
evidence="$out/evidence"
formal="$evidence/formal"
mkdir -p "$formal" "$out/modules"
archived=experiments/holdout
timing='wall=%e user=%U system=%S rss_kib=%M exit=%x'
if ! /usr/bin/time -f "$timing" -o "$formal/development.time" \
  bash scripts/replay-development.sh "$out/development" >"$formal/development.log" 2>&1; then
  cat "$formal/development.log" >&2
  exit 1
fi
upstream=$(sed -n 's/^Lean module search path: //p' "$formal/development.log")
test -n "$upstream"
development_modules=${upstream%%:*}
cmp "$development_modules/Audit.log" experiments/development/evidence/axioms.log
cmp "$development_modules/Examples.log" experiments/development/evidence/examples.log
export LEAN_PATH="$out/modules:$upstream"

compile() {
  local src=$1 name=$2 tag=$3
  lean --deps -DwarningAsError=true --root="$src" "$src/$name.lean" >"$formal/$tag.deps"
  /usr/bin/time -f "$timing" -o "$formal/$tag.time" \
    lean -DwarningAsError=true --root="$src" -o "$out/modules/$name.olean" "$src/$name.lean" \
    2>&1 | tee "$formal/$tag.log"
}
compile "$root/$archived/reference" HoldoutCases implementations
compile "$root/$archived" HoldoutTheory theory
compile "$root/$archived" HoldoutCounterexamples witness
compile "$root/$archived" HoldoutCertificates certificates
cmp "$archived/evidence/formal/certificates.log" "$formal/certificates.log"

for method in fixed random wave; do
  dir="$evidence/$method"
  baseline="$archived/evidence/$method"
  mkdir "$dir"
  /usr/bin/time -f "$timing" -o "$dir/time.log" \
    python3 "$archived/numerical.py" "$method" "$dir" | tee "$dir/run.log"
  # The gzip container can vary with the compressor version.
  for name in inputs.txt.gz outputs.tsv.gz; do
    gzip -t "$dir/$name" "$baseline/$name"
    cmp <(gzip -cd "$dir/$name") <(gzip -cd "$baseline/$name")
  done
  for name in stderr.log cells.json run.log; do cmp "$dir/$name" "$baseline/$name"; done
done
python3 scripts/compare-wave-metrics.py "$archived/evidence/wave/waves.json" "$evidence/wave/waves.json"
python3 "$archived/blind.py" "$evidence" "$out/judgments"
for name in cells.json branches.json table.md; do
  cmp "$out/judgments/$name" "$archived/judgments/$name"
done
