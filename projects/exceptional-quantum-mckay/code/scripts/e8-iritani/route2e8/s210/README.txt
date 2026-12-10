work/route2e8/s210 -- E8 IRITANI FORM, PART A: RIGOUR REVIEW S2.10 OF THE VALIDATED TRACKER tracker-v3-e8 WITH RULE T
(11 Oct 2026, desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b; the user's instruction: "Launch S2.10 as soon as rule T's final review is
READY; findings get fixed and re-reviewed; nothing is submitted")

Workflow S2.10 (run wf_da0c8c0f-89a, 12 agents, 0 errors, 7 h 52 min, about 12:29-20:21): five reviews -> attack -> synthesis with the fixes ->
re-review (verify + re-attack) -> fix round 2 -> re-review round 2 (the script stops after round 2).  Nothing was submitted.
  role          verdict                         findings (CRITICAL/MAJOR/MINOR/NOTE)   report (reports/)
  coef          RIGOROUS_AFTER_FIXES            0/0/3/5                                review-coef-REPORT.txt
  start         RIGOROUS                        0/0/1/4                                review-start-REPORT.txt
  events        RIGOROUS                        0/0/2/5                                review-events-REPORT.txt
  core          RIGOROUS                        0/0/0/7                                review-core-REPORT.txt
  assembly      RIGOROUS_AFTER_FIXES            0/0/6/6                                review-assembly-REPORT.txt
  attack        NO_FALSE_CERTIFICATE_FOUND      0/0/2/5 (+ N3, a planted-code route)  attack-REPORT.txt
  synth (r1)    RIGOROUS_AFTER_FIXES            tree cbb9dc11                          synth-FINAL-REPORT.txt, synth-DIFF-vs-frozen.txt
  verify-r1     RIGOROUS_AFTER_FIXES            0/1/1/4  (V-1)                         verify-r1-REPORT.txt
  reattack-r1   NOT_RIGOROUS                    0/1/0/3  (R-1 = V-1)                   reattack-r1-REPORT.txt
  synth-r2      RIGOROUS_AFTER_FIXES            tree 9d416057                          synth-FINAL-REPORT-2.txt, synth-DIFF-s2-vs-s1.txt
  verify-r2     RIGOROUS                        0/0/0/5                                verify-r2-REPORT.txt
  reattack-r2   RIGOROUS_AFTER_FIXES            0/1/1/4  (R2-1, R2-N1; fixes tested,   reattack-r2-REPORT.txt
                                                NOT applied)
  ("tree" = sha256 of the tree's CODE-SHA256SUMS.txt, the anchor of a TEST build.)

RESULTS IN BRIEF (the reports give the evidence)
  - No reviewer found a CRITICAL finding.  No route to a false certificate of (0, 6] from the output of the pinned code was found; every route
    found needs a deliberately planted or hand-forged result file (the trust model H-TRUST: provenance from the Stanage logs, the whole-directory
    copy-back, the anchor, the final mode).
  - Coefficients (exact 6d98e6c6, balls 28904148): rows m = 0 and m = 9 proved outright; rows 1..8 by the modular reconstruction; the character
    layer now proved exactly (rev-ustruct.wls, F1); ONE input, the user's T_l data = the exterior-power characters of the 248 (H-C3), used only for
    the coordinate bound (margin 2^370 against 2^53.83) and checked by Schwartz-Zippel (false-pass probability <= 2^-157.8), not deterministically.
  - Core (vt-arith, vt-core) byte-identical to E7's reviewed files; events and rule T (vt-events-e8 8568340a) RIGOROUS; MINOR-1 of the rule-T review
    fixed (the third-label control now refused for "relation" in all 18 real groups).
  - The one MAJOR of round 1 (V-1 = R-1): the reader adopted for attack N3 ("read result files without evaluation") evaluated code written in
    Wolfram linear box syntax; both re-reviewers forged a "VERDICT: CERTIFIED (0, 6]" from 23 fabricated pieces with it.  Round 2 replaced the
    reader (e8s2, in vtrack-assemble.wls and e8-start-theory.wls): bytes read, printable ASCII only, no backslash except escaped ones,
    \[FormalZ], \[FormalV], symbols checked by full name.  Both round-2 reviewers confirm it closed (the same forgeries refused by "(a) attack N3";
    30 further payloads on both readers refused with no code run; all 1467 .m files Mathematica 13.2.1 wrote on Stanage for this project pass the
    screen).  Its completeness is an argument about the Wolfram parser (H-READ), confirmed by tests, not proved.

OPEN AT ARCHIVING (none blocks the honest pipeline; the decisions are the user's)
  R2-1  MAJOR (reattack-r2, section 2)  The assembler's rule-T re-check (translateRuleWhy, vtrack-assemble.wls lines 349-373) checks that every
        RECORDED member is a 2 pi i-copy of the representative, but not that every such copy in bendsBefore WAS recorded.  A record that drops a
        member, with every derived field recomputed, passes when its piece is assembled ALONE (partial); a FULL assembly refuses it at the next
        boundary and at canonFrom.  The pinned job's T4 makes every honest group complete (an exact check on the 18 real groups: complete).
        Tested fix (one block + a built-in control): reattack-r2/patch-complete.pl in s210-records.tar.gz, tests runs/att6.  Needed if the
        assembler is to be a stand-alone re-check of one piece (the desktop re-assembly, R_E8).  NOT applied.
  R2-N1 MINOR (reattack-r2, section 5)  verdict-e8.sh (6) reads the input hashes after the FIRST "inputs"-><| of assembly.m; a planted event key
        "inputs" makes it skip two of its checks.  Tested one-character fix (the LAST occurrence: ${C##*...}).  NOT applied.
  VR2-N1..N5 NOTEs (verify-r2): the V-2 built-in control is tautological (it re-evaluates the predicate, not the check line); a count in
        FINAL-REPORT-2 1.1 is wrong (26 theory control lines, not 27); H-READ evidence; the MINOR-2 options' one asymmetry; the screen refuses an honest
        file whenever Put had to escape something (fail-safe).
  MINOR-2 (the user's decision, reports/minor2/README-MINOR2.txt): a rule-T group whose members use only two labels is accepted with an INFO
        line under option (a).  (i) refuse it in T1 (vt-events-e8.wl), or (ii) tie it to a certified far-end switch in the assembler.  Both
        rewritten against the round-2 sources and tested; neither applied.  None occurs in the inventory of the nine base classes.
  The synthesis' open items O1-O8 (synth-FINAL-REPORT-2.txt section 7): O1 the large-radius link (C4); O2 R_E8 from the certified data;
        O3 H-C3; O4 the real build, its short review (the anchor), the final run, the copy-back checks; O5 MINOR-2; O6 start S-5; O7 packaging;
        O8 H-READ and N-CK.
  NEXT (synth-FINAL-REPORT-2.txt section 6): the real build from the 17 real class files (about 1.5 h local), its short review that records the
        anchor, then ONE Stanage run that can be the final certified run (6.3, four conditions; condition (4): the inventory classifier on the
        17 real classes shows no two-label rule-T group, or MINOR-2 decided before packing).  Estimated 10-13 kernel-hours, wall 1.5-2 h.

AUDIT BY THE MAIN SESSION (11 Oct, 20:20-20:35)
  The final tree E8REV/synth/e8-track: sha256(CODE-SHA256SUMS.txt) = 9d4160576d792e20380c16ba416e4f60443b0c629d4a95e081dc50bbf04c1f12, 32 of 32
  files OK; the same value in the synthesis' result and in both round-2 reviewers' results.  bundles/e8-track-survey.tar.gz (e75e7aaf, the
  synthesis' dev/out tarball, listed in its SHA256SUMS.txt) unpacks to a tree identical (diff -r) to E8REV/synth/e8-track.  find over the
  project: no file newer than the brief except the user's copy-back of 16:18 into cluster/ (tarballs), the archive work/route2e8/ruleT, the
  check O4 (work/route2e8/o4) and the status log; no agent wrote into the project.  The E8 root inputs were never copied (the coef reviewer
  read DictFileRed.bin and SolFileE8Red.bin in place).

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt, mklist3.pl (ruleT's, unchanged; made the file list)
  BRIEF-S210.txt       the brief (E8REV/BRIEF.txt);  s210-workflow.js  the workflow script
  reports/             the 12 agents' reports, the synthesis' two DIFFs, workflow-journal.jsonl (each agent's returned result), minor2/ (the
                       MINOR-2 proposals of round 2: README, the two diffs, their perl forms, test-minor2.wls)
  bundles/             e8-track-survey.tar.gz (+ .sha256): the reviewed TEST build after round 2 (anchor 9d416057; NOT for submission)
  s210-records.tar.gz  the whole scratchpad folder e8rev/ (12369 files: frozen/, the five reviews, attack/, synth/ with s2/, dev/, proposals/,
                       verify-r1/2, reattack-r1/2), less the 573 files of OMITTED.txt (identical copies in the project, in
                       work/route2e8/{d1,d2,ruleT}/*-records.tar.gz, in cluster/e8-run1, or earlier in this archive): 11796 files.
                       Unpack: tar -xzf s210-records.tar.gz -C <dir>  (add --force-local for a Windows path with a drive letter).
