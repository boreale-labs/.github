#!/bin/sh
# Installs or updates $DKP_PACKAGES with dkp-pacman, tolerating pkg.devkitpro.org's
# 403s (see action.yml). Writes synced=true to $GITHUB_OUTPUT after a live sync.
set -u

pkgs=${DKP_PACKAGES:?DKP_PACKAGES is empty}
tries=${DKP_TRIES:-6}
out=${GITHUB_OUTPUT:-/dev/null}
sync_dir=/opt/devkitpro/pacman/var/lib/pacman/sync

i=1
while [ "$i" -le "$tries" ]; do
    # shellcheck disable=SC2086 # the package list is split on purpose
    if dkp-pacman -Sy --noconfirm --needed $pkgs; then
        echo "synced=true" >> "$out"
        exit 0
    fi
    [ "$i" -eq "$tries" ] && break
    jitter=$(( $(od -An -N1 -tu1 /dev/urandom | tr -d ' ') % 15 ))
    wait=$(( i * 15 + jitter ))
    echo "::warning::dkp-pacman sync failed (try $i of $tries), waiting ${wait}s"
    sleep "$wait"
    i=$(( i + 1 ))
done

echo "synced=false" >> "$out"
echo "::warning::pkg.devkitpro.org is unreachable: falling back to what is installed or cached"

missing=""
for p in $pkgs; do
    dkp-pacman -Q "$p" > /dev/null 2>&1 || missing="$missing $p"
done
if [ -z "$missing" ]; then
    echo "::warning::all of ($pkgs) are installed already, but possibly not at the latest version"
    exit 0
fi

if ls "$sync_dir"/*.db > /dev/null 2>&1; then
    echo "Installing${missing} from the cached sync database and packages"
    # shellcheck disable=SC2086
    dkp-pacman -S --noconfirm --needed $missing && exit 0
fi

echo "::error::cannot install${missing}: pkg.devkitpro.org answers 403 and nothing usable is cached"
exit 1
