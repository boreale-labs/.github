#!/bin/sh
# Installed as "dkp-pacman" ahead of the real one (see install.sh). Calls that
# sync or install (-S...) are retried with backoff and jitter; if every try
# fails, a sync (-Sy, -Syu) is redone without the database refresh, from what
# is installed and cached. Other calls (-Q...) go straight to the real one.
real=${DKP_REAL:?DKP_REAL is not set}
tries=${DKP_TRIES:-6}

case " $* " in
    *" -S"*) ;;
    *) exec "$real" "$@" ;;
esac

synced=0
case " $* " in *" -Sy"*) synced=1 ;; esac

i=1
while :; do
    "$real" "$@" && {
        [ "$synced" -eq 1 ] && [ -n "${DKP_FLAG:-}" ] && : > "$DKP_FLAG"
        exit 0
    }
    status=$?
    [ "$i" -ge "$tries" ] && break
    jitter=$(( $(od -An -N1 -tu1 /dev/urandom | tr -d ' ') % 15 ))
    wait=$(( i * 15 + jitter ))
    echo "::warning::dkp-pacman $* failed (try $i of $tries), waiting ${wait}s" >&2
    sleep "$wait"
    i=$(( i + 1 ))
done

if [ "$synced" -eq 1 ]; then
    echo "::warning::pkg.devkitpro.org is unreachable: redoing 'dkp-pacman $*' without the database refresh" >&2
    c=$#
    while [ "$c" -gt 0 ]; do
        a=$1
        shift
        case $a in
            -Syu) a=-Su ;;
            -Sy) a=-S ;;
        esac
        set -- "$@" "$a"
        c=$(( c - 1 ))
    done
    exec "$real" "$@"
fi
exit "$status"
