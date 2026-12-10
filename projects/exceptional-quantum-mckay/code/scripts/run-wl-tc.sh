#!/usr/bin/env bash
# run-wl-tc.sh LIMIT_SECONDS FILE.wls [ARGS...]
# Run a Wolfram script under BOTH protections:
#   * the machine-wide lock of run-wl.sh (one kernel at a time), and
#   * a HARD wall-clock limit enforced inside the kernel by tc-launch.wls (TimeConstrained, and a 12 GB memory limit),
#     so that a runaway computation aborts itself and frees the licence.  No external process kill is used.
# Exit codes: the script's own, or 124 = time limit hit, 125 = memory limit hit, 126 = misuse.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && (pwd -W 2>/dev/null || pwd))"
if [ $# -lt 2 ]; then echo "usage: run-wl-tc.sh LIMIT_SECONDS FILE.wls [ARGS...]" >&2; exit 126; fi
LIMIT="$1"; shift
TARGET="$(cd "$(dirname "$1")" && (pwd -W 2>/dev/null || pwd))/$(basename "$1")"; shift
exec bash "$HERE/run-wl.sh" "$HERE/tc-launch.wls" "$LIMIT" "$TARGET" "$@"
