#!/bin/bash
# Decides the release-ready status of a pull request and posts it (see
# action.yml). Exits 1 when the repository's own check failed.
set -euo pipefail

context="release-ready"
label="release-ready"

for name in OWN_CHECK DRY_RUN; do
    case ${!name} in
        true | false) ;;
        *)
            echo "::error::release-gate: $name must be \"true\" or \"false\""
            exit 1
            ;;
    esac
done

event() { jq -r "$@" "$GITHUB_EVENT_PATH"; }

sha=$(event '.pull_request.head.sha // ""')
if ! [[ $sha =~ ^[0-9a-f]{40}$ ]]; then
    echo "::error::release-gate: call it on a pull_request event"
    exit 1
fi
# A deleted fork has no repository: not ours either.
fork=$(event '.pull_request.head.repo.full_name != .repository.full_name')
release=$(event '.pull_request.head.ref | startswith("release-please--")')
# shellcheck disable=SC2016 # $label is jq's
ready=$(event --arg label "$label" 'any(.pull_request.labels[]; .name == $label)')

check=false
if [ "$release" != true ]; then
    state=success description="Not a release pull request"
elif [ "$ready" != true ]; then
    state=pending description="Waiting for the $label label"
elif [ "$OWN_CHECK" != true ]; then
    state=success description="Labelled $label"
elif [ -z "$RESULT" ]; then
    state=pending description="Labelled $label, checking" check=true
elif [ "$RESULT" = success ]; then
    state=success description="Labelled $label, check passed"
else
    state=failure description="The release check did not pass"
fi

{
    echo "state=$state"
    echo "check=$check"
} >> "$GITHUB_OUTPUT"
echo "$context: $state ($description)"

if [ "$DRY_RUN" = true ]; then
    echo "Dry run: nothing posted."
elif ! gh api "repos/$GITHUB_REPOSITORY/statuses/$sha" -f "state=$state" -f "context=$context" \
    -f "description=$description" \
    -f "target_url=$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID" > /dev/null; then
    # A fork's token only reads: its pull request needs the status by hand.
    [ "$fork" = true ] || exit 1
    echo "::warning::The $context status cannot be posted from a fork's pull request: a maintainer has to post it"
fi

[ "$state" != failure ]
