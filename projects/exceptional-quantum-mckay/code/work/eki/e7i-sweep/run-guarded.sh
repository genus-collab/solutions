#!/bin/bash
# run-guarded.sh LOG STAGGER CMD ARGS... -- run one Wolfram job (CMD = wolframscript -file tc-launch.wls ...) with a start-up guard.
#
# Why: on the cluster a kernel can fail at START-UP, before the script prints anything (seen 2026-09-25 on Stanage with 13.2.1:
# one of seven simultaneously started kernels ended at once with "TerminatedEvaluation[RecursionLimit]" and exit 0, another sat with
# an empty log).  Seven kernels starting at the same moment (licence checkout, first-start initialisation in the shared home
# directory) is the likely trigger.  So:
#   1. the start is delayed by STAGGER seconds (the job scripts pass 20 s x the array index), to spread the kernel start-ups;
#   2. tc-launch.wls writes the marker file LOG.started as soon as it is running (the environment variable TC_MARKER names it);
#      if the marker does not appear within STARTUP seconds (default 900), or the process ends without it, the attempt counts as a
#      start-up failure: the process group is terminated, the log is kept as LOG.startfail<n>, and the job is retried after a pause
#      (at most ATTEMPTS attempts, default 3);
#   3. once the marker exists the job runs to its end and its exit code is returned (tc-launch.wls exits non-zero unless the
#      script completed; the scripts themselves exit 1 if a check failed).
# Exit codes: that of the job, or 4 if every attempt failed at start-up.
LOG="$1"; STAGGER="$2"; shift 2
STARTUP="${STARTUP:-900}"; ATTEMPTS="${ATTEMPTS:-3}"
MARK="$LOG.started"
[ "${STAGGER:-0}" -gt 0 ] 2>/dev/null && sleep "$STAGGER"
for attempt in $(seq 1 "$ATTEMPTS"); do
  rm -f "$MARK"
  # own session / process group, so that a failed start-up can be terminated together with its kernel
  if command -v setsid >/dev/null 2>&1; then TC_MARKER="$MARK" setsid "$@" > "$LOG" 2>&1 & else TC_MARKER="$MARK" "$@" > "$LOG" 2>&1 & fi
  pid=$!
  waited=0; started=0
  while [ "$waited" -lt "$STARTUP" ]; do
    if [ -e "$MARK" ]; then started=1; break; fi
    kill -0 "$pid" 2>/dev/null || break
    sleep 5; waited=$((waited + 5))
  done
  [ -e "$MARK" ] && started=1
  if [ "$started" -eq 1 ]; then
    wait "$pid"; rc=$?
    echo "[run-guarded] $(date): attempt $attempt started normally; the job ended with exit $rc"
    exit "$rc"
  fi
  # start-up failure: the process ended without the marker, or no marker within STARTUP seconds
  if kill -0 "$pid" 2>/dev/null; then
    kill -TERM -- "-$pid" 2>/dev/null || { pkill -TERM -P "$pid" 2>/dev/null; kill -TERM "$pid" 2>/dev/null; }
    sleep 10
    kill -KILL -- "-$pid" 2>/dev/null || { pkill -KILL -P "$pid" 2>/dev/null; kill -KILL "$pid" 2>/dev/null; }
  fi
  wait "$pid" 2>/dev/null
  mv -f "$LOG" "$LOG.startfail$attempt" 2>/dev/null
  echo "[run-guarded] $(date): attempt $attempt FAILED AT START-UP (no marker after ${waited} s; log kept as $(basename "$LOG").startfail$attempt: $(head -c 200 "$LOG.startfail$attempt" 2>/dev/null | tr '\n' ' '))"
  [ "$attempt" -lt "$ATTEMPTS" ] && sleep "${RETRY_PAUSE:-$((60 + RANDOM % 60))}"
done
echo "[run-guarded] $(date): every attempt failed at start-up"
exit 4
