#!/usr/bin/env bash
# run-all.sh [RUNLIST]
# Run every entry of the run list (default runs.txt) in order, one kernel at a time through run-wl-tc.sh.
# Each run writes logs/<TAG>.log, and one line is appended to logs/SUMMARY.tsv:
#   tag, script, arguments, exit code, seconds, number of PASS lines, number of FAIL lines, final verdict line.
# The verdict is the rule of the cluster bundle e6-iritani-packrun (task.sbatch, v4): the last of ALL CHECKS PASSED / SOME CHECKS FAILED /
# N CHECK(S) FAILED / HARD TIME LIMIT / MEMORY LIMIT; else ABNORMAL END; else the script's last summary line (a line starting with SUMMARY or
# "checks passed N, failed M", or containing "; checks passed N, failed M", without CR characters and without a trailing time); else
# "no verdict line".  (Until 3 Oct 2026 only the first group was recognised; rows written before then keep their old verdict.)
# Run-list lines:  TAG|SCRIPT|LIMIT_SECONDS|ARG1|ARG2|...   (blank lines and lines starting with # are ignored).
# ONLY=tag1,tag2 restricts the run to those tags.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST="${1:-$HERE/runs.txt}"
LOGS="$HERE/logs"; mkdir -p "$LOGS"
SUM="$LOGS/SUMMARY.tsv"
[ -f "$SUM" ] || printf 'tag\tscript\targs\texit\tseconds\tpass\tfail\tverdict\n' > "$SUM"
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"
  case "$line" in ''|'#'*) continue;; esac
  IFS='|' read -r -a F <<< "$line"
  tag="${F[0]}"; script="${F[1]}"; limit="${F[2]}"; args=("${F[@]:3}")
  if [ -n "${ONLY:-}" ] && [[ ",$ONLY," != *",$tag,"* ]]; then continue; fi
  log="$LOGS/$tag.log"
  echo "[run-all] $(date '+%H:%M:%S') $tag: $script ${args[*]}"
  start=$(date +%s)
  bash "$HERE/run-wl-tc.sh" "$limit" "$HERE/$script" "${args[@]}" > "$log" 2>&1 < /dev/null
  code=$?
  secs=$(( $(date +%s) - start ))
  np=$(grep -c -E '^PASS' "$log"); nf=$(grep -c -E '^FAIL' "$log")
  verdict=$(grep -o -E 'ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT' "$log" | tail -1)
  [ -n "$verdict" ] || verdict="$(grep -o -E 'ABNORMAL END' "$log" | tail -n 1)"
  [ -n "$verdict" ] || verdict="$(grep -E '^SUMMARY|^checks passed [0-9]+, failed [0-9]+|; checks passed [0-9]+, failed [0-9]+' "$log" | tr -d '\r' | tail -n 1 | tr -s ' \t' ' ' | sed -E 's/ *\[[0-9.]* s\] *$//; s/ *\([0-9.]* s\) *$//; s/[;,]? *[0-9.]+ s *$//' | cut -c1-100)"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$tag" "$script" "${args[*]}" "$code" "$secs" "$np" "$nf" "${verdict:-no verdict line}" >> "$SUM"
  echo "[run-all]          exit $code, ${secs} s, PASS $np, FAIL $nf, ${verdict:-no verdict line}"
done < "$LIST"
echo "[run-all] done"
