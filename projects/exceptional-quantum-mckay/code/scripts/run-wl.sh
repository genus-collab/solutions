#!/usr/bin/env bash
# run-wl.sh FILE.wls [ARGS...]
# Run wolframscript under a machine-wide mutex.  The Wolfram licence these scripts were developed under permits only ONE
# kernel at a time, and a second concurrent run aborts with a licence error; every run should go through this wrapper
# (or through run-wl-tc.sh, which calls it).
#   * The lock is a directory in the system temporary folder: mkdir is atomic, so exactly one caller acquires it.
#   * A lock older than STALE seconds is presumed abandoned (e.g. a killed shell) and is broken.
#   * The lock is released on exit even if wolframscript fails.  The exit code is propagated.
LOCK="${TMPDIR:-${TEMP:-/tmp}}/typeecrc-wolfram.lock"
STALE=7200
waited=0
while ! mkdir "$LOCK" 2>/dev/null; do
  if [ -d "$LOCK" ]; then
    age=$(( $(date +%s) - $(stat -c %Y "$LOCK" 2>/dev/null || date +%s) ))
    if [ "$age" -gt "$STALE" ]; then
      echo "[run-wl] breaking stale lock (age ${age}s)" >&2
      rmdir "$LOCK" 2>/dev/null
      continue
    fi
  fi
  if [ "$waited" -eq 0 ]; then echo "[run-wl] waiting for the Wolfram lock (another run is active)..." >&2; fi
  sleep 5; waited=$((waited + 5))
done
[ "$waited" -gt 0 ] && echo "[run-wl] lock acquired after ${waited}s" >&2
trap 'rmdir "$LOCK" 2>/dev/null' EXIT
wolframscript -file "$@" < /dev/null
exit $?
