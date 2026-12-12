#!/bin/sh
# coordinator's `coord cache` CLI over a directory ($FAKEREMOTE_DIR), for tests: has [--key], get [--key] K [FILE|-],
# put [--key K] [FILE|-]. POSIX sh and busybox tools only.
D=${FAKEREMOTE_DIR:?}
mkdir -p "$D/blob" "$D/key"
case "${1:-}" in
has) sub=blob; [ "${2:-}" = --key ] && sub=key
     while read -r k; do [ -f "$D/$sub/$k" ] && echo "$k"; done; exit 0 ;;
get) if [ "${2:-}" = --key ]; then f="$D/key/$3"; out=${4:--}; else f="$D/blob/$2"; out=${3:--}; fi
     [ -f "$f" ] || exit 1
     if [ "$out" = - ]; then cat "$f"; else cp "$f" "$out"; fi ;;
put) if [ "${2:-}" = --key ]; then cat "${4:--}" > "$D/key/.t$$" && mv "$D/key/.t$$" "$D/key/$3"
     else t="$D/blob/.t$$"; cat "${2:--}" > "$t"; h=$(sha256sum "$t" | cut -d' ' -f1); mv "$t" "$D/blob/$h"; echo "$h"; fi ;;
*) exit 2 ;;
esac
