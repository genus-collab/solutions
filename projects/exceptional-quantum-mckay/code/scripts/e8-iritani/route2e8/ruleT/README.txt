work/route2e8/ruleT -- E8 IRITANI FORM, PART A: THE TRACKER'S RULE T (exactly simultaneous inserts on 2 pi i-translated edges)
(11 Oct 2026, desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b; the user's "yes" to steps 0-5 with option (a): BRIEF-T.txt section 0)

Workflow e8-ruleT (run wf_1664bf7f-3db, 3 agents, 0 errors, 5 h 21 min, about 07:05-12:26): inventory -> build -> adversarial review
(review READY AFTER FIXES with minor findings only, so no fix round).
  role        verdict                         delivered
  inventory   DONE                            reports/inventory-REPORT.txt, inventory-INVENTORY.txt
  ruleT       DONE                            bundles/e8-track-survey.tar.gz c82b04be (a TEST build from synthetic classes; 32 files in
                                              CODE-SHA256SUMS.txt); reports/ruleT-REPORT.txt, ruleT-DIFF-rT.txt (against day 1's round 2)
  review r1   READY AFTER FIXES, 0B/0M/2m     reports/review-ruleT-r1-REPORT.txt (sha256 of the tar verified)

RESULTS IN BRIEF (the reports give the evidence)
  Step 0, inventory (numerical, not a certificate): in the nine base classes every multi-event step is K2 (the two-label one-edge group at
    about 0.5880, 10 or 12 inserts, with the far switch 1 -> 2) or K3 (G1 at 0.96770: 7 members, or 8 in 2' L17, 4 L35, 6 L35, 2 L49, with one
    reversed hairpin partner, m = 0; G2 at 1.33503: 6 members, none reversed).  NO K4: nothing outside rule T and the existing v3 rule.  One
    hairpin (H = 1:1, formed at 0.628829 (k0 = 0) or 0.622696 (k0 = 1)); its only later events are G1's reversed pair.  The classifier
    was re-implemented independently by the reviewer: same partition, kinds, shifts and reversal flags in all 24 multi-event steps.
  Steps 1-4, rule T: a NEW file vt-events-e8.wl (VTETranslateScope = T1 exact from the ids; VTETranslateGroup = T2); vt-arith, vt-core,
    vt-events, vt-wall byte-identical to E7's reviewed files (06132762, 244e714f, ee8fb94c, 1caa5219); one branch in vtrack-job.wls (T3, T4,
    T5 'translateGroup' record); in vtrack-assemble.wls an exact re-check (translateRuleOK) and replay, 10 built-in rT controls; manifest key
    vt-events-e8.wl.  ALL 16 K3 GROUPS CERTIFIED with end lists equal to the classes' lists: G1 t* in [0.96765812408807323, 0.96765812408807688],
    G2 t* in [1.33490383601836583, 1.33490383601836948]; string 5 across G1 and G2; all nine strings at G1 and at G2.  Regressions unchanged
    (0.588 group with the far switch, the halving at 0.59, the events at 0.6288 and 0.7178).  Controls: rt-unit 127 PASS, 98/98 refused;
    assembler tests 23/0.  A removed member is accepted by a PARTIAL assembly (as in E7) and refused once the next piece follows (FULL).
    Far-end tie option (a): kept for two-label groups; rule-T groups exempt (INFO line).  Folded-in minors MINOR-r3-1 (FORCE=1 moves the old
    result to results/prev/), MINOR-r3-2, NOTE-r3-2, NOTE-r3-4 fixed (the ball builder reproduces data/e8-coef.m 28904148).
  Review r1: no non-rigorous step in the certified path; re-ran G1 and G2 (string 5 and all nine strings), the regressions, the bundle tests;
    mutations of vt-events-e8.wl fail at T4; attacks (a far-edge member, all sides flipped) refused.

OPEN AT ARCHIVING (both go into the rigour review S2.10, launched 11 Oct about 12:35, run wf_da0c8c0f-89a; its brief section 4b)
  MINOR-1  the "extra member of a third label" control is refused by the wrong check (the degenerate-triple check) in the 5 G2 groups of the
           18 recorded ones (tests/rt-unit-body.wls 104-105; the assembler's (h) control): a test defect; S2.10's synthesis fixes it.
  MINOR-2  A DECISION FOR THE USER: T1 as implemented admits a rule-T group whose members use only two labels (a modulus crossing), and
           option (a) exempts it from the far-end tie with an INFO line only.  None occurs.  Options: (i) refuse such a group in T1, or (ii)
           tie it to a certified far-end switch in the assembler (one line either way).  S2.10 implements neither and prepares both.
  The bundle stays a TEST build until the 17 real class files return.

AUDIT BY THE MAIN SESSION (11 Oct)
  The tar's sha256 is the one the reviewer verified; its CODE-SHA256SUMS.txt checks (32 files) on a fresh unpack (S2.10's frozen copy).
  find over the project: no file newer than BRIEF-T.txt except the day-2 installs in scripts/, the status log and the archives in
  work/route2e8/{d2,ruleT}.  The E8 root inputs were never copied.  The build report discloses two INVALID logs (a relative working folder,
  no kernel ran; a wrong argument), each with a passing rerun.

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt, mklist3.pl (made the file list)
  BRIEF-T.txt          the stage's brief
  reports/             inventory-REPORT.txt and inventory-INVENTORY.txt, ruleT-REPORT.txt and ruleT-DIFF-rT.txt, review-ruleT-r1-REPORT.txt,
                       workflow-journal.jsonl (each agent's returned result)
  bundles/             e8-track-survey.tar.gz (+ .sha256), the TEST build after rule T (NOT for submission)
  ruleT-records.tar.gz the whole scratchpad folder e8t/ (2032 files: inventory/, ruleT/ with dev/, dev-mixed/, tests/, T/, the older tars,
                       review-ruleT-r1/), less the 100 files of OMITTED.txt (identical copies in the project, in work/route2e8/d1/d1-records.tar.gz,
                       in work/route2e8/d2/d2-records.tar.gz, or earlier in this archive).  Unpack: tar -xzf ruleT-records.tar.gz -C <dir>
                       (add --force-local for a Windows path with a drive letter).
