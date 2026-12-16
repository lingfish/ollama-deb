#!/usr/bin/env bash
# Generates a CONTENTS.md file with release and .deb package information

set -euo pipefail

OUTPUT="CONTENTS.md"
RELEASE_NAME="${VERSION_REF:-unknown}"
UPSTREAM_URL="https://github.com/ollama/ollama/releases/tag/${RELEASE_NAME}"

# Header
{
  echo "# ollama ${RELEASE_NAME}"
  echo
  echo "Debian packages of [ollama ${RELEASE_NAME}](${UPSTREAM_URL}), built by ollama-deb."
  echo "Upstream's release notes are reproduced below, followed by the package details."
  echo
  echo "---"
  echo
  echo "## Upstream release notes"
  echo
  echo "> _From [ollama/ollama ${RELEASE_NAME}](${UPSTREAM_URL}):_"
  echo
} > "$OUTPUT"

# Upstream release notes
gh release view "${RELEASE_NAME}" --repo https://github.com/ollama/ollama --json body --jq .body >> "$OUTPUT" \
  || echo "_Upstream release notes unavailable._" >> "$OUTPUT"

# Upstream's body may lack a trailing newline; "---" directly under text would
# make it a heading rather than a rule
{
  echo
  echo
  echo "---"
  echo
  echo "## Package information"
  echo
  echo "_Each package's \`dpkg -I\` details are collapsed. Click a package name to expand it._"
  echo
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
