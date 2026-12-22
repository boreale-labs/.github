#!/bin/bash
# Stops on a missing release app or a misspelt switch (see action.yml), rather
# than leaving a repository without release pull requests and without an error.
set -euo pipefail

for name in DRY_RUN PRERELEASE; do
    case ${!name} in
        true | false) ;;
        *)
            echo "::error::release-please: $name must be \"true\" or \"false\""
            exit 1
            ;;
    esac
done
[ "$DRY_RUN" = true ] && exit 0

missing=()
[ -n "$CLIENT_ID" ] || missing+=("client-id (variable RELEASE_APP_CLIENT_ID)")
[ "$HAS_KEY" = true ] || missing+=("private-key (secret RELEASE_APP_PRIVATE_KEY)")
if [ ${#missing[@]} -gt 0 ]; then
    list=$(printf ', %s' "${missing[@]}")
    echo "::error title=No release app::release-please cannot run without ${list:2}. No release pull request was opened or updated."
    exit 1
fi
