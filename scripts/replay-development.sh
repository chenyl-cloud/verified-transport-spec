#!/usr/bin/env bash
# Rebuild the development proofs against the locked dependencies.
# Only the selected temporary parent directory receives output.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd -P)
export LC_ALL=C.UTF-8
export GIT_OPTIONAL_LOCKS=0
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-4}
lean --version
lake --version
test "$(lean --githash)" = '6caaee842e9495688c1567e78c0e68dbb96942aa' # official v4.19.0

parent=${1:-.cache/development-replay}
mkdir -p "$parent"
out=$(mktemp -d "$(realpath "$parent")/build.XXXXXXXX")
mkdir "$out/Transport"
printf 'Fresh project modules: %s\n' "$out"

# Select only upstream search paths; do not load any cached Transport module.
deps=$(python3 - <<'PY'
import json
import pathlib
import subprocess

paths = []
for pkg in json.loads(pathlib.Path("lake-manifest.json").read_text())["packages"]:
    checkout = pathlib.Path(".lake/packages", pkg["name"])
    revision = subprocess.check_output(["git", "-C", checkout, "rev-parse", "HEAD"], text=True).strip()
    if revision != pkg["rev"]:
        raise SystemExit(f"wrong revision of {pkg['name']}: {revision}")
    if subprocess.check_output(["git", "-C", checkout, "status", "--porcelain", "--untracked-files=no"]):
        raise SystemExit(f"tracked dependency sources changed: {pkg['name']}")
    paths.append(str((checkout / ".lake/build/lib/lean").resolve()))
print(":".join(paths))
PY
)
export LEAN_PATH="$out:$deps"
printf 'Lean module search path: %s\n' "$LEAN_PATH"
opts=(-DwarningAsError=true --root="$root")
for module in Transport/Grid Transport/Update Transport/Specification Transport/Verification Transport; do
  printf '+ lean -DwarningAsError=true -o %s.olean %s.lean\n' "$module" "$module"
  lean --deps "${opts[@]}" "$module.lean"
  lean "${opts[@]}" -o "$out/$module.olean" "$module.lean"
done

for unit in Audit Examples; do
  printf '+ lean -DwarningAsError=true experiments/development/%s.lean\n' "$unit"
  lean --deps "${opts[@]}" "experiments/development/$unit.lean"
  lean "${opts[@]}" "experiments/development/$unit.lean" | tee "$out/$unit.log"
done

python3 - "$out" <<'PY'
import pathlib
import re
import sys

out = pathlib.Path(sys.argv[1])
allowed = {"propext", "Classical.choice", "Quot.sound"}
checked = 0
for unit in ("Audit", "Examples"):
    source = pathlib.Path(f"experiments/development/{unit}.lean").read_text()
    expected = set(re.findall(r"^#print axioms (\S+)$", source, re.M))
    if unit == "Examples":
        expected = {"Transport.Development." + name for name in expected}
    report = (out / f"{unit}.log").read_text()
    found = set()
    for name, axioms in re.findall(r"'([^'\n]+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)", report):
        found.add(name)
        unexpected = {a.strip() for a in axioms.split(",") if a.strip()} - allowed
        if unexpected:
            raise SystemExit(f"{name}: unexpected axioms {unexpected}")
    if not expected or found != expected:
        raise SystemExit(f"{unit}: missing or unexpected axiom reports: {expected ^ found}")
    checked += len(found)
print(f"Verified axiom closure for {checked} declarations (standard Lean axioms only).")
PY
