#!/bin/bash
# Warns when the repository's changelog sections are not those of
# changelog-sections.json: release-please has no way to inherit them, so each
# repository keeps its copy. Never stops a release.
set -uo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
query=()
[ -n "${BRANCH:-}" ] && query=(-f "ref=$BRANCH")

if ! config=$(gh api -X GET "repos/$REPO/contents/$CONFIG_FILE" "${query[@]}" \
    -H 'Accept: application/vnd.github.raw+json' 2> /dev/null); then
    echo "::warning::The changelog sections were not compared: the configuration could not be read"
    exit 0
fi

# Every list of the file: the top level one and those of the packages.
same=$(jq --slurpfile shared "$here/changelog-sections.json" '
    [.["changelog-sections"], .packages[]?["changelog-sections"]]
    | map(select(. != null))
    | length > 0 and all(. == $shared[0])' <<< "$config" 2> /dev/null)
if [ "$same" = true ]; then
    echo "The changelog sections are the shared ones."
else
    echo "::warning title=Changelog sections::They differ from boreale-labs/.github's changelog-sections.json: copy that list into the release-please configuration"
fi
