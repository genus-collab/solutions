#!/bin/bash
# ---- TypeECRC scripts package, folder e8-iritani: this block and the lines named in e8-iritani/PACKAGE.txt were changed by the packer
#      (tools/pack-e8i.pl, pairs tools/pairs/verdict-recheck-ctl.txt).  PKG_IROOT = scripts/e8-iritani (found from this script's folder, 4 levels
#      below it), PKG_OUT = scripts/out/e8-iritani, PKG_PROJECT = the project folder (read only; the environment variable PKG_PROJECT
#      if set, else the folder above scripts/): the script reads the package's verbatim copies of its inputs and writes below PKG_OUT.
PKG_IROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"; PKG_OUT="$(dirname "$PKG_IROOT")/out/e8-iritani"
PKG_PROJECT="${PKG_PROJECT:-$(dirname "$(dirname "$PKG_IROOT")")}"; mkdir -p "$PKG_OUT"
# ---- end of the package block ----
# verdict-e8.sh -- e8: the E8 port (10 Oct 2026) of verdict-e7.sh (tracker-v3-e7r, reviewed; every change marked "e8": the E8 files, the
# version tracker-v3-e8, the weight module among the theory inputs, assembly.m synthetic -> False and testOnly -> False; e8r1, fix round 1:
# (5) also requires the theory's records of both copies of the group data, groupData and groupDataScripts, review MINOR-5).
# rT (the rule-T stage, 11 Oct 2026): (4) also requires the key vt-events-e8.wl (rule T, loaded by every job) = the pinned file.
# e8s (synthesis of the E8 rigour review S2.10, 11 Oct 2026; every change marked "e8s" or "asm-rev P6"):
#   asm-rev P6: the ANCHOR -- the sha256 of CODE-SHA256SUMS.txt is printed in the verdict; with ANCHOR=<the reviewed value, taken from the
#     review report, never from the bundle> a different list is NOT CERTIFIED (submit.sh final requires ANCHOR and exports it to this job);
#   (1) assembly.m must also say "partial" -> False (asm-rev P2); (2) no line of logs/assemble.log may begin with FAIL (attack N3: a FAIL
#   printed before a forged result reset the count); (6) every task of tasks.tsv has logs/<name>.log with a line RESULT CERTIFIED (attack N3).
# e8s3 (stage S2.11, 11 Oct 2026, the user's decision D3 = reattack-r2 R2-N1): (6) takes the input hashes from the LAST "inputs"-><| of
#   assembly.m, which is its top-level record (written after "sameArg", "strings", "farSwitch"; only "synthetic", "testOnly", "partial" and
#   "version" follow it); the first occurrence could be a key "inputs" carried by an event record.
# The E7 text:
# verdict-e7.sh -- e7r (synthesis of the E7 rigour review, 6 Oct 2026; proposed and tested by reviewer "assembly", finding A4; adapted from
# E6's e6-vtrack-final/verdict.sh): the ONE-LINE VERDICT of the E7 final run, judged ONLY from files (never from exit codes).  Run from the
# bundle directory (asm.sbatch runs it last).  No kernel.
# CERTIFIED (0, 6] requires ALL of:
#   (1) results/jobs/assembly.m begins with <|"certified" -> True, and contains "range" -> {0, 6}, "link" -> None (E7: no link, OPEN) and
#       "version" -> "tracker-v3-e7r";
#   (2) the last non-empty line of logs/assemble.log begins with "CERTIFIED: (0, 6]" and says "partial assembly: False";
#   (3) every file listed in CODE-SHA256SUMS.txt (the REVIEWED code and data) has its listed sha256;
#   (4) the manifest recorded IN assembly.m (the files the assembler hashed and bound every piece to) equals CODE-SHA256SUMS.txt for its
#       13 keys (rT: 14, with vt-events-e8.wl), i.e. the certificate was produced by, and bound to, the reviewed files (not only the files present now);
#   (5) results/start-theory.m records the pinned exact coefficients, defdata and orbits (exactCoef, defdata, orbits);
#   (6) the input files recorded in assembly.m are the files present: sha256 of results/start.m, results/start-theory.m and of every
#       results/jobs/<name>/result.m, one per task of tasks.tsv (25), no other;
#   (7) MANIFEST.sha256 (the whole bundle as installed), if present, matches.
# Output: one line, also written to results/VERDICT.txt.  Exit 0 if CERTIFIED, 1 otherwise.
# c2-link ADAPTATION (E8, 16 Oct 2026): a READ-ONLY re-run of the certificate's verdict from the copy-back in the project.  Changes: this
# comment, this line (cd into the bundle in the project, ANCHOR = the reviewed anchor of the brief) and the last line (the verdict line is
# written to this agent's logs/verdict-recheck.txt, NOT to results/VERDICT.txt).  Everything else is verdict-e8.sh (dccdf44b...) unchanged.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; OUTF="$PKG_OUT/route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt"; mkdir -p "$(dirname "$OUTF")"; ANCHOR="0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290550"
cd "$PKG_IROOT/data/project/cluster/e8-track-final/e8-track-survey" || exit 126
TRK="work/route2e8/cert8/tracker"   # e8
want() { tr -d '\r' < CODE-SHA256SUMS.txt | awk -v p="$1" '{ q = $0; sub(/^[0-9a-f]+ [ *]?/, "", q); sub(/^\.\//, "", q); if (q == p) { print $1; exit } }'; }
shaof() { sha256sum "$1" 2>/dev/null | cut -d' ' -f1; }
reasons=""
# (1)
F=results/jobs/assembly.m
if [ -f "$F" ]; then
  C="$(tr -d ' \t\r\n' < "$F")"
  case "$C" in '<|"certified"->True,'*) ;; *) reasons="$reasons; assembly.m does not begin with certified -> True";; esac
  case "$C" in *'"range"->{0,6}'*) ;; *) reasons="$reasons; assembly.m range is not {0, 6}";; esac
  case "$C" in *'"link"->None'*) ;; *) reasons="$reasons; assembly.m link is not None";; esac
  case "$C" in *'"version"->"tracker-v3-e8"'*) ;; *) reasons="$reasons; assembly.m is not from the E8 assembler (version tracker-v3-e8)";; esac
  case "$C" in *'"synthetic"->False'*) ;; *) reasons="$reasons; assembly.m: the definitions data were made from SYNTHETIC classes (or record no flag)";; esac   # e8
  case "$C" in *'"testOnly"->False'*) ;; *) reasons="$reasons; assembly.m is a TEST assembly (allowSynthetic)";; esac   # e8
  case "$C" in *'"partial"->False'*) ;; *) reasons="$reasons; assembly.m is a partial assembly (or records no partial flag)";; esac   # e8s (asm-rev P2)
else reasons="$reasons; $F missing"; C=""; fi
# (2)
L=logs/assemble.log
if [ -f "$L" ]; then
  last="$(awk 'NF' "$L" | tail -n 1 | tr -d '\r')"
  case "$last" in 'CERTIFIED: (0, 6]'*) ;; *) reasons="$reasons; last line of $L is '$(echo "$last" | cut -c1-80)'";; esac
  case "$last" in *'(partial assembly: False)'*) ;; *) reasons="$reasons; not a full assembly (partial assembly: False missing)";; esac
  NFL="$(tr -d '\r' < "$L" | grep -c '^FAIL')"   # e8s (attack N3): a certified assembly prints no FAIL line at all
  [ "$NFL" = 0 ] || reasons="$reasons; $L has $NFL FAIL line(s)"
else reasons="$reasons; $L missing"; fi
# (3)
if [ -f CODE-SHA256SUMS.txt ]; then
  NC="$(grep -c . CODE-SHA256SUMS.txt)"
  BADC="$(tr -d '\r' < CODE-SHA256SUMS.txt | sha256sum -c 2>/dev/null | grep -v ': OK$' | sed 's/: .*//' | head -n 5 | tr '\n' ' ')"
  [ -z "$BADC" ] && CT="code: $NC pinned files match" || { CT="code differs: $BADC"; reasons="$reasons; $CT"; }
else CT="no CODE-SHA256SUMS.txt"; reasons="$reasons; $CT"; fi
# asm-rev P6: the anchor = the sha256 of CODE-SHA256SUMS.txt itself (the bundle cannot vouch for its own list: compare it with the REVIEWED value)
CS="$(shaof CODE-SHA256SUMS.txt)"
if [ -n "${ANCHOR:-}" ]; then
  if [ "$CS" = "$ANCHOR" ]; then AT="anchor: CODE-SHA256SUMS.txt sha256 $CS = ANCHOR"; else AT="anchor differs"; reasons="$reasons; CODE-SHA256SUMS.txt (sha256 $CS) is not the reviewed list (ANCHOR $ANCHOR)"; fi
else AT="anchor: CODE-SHA256SUMS.txt sha256 $CS (no ANCHOR given: compare it with the reviewed value)"; fi
# (4) the manifest inside assembly.m against the pinned list
NM=0; BADM=""
for kv in "vt-arith.wl:$TRK/vt-arith.wl" "vt-core.wl:$TRK/vt-core.wl" "vt-events.wl:$TRK/vt-events.wl" "vt-wall.wl:$TRK/vt-wall.wl" "DEF:$TRK/e8-def.wl" \
          "vtrack-job.wls:$TRK/vtrack-job.wls" "vtrack-start.wls:$TRK/vtrack-start.wls" "e8-start-theory.wls:$TRK/e8-start-theory.wls" "coef:$TRK/data/e8-coef.m" \
          "groupData:$TRK/data/e8-group-data.m" "trackEvents:$TRK/data/e8-defdata.m" "defdata:$TRK/data/e8-defdata.m" "vtrack-assemble.wls:$TRK/vtrack-assemble.wls" "vt-events-e8.wl:$TRK/vt-events-e8.wl"; do   # rT: rule T (vt-events-e8.wl)
  k="${kv%%:*}"; f="${kv#*:}"; NM=$((NM + 1))
  got="$(printf '%s' "$C" | grep -o "\"$k\"->\"[0-9a-f]\{64\}\"" | head -n 1 | grep -o '[0-9a-f]\{64\}')"
  w="$(want "$f")"
  [ -n "$got" ] && [ -n "$w" ] && [ "$got" = "$w" ] || BADM="$BADM$k "
done
[ -z "$BADM" ] && MT="assembly manifest: $NM keys = the pinned files" || { MT="assembly manifest differs from the pinned files: $BADM"; reasons="$reasons; $MT"; }
# (5) the start theory's inputs
T=results/start-theory.m
if [ -f "$T" ]; then
  TC="$(tr -d ' \t\r\n' < "$T")"
  for kv in "exactCoef:work/route2e8/cert8/data/e8-coef.m" "defdata:$TRK/data/e8-defdata.m" "orbits:scripts/data/e8/e8-orbits.m" "weights:work/route2e8/coef/e8weights.wl" \
            "groupData:$TRK/data/e8-group-data.m" "groupDataScripts:scripts/data/e8/e8-group-data.m"; do   # e8; e8r1: both copies of the group data (review MINOR-5)
    k="${kv%%:*}"; f="${kv#*:}"
    got="$(printf '%s' "$TC" | grep -o "\"$k\"->\"[0-9a-f]\{64\}\"" | head -n 1 | grep -o '[0-9a-f]\{64\}')"
    w="$(want "$f")"
    [ -n "$got" ] && [ -n "$w" ] && [ "$got" = "$w" ] || reasons="$reasons; start theory $k is not the pinned file"
  done
else reasons="$reasons; $T missing"; fi
# (6) the input files recorded in assembly.m are the files present, one result per task
INP="${C##*\"inputs\"-><|}"; [ "$INP" = "$C" ] && INP=""   # e8s3 (D3, R2-N1): the LAST (top-level) "inputs" record, not the first
if [ -z "$INP" ]; then reasons="$reasons; assembly.m records no inputs"; else
  gs="$(printf '%s' "$INP" | grep -o '"start"->"[0-9a-f]\{64\}"' | head -n 1 | grep -o '[0-9a-f]\{64\}')"
  gt="$(printf '%s' "$INP" | grep -o '"theory"->"[0-9a-f]\{64\}"' | head -n 1 | grep -o '[0-9a-f]\{64\}')"
  [ -n "$gs" ] && [ "$gs" = "$(shaof results/start.m)" ] || reasons="$reasons; results/start.m is not the file assembled"
  [ -n "$gt" ] && [ "$gt" = "$(shaof results/start-theory.m)" ] || reasons="$reasons; results/start-theory.m is not the file assembled"
  NJ=0; BADJ=""
  while IFS=, read -r nm hx; do
    nm="${nm#\{\"}"; nm="${nm%\"}"; hx="${hx#\"}"; hx="${hx%\"\}}"; NJ=$((NJ + 1))
    [ "$hx" = "$(shaof "results/jobs/$nm")" ] || BADJ="$BADJ$nm "
  done < <(printf '%s' "$INP" | grep -o '{"[A-Za-z0-9._-]*/result\.m","[0-9a-f]\{64\}"}')
  [ -z "$BADJ" ] || reasons="$reasons; job results differ from the files assembled: $BADJ"
  NAMES_A="$(printf '%s' "$INP" | grep -o '{"[A-Za-z0-9._-]*/result\.m"' | sed 's/^{"//; s/\/result\.m"$//' | sort | tr '\n' ' ')"
  NAMES_T="$(awk -F'\t' '!/^#/ && NF { print $2 }' tasks.tsv | sort | tr '\n' ' ')"
  NTASK="$(awk -F'\t' '!/^#/ && NF' tasks.tsv | wc -l | tr -d ' ')"
  [ "$NAMES_A" = "$NAMES_T" ] && [ "$NJ" = "$NTASK" ] || reasons="$reasons; the assembled job results ($NJ) are not exactly the $NTASK tasks of tasks.tsv"
  IT="inputs: start, theory and $NJ job results = the files present"
fi
# (7)
if [ -f MANIFEST.sha256 ]; then
  BADB="$(tr -d '\r' < MANIFEST.sha256 | sha256sum -c 2>/dev/null | grep -v ': OK$' | sed 's/: .*//' | head -n 5 | tr '\n' ' ')"
  [ -z "$BADB" ] && BT="MANIFEST.sha256 matches" || { BT="MANIFEST.sha256 differs: $BADB"; reasons="$reasons; $BT"; }
else BT="no MANIFEST.sha256"; fi
NT="$(grep -l '^RESULT CERTIFIED' logs/[ef][vx]-[0-9][0-9].log 2>/dev/null | wc -l | tr -d ' ')"
# e8s (attack N3): every task of tasks.tsv has its log with RESULT CERTIFIED (a result file without its Stanage log is not accepted)
BADL=""; NTT=0
for nm in $(awk -F'\t' '!/^#/ && NF { print $2 }' tasks.tsv); do NTT=$((NTT + 1)); { [ -f "logs/$nm.log" ] && tr -d '\r' < "logs/$nm.log" | grep -q '^RESULT CERTIFIED'; } || BADL="$BADL$nm "; done
[ -z "$BADL" ] || reasons="$reasons; task logs without RESULT CERTIFIED: $(echo $BADL | cut -c1-200)"
if [ -z "$reasons" ]; then
  LINE="VERDICT: CERTIFIED (0, 6] -- assembly.m certified -> True, range {0, 6}, link None (large-radius link OPEN); assemble.log ends 'CERTIFIED: (0, 6] (partial assembly: False)'; $CT; $MT; start theory bound to the pinned exact coefficients, defdata, orbits; $IT; $BT; $AT; $NT task logs RESULT CERTIFIED (all $NTT tasks of tasks.tsv); no FAIL line in the assembly log"; rc=0
else
  LINE="VERDICT: NOT CERTIFIED --${reasons#;} ($AT)"; rc=1
fi
echo "$LINE ($(date))" > "$OUTF"; echo "$LINE"; exit $rc
