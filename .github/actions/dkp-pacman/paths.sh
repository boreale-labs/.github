#!/bin/sh
# Writes the folders to cache (pacman's sync database and package cache) to
# $GITHUB_OUTPUT, as reported by dkp-pacman itself, with the devkitPro image's
# usual locations as the default.
db=/opt/devkitpro/pacman/var/lib/pacman
cache=/opt/devkitpro/pacman/var/cache/pacman/pkg
if info=$(dkp-pacman -v 2>/dev/null); then
    v=$(printf '%s\n' "$info" | sed -n 's/^DB Path *: *//p' | head -n 1)
    [ -n "$v" ] && db=${v%/}
    v=$(printf '%s\n' "$info" | sed -n 's/^Cache Dirs *: *//p' | head -n 1 | awk '{print $1}')
    [ -n "$v" ] && cache=${v%/}
fi
{
    echo "paths<<EOF"
    echo "$db/sync"
    echo "$cache"
    echo "EOF"
    echo "db=$db"
} >> "${GITHUB_OUTPUT:-/dev/null}"
echo "pacman database: $db, package cache: $cache"
