#!/usr/bin/env bash
# ---- TypeECRC scripts package, folder e8-iritani: this block and the lines named in e8-iritani/PACKAGE.txt were changed by the packer
#      (tools/pack-e8i.pl, pairs tools/pairs/s212-run.txt).  PKG_IROOT = scripts/e8-iritani (found from this script's folder, 3 levels
#      below it), PKG_OUT = scripts/out/e8-iritani, PKG_PROJECT = the project folder (read only; the environment variable PKG_PROJECT
#      if set, else the folder above scripts/): the script reads the package's verbatim copies of its inputs and writes below PKG_OUT.
PKG_IROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"; PKG_OUT="$(dirname "$PKG_IROOT")/out/e8-iritani"
PKG_PROJECT="${PKG_PROJECT:-$(dirname "$(dirname "$PKG_IROOT")")}"; mkdir -p "$PKG_OUT"
# ---- end of the package block ----
# s212-run.sh -- E8 Iritani form, Part A, Route 2, O2 item s212 = S2.12 LOCAL HALF (plan agreed 13 Oct 2026; BRIEF-O2.txt, THE ITEMS).
# The driver: it re-runs the ANCHORED code of the certified S2.11 run unchanged, in a COPY of its copy-back F, and then runs the comparator
# s212-compare.wls (the script of record: one PASS/FAIL line per check, controls, the fail-closed output data/s212-compare.m).
#   F    = PROJ/cluster/e8-track-final/e8-track-survey (read only; the anchor = sha256 of F/CODE-SHA256SUMS.txt = 0e43a0cc...)
#   COPY = O2/b-s212/F-copy (recreated by every run of this driver; O2 = the folder five levels above this script)
# PHASE 1 (all its output goes to logs/s212-run.log; one Mathematica kernel at a time, always through PROJ/work/e6i/run-wl-par.sh, LIMIT 540 s):
#   F0 remove the stale files of an earlier run: every log this driver writes, the run manifest, the comparator's log and its outputs
#      data/s212-compare.m, data/s212-compare.FAILED.m, data/s212-compare*.tmp (round 2; BRIEF-O2-R2 F0);
#   0  the anchor of F and sha256sum -c of its 33 pinned files, in place (no kernel); the pin of SCREEN;
#   1  COPY = cp -r F; diff -r F COPY must be empty; sha256sum -c in COPY;
#   2  e8-start-theory.wls of COPY on COPY/results/start.m, out = COPY/rerun/start-theory.m           -> logs/theory-rerun.log
#   3  vtrack-assemble.wls of COPY exactly as F/asm.sbatch: e8-def.wl COPY/results/start.m COPY/results/jobs T0=6 theory=COPY/results/start-theory.m
#      (it deletes and rewrites COPY/results/jobs/assembly.m: COPY only)                              -> logs/assemble-rerun.log
#   4  three tampered copies of the 24 job results, ONE altered byte each (tamper.pl t1, t2, t3), each assembled with the same code
#                                                                                                     -> logs/assemble-tamper-t1|t2|t3.log
#   5  SCREEN (O2/inputs/s211rec/fix/s2/screen.pl, the perl text screen of the e8s2 reader) over every file of F/results (in place, read
#      only), over every file of COPY/results after the reruns plus COPY/rerun/start-theory.m, over the t1 file and a one-byte backslash
#      copy (controls), and over the t2, t3 files (information)                                      -> logs/screen-*.txt, logs/screen-*.list
#   5b the feet control (round 2, M1): a copy of the regenerated assembly.m with the last printed digit of its first "feet" Real changed
#      (tamper.pl ft)                                                                                 -> O2/b-s212/feet-ctl/assembly-feet.m
#   the driver checks (round 2, M2): every step produced its files (each counted: "  ok" or "  FAIL"); the last line of logs/s212-run.log is
#      "s212-run.sh: ALL CHECKS PASSED" only if every driver check passed ("s212-run.sh: SOME CHECKS FAILED" otherwise; a STOP line and
#      "s212-run.sh: STOPPED" if a step 0/1 condition or a tool failed).
# PHASE 2 (after logs/s212-run.log is complete and closed; output to the terminal):
#   6  the run manifest logs/s212-run-manifest.txt = the sha256 of every file the comparator reads from phase 1, of logs/s212-run.log, of
#      this script and of tamper.pl (as "sha256  ROOT:relative path"); then s212-compare.wls PROJ O2 msha=<sha256 of the manifest>
#                                                                                                     -> logs/s212-compare.log
#      The comparator pins this script and tamper.pl by their sha256 and requires the last line of logs/s212-run.log.
# The driver's own exit code is the comparator's verdict: 0 only if logs/s212-compare.log ends ALL CHECKS PASSED (2 if phase 1 stopped).
# Usage:  bash s212-run.sh            (PROJ=... to name another project folder; nothing in PROJ is written)
set -u -o pipefail   # pipefail: a failing tamper.pl stops the driver although its output goes through tee
P="$(CDPATH= cd "$PKG_IROOT/data/project" && (pwd -W 2>/dev/null || pwd))"   # [pkg] pair s212-proj: F = PROJ/cluster/e8-track-final/e8-track-survey is the package's verbatim copy (Q2); the Windows form, as the original G:/... (the comparator checks that the driver log names this PROJ)
D="$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && (pwd -W 2>/dev/null || pwd))"
mkdir -p "$PKG_OUT/route2e8/o2/b-s212"; O2="$(CDPATH= cd "$PKG_OUT/route2e8/o2" && (pwd -W 2>/dev/null || pwd))"   # [pkg] pair s212-o2: O2 = out/e8-iritani/route2e8/o2 (O2 README section 6 LAYOUT: X; step 2 makes X/b-s212)
F="$P/cluster/e8-track-final/e8-track-survey"
B="$O2/b-s212"; C="$B/F-copy"; TR="work/route2e8/cert8/tracker"
RUN="$PKG_PROJECT/work/e6i/run-wl-par.sh"; SCREEN="$PKG_IROOT/data/route2e8/o2/inputs/s211rec/fix/s2/screen.pl"; LOGS="$PKG_OUT/route2e8/o2/s212/logs"; DATA="$PKG_OUT/route2e8/o2/s212/data"; LIM=540   # [pkg] pair s212-paths
ANCHOR=0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557
SCREENSHA=e997e8e27371aa5e7ec34c29ad8818e277913c40fc12e804a5c73822b3d91ebf
RUNLOG="$LOGS/s212-run.log"
STALE="theory-rerun.log assemble-rerun.log assemble-tamper-t1.log assemble-tamper-t2.log assemble-tamper-t3.log screen-F.txt screen-F.list screen-copy.txt screen-copy.list screen-ctl-t1.txt screen-ctl-bs.txt screen-info-t23.txt s212-tamper.txt s212-runs.txt s212-run-manifest.txt s212-compare.log"
[ -f "$D/s212-compare.wls" ] || { echo "STOP  no s212-compare.wls next to this script"; exit 2; }
[ -f "$D/tamper.pl" ] || { echo "STOP  no tamper.pl next to this script"; exit 2; }
[ -f "$RUN" ] || { echo "STOP  no runner $RUN"; exit 2; }
mkdir -p "$LOGS" "$DATA" || { echo "STOP  cannot create logs/ or data/"; exit 2; }
echo "s212-run.sh: phase 1 -> logs/s212-run.log"
# ======================================================= PHASE 1 =======================================================
(
stop() { echo "STOP  $*"; echo "s212-run.sh: STOPPED"; exit 2; }
nd=0; nf=0
dchk() { local what="$1"; shift; if "$@"; then nd=$((nd+1)); echo "  ok    $what"; else nf=$((nf+1)); echo "  FAIL  $what"; fi; }
firstline_has() { head -n 1 "$1" 2>/dev/null | tr -d '\r' | grep -qF -- "$2"; }
has_cr() { [ -s "$1" ] && [ "$(tr -cd '\r' < "$1" | wc -c)" -gt 0 ]; }
one_byte() { [ -s "$1" ] && [ -s "$2" ] && [ "$(cmp -l "$1" "$2" 2>/dev/null | wc -l)" = 1 ]; }
one_screen_line() { [ "$(grep -c '^screen: ' "$1" 2>/dev/null)" = 1 ]; }
echo "s212-run.sh  $(date '+%Y-%m-%d %H:%M:%S');  PROJ=$P;  O2=$O2;  COPY=$C"
# ---- F0: the stale files of an earlier run (only the files this driver and its comparator write) ----
rmd=""
for r in $STALE; do if [ -e "$LOGS/$r" ]; then rm -f "$LOGS/$r" && rmd="$rmd logs/$r"; fi; done
for f in "$DATA/s212-compare.m" "$DATA/s212-compare.FAILED.m" "$DATA"/s212-compare*.tmp; do if [ -e "$f" ]; then rm -f "$f" && rmd="$rmd data/$(basename "$f")"; fi; done
left=""
for r in $STALE; do [ -e "$LOGS/$r" ] && left="$left logs/$r"; done
for f in "$DATA/s212-compare.m" "$DATA/s212-compare.FAILED.m" "$DATA"/s212-compare*.tmp; do [ -e "$f" ] && left="$left data/$(basename "$f")"; done
[ -z "$left" ] || stop "F0: stale files could not be removed:$left"
echo "F0: removed the stale files of an earlier run:${rmd:- none present}; none is left"
# ---- 0: the anchor and the 33 pinned files of F, in place (read only) ----
a="$(sha256sum "$F/CODE-SHA256SUMS.txt" | cut -c1-64)"; [ "$a" = "$ANCHOR" ] || stop "F/CODE-SHA256SUMS.txt sha256 $a is not the anchor"
echo "step 0: anchor of F = $a (OK)"
nOK="$(cd "$F" && sha256sum -c CODE-SHA256SUMS.txt 2>&1 | grep -c ': OK$')"; nL="$(grep -c '' "$F/CODE-SHA256SUMS.txt")"
[ "$nOK" = 33 ] && [ "$nL" = 33 ] || stop "sha256sum -c in F: $nOK of $nL OK (33 expected)"
echo "step 0: sha256sum -c in F: $nOK of $nL OK"
s="$(sha256sum "$SCREEN" | cut -c1-64)"; [ "$s" = "$SCREENSHA" ] || stop "screen.pl sha256 $s is not the pinned e997e8e2..."
echo "step 0: screen.pl sha256 = $s (OK)"
# ---- 1: the copy ----
case "$C" in "$O2"/b-s212/*) ;; *) stop "the copy path $C is not inside O2/b-s212";; esac
rm -rf "$C" "$B"/tamper-t1 "$B"/tamper-t2 "$B"/tamper-t3 "$B"/screen-ctl "$B"/feet-ctl
for x in "$C" "$B"/tamper-t1 "$B"/tamper-t2 "$B"/tamper-t3 "$B"/screen-ctl "$B"/feet-ctl; do [ -e "$x" ] && stop "F0: $x could not be removed"; done
cp -r "$F" "$C" || stop "cp -r F COPY failed"
dr="$(diff -r "$F" "$C" 2>&1)"; [ -z "$dr" ] || stop "diff -r F COPY is not empty: $dr"
nOKc="$(cd "$C" && sha256sum -c CODE-SHA256SUMS.txt 2>&1 | grep -c ': OK$')"; [ "$nOKc" = 33 ] || stop "sha256sum -c in COPY: $nOKc of 33 OK"
echo "step 1: COPY made; diff -r F COPY empty; sha256sum -c in COPY: $nOKc of 33 OK; $(find "$C" -type f | wc -l) files"
mkdir -p "$C/rerun"
: > "$LOGS/s212-runs.txt"
runk() {   # runk TAG LOG SCRIPT ARGS...  -- one kernel, through the runner; exit code and wall time to s212-runs.txt
  local tag="$1" log="$2"; shift 2; local t0 t1 rc
  t0="$(date +%s.%N)"; bash "$RUN" "$LIM" "$@" > "$log" 2>&1; rc=$?; t1="$(date +%s.%N)"
  printf '%s\texit %s\twall %.1f s\n' "$tag" "$rc" "$(awk -v a="$t0" -v b="$t1" 'BEGIN{print b-a}')" >> "$LOGS/s212-runs.txt"
  echo "  run $tag: exit $rc;  last lines:"; tail -n 2 "$log" | cut -c1-200 | sed 's/^/    /'; }
# ---- 2: the start theory on the copied start.m ----
echo "step 2: e8-start-theory.wls (COPY)"
runk theory "$LOGS/theory-rerun.log" "$C/$TR/e8-start-theory.wls" "START=$C/results/start.m" "out=$C/rerun/start-theory.m"
dchk "step 2: the rerun output COPY/rerun/start-theory.m was written (CR LF line ends: Put on Windows)" has_cr "$C/rerun/start-theory.m"
dchk "step 2: logs/theory-rerun.log begins with the tc-launch header of e8-start-theory.wls" firstline_has "$LOGS/theory-rerun.log" "[tc-launch] running e8-start-theory.wls with args {START=$C/results/start.m, "
# ---- 3: the assembly, exactly as F/asm.sbatch, in COPY ----
echo "step 3: vtrack-assemble.wls (COPY)"
runk assemble "$LOGS/assemble-rerun.log" "$C/$TR/vtrack-assemble.wls" e8-def.wl "$C/results/start.m" "$C/results/jobs" T0=6 "theory=$C/results/start-theory.m"
dchk "step 3: COPY/results/jobs/assembly.m was rewritten by the assembler (CR LF line ends: Put on Windows)" has_cr "$C/results/jobs/assembly.m"
dchk "step 3: logs/assemble-rerun.log begins with the tc-launch header of vtrack-assemble.wls" firstline_has "$LOGS/assemble-rerun.log" "[tc-launch] running vtrack-assemble.wls with args {e8-def.wl, $C/results/start.m, $C/results/jobs, "
# ---- 4: three tampered copies of the job results, one byte each ----
for t in t1 t2 t3; do
  mkdir -p "$B/tamper-$t/jobs" || stop "mkdir tamper-$t"
  for j in "$F"/results/jobs/*/; do n="$(basename "$j")"; mkdir -p "$B/tamper-$t/jobs/$n"; cp "$F/results/jobs/$n/result.m" "$B/tamper-$t/jobs/$n/result.m" || stop "cp $n"; done
  case "$t" in t1) tf="ev-03";; *) tf="fx-05";; esac
  perl "$D/tamper.pl" "$t" "$B/tamper-$t/jobs/$tf/result.m" | tee -a "$LOGS/s212-tamper.txt" || stop "tamper.pl $t"
  dchk "step 4 $t: the tampered copy of $tf/result.m differs from F's in exactly one byte" one_byte "$F/results/jobs/$tf/result.m" "$B/tamper-$t/jobs/$tf/result.m"
  echo "step 4: assemble the tampered jobs $t"
  runk "assemble-$t" "$LOGS/assemble-tamper-$t.log" "$C/$TR/vtrack-assemble.wls" e8-def.wl "$C/results/start.m" "$B/tamper-$t/jobs" T0=6 "theory=$C/results/start-theory.m"
  dchk "step 4 $t: the assembler wrote tamper-$t/jobs/assembly.m" has_cr "$B/tamper-$t/jobs/assembly.m"
  dchk "step 4 $t: logs/assemble-tamper-$t.log begins with the tc-launch header of vtrack-assemble.wls on tamper-$t/jobs" firstline_has "$LOGS/assemble-tamper-$t.log" "[tc-launch] running vtrack-assemble.wls with args {e8-def.wl, $C/results/start.m, $B/tamper-$t/jobs, "
done
# ---- 5: SCREEN ----
echo "step 5: screen.pl"
(cd "$F/results" && find . -type f | sort) > "$LOGS/screen-F.list"
(cd "$F/results" && find . -type f -print0 | sort -z | xargs -0 perl "$SCREEN") > "$LOGS/screen-F.txt" 2>&1
(cd "$C/results" && find . -type f | sort; echo "../rerun/start-theory.m") > "$LOGS/screen-copy.list"
(cd "$C/results" && { find . -type f -print0 | sort -z; printf '../rerun/start-theory.m\0'; } | xargs -0 perl "$SCREEN") > "$LOGS/screen-copy.txt" 2>&1
mkdir -p "$B/screen-ctl" && cp "$C/rerun/start-theory.m" "$B/screen-ctl/start-theory-bs.m" || stop "screen-ctl copy"
perl "$D/tamper.pl" bs "$B/screen-ctl/start-theory-bs.m" | tee -a "$LOGS/s212-tamper.txt" || stop "tamper.pl bs"
dchk "step 5: the backslash control file differs from the rerun output in exactly one byte" one_byte "$C/rerun/start-theory.m" "$B/screen-ctl/start-theory-bs.m"
(cd "$B" && perl "$SCREEN" tamper-t1/jobs/ev-03/result.m) > "$LOGS/screen-ctl-t1.txt" 2>&1
(cd "$B" && perl "$SCREEN" screen-ctl/start-theory-bs.m) > "$LOGS/screen-ctl-bs.txt" 2>&1
(cd "$B" && perl "$SCREEN" tamper-t2/jobs/fx-05/result.m tamper-t3/jobs/fx-05/result.m) > "$LOGS/screen-info-t23.txt" 2>&1
for x in F copy ctl-t1 ctl-bs info-t23; do echo "  screen-$x: $(tail -n 1 "$LOGS/screen-$x.txt")"; dchk "step 5: logs/screen-$x.txt holds exactly one screen: line" one_screen_line "$LOGS/screen-$x.txt"; done
# ---- 5b: the feet control (M1) ----
echo "step 5b: the feet control"
mkdir -p "$B/feet-ctl" && cp "$C/results/jobs/assembly.m" "$B/feet-ctl/assembly-feet.m" || stop "feet-ctl copy"
perl "$D/tamper.pl" ft "$B/feet-ctl/assembly-feet.m" | tee -a "$LOGS/s212-tamper.txt" || stop "tamper.pl ft"
dchk "step 5b: the feet control file differs from the regenerated assembly.m in exactly one byte" one_byte "$C/results/jobs/assembly.m" "$B/feet-ctl/assembly-feet.m"
echo "driver checks: $nd passed, $nf failed"
if [ "$nf" = 0 ]; then echo "s212-run.sh: ALL CHECKS PASSED"; exit 0; else echo "s212-run.sh: SOME CHECKS FAILED"; exit 1; fi
) > "$RUNLOG" 2>&1
rc1=$?
# ======================================================= PHASE 2 =======================================================
echo "s212-run.sh: phase 1 exit $rc1;  last line of logs/s212-run.log: $(tail -n 1 "$RUNLOG" | tr -d '\r')"
if [ "$rc1" = 2 ]; then echo "s212-run.sh: phase 1 STOPPED (see logs/s212-run.log); the comparator is not run"; tail -n 3 "$RUNLOG"; exit 2; fi
{
  for r in "b-s212/F-copy/rerun/start-theory.m" "b-s212/F-copy/results/jobs/assembly.m" "b-s212/F-copy/results/start.m" "b-s212/F-copy/results/start-theory.m" \
           "b-s212/tamper-t1/jobs/ev-03/result.m" "b-s212/tamper-t2/jobs/fx-05/result.m" "b-s212/tamper-t3/jobs/fx-05/result.m" \
           "b-s212/tamper-t1/jobs/assembly.m" "b-s212/tamper-t2/jobs/assembly.m" "b-s212/tamper-t3/jobs/assembly.m" "b-s212/screen-ctl/start-theory-bs.m" \
           "b-s212/feet-ctl/assembly-feet.m"; do
    printf '%s  O2:%s\n' "$(sha256sum "$O2/$r" | cut -c1-64)" "$r"; done
  for r in theory-rerun.log assemble-rerun.log assemble-tamper-t1.log assemble-tamper-t2.log assemble-tamper-t3.log screen-F.txt screen-F.list \
           screen-copy.txt screen-copy.list screen-ctl-t1.txt screen-ctl-bs.txt screen-info-t23.txt s212-tamper.txt s212-runs.txt s212-run.log; do
    printf '%s  TCWork:route2e8/o2/s212/logs/%s\n' "$(sha256sum "$LOGS/$r" | cut -c1-64)" "$r"; done
  for r in s212-run.sh tamper.pl; do printf '%s  TCWork:route2e8/o2/s212/%s\n' "$(sha256sum "$PKG_IROOT/data/route2e8/o2/s212/$r" | cut -c1-64)" "$r"; done   # [pkg] pair s212-manifest: the verbatim copies
} > "$LOGS/s212-run-manifest.txt"
MSHA="$(sha256sum "$LOGS/s212-run-manifest.txt" | cut -c1-64)"
echo "step 6: manifest $(grep -c '' "$LOGS/s212-run-manifest.txt") files, sha256 $MSHA; the comparator"
t0="$(date +%s.%N)"; bash "$RUN" "$LIM" "$D/s212-compare.wls" "$P" "$O2" "msha=$MSHA" > "$LOGS/s212-compare.log" 2>&1; rc=$?; t1="$(date +%s.%N)"
printf 'compare\texit %s\twall %.1f s\n' "$rc" "$(awk -v a="$t0" -v b="$t1" 'BEGIN{print b-a}')"
tail -n 6 "$LOGS/s212-compare.log"
if [ "$(tail -n 1 "$LOGS/s212-compare.log" | tr -d '\r')" = "ALL CHECKS PASSED" ]; then echo "s212-run.sh + s212-compare.wls: ALL CHECKS PASSED"; exit 0; else echo "s212-run.sh + s212-compare.wls: SOME CHECKS FAILED (see logs/s212-compare.log)"; exit 1; fi
