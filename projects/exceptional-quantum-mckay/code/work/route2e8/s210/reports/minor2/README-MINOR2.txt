MINOR-2 OF THE RULE-T REVIEW (E8T/review-ruleT-r1): TWO PROPOSALS, NEITHER APPLIED -- THE USER DECIDES
(synthesis of the E8 rigour review S2.10, 11 Oct 2026; folder E8REV/synth/proposals)

ROUND 2 (e8s2, the synthesis' fix round 2, 11 Oct 2026; the round-1 files are kept as <name>.s1):
  - both diffs are REGENERATED against the round-2 reviewed sources (vtrack-assemble-src.wls changed in round 2: the reader; vt-events-e8.wl
    is unchanged, 8568340a): MINOR2-option-i.diff, MINOR2-option-ii.diff (made in src2/: orig, i, ii);
  - re-review V-4 (NOTE) is addressed in option (i): the assembler part now has a BUILT-IN control with the targeted tag "twolabel" (a
    constructed two-label record: string 1, [1:1, 2:0] O 1:5 and its shift by 1, [1:2, 2:1] O 1:6) and its POSITIVE TWIN (the same record
    with the obstacles of a third label, 3:5 and 3:6, is "ok"), so the refusal is shown to come from the two-label condition alone;
  - RE-TESTED on round-2 trees (scratch copies; logs in E8REV/synth/s2/logs):
      test-minor2-i.log    40/0  option (i) at function level (test-i-s2/M: job T1 refuses III.16 with "two labels"; the 18 real groups still
                                 accepted; translateRuleWhy "twolabel" on the forged record);
      test-minor2-none.log 39/0  the round-2 reviewed tree (current behaviour: III.16 admitted, the forged record "ok");
      asm-M2-cur-twolabel-rT     the round-2 reviewed assembler: the forged two-label rule-T record passes (TEST ONLY) with the INFO line;
      asm-M2i-g1-s5, asm-M2i-J00-base   option (i)'s assembler (test-i-s2/MA, TA: the assembler alone patched, so the honest job manifests
                                 still match): every check passes, the positive twin "ok", the V-4 control refused by "twolabel" (28/28);
      asm-M2i-twolabel-rT        option (i)'s assembler on the forged record: NOT CERTIFIED by "(e) rT" (tag "twolabel"); the six
                                 built-in rT controls on that corrupted first group are then refused by "twolabel" instead of their targets
                                 and add FAIL lines (reattack R-N2: harmless, they only add FAILs);
      asm-M2ii-twolabel-rT       option (ii) (test-ii-s2/T): NOT CERTIFIED by "(e) minor2-ii" ALONE (1 FAIL);
      asm-M2ii-J00-base, asm-M2ii-g1-s5, asm-M2ii-reg-058   option (ii): every check passes, its positive twin tied, its 3 controls refused.
  The assessment below is unchanged.

THE QUESTION
  T1 as implemented (vt-events-e8.wl VTETranslateScope) admits a rule-T group whose triples {A, B, O} use only TWO labels a, b.  Such a group
  sits at a modulus crossing |u_a| = |u_b| (each member a single two-label insert, c_i = 2 pi k_i Re(ell_b - ell_a), events review I.8), and
  option (a) as implemented exempts it from the far-end tie with an INFO line only.  BRIEF-T step 3 describes the exempt groups as "three
  labels, not modulus crossings".  No such group occurs: the inventory of the nine base classes, every rule-T run, and every record of this
  review (18 rule-T groups, all with three labels).

THE CURRENT CODE (option (a) as implemented) IS SOUND (events review section 3, MINOR-2; re-checked here): the identity c' = c (common shift)
  and c' = -c, f' = q - f (reversal) does not use the far end or the number of labels; each member's zero is certified on its own by
  crossDecide; T4 re-checks the new list.  The tie to a far-end switch is a consistency check (E7: assembly A6, MINOR), not part of the proof.
  Measured here (logs/asm-M2-twolabel-rT-current.log): the attack's forged two-label rule-T record (runs/minor2/A-twolabel-rT) passes the
  reviewed assembler's rT re-check (now with P1) and is named in the INFO line "rule-T group(s) whose members use only TWO labels".

OPTION (i): REFUSE A TWO-LABEL GROUP IN T1           diff: MINOR2-option-i.diff        apply: perl minor2-option-i.pl <tracker dir>
  vt-events-e8.wl VTETranslateScope: after the degenerate-triple test, fail["the members use only the labels {a, b} (two labels: a modulus
  crossing): not a rule-T group (minor2-i)"]; the assembler's translateRuleWhy mirrors it (tag "twolabel").  Effect: the job meets the e8r1
  noRule refusal and stops FAILED at such a group (on Stanage, before the assembly).
  TESTED HERE (scratch tree test-i/M, function level; logs/test-minor2-i.log, 39 PASS 0 FAIL; the same script on the reviewed tree,
  logs/test-minor2-none.log, 39 PASS 0 FAIL, shows the current behaviour):
    - the events review's two-label group III.16 ([1:0, 2:0] O 1:1 and its shift by 5) is REFUSED by the job's T1 with the targeted reason
      ("two labels"); without option (i) it is admitted;
    - REGRESSION: all 18 real rule-T groups (g1-s5, g2-s5 of this review; g1-all, g2-allA, g2-allB of the rule-T stage) are still accepted by
      VTETranslateGroup with their recorded edges, shifts and sides, and translateRuleWhy = "ok";
    - the forged two-label record is refused by translateRuleWhy with "twolabel" (without option (i): "ok").
  STILL NEEDED IF CHOSEN: (1) the rule-T unit test rt-unit gets the III.16 control (refused, reason "two labels"); (2) vt-events-e8.wl
  changes, so every job result must be recomputed (the job manifests record it): the rule-T stage's job reruns (g1-s5, g2-s5, reg-058,
  reg-062, reg-071, g1-all, g2-allA, g2-allB, next-*: about 40 min of kernel time on the desktop) and the bundle tests (stand-in, job,
  unpack: about 25 min); (3) a new pin of nothing (vt-events-e8.wl is bound by equality, not by a constant), a new CODE-SHA256SUMS.txt and
  anchor; (4) a short re-review of the two changed files.

OPTION (ii): ADMIT IT AND TIE IT TO THE FAR-END SWITCH IN THE ASSEMBLER     diff: MINOR2-option-ii.diff     apply: perl minor2-option-ii.pl <tracker dir>
  vtrack-assemble.wls only: a new check "(e) minor2-ii: every rule-T group whose members use only two labels is tied to a certified far-end
  switch (same two labels, intersecting enclosures)", a constructed two-label record (string 1: [1:0, 2:0] O 1:5 and its shift by 1) as the
  built-in control (no switch; a switch of other labels; a switch at another instant: all refused) and as the positive twin (a switch 1 -> 2
  at its instant: tied).  The job and vt-events-e8.wl are unchanged, so no job result changes.
  TESTED HERE (scratch trees test-ii/T and test-ii/M; logs/asm-M2ii-*.log): the forged two-label record is NOT CERTIFIED by the new check
  alone (1 FAIL: "(e) minor2-ii"); the honest baselines J00 (TEST tree, [1/500, 1/480]), g1-s5 and reg-058 (dev-mixed) pass every check with
  the new check, its positive twin and its three controls ("TEST ONLY ... every check passed").
  STILL NEEDED IF CHOSEN: the assembler's tests (the stand-in, job and unpack tests of the bundle; the assembly suites asm-tests.sh,
  run-ctl.sh, run-base.sh of this synthesis: about 15 min), a new CODE-SHA256SUMS.txt and anchor, a short re-review of one file.

WHAT THE EVIDENCE FAVOURS
  Soundness does not decide it: the certificate is sound under the current code, under (i) and under (ii) (events review; attack 11f: a
  forged two-label record shows the policy, not a false event).  The reviewers' remaining arguments:
    - for (i): it makes T1 coincide with the user's specification (BRIEF-T step 3: rule T is for three-label translates, "not modulus
      crossings"), and a surprise fails EARLY, in the job, with a STOP line naming the group, before any assembly;
    - for (ii): it is the cheaper change (one file, no job result recomputed) and keeps E7's consistency tie for every two-label group,
      whether one-edge (E7's rule) or on translated edges;
    - against (i): it changes a job file after the review (all results recomputed; the rule-T job tests rerun);  against (ii): the tie
      carries no rigour (E7 A6), and a two-label group away from the far switch is refused only at assembly, after the Stanage run.
  On balance the evidence slightly favours (i), on fidelity to the specification and fail-early grounds; (ii) is the choice if no job file
  is to change after this review.  The real class files decide whether it matters at all: the inventory classifier on the 17 real files
  (events review R3) must show no two-label rule-T group, in which case both options are dormant.

FILES
  MINOR2-option-i.diff, MINOR2-option-ii.diff   unified diffs against the reviewed sources (dev/dev/work/route2e8/cert8/tracker/vt-events-e8.wl
                                                 and vtrack-assemble-src.wls)
  minor2-option-i.pl, minor2-option-ii.pl        the same changes as literal OLD/NEW replacements (each OLD exactly once)
  test-minor2.wls                                the function-level test (S1-S3)
  test-i/, test-ii/                              the scratch trees the options were tested in in round 1 (NOT the reviewed tree)
  e8s2: src2/ (orig, i, ii: the round-2 sources and the patched copies the diffs are made from); test-i-s2/{T, M} (option (i) applied,
  job and assembler), test-i-s2/{TA, MA} (the assembler part only), test-ii-s2/{T, M}: the round-2 scratch trees (NOT the reviewed tree);
  the inputs of the round-2 assemblies are in E8REV/synth/s2/runs/minor2-s2/{cur, i, ii}.
