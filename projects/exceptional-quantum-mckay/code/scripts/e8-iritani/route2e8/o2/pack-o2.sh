#!/usr/bin/env bash
# pack-o2.sh -- builds the STAGE of the O2 archive (E8 Iritani form, Part A, Route 2, O2 = S2.12-S2.15 and lem:E8Inorm), byte for byte what
# becomes <project>/work/route2e8/o2/.  Written for the archive step of 14 Oct 2026 (session 982b2be2); adapted from the S1.14 packing
# (work/route2e8/s114: mklist4.pl and its README) and S2.11's mklist3.pl.  Reads only; writes only below $A (the o2arch folder).
#   0  every file of record is checked against its full SHA-256 (the round-3 final state, verify3-REPORT.txt); a mismatch stops the packer;
#      the bindings inside the outputs (script sha256s; orb's sha256 in s215's output; the s214b rerun files; the s212 manifest) likewise;
#   1  fresh unpacks of the project tarballs used as references (into $A/ref; never into the project);
#   2  the stage: per item the scripts, logs and outputs of record; the briefs; the notes; reports/; workflows/;
#   3  o2-tree.tar.gz = O2/dev as o2-tree/ less the files with a byte-identical copy in the project (mklist5.pl, every size);
#   4  o2-records.tar.gz = the rest of O2 and O2S (the survey) less the files with a byte-identical copy in the project (every size) and the
#      files of 100 KB or more with a copy earlier in the archive (mklist5.pl); OMITTED.txt lists both;
#   5  the two tarballs and OMITTED.txt must equal the ones the archive rerun tested (pinned below; tar | gzip is deterministic here); the tools,
#      README.txt (written by hand: $A/README.txt), audit/ (the archive rerun, $A/audit), the README's command block = the one the rerun ran
#      (audit/rerun-commands-README.txt), SHA256SUMS.txt (every file of the stage but itself), sha256sum -c.
# Usage: bash pack-o2.sh            (no arguments; the folders are fixed below)
set -u -o pipefail
SP="<scratch>/scratchpad"
P="G:/My Drive/Projects/TypeECRC"
O2="$SP/o2"; O2S="$SP/o2s"; DEV="$O2/dev"; DI="$DEV/work/route2e8/o2"; A="$SP/o2arch"; ST="$A/stage"; REF="$A/ref"; L="$A/lists"
WFS="<user home>/.claude/projects/G--My-Drive-Projects-TypeECRC-work-route2e8-s114/982b2be2-b8c5-49bd-9ef9-8b07914ada2b/workflows/scripts"
WFJ="<user home>/.claude/projects/G--My-Drive-Projects-TypeECRC/982b2be2-b8c5-49bd-9ef9-8b07914ada2b/subagents/workflows"
F="$P/cluster/e8-track-final/e8-track-survey"
stop() { echo "STOP  $*"; exit 2; }
pin() { local h; h="$(sha256sum "$2" 2>/dev/null | cut -c1-64)"; [ "$h" = "$1" ] || stop "$2: sha256 ${h:-missing}, pinned $1"; echo "  pin ok  ${1:0:8}  ${2#$SP/}"; }
has() { grep -qF -- "$1" "$2" || stop "$2 does not record $1"; }
case "$ST" in "$A"/stage) ;; *) stop "stage path";; esac

echo "== 0  pins of the final state (verify3-REPORT.txt) and the bindings"
pin 2046553b558be1ca0def3bbd7281027732e9c25439e43a203734cdf87b2320e4 "$DI/s212/s212-compare.wls"
pin 1fbf65ff02af0a07d28cd44f3be4fec526ed180ef236b7a7b2ff03362896cefa "$DI/s212/s212-compare-body.wls"
pin e1cc1526a1f895452b39dd7bbaee34a5330ca4680e44724f88d367d7d7e66476 "$DI/s212/s212-run.sh"
pin 62b87f4ffa1dd3f76af051ac0f2fa5a28766a42c0c1079d3799cbe17f24bdbf0 "$DI/s212/tamper.pl"
pin a71290fcdf931420f146dcd21da73ab665d9289428f97814882cc462fdf556a9 "$DI/s212/logs/s212-compare.log"
pin 42e5c0a8fb4b017ad3065a9f2cee139cf62602c97e7d894c54de8a8e87d16714 "$DI/s212/logs/s212-run.log"
pin 66860568d6d4bbbfe200860cb749de55997473dcdf885183595e5163fbd08099 "$DI/s212/logs/s212-run-manifest.txt"
pin e887e78312af2aea9a0112b9e260f0548c4b9f3aa3628714ba463bebbe4430e3 "$DI/s212/data/s212-compare.m"
pin a65a6c84496b75201df702110ebe487969be596cf197e91b8c2338d77755cb28 "$DI/s213/e8-s213.wls"
pin 11e74549453153b0083d357aafa5151002c66c91f6c0d2c8542f6827750360ae "$DI/s213/logs/e8-s213.log"
pin dffa7f80d0d431f6191506c74c9923c3d926e0165c1c6a642012f654c81381b9 "$DI/s213/data/e8-s213.m"
pin 10df776ef0724a690b706212dc5ae0d9687556c5e88d6d086f10acc6dc0c4d03 "$DI/orb/e8-orb.wls"
pin 67dd1bef37dd6cbd493267d4eaadc1d72d57619a0659c20384288f19d63fbc5d "$DI/orb/logs/e8-orb.log"
pin b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280 "$DI/orb/data/e8-orb.m"
pin cae67b311f48dd36de0da4fc7b23229c3cdf7daddcb5e7e1b179248b85b837c8 "$DI/s214/e8-s214.wls"
pin 8e8b7940f855714f1b4075f671de04014af078a64b89731e158e6bb6b4282691 "$DI/s214/logs/e8-s214.log"
pin 57323659a9ea70554697e6701e4b3dcce640bd105f9339ec5fc443a99bf7662d "$DI/s214/data/e8-s214.m"
pin 39c1a331d3fdd3934ead3c67303186ff662b9fc2d71bdd58b4742e434e19992f "$DI/s214/e8-s214b.wls"
pin 7ff1344ceb2e5b0eb3318a92bd1c5ed4a3f951487a62da7de4265de6ba197fbf "$DI/s214/logs/e8-s214b.log"
pin 4288f7b16f226b7ebe6de780265647c6ed2ef545c8da6a1aad03ec3aea9319ed "$DI/s214/data/e8-s214b.m"
pin 79c9006b9ca3d39cd7f6dd878cbf01ccd67eab55e7d8b2884b31ca4c15bb72f7 "$DI/s214/data/startcopy/start-rerun.m"
pin a463a65b09ae7c4a79f2fdb557a734687cafd2f4c42991b377737a95c5c87ac2 "$DI/s214/data/startcopy/vtrack-start-output.txt"
pin 999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034 "$DI/s215/e8-s215.wls"
pin 0686b2bd754c1d68ac82949fef5a6d18a018e519218d57574fc9406141b41739 "$DI/s215/e8-s215-body.wls"
pin 50d32c9d24de240fb924322c3839fd44bee35f68678fd1e594435bfe6be9788f "$DI/s215/logs/e8-s215.log"
pin 83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a "$DI/s215/data/e8-s215.m"
pin de73633b1f5bcc4228eafb2a0a5f60dd2fdd8f15eea072dfea8c2898704c591f "$DEV/work/TCWORK-ROOT.txt"
pin 4257cd284a57d1a2036fd3cf96d95a959a12cca24f2b17ff13da22cec9f7a665 "$O2/notes/R-E8-proof.txt"
pin d1c85564401fa0824fde16df63cbd95eb0f0a2ba3c2319e25ee06cc40d68cc67 "$O2/notes/notes-sources.txt"
pin a981270fbd734089b4a782fe3524d29fbe3497c445a61c666fd1d2dc74d0f521 "$O2/notes/chk/work/route2e8/notes/e8-notes-k.wls"
pin efabc9a3b7f0fb21b6b657343d9af028957cd7a347b50eee99c5243b438464a6 "$O2/notes/chk/e8-notes-k-body.wls"
pin f836fba2934d911013681855557480a245970a2ac0813a812654c3165686bc1f "$O2/notes/chk/work/route2e8/notes/logs/e8-notes-k.log"
pin ea7f11e941d6e8e1f2976e96f377090aa0e76ca86fa854d84dc0cee462f119c2 "$O2/notes/chk/work/route2e8/notes/data/e8-notes-k.m"
pin 62500e1a7977f162e3506839242db5afcf086b9dfe3a058d4ff2931605e98883 "$O2/reports/verify3-REPORT.txt"
# the runnable s212-compare and e8-s215 are the 2-line location block + their bodies
cmp -s <(tail -n +3 "$DI/s212/s212-compare.wls") "$DI/s212/s212-compare-body.wls" || stop "s212-compare.wls != locblock + body"
cmp -s <(tail -n +3 "$DI/s215/e8-s215.wls") "$DI/s215/e8-s215-body.wls" || stop "e8-s215.wls != locblock + body"
for f in s212/s212-compare.wls s213/e8-s213.wls orb/e8-orb.wls s214/e8-s214.wls s214/e8-s214b.wls s215/e8-s215.wls; do
  cmp -s <(head -n 2 "$DI/$f") "$P/work/route2e7/rE7/locblock.txt" || stop "$f: the first two lines are not P/work/route2e7/rE7/locblock.txt"; done
echo "  the six scripts begin with P/work/route2e7/rE7/locblock.txt; s212-compare.wls and e8-s215.wls = locblock + body"
# each output records its script (and s215 orb's output, s214b its rerun files, s212 the driver, tamper.pl, the run log and the manifest)
has 2046553b558be1ca0def3bbd7281027732e9c25439e43a203734cdf87b2320e4 "$DI/s212/data/s212-compare.m"
has e1cc1526a1f895452b39dd7bbaee34a5330ca4680e44724f88d367d7d7e66476 "$DI/s212/data/s212-compare.m"
has 62b87f4ffa1dd3f76af051ac0f2fa5a28766a42c0c1079d3799cbe17f24bdbf0 "$DI/s212/data/s212-compare.m"
has 42e5c0a8fb4b017ad3065a9f2cee139cf62602c97e7d894c54de8a8e87d16714 "$DI/s212/data/s212-compare.m"
has 66860568d6d4bbbfe200860cb749de55997473dcdf885183595e5163fbd08099 "$DI/s212/data/s212-compare.m"
has a65a6c84496b75201df702110ebe487969be596cf197e91b8c2338d77755cb28 "$DI/s213/data/e8-s213.m"
has 10df776ef0724a690b706212dc5ae0d9687556c5e88d6d086f10acc6dc0c4d03 "$DI/orb/data/e8-orb.m"
has cae67b311f48dd36de0da4fc7b23229c3cdf7daddcb5e7e1b179248b85b837c8 "$DI/s214/data/e8-s214.m"
has 39c1a331d3fdd3934ead3c67303186ff662b9fc2d71bdd58b4742e434e19992f "$DI/s214/data/e8-s214b.m"
has 79c9006b9ca3d39cd7f6dd878cbf01ccd67eab55e7d8b2884b31ca4c15bb72f7 "$DI/s214/data/e8-s214b.m"
has a463a65b09ae7c4a79f2fdb557a734687cafd2f4c42991b377737a95c5c87ac2 "$DI/s214/data/e8-s214b.m"
has 999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034 "$DI/s215/data/e8-s215.m"
has b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280 "$DI/s215/data/e8-s215.m"
has a981270fbd734089b4a782fe3524d29fbe3497c445a61c666fd1d2dc74d0f521 "$O2/notes/chk/work/route2e8/notes/data/e8-notes-k.m"
for f in "$DI/s212/data/s212-compare.m" "$DI/s213/data/e8-s213.m" "$DI/orb/data/e8-orb.m" "$DI/s214/data/e8-s214.m" "$DI/s214/data/e8-s214b.m" \
         "$DI/s215/data/e8-s215.m" "$O2/notes/chk/work/route2e8/notes/data/e8-notes-k.m"; do has '"result" -> "ALL CHECKS PASSED"' "$f"; done
for f in "$DI/s212/logs/s212-compare.log" "$DI/s213/logs/e8-s213.log" "$DI/orb/logs/e8-orb.log" "$DI/s214/logs/e8-s214.log" "$DI/s214/logs/e8-s214b.log" \
         "$DI/s215/logs/e8-s215.log" "$O2/notes/chk/work/route2e8/notes/logs/e8-notes-k.log"; do
  [ "$(tail -n 1 "$f" | tr -d '\r')" = "ALL CHECKS PASSED" ] || stop "$f does not end ALL CHECKS PASSED"; done
[ "$(tail -n 1 "$DI/s212/logs/s212-run.log" | tr -d '\r')" = "s212-run.sh: ALL CHECKS PASSED" ] || stop "s212-run.log last line"
for x in s213/data/e8-s213 orb/data/e8-orb s214/data/e8-s214 s214/data/e8-s214b s215/data/e8-s215 s212/data/s212-compare; do
  [ -e "$DI/$x.FAILED.m" ] && stop "$DI/$x.FAILED.m present (verify3 NOTE-1: accept an output only when FAILED.m is absent)"; done
echo "  outputs record their scripts; s215 records orb b76d0fc5; s214b records its rerun files; every output verdict ALL CHECKS PASSED;"
echo "  every log of record ends ALL CHECKS PASSED; no FAILED.m beside an output"
nm=0; while read -r h p; do case "$p" in O2:*) f="$O2/${p#O2:}";; TCWork:*) f="$DEV/work/${p#TCWork:}";; *) stop "manifest root $p";; esac
  [ "$(sha256sum "$f" | cut -c1-64)" = "$h" ] || stop "s212 manifest: $p"; nm=$((nm+1)); done < <(tr -d '\r' < "$DI/s212/logs/s212-run-manifest.txt")
[ "$nm" = 29 ] || stop "s212 manifest: $nm lines"
echo "  the s212 run manifest (29 files) equals the files present"

echo "== 1  references: fresh unpacks of project tarballs (into $REF)"
rm -rf "$REF" "$L"; mkdir -p "$REF/classes-back" "$REF/e8-track" "$REF/s211rec" "$REF/e8-thim-classes" "$REF/e8-thim-basis" "$REF/e8-thim-basis-fix2" "$L" || stop mkdir
tar --force-local -xzf "$P/cluster/e8-thim-classes-back.tar.gz" --strip-components=1 -C "$REF/classes-back" || stop "unpack classes-back"
tar --force-local -xzf "$P/scripts/e8-track.tar.gz" -C "$REF/e8-track" || stop "unpack e8-track"
tar --force-local -xzf "$P/work/route2e8/s211/s211-records.tar.gz" -C "$REF/s211rec" || stop "unpack s211-records"
tar --force-local -xzf "$P/scripts/e8-thim-classes.tar.gz" -C "$REF/e8-thim-classes" || stop "unpack e8-thim-classes"
tar --force-local -xzf "$P/scripts/e8-thim-basis.tar.gz" -C "$REF/e8-thim-basis" || stop "unpack e8-thim-basis"
tar --force-local -xzf "$P/scripts/e8-thim-basis-fix2.tar.gz" -C "$REF/e8-thim-basis-fix2" || stop "unpack e8-thim-basis-fix2"
sha256sum "$P/cluster/e8-thim-classes-back.tar.gz" "$P/scripts/e8-track.tar.gz" "$P/work/route2e8/s211/s211-records.tar.gz" "$P/scripts/e8-thim-classes.tar.gz" \
  "$P/scripts/e8-thim-basis.tar.gz" "$P/scripts/e8-thim-basis-fix2.tar.gz" | sed 's/^/  /'

echo "== 2  the stage"
rm -rf "$ST"; mkdir -p "$ST" || stop "mkdir stage"
cpf() { mkdir -p "$(dirname "$ST/$2")" && cp -p "$1" "$ST/$2" || stop "cp $1"; }
for f in s212-compare.wls s212-compare-body.wls s212-run.sh tamper.pl data/s212-compare.m \
         logs/s212-compare.log logs/s212-run.log logs/s212-run-manifest.txt logs/theory-rerun.log logs/assemble-rerun.log \
         logs/assemble-tamper-t1.log logs/assemble-tamper-t2.log logs/assemble-tamper-t3.log logs/screen-F.list logs/screen-F.txt \
         logs/screen-copy.list logs/screen-copy.txt logs/screen-ctl-t1.txt logs/screen-ctl-bs.txt logs/screen-info-t23.txt \
         logs/s212-tamper.txt logs/s212-runs.txt; do cpf "$DI/s212/$f" "s212/$f"; done
for f in e8-s213.wls logs/e8-s213.log data/e8-s213.m; do cpf "$DI/s213/$f" "s213/$f"; done
for f in e8-orb.wls logs/e8-orb.log data/e8-orb.m; do cpf "$DI/orb/$f" "orb/$f"; done
for f in e8-s214.wls e8-s214b.wls logs/e8-s214.log logs/e8-s214b.log logs/e8-s214b.exit.txt data/e8-s214.m data/e8-s214b.m \
         data/startcopy/start-rerun.m data/startcopy/vtrack-start-output.txt; do cpf "$DI/s214/$f" "s214/$f"; done
for f in e8-s215.wls e8-s215-body.wls logs/e8-s215.log data/e8-s215.m; do cpf "$DI/s215/$f" "s215/$f"; done
for f in BRIEF-O2.txt BRIEF-O2-R2.txt BRIEF-O2-R3.txt notes/R-E8-proof.txt notes/notes-sources.txt; do cpf "$O2/$f" "$f"; done
cpf "$O2/notes/chk/work/route2e8/notes/e8-notes-k.wls" notes/chk/e8-notes-k.wls
cpf "$O2/notes/chk/e8-notes-k-body.wls" notes/chk/e8-notes-k-body.wls
cpf "$O2/notes/chk/work/route2e8/notes/logs/e8-notes-k.log" notes/chk/logs/e8-notes-k.log
cpf "$O2/notes/chk/work/route2e8/notes/data/e8-notes-k.m" notes/chk/data/e8-notes-k.m
for f in "$O2"/reports/*; do cpf "$f" "reports/$(basename "$f")"; done
for w in s113-role-research:wf_f89f07c1-81f o2-norm-survey:wf_733b7b4a-514 e8-o2-build:wf_037d1a7e-bf4 e8-o2-fix2:wf_9cfa0761-3f9 e8-o2-fix3:wf_d2ae686c-582; do
  n="${w%%:*}"; r="${w##*:}"; cpf "$WFS/$n-$r.js" "workflows/$n-$r.js"; cpf "$WFJ/$r/journal.jsonl" "workflows/workflow-journal-$n.jsonl"; done
# the stage's per-item files are byte-identical to DEV (and the notes, briefs, reports to O2)
for f in $(cd "$ST" && find s212 s213 orb s214 s215 -type f); do cmp -s "$ST/$f" "$DI/$f" || stop "stage $f differs from DEV"; done
for f in $(cd "$ST/reports" && ls); do cmp -s "$ST/reports/$f" "$O2/reports/$f" || stop "reports/$f"; done
[ "$(ls "$ST/reports" | wc -l)" = "$(ls "$O2/reports" | wc -l)" ] || stop "reports count"
echo "  per-item files: $(cd "$ST" && find s212 s213 orb s214 s215 -type f | wc -l), byte-identical to DEV; reports: $(ls "$ST/reports" | wc -l); workflows: $(ls "$ST/workflows" | wc -l)"

echo "== 3  o2-tree.tar.gz"
perl "$A/tools/mklist5.pl" "$O2" dev none dev/work/TCWORK-ROOT.txt "$L" 1 999999999999 "ARCHIVE/o2-tree.tar.gz" \
  "$F" "PROJECT/cluster/e8-track-final/e8-track-survey" \
  "$REF/classes-back" "PROJECT/cluster/e8-thim-classes-back.tar.gz(--strip-components=1)" \
  "$P/work/route2e8/s0/op" "PROJECT/work/route2e8/s0/op" \
  "$P/scripts/data/e8" "PROJECT/scripts/data/e8" || stop "mklist5 tree"
mv "$L/keep.lst" "$L/tree-keep.lst"; mv "$L/keep.tsv" "$L/tree-keep.tsv"; mv "$L/omit.txt" "$L/tree-omit.txt"
[ "$(grep -c '' "$L/tree-omit.txt")" = 27 ] || stop "tree: $(grep -c '' "$L/tree-omit.txt") omissions, 27 expected (classes-back 18, startcopy 9)"
grep -v '^dev/work/route2e8/o2/s215/classes-back/\|^dev/work/route2e8/o2/s214/data/startcopy/' "$L/tree-omit.txt" && stop "tree: an unexpected omission"
tar --force-local -czf "$ST/o2-tree.tar.gz" -C "$O2" --transform 's,^dev/,o2-tree/,' --null -T "$L/tree-keep.lst" || stop "tar tree"
echo "  o2-tree.tar.gz: $(tar --force-local -tzf "$ST/o2-tree.tar.gz" | grep -vc '/$') files, $(stat -c %s "$ST/o2-tree.tar.gz") bytes"

echo "== 4  o2-records.tar.gz"
perl "$A/tools/mklist5.pl" "$SP" "o2 o2s" \
  "o2/dev o2/reports o2/notes/R-E8-proof.txt o2/notes/notes-sources.txt o2/BRIEF-O2.txt o2/BRIEF-O2-R2.txt o2/BRIEF-O2-R3.txt" \
  "o2/inputs o2s/inputs" "$L" 1 102400 "ARCHIVE/o2-records.tar.gz" \
  "$F" "PROJECT/cluster/e8-track-final/e8-track-survey" \
  "$P/work/route2e8/s0/op" "PROJECT/work/route2e8/s0/op" \
  "$REF/classes-back" "PROJECT/cluster/e8-thim-classes-back.tar.gz(--strip-components=1)" \
  "$P/cluster/e8-thim-classes-back.tar.gz" "PROJECT/cluster/e8-thim-classes-back.tar.gz" \
  "$REF/e8-thim-classes" "PROJECT/scripts/e8-thim-classes.tar.gz" \
  "$REF/e8-thim-basis" "PROJECT/scripts/e8-thim-basis.tar.gz" \
  "$REF/e8-thim-basis-fix2" "PROJECT/scripts/e8-thim-basis-fix2.tar.gz" \
  "$REF/e8-track" "PROJECT/scripts/e8-track.tar.gz" \
  "$P/scripts/data/e8" "PROJECT/scripts/data/e8" \
  "$P/work/eki/data" "PROJECT/work/eki/data" \
  "$P/work/route2e7/rE7" "PROJECT/work/route2e7/rE7" \
  "$REF/s211rec" "PROJECT/work/route2e8/s211/s211-records.tar.gz" \
  "$DEV" "ARCHIVE/o2-tree.tar.gz(o2-tree/)" || stop "mklist5 records"
mv "$L/keep.lst" "$L/rec-keep.lst"; mv "$L/keep.tsv" "$L/rec-keep.tsv"; mv "$L/omit.txt" "$L/rec-omit.txt"
tar --force-local -czf "$ST/o2-records.tar.gz" -C "$SP" --null -T "$L/rec-keep.lst" || stop "tar records"
echo "  o2-records.tar.gz: $(tar --force-local -tzf "$ST/o2-records.tar.gz" | grep -vc '/$') files, $(stat -c %s "$ST/o2-records.tar.gz") bytes"

echo "== 5  OMITTED.txt, the tools, README.txt, SHA256SUMS.txt"
nt="$(grep -c '' "$L/tree-omit.txt")"; nr="$(grep -c '' "$L/rec-omit.txt")"
{
  echo "Files of the O2 archive (work/route2e8/o2) left out of its two tarballs.  Every one has a byte-identical copy (the same sha256): in the"
  echo "project (PROJECT = the project folder; a name ending in .tar.gz, or .tar.gz(--strip-components=1), means the file of that path in a fresh"
  echo "unpack of that project tarball, with that option), or elsewhere in this archive (ARCHIVE = this folder).  Made by pack-o2.sh with"
  echo "mklist5.pl: o2-tree.tar.gz omits the files with a copy in the project at every size; o2-records.tar.gz omits the files with a copy in the"
  echo "project at every size (the unpacked copies of F, of op's data and of the class files that the builders and reviewers made for their"
  echo "runs and controls) and the files of 100 KB (102400 bytes) or more with a copy earlier in the archive (o2-tree.tar.gz, or earlier in"
  echo "o2-records.tar.gz in sorted path order), and keeps o2/inputs and o2s/inputs in full."
  echo "Columns: path in the tarball | bytes | sha256 | identical copy"
  echo ""
  echo "A. o2-tree.tar.gz: $nt files (paths below o2-tree/; the README's HOW TO RERUN restores s215/classes-back from the class tarball;"
  echo "   e8-s214b deletes data/startcopy and copies its nine files from F itself at every run)"
  sed 's,^dev/,o2-tree/,' "$L/tree-omit.txt"
  echo ""
  echo "B. o2-records.tar.gz: $nr files (paths as in the tarball: o2/... = the session scratchpad's o2/, o2s/... = its o2s/)"
  cat "$L/rec-omit.txt"
  echo ""
  echo "C. Parts of o2/ that are in this archive outside o2-records.tar.gz: o2/dev -> o2-tree.tar.gz (as o2-tree/); o2/reports -> reports/;"
  echo "   o2/notes/R-E8-proof.txt, o2/notes/notes-sources.txt -> notes/; o2/BRIEF-O2.txt, BRIEF-O2-R2.txt, BRIEF-O2-R3.txt -> this folder."
} > "$ST/OMITTED.txt"
# the archive rerun (README section 10) tested these two tarballs and this OMITTED.txt; the pack is deterministic, so a repack must give them again
TESTED_TREE=a81cfb99e74a17635ef58923199a298c2414a521b6c8cac241539a87b1d182cf
TESTED_REC=83755693915dfe86f4fb61c7a56db35d05a0af2be0529659e51f757a0cfba4ae
TESTED_OMIT=c81135485c35b5d1f438fbafc2e1662660de8efbca42d8e64cafd11c85836b01
for x in "o2-tree.tar.gz $TESTED_TREE" "o2-records.tar.gz $TESTED_REC" "OMITTED.txt $TESTED_OMIT"; do set -- $x
  if [ "$(sha256sum "$ST/$1" | cut -c1-64)" = "$2" ]; then echo "  $1 = the one the archive rerun tested (${2:0:16}...)"; else stop "$1 is not the one the archive rerun tested"; fi; done
cpf "$A/tools/mklist5.pl" mklist5.pl; cpf "$A/tools/pack-o2.sh" pack-o2.sh
[ -f "$A/README.txt" ] && cpf "$A/README.txt" README.txt || echo "  (no README.txt yet)"
[ -d "$A/audit" ] && for f in "$A"/audit/*; do cpf "$f" "audit/$(basename "$f")"; done
# the README's command block (section 6) must be the one the archive rerun extracted and ran
if [ -f "$ST/README.txt" ] && [ -f "$ST/audit/rerun-commands-README.txt" ]; then
  cmp -s <(awk '/^6\. HOW TO RERUN/{s=1} /^7\. OPEN ITEMS/{s=0} s && /^    /' "$ST/README.txt" | sed 's/^    //') "$ST/audit/rerun-commands-README.txt" \
    && echo "  README section 6: the command block is the one the archive rerun ran" || stop "README section 6 differs from audit/rerun-commands-README.txt"; fi
grep -n $'\r' "$ST/README.txt" "$ST/OMITTED.txt" "$ST/pack-o2.sh" "$ST/mklist5.pl" >/dev/null 2>&1 && stop "CR in a file written for the stage"
LC_ALL=C grep -nP '[^\x09\x0a\x20-\x7e]' "$ST/OMITTED.txt" "$ST/pack-o2.sh" "$ST/mklist5.pl" >/dev/null 2>&1 && stop "non-ASCII in a tool or OMITTED.txt"
[ -f "$ST/README.txt" ] && LC_ALL=C grep -nP '[^\x09\x0a\x20-\x7e]' "$ST/README.txt" && stop "non-ASCII in README.txt"
(cd "$ST" && find . -type f ! -name SHA256SUMS.txt | sed 's,^\./,,' | LC_ALL=C sort | while IFS= read -r f; do sha256sum "$f"; done > SHA256SUMS.txt) || stop "SHA256SUMS"
(cd "$ST" && sha256sum -c --quiet SHA256SUMS.txt) || stop "sha256sum -c"
echo "  SHA256SUMS.txt: $(grep -c '' "$ST/SHA256SUMS.txt") files, sha256sum -c OK"
echo "  stage: $(find "$ST" -type f | wc -l) files, $(du -sb "$ST" | cut -f1) bytes"
echo "pack-o2.sh: DONE"
