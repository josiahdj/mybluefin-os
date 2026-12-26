#!/usr/bin/env bash
#
# Print "changed=true" or "changed=false": does this build differ from the
# previous release? Used by .github/workflows/build.yml.
#
#   image-changed.sh <previous tag, may be empty> <contents.txt of this build>
#
# Anything that cannot be compared counts as changed, so a problem here causes
# an extra release rather than a missing one.
set -euo pipefail

previous="$1"
contents="$2"

changed() {
  echo "$2" >&2
  echo "changed=$1"
  exit 0
}

[[ -s "$contents" ]] || { echo "error: $contents is missing or empty" >&2; exit 1; }
[[ -n "$previous" ]] || changed true "No previous release"

commits="$(git rev-list --count "${previous}..HEAD")"
[[ "$commits" == 0 ]] || changed true "$commits commit(s) since $previous"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
gh release download "$previous" --pattern contents.txt --dir "$workdir" >&2 ||
  changed true "$previous has no contents.txt to compare with"

if diff "$workdir/contents.txt" "$contents" >&2; then
  changed false "Same base and packages as $previous; skipping release"
fi
changed true "Base or packages differ from $previous"
