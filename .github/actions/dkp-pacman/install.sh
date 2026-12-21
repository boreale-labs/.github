#!/bin/sh
# Runs $DKP_RUN, or installs or updates $DKP_PACKAGES, with dkp-pacman
# tolerating pkg.devkitpro.org's 403s (see action.yml). Writes synced=true to
# $GITHUB_OUTPUT after a live sync.
#
# Both modes go through wrap.sh, put first on PATH as "dkp-pacman": every call
# that syncs or downloads is retried, and a sync that keeps failing is redone
# offline from the cached database.
set -u

out=${GITHUB_OUTPUT:-/dev/null}
here=$(cd "$(dirname "$0")" && pwd)
real=$(command -v dkp-pacman) || { echo "::error::dkp-pacman not found: run this step in a devkitPro image"; exit 1; }

work=$(mktemp -d)
mkdir "$work/bin"
cp "$here/wrap.sh" "$work/bin/dkp-pacman"
chmod +x "$work/bin/dkp-pacman"
export DKP_REAL="$real" DKP_FLAG="$work/synced" PATH="$work/bin:$PATH"

status=0
if [ -n "${DKP_RUN:-}" ]; then
    sh -c "$DKP_RUN" || status=$?
elif [ -n "${DKP_PACKAGES:-}" ]; then
    # shellcheck disable=SC2086 # the package list is split on purpose
    dkp-pacman -Sy --noconfirm --needed $DKP_PACKAGES || status=$?
    if [ "$status" -ne 0 ]; then
        # No live sync and nothing cached: fine if the image has them already.
        missing=""
        for p in $DKP_PACKAGES; do
            dkp-pacman -Q "$p" > /dev/null 2>&1 || missing="$missing $p"
        done
        if [ -z "$missing" ]; then
            echo "::warning::all of ($DKP_PACKAGES) are installed already, but possibly not at the latest version"
            status=0
        else
            echo "::error::cannot install${missing}: pkg.devkitpro.org answers 403 and nothing usable is cached"
        fi
    fi
else
    echo "::error::dkp-pacman: give packages or run"
    exit 1
fi

[ -e "$work/synced" ] && echo "synced=true" >> "$out" || echo "synced=false" >> "$out"
exit "$status"
