#!/bin/sh
set -eu
proofdir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
topic_lean_dir=$(CDPATH= cd -- "$proofdir/../.." && pwd)
cd "${1:-$topic_lean_dir/environment}"
mathlib_rev=$(git -C .lake/packages/mathlib rev-parse HEAD)
test "$mathlib_rev" = 56a005855ea17e0b0958f73ec801ae140b0a1679
printf 'Mathlib %s\n' "$mathlib_rev"
leanpath=$(lake env printenv LEAN_PATH)
build=$(mktemp -d "$proofdir/rare-adic-bridge-build.XXXXXX")
trap 'rm -rf "$build"' 0
target_digest=$(shasum -a 256 "$topic_lean_dir/targets/proposition/Target.lean")
target_digest=${target_digest%% *}
test "$target_digest" = fa6fe97f778132aa2c9ddd3c0a9f62b690523bf8a3bc9ae4795aea75338965ef
printf 'Frozen target SHA256 %s\n' "$target_digest"
cp "$topic_lean_dir/targets/proposition/Target.lean" "$build/Target.lean"
export LEAN_PATH="$build:$leanpath"
lean --version
lean -j1 --root="$build" --trust=0 -DwarningAsError=true -o "$build/Target.olean" "$build/Target.lean"
for module in RareAdic328D RareAdic328DBridge; do
  lean -j1 --root="$proofdir" --trust=0 -DwarningAsError=true \
    -o "$build/$module.olean" "$proofdir/$module.lean"
done
leanchecker -v RareAdic328DBridge
