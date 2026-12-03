#!/usr/bin/env bash
# Every released version must have its own section in CHANGELOG.md.
#
# Usage: .github/scripts/check-changelog.sh [version ...]
# Without arguments, checks the version in .release-please-manifest.json and
# every vX.Y.Z tag of the repository (fetch the tags first). Accepted headings:
# "## 1.2.3", "## v1.2.3", "## [1.2.3](...)".
set -euo pipefail

file=CHANGELOG.md
[ -f "$file" ] || { echo "::error::$file is missing"; exit 1; }

if [ "$#" -gt 0 ]; then
  versions="$*"
else
  versions="$(sed -nE 's/.*"\.": *"([^"]+)".*/\1/p' .release-please-manifest.json 2>/dev/null || true)
$(git tag --list 'v[0-9]*' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' || true)"
fi

status=0
for v in $(printf '%s\n' $versions | sed 's/^v//' | sort -u); do
  re="${v//./\.}"
  if grep -qE "^##+ \[?v?${re}\]?([^0-9A-Za-z.-]|$)" "$file"; then
    echo "ok      $v"
  else
    echo "::error file=$file::no section for version $v"
    status=1
  fi
done
exit "$status"
