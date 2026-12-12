#!/usr/bin/env bash
# Generates a CONTENTS.md file with release and .deb package information

set -euo pipefail

OUTPUT="CONTENTS.md"
RELEASE_NAME="${VERSION_REF:-unknown}"

# Header
{
  echo "# ollama ${RELEASE_NAME}"
  echo
  echo "## Upstream release notes"
} > "$OUTPUT"

# Upstream release notes
gh release view "${RELEASE_NAME}" --repo https://github.com/ollama/ollama --json body --jq .body >> "$OUTPUT" \
  || echo "_Upstream release notes unavailable._" >> "$OUTPUT"

{
  echo
  echo "## Package information"
} >> "$OUTPUT"

# Per-package dpkg -I info
for f in *.deb; do
  {
    echo "<details><summary>$f</summary>"
    echo
    echo '```'
    dpkg -I "$f"
    echo '```'
    echo
    echo "</details>"
  } >> "$OUTPUT"
done

# This is disabled due to the GitHub API rejecting large payloads
# Per-package file listing
#echo "## deb file contents:" >> "$OUTPUT"
#for f in *.deb; do
#  {
#    echo "### $f"
#    echo '```'
#    dpkg -c "$f"
#    echo '```'
#  } >> "$OUTPUT"
#done
