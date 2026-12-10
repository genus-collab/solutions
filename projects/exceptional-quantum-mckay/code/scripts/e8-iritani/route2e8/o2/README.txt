work/route2e8/o2 -- E8 IRITANI FORM, PART A, ROUTE 2, O2 (S2.12 - S2.15): R_E8 FROM THE CERTIFIED DATA, AND THE NORMALISATION LEMMA lem:E8Inorm
(13-14 Oct 2026, desktop, Mathematica 13.0, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b.  The user: "yes" to the plan (13 Oct, status log entry
"O2 + lem:E8Inorm: plan AGREED"), "yes" to fix round 2 (14 Oct, "O2 round 1 built and reviewed"); fix round 3 within the agreed plan (fix rounds
until 0 CRITICAL/MAJOR, one verifier on the fixes).  Developed in the session scratchpad (o2/, o2s/), archived here.  Nothing ran on Stanage.)

Names: P = the project folder; F = P/cluster/e8-track-final/e8-track-survey, the copy-back of the S2.11 CERTIFIED run (F/results/VERDICT.txt:1
"VERDICT: CERTIFIED (0, 6]"; anchor = sha256 of F/CODE-SHA256SUMS.txt = 0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557);
OP = P/work/route2e8/s0/op (op's exact stage-0 table, REPORT.txt); DEV = the development tree (the scratchpad's o2/dev, archived as
o2-tree.tar.gz).  The briefs BRIEF-O2.txt, BRIEF-O2-R2.txt, BRIEF-O2-R3.txt (here) give the agreed items, the rules and every input's sha256.
The proof chain is notes/R-E8-proof.txt (HAND, with status marks EXACT / BALL / CERT / HAND / INPUT / NUM / OPEN); its sources line by line are
notes/notes-sources.txt.  This README binds the hashes; the notes cite scripts by name and check label.

=====================================================================================================================================
1. WHAT O2 ESTABLISHES (status marks as in the notes; the evidence: the logs of record; the argument: notes/R-E8-proof.txt)
=====================================================================================================================================
 R_E8 (lem:E8IRcert).  From the certified height indices, the exact labels and the orbifold table, R(q) EQUALS op's R(q) in all 81 entries,
   det R = -4 q^210, the m = 0 row is (2, 0, ..., 0) (Pi_0 = 2 T_1 given PL(b), notes section 5), and the support (17 nonzero entries) is the set
   of the 17 (m, label) classes of the defdata's class files [EXACT: e8-s215 (3)].  The same R comes from orb's INDEPENDENT rebuild of op's
   table (no code of op's: the W-orbits of P/scripts/data/e8/e8-orbits.m, the family line and its 60 line points, labels by W-transport from the
   two certified cluster points, all 270 walls) [EXACT: e8-orb (R); e8-s215 (3) ok1, ok2].  Rows m = 0, 8, 10, 17, 18, 26, 35, 49, 51; columns
   1, 2, 2', 3, 3', 4, 4', 5, 6; R_{m,b} = m_beta sign<beta, v> q^(m - k0(b)) (the table: notes section 4 (b)).  That this exact R is the ray
   matrix R_E8, i.e. Pi_m = sum_b R_{m,b} T_b on (0, 6], is lem:E8IRcert (b), CONDITIONAL on lem:E8Inorm and on PL(b); PL(b) is NOT claimed
   (section 7.2).  lem:E8IRcert (a), the classes of the T_b on [3/2, 6], rests also on the human arguments of section 7.1; R's entries do not
   depend on (a) [EXACT + HAND, notes section 4].
 kStart = k0.  kStart(b) = sigma_b + 2 nStart(b) = k0(b) = (0, 1, 1, 0, 0, 1, 0, 0, 1) for the nine strings (k0 = 0 for 1, 3, 3', 4', 5 over +2;
   1 for 2, 2', 4, 6 over -2) [CERT F/logs/assemble.log:580; e8-s215 (1), e8-s214 I7, e8-s214b I4].
 THE REPLAY INVENTORY.  The independent replay of the certified records from the straight strings at t = 1/10000 through all 24 pieces
   reproduces every piece's start list, every bendsBefore and every end list, and the canonical lists at canonFrom = 3/2, unchanged to t = 6
   [e8-s215 (2)].  Pinned inventory (assemble.log:318, 326): 46 inserts = 38 single inserts + 8 two-label group records (88 obstacles; 12 for the
   strings 2, 2', 4, 6, 10 for 3, 3', 4', 5), 5 releases, 16 rule-T groups (108 members), 67 same-argument events, one far-end switch 1 -> 2 at t
   in [0.588005256267068, 0.588005256267072].  Integrity [e8-s215 (0)]: the anchor, VERDICT with the anchor, assembly.m certified True on {0, 6},
   version tracker-v3-e8, synthetic/testOnly/partial False, link None, its recorded input sha256s = the files present, the defdata cf25a987 with
   its 17 class hashes = the class files, RA2-M1 (results/jobs holds exactly the 24 task directories and assembly.m).  RA2-M2: the two-label
   groups are used only inside the full certified chain and are tied to the far switch 1 -> 2.  RA2-N1: integer lifts and sides everywhere; no
   group accepted pre-split.  WHAT THE REPLAY PROVES: the CONSISTENCY of the certified event records with one another and with the end lists,
   not their content (times, sides, lifts), which rests on the certified run and on H-READ / H-TRUST (notes section 4, attack-s215 N1, N2).
 THE EXACT SLOPES.  In Q(zeta120): op's slopes along the final d = (2,1,1,2,1,1,1,3) equal the certified start theory's slopesExact (E1); the
   formula s_b = (Lambda0/2) w^(b) (M C^-1 d) gives them (E2); op's stored gradients at all 60 line points and 270 walls give them (E3); every
   slope is PURELY IMAGINARY, s_b + conj(s_b) = 0 (E4; critic C5, not checked exactly before); within each cluster the slopes are pairwise
   distinct (E5).  BALL (400 bits): the exact s_b lies INSIDE the certified ball V_b(0) of start.m (B1, true containment; critic C1) and the other
   exact slopes of its cluster outside it (B2) [e8-s213].  So V_b(0) = s_b.
 THE SLIVER [P_b] = [S_b] ON ALL OF (0, 1/10000] (t = s R, R = 1/5000, s in (0, 1/2]).  For the 16 same-cluster pairs Im((V_c(s) - V_b(s))/Lambda0)
   is sign-definite on s in [0, 1/2] with the sign predicted by the exact slopes [BALL: e8-s214b P3, least margin 16.64 (pair 4', 5); controls
   PC1, PC2]; with the start's certified check (4) for the S_b side, the band bound (T2), Re(1 + x_c) > 0 (P1) and Re(B - A) > 0 (S3), the hand step
   (notes section 3, Steps 1-6) gives [P_b] = [S_b] for EVERY t in (0, 1/10000]: the class step of lem:E8Inorm needs no t_PL.  A certified check at
   t = 1/10000 [BALL: e8-s214 C1-C5]: every in-band obstacle to the right of the start lies strictly on the same side of P_b and of S_b, the side
   predicted by the exact slopes (C4, load-bearing); non-vacuous: (4,0) and (6,1) for 2', (5,0) for 3' and for 4', (4,0) for 6.
 STEP 10, EVERY FAR-END CONSTANT K >= 50.  The strings with K = 1000 are straight and obstacle-free on (0, 1/10000] and the triangle
   (A, B_50, B_1000) holds no obstacle [BALL: e8-s214b S3, T1, T2]; with the start's check (3) (Im(Ft_c - Ft_b) sign-definite on [0, 1/2] for the 16
   pairs, F/logs/start.log:59-94) and the exact identity c_K/s = c_50/s + log(K/50) Im(Ft_c - Ft_b) [EXACT: e8-notes-k A1-A3; B1-B3 read check (3)
   and its 16 ranges], every K >= 50 gives the same classes, so R does not depend on the far-end constant K >= 50 [HAND, notes section 3 Step 10].
 lem:E8Inorm (notes section 2) [HAND, with its machine inputs: HAND + CERT (the height indices), HAND + BALL + CERT (the class), HAND + EXACT
   (the sign), notes section 9; its I10 (PL(a)) is a HAND transfer whose E8 write-up is OPEN, section 7.2]: for 0 < t < t_PL, every ray m in
   {0, 8, 10, 17, 18, 26, 35, 49, 51}, every line point X'_k of the parity of m and beta = beta(k, b): T^(m)_beta = sign<beta, v> q^(m - k0(b)) T_b
   at X(t), T_b the thimble of the straight string S_b with the positive tail coefficient dim b/30.  The transfer of lem:E7Inorm; the hypotheses
   I1-I11 with their sources; t_PL is needed only for the definition of T^(m)_beta, PL(a) and PL(b), not for the height index, the class or the
   validity of S_b.
 THE 13.0 = 13.2.1 BIT-IDENTITY.  The desktop (13.0) reruns reproduce the Stanage (13.2.1) results bit for bit: the pinned start construction
   reproduces all 18 balls of start.m (nine end balls, nine V_b(0)) [e8-s214b R3, "identical" label by label]; the start theory rerun equals
   start-theory.m key by key, its only differing field the documented path "start" [s212-compare S2]; the re-assembly equals assembly.m key by key
   (the 176 feet Reals digit for digit) and its LF text is byte-identical to F's [s212-compare S3].  No containment or overlap fallback was needed.
 S2.12 also shows: one altered byte in a copied job result is refused by the reader (t1, a non-ASCII byte) or by the chain (t2, a tReached digit);
   t3 (one ball digit, about 1e-110 relative) is CERTIFIED by the anchored assembler and flagged by the comparator through the recorded input
   sha256 (combined-s212 N2: information about the assembler, not a defect of the run); screen.pl passes every file of F/results (53) and of the
   copy after the reruns (54).
 THE m = 0 ROW (correction K1, section 4): m_beta = 2 sign<beta, v> on the wall of label 1 and 0 elsewhere, entry 2.

=====================================================================================================================================
2. THE SCRIPTS OF RECORD (the runs of record: round 2 for s212, e8-s214, e8-s214b; round 3 for e8-s213, e8-orb, e8-s215)
=====================================================================================================================================
 Every script: ASCII, begins with the 2-line location block P/work/route2e7/rE7/locblock.txt, binds every input by its full SHA-256 before it is
 read, one PASS/FAIL line per check, counted controls, the pinned numbers of checks and controls and zero kernel messages in the pass rule,
 fail-closed output data/<name>.m only on ALL CHECKS PASSED (with "verdict" and "script" = the sha256 of First[$ScriptCommandLine]; inputs by
 root + relative path + sha256), otherwise data/<name>.FAILED.m.  Accept an output only when no <name>.FAILED.m is beside it AND the log ends
 ALL CHECKS PASSED (verify3 NOTE-1).

 s212/  S2.12 LOCAL HALF: the anchored e8-start-theory.wls and vtrack-assemble.wls rerun unchanged in a COPY of F, the comparator against F
   s212-run.sh             e1cc1526a1f895452b39dd7bbaee34a5330ca4680e44724f88d367d7d7e66476  the driver (phase 1: copy, 5 kernels; phase 2: manifest
                                                                                             and the comparator)
   tamper.pl               62b87f4ffa1dd3f76af051ac0f2fa5a28766a42c0c1079d3799cbe17f24bdbf0  the one-byte tamper tool (t1 t2 t3 bs ft)
   s212-compare.wls        2046553b558be1ca0def3bbd7281027732e9c25439e43a203734cdf87b2320e4  the comparator = locblock + s212-compare-body.wls
   s212-compare-body.wls   1fbf65ff02af0a07d28cd44f3be4fec526ed180ef236b7a7b2ff03362896cefa
   logs/s212-compare.log   a71290fcdf931420f146dcd21da73ab665d9289428f97814882cc462fdf556a9  235 lines; SUMMARY "checks 84 passed (pinned 84), 0
                                                                                             failed; controls 24 of 24 detected (pinned 24); kernel
                                                                                             messages 0; 10.1 s"; ALL CHECKS PASSED
   logs/s212-run.log       42e5c0a8fb4b017ad3065a9f2cee139cf62602c97e7d894c54de8a8e87d16714  "driver checks: 20 passed, 0 failed", last line
                                                                                             "s212-run.sh: ALL CHECKS PASSED"; 14 Oct 06:54:40
   logs/s212-run-manifest.txt 66860568d6d4bbbfe200860cb749de55997473dcdf885183595e5163fbd08099  = msha; 29 files (12 in O2/b-s212: 10 kept in
                                                                                             o2-records.tar.gz, and F-copy/results/start.m and
                                                                                             start-theory.m, which are F's own files, OMITTED.txt B;
                                                                                             15 logs and the 2 tools, here)
   data/s212-compare.m     e887e78312af2aea9a0112b9e260f0548c4b9f3aa3628714ba463bebbe4430e3  the output of record
   logs/ also holds the phase-1 logs the manifest binds (theory-rerun.log, assemble-rerun.log, assemble-tamper-t1|t2|t3.log, screen-*.txt|list,
   s212-tamper.txt, s212-runs.txt: theory 36.4 s, assemble 11.5 s, t1 9.8 s, t2 10.2 s, t3 10.5 s wall).  The whole driver run: about 2.5 min.
 s213/  S2.13 op-slopes / V_0 (EXACT in Q(zeta120) + BALL)
   e8-s213.wls             a65a6c84496b75201df702110ebe487969be596cf197e91b8c2338d77755cb28
   logs/e8-s213.log        11e74549453153b0083d357aafa5151002c66c91f6c0d2c8542f6827750360ae  73 lines; "checks 22 of 22 passed (expected 22);
                                                                                             controls 14 of 14 detected (expected 14); FAIL lines 0;
                                                                                             kernel messages 0; run time 6.2 s"; 14 Oct 07:52
   data/e8-s213.m          dffa7f80d0d431f6191506c74c9923c3d926e0165c1c6a642012f654c81381b9
 orb/   e8-orb: the independent rebuild of op's orbifold table (= S1.15 op-rev, D2 = b; EXACT)
   e8-orb.wls              10df776ef0724a690b706212dc5ae0d9687556c5e88d6d086f10acc6dc0c4d03
   logs/e8-orb.log         67dd1bef37dd6cbd493267d4eaadc1d72d57619a0659c20384288f19d63fbc5d  112 lines; "checks 37 of 37 passed (expected 37);
                                                                                             controls 16 of 16 detected (expected 16); FAIL lines 0;
                                                                                             kernel messages 0; run time 10. s"; 14 Oct 07:53
   data/e8-orb.m           b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280
 s214/  S2.14 op-basis at t = 1/10000 and S2.14b sliver + far end (BALL, 400 bits, the pinned vt-arith.wl)
   e8-s214.wls             cae67b311f48dd36de0da4fc7b23229c3cdf7daddcb5e7e1b179248b85b837c8
   logs/e8-s214.log        8e8b7940f855714f1b4075f671de04014af078a64b89731e158e6bb6b4282691  82 lines; "checks: 37 passed (pinned expectation 37), 0
                                                                                             failed; controls: 7 of 7 detected (pinned expectation 7);
                                                                                             kernel messages printed: 0; run time 3.8000000000000003 s";
                                                                                             14 Oct 06:54
   data/e8-s214.m          57323659a9ea70554697e6701e4b3dcce640bd105f9339ec5fc443a99bf7662d
   e8-s214b.wls            39c1a331d3fdd3934ead3c67303186ff662b9fc2d71bdd58b4742e434e19992f
   logs/e8-s214b.log       7ff1344ceb2e5b0eb3318a92bd1c5ed4a3f951487a62da7de4265de6ba197fbf  101 lines; "checks: 64 passed (pinned expectation 64), 0
                                                                                             failed; controls: 9 of 9 detected (pinned expectation 9);
                                                                                             kernel messages printed: 0; run time 470.8 s"; 14 Oct
                                                                                             06:54 (logs/e8-s214b.exit.txt: "runner exit 0")
   data/e8-s214b.m         4288f7b16f226b7ebe6de780265647c6ed2ef545c8da6a1aad03ec3aea9319ed
   data/startcopy/start-rerun.m             79c9006b9ca3d39cd7f6dd878cbf01ccd67eab55e7d8b2884b31ca4c15bb72f7  the rerun of the pinned start
   data/startcopy/vtrack-start-output.txt   a463a65b09ae7c4a79f2fdb557a734687cafd2f4c42991b377737a95c5c87ac2  construction (both recorded in e8-s214b.m)
   (data/startcopy also held the nine copies of F's files the construction runs on; they are byte-identical to F, OMITTED.txt A, and e8-s214b
   deletes data/startcopy and copies them from F itself at every run, R0.)
 s215/  S2.15 op-R (EXACT): integrity, kStart = k0, the independent replay, R = op's R
   e8-s215.wls             999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034  = locblock + e8-s215-body.wls
   e8-s215-body.wls        0686b2bd754c1d68ac82949fef5a6d18a018e519218d57574fc9406141b41739
   logs/e8-s215.log        50d32c9d24de240fb924322c3839fd44bee35f68678fd1e594435bfe6be9788f  217 lines; "mode full (orb required); checks: 47 passed, 0
                                                                                             failed (47 run, 47 expected); controls: 77 of 77 detected
                                                                                             (77 expected); kernel messages: 0; run time 8. s"; 14 Oct
                                                                                             07:53:29
   data/e8-s215.m          83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a
 notes/chk/  the notes writer's check e8-notes-k (round 2; reads F only; its tree is o2/notes/chk of o2-records.tar.gz)
   e8-notes-k.wls          a981270fbd734089b4a782fe3524d29fbe3497c445a61c666fd1d2dc74d0f521  = locblock + e8-notes-k-body.wls (efabc9a3...)
   logs/e8-notes-k.log     f836fba2934d911013681855557480a245970a2ac0813a812654c3165686bc1f  "checks 15 of 15 passed (expected 15); controls 9 of 9
                                                                                             detected (expected 9); ...; run time 3.9 s"
   data/e8-notes-k.m       ea7f11e941d6e8e1f2976e96f377090aa0e76ca86fa854d84dc0cee462f119c2
 notes/R-E8-proof.txt     4257cd284a57d1a2036fd3cf96d95a959a12cca24f2b17ff13da22cec9f7a665  (562 lines; the round-3 notes, verify3 S2)
 notes/notes-sources.txt  d1c85564401fa0824fde16df63cbd95eb0f0a2ba3c2319e25ee06cc40d68cc67
 Each output records its script's sha256; every script, log and output above is byte-identical to DEV's (pack-o2.sh checks it); the arguments of
 the runs of record are in HOW TO RERUN (section 6) and in the first line of each log.

=====================================================================================================================================
3. THE BINDING CHAIN
=====================================================================================================================================
 e8-s215's output 83a5311a records its script 999da24d and orb's output sha256 b76d0fc5 (the argument orbsha= of the run of record, checked before
 orb's file is read); orb's output b76d0fc5 records orb's script 10df776e.  So the R of e8-s215 (3) ok1/ok2 is tied to the orb script of record.
 s212-compare.m e887e783 records its script 2046553b, the driver e1cc1526, tamper.pl 62b87f4f, s212-run.log 42e5c0a8 and the manifest
 66860568 (= msha), and the manifest binds the 29 files of the driver run.  e8-s214b.m 4288f7b1 records start-rerun.m 79c9006b and
 vtrack-start-output.txt a463a65b.  Every script binds F through the anchor 0e43a0cc and the F files it reads (e8-s214 and e8-s214b read F
 only).  e8-s213 also binds op's e8op-labels.m d06c07e4, P/scripts/data/e8/e8-group-data.m 4a106673 and SLOPES 0dd5db81 (from
 P/scripts/e8-track.tar.gz 0a41f49d); e8-orb binds op's e8op-labels.m, e8-group-data.m, P/scripts/data/e8/e8-orbits.m f4eb6bb4 and Part B's
 P/work/eki/data/e8lg-rays.m d7732b22; e8-s215 binds op's e8op-labels.m, Part B's rays, the class tarball P/cluster/e8-thim-classes-back.tar.gz
 cc74ed7c (hashed only), its inventory 0174449c, the 17 class files and orb's output; s212 binds SCREEN e997e8e2 (from
 P/work/route2e8/s211/s211-records.tar.gz 2349bd73) and the files of its driver run (the manifest).
 Stage 3 should read the outputs only, and require "verdict" -> "result" == "ALL CHECKS PASSED", "script" -> "sha256" == the script of record
 above, and (for e8-s215) the orb sha256 b76d0fc5 in it.

=====================================================================================================================================
4. CORRECTIONS (BRIEF-O2-R2, binding from round 2)
=====================================================================================================================================
 K1  "m_beta in {-2, 0} at m = 0" (op REPORT.txt F7, :171-172; critic C8; BRIEF-O2.txt item orb) is FALSE.  At m = 0, at each of the 30 even line
     points, exactly one wall has m_beta != 0, the wall of label 1, and there m_beta = 2 sign<beta, v> (+2 at 15 line points, -2 at the other 15);
     every other wall has m_beta = 0; so the R entry is always 2 (Pi_0 = 2 T_1 given PL(b)).  Found by the orb builder (build-s213-orb F-1) and
     the s215 builder (build-s215 F1); e8-orb (R) the finer statement and its log INFO {{2, 15}, {-2, 15}}; e8-s215 (3) op's rays; confirmed by
     combined-s213-orb and verify-s215.  R and det R are unaffected (notes section 5).
 K2  The straight-string check (4) of the pinned vtrack-start.wls (15377ee1...) is at lines 181-200 (cluster branch 189-190), not 176-194 as
     BRIEF-O2.txt says (verify-s214 MINOR-4).

=====================================================================================================================================
5. REVIEW HISTORY
=====================================================================================================================================
 workflow (script in workflows/)        run               agents  roles / outcome
 s113-role-research                     wf_f89f07c1-81f   4       read only: is S1.13 an input of the exact A for E8 (e6-structure, e8-chain,
                                                                  e7-precedent, critic); background for the S1.13 decision (waived 13 Oct)
 o2-norm-survey                         wf_733b7b4a-514   4       read only: e7-o2, e8-inputs, norm-lemma, critic-plan -> o2s/main/{e7,e8,lem,
                                                                  plan-*}.txt (in o2-records.tar.gz); the plan agreed 13 Oct
 e8-o2-build    (round 1)               wf_037d1a7e-bf4   10      4 builders (s212; s213 + orb; s214 + s214b; s215), all ALL CHECKS PASSED; 6
                                                                  reviews (combined-s212, combined-s213-orb, verify-s214, attack-s214,
                                                                  verify-s215, attack-s215), all RIGOROUS: 0 CRITICAL, 0 MAJOR, 17 MINOR,
                                                                  47 NOTE by the six verdict lines (3+2+4+3+2+3 MINOR, 7+8+8+8+8+8 NOTE); the
                                                                  status log and BRIEF-O2-R2 say "19 MINOR" -- the reports' own count is 17
 e8-o2-fix2     (round 2)               wf_9cfa0761-3f9   8       4 fixers (every round-1 MINOR; F0 in all six scripts), the notes writer,
                                                                  record2-s215; verify2-scripts RIGOROUS 0/0/1/12 (MINOR-1: no failure record
                                                                  on the launcher's limits in e8-s213, e8-orb); verify2-notes FINDINGS 0/1/2/7
                                                                  (MAJOR-1: the rule-T groups cited to lem:E7Itaut)
 e8-o2-fix3     (round 3)               wf_d2ae686c-582   3       fix3-S1 (provisional FAILED.m in e8-s213, e8-orb; their runs of record and
                                                                  e8-s215's), fix3-S2 (the notes: MAJOR-1 -> H-rT with H-E5, H-E3, H-HP;
                                                                  MINOR-1, MINOR-2, NOTE-1, -3, -4, -5, -7); verify3 RIGOROUS 0/0/0/7 (fresh
                                                                  reruns of e8-s213, e8-orb, e8-s215: outputs byte-identical; vn3-chk 25/14)
 e8-o2-archive  (this archive)         wf_b3370115-42b   2       the stage builder (STAGED; fresh-unpack rerun of README section 6: all six
                                                                  scripts and e8-notes-k pass, section 10.2) and the independent auditor (AUDIT
                                                                  FINDINGS 0/0/2/9: two README wording MINORs, fixed by the main session,
                                                                  section 10.5)
 Findings counted as CRITICAL / MAJOR / MINOR / NOTE.  Every report is in reports/ (build, combined, verify, attack, fix2, record2, notes,
 verify2, fix3, verify3, and the DIFF files of every changed script and of the notes, round to round); every agent's own folder (with its scripts,
 logs and attack trees) is in o2-records.tar.gz; the workflow scripts and each run's journal (every agent's returned result) are in workflows/.
 The pristine round-1 and round-2 scripts, logs and outputs are in o2-tree.tar.gz (work/route2e8/o2/<item>/r1/, r2/), with every development log.

=====================================================================================================================================
6. HOW TO RERUN (checked at archiving: section 10)
=====================================================================================================================================
 The scripts find their work tree from their own location (the folder above them that holds TCWORK-ROOT.txt), so they run inside the tree of
 o2-tree.tar.gz, NEVER from this folder: run here, F0 would delete the outputs of record in data/, s212-run.sh would make its copy of F five
 folders up (beside the project folder) and e8-s213 would look for TRACK there.  Git Bash; one Mathematica kernel at a time; every kernel through
 P/work/e6i/run-wl-par.sh (the lock-free runner of the runs of record; same launcher P/scripts/tc-launch.wls, in-kernel time limit, 12 GB).
 X is an empty folder outside the project (create it first); it plays the part of the session's o2/ folder (LAYOUT below).  tar needs
 --force-local for a path with a drive letter.  Total about 11 min, 7-8 of them e8-s214b (measured at archiving: section 10).
    P="G:/My Drive/Projects/TypeECRC"; X="<an empty folder>"
    # 1. the tree
    tar --force-local -xzf "$P/work/route2e8/o2/o2-tree.tar.gz" -C "$X"
    # 2. the inputs that are not in the tree (OMITTED.txt A; the O2 layout)
    mkdir -p "$X/inputs/e8-track" "$X/inputs/s211rec" "$X/b-s212" "$X/o2-tree/work/route2e8/o2/s215/classes-back"
    tar --force-local -xzf "$P/scripts/e8-track.tar.gz" -C "$X/inputs/e8-track" e8-track/work/route2e8/track/data/e8op-slopes-d.m
    tar --force-local -xzf "$P/work/route2e8/s211/s211-records.tar.gz" -C "$X/inputs/s211rec" fix/s2/screen.pl
    tar --force-local -xzf "$P/cluster/e8-thim-classes-back.tar.gz" --strip-components=1 -C "$X/o2-tree/work/route2e8/o2/s215/classes-back"
    # 3. the runs, in this order (the arguments of the runs of record; PROJ defaults to G:/My Drive/Projects/TypeECRC in every script)
    T="$X/o2-tree/work/route2e8/o2"; RUN="$P/work/e6i/run-wl-par.sh"
    bash "$T/s212/s212-run.sh" > "$X/s212-run-stdout.txt" 2>&1
    bash "$RUN" 300 "$T/s213/e8-s213.wls" > "$X/e8-s213-rerun.log" 2>&1
    bash "$RUN" 540 "$T/orb/e8-orb.wls" > "$X/e8-orb-rerun.log" 2>&1
    bash "$RUN" 540 "$T/s214/e8-s214.wls" > "$X/e8-s214-rerun.log" 2>&1
    bash "$RUN" 900 "$T/s214/e8-s214b.wls" > "$X/e8-s214b-rerun.log" 2>&1
    ORB="$T/orb/data/e8-orb.m"; ORBSHA="$(sha256sum "$ORB" | cut -c1-64)"; echo "$ORBSHA"
    cd "$T/s215" && bash "$RUN" 540 e8-s215.wls "$P" "orb=$ORB" "orbsha=$ORBSHA" > "$X/e8-s215-rerun.log" 2>&1
    # 4. (optional) the notes' check e8-notes-k, from the records tarball
    mkdir -p "$X/rec" && tar --force-local -xzf "$P/work/route2e8/o2/o2-records.tar.gz" -C "$X/rec" o2/notes/chk
    bash "$RUN" 300 "$X/rec/o2/notes/chk/work/route2e8/notes/e8-notes-k.wls" > "$X/e8-notes-k-rerun.log" 2>&1
 LAYOUT.  s212-run.sh takes O2 = the folder five levels above itself = X: it makes its copy of F in X/b-s212/F-copy (the folder X/b-s212 must
 exist, combined-s212 N4) and reads SCREEN from X/inputs/s211rec/fix/s2/screen.pl; its own logs go to T/s212/logs (replacing the tree's copies of
 the logs of record) and its output to T/s212/data.  e8-s213's TRACK defaults to the folder inputs/e8-track/e8-track beside the tree's top folder,
 i.e. X/inputs/e8-track/e8-track.  e8-s215's CLASSES defaults to classes-back beside it; without it the script stops and prints the tar command.
 e8-s214b writes only into T/s214/data (startcopy/ included); every other script only into its own data/.  e8-s215 must use the orb output of the
 same tree: ORBSHA should be b76d0fc5..., the orb output of record (if it is not, the orb rerun differs from the record: compare before going on).
 EXPECT.  Each log ends ALL CHECKS PASSED with the counts of section 2 (s212: the driver's stdout ends "s212-run.sh + s212-compare.wls: ALL CHECKS
 PASSED", logs/s212-run.log ends "s212-run.sh: ALL CHECKS PASSED", logs/s212-compare.log 84/24).  The outputs e8-s213.m, e8-orb.m, e8-s214.m,
 e8-s215.m and e8-notes-k.m are byte-identical to the ones here.  s212-compare.m and e8-s214b.m differ only in recorded paths, times and the
 sha256 of the files that contain them: s212-compare.m in the sha256 of rerun/start-theory.m (its field "start" is the copy's path), of
 screen-ctl/start-theory-bs.m (made from it), of the five phase-1 kernel logs (tc-launch headers with paths, timings), of s212-run.log,
 s212-runs.txt and s212-tamper.txt (the bs offset 6883 moves with the length of the path of X), and the msha (11 hashes: 10 files and the msha
 in all); the regenerated assembly.m, the feet control, the three tamper assemblies and every screen output are byte-identical to the record's.
 e8-s214b.m differs in "rerun"/"seconds", "timing" and the sha256 of start-rerun.m (the pinned vtrack-start.wls records the absolute path of the
 copy's e8-coef.m) and of vtrack-start-output.txt (its "written <path>" line and run time); its 16 P3 ranges, the balls and every other value
 are equal.  After replacing the paths, dates and numbers of seconds (audit/nrm.pl) the logs equal the logs of record except: s212-compare.log
 in the msha, the bs offset and the two sha256s it prints; s212-run.log and s212-tamper.txt in the bs offset; e8-s214b.log in its output's
 sha256; e8-notes-k.log in its F0 line (the run of record removed the FAILED.m of its abort demonstration, a fresh run removes the copy of the
 output the records carry).  The F0 lines of the other scripts match the record's: each deletes the copy of its output of record that the tree
 carries, as each run of record deleted a development output.  Section 10 lists what the archive rerun found.

=====================================================================================================================================
7. OPEN ITEMS (none blocks stage 3; decisions for the user)
=====================================================================================================================================
 7.1 THE HUMAN ARGUMENTS (notes section 7, marked HAND (human)): every CERT and BALL statement rests on them as well as on the machine checks.
   - H-READ (P/work/route2e8/s210/reports/synth-FINAL-REPORT-2.txt:259-267): the e8s2 reader evaluates nothing on printable ASCII without an
     unescaped backslash -- an argument about the Wolfram parser, supported by tests, not a proof.
   - H-TRUST (:253-258): every result file is the pinned code's output on Stanage; a consistently forged data file is undetectable by any
     assembler or replay (the defence is provenance).
   - The string-event arguments of the S2.10 synthesis used by lem:E8IRcert(a) (synth-FINAL-REPORT.txt:263-281, review-events-REPORT.txt:291-300;
     kept for a human by synth-FINAL-REPORT-2.txt:250-251): H-rT (rule T: the identity, ONE INSTANT, locality, coincident strands, the hairpin case
     A, H, A -> A, O, H, O, A of the 8 G1 groups at t = 0.96766, T4), H-E3 (the 10/12-obstacle two-label groups), H-HP (hairpin-forming single
     inserts), H-E5 (taut-string uniqueness), H-E2 (far-end independence; its triangle part written out by hand for E8 in notes section 3).
   - The start review's H1-H9 (P/work/route2e8/s210/reports/review-start-REPORT.txt:283-302): the local model, Bourbaki for W_aff, the meaning of
     the labels (H3), counting, the branch, the exclusion arguments of the start's checks (3) and (4), the Taylor tail, (C), the level shift.
   - The W-transport statement used for orb's labels (u is W_aff-invariant, so the label moves with w; build-s213-orb O-1, combined-s213-orb
     NOTE-4); three methods agree at all 270 walls (W-transport, op's exact gradients, combined-s213-orb's invariant).
 7.2 PL(a) for E8: used as a HAND transfer of Step 3 of lem:E7IPL (notes I10, with the chart of lem:E7Icover(c) at every line point and the
   section s_m per line point); its E8 write-up is OPEN.  PL(b) (Pi_m = sum m_beta T^(m)_beta, with the m = 0 row and the tacnodes) and an
   explicit t_PL: NOT claimed (lem:E8IRcert (b) is conditional on PL(b)); the E8 counterparts of lem:E7Iorb, lem:E7IPL, lem:E7Icont,
   prop:E7Idecomp and of lem:E7Irays(c) / Lemma P1: not written.
 7.3 t > 6 and the large-radius link: O1, stage 3.  S1.13 (e8-verify): WAIVED by the user on 13 Oct 2026.
 7.4 THE DEFERRED NOTEs (BRIEF-O2-R2: NOTEs deferred unless a fix needs them; titles as in the reports; "applied" = taken up in the notes):
   combined-s212 N1 the reader merges duplicate keys and evaluates the allowed arithmetic; N2 the assembler certifies t3 (one ball digit,
     ~1e-110), the comparator flags it; N3 stale outputs (closed by F0, round 2); N4 the driver does not create O2/b-s212 (the README's mkdir);
     N5 every parsed file is bound before it is loaded; N6 13.0 vs 13.2.1 bit-identical; N7 e8-start-theory.wls records its input hashes but
     has no pin of its own (it passed on a changed defdata in A8d).
   combined-s213-orb NOTE-1 F-1 confirmed (K1); NOTE-2 the eigenvalue convention does not matter; NOTE-3 Get of the group data and the orbits
     (H-TRUST); NOTE-4 labels by three methods; NOTE-5 s213's default TRACK is the O2 layout (HOW TO RERUN keeps it); NOTE-6 the message counter
     counts printed messages only; NOTE-7 a "$Aborted" token in atk-A13.log (buffering); NOTE-8 orb sets k0 by the cluster.
   verify-s214 NOTE-1 stale files (closed by F0); NOTE-2 the nStart + 1 control is detected by C1, not the side test; NOTE-3 the far-end port
     control; NOTE-4 H-d rests on the desktop rerun's TMs; NOTE-5 the hand step's presentation (applied); NOTE-6 R1 also counts PASS/FAIL in the
     pinned code's capture; NOTE-7 the margins confirmed; NOTE-8 no second implementation of the scripts (one ball implementation, vt-arith.wl).
   attack-s214 NOTE-1 e8-s214 loads vt-arith.wl by Get in place from F, after its sha256 check; NOTE-2 P_b is not a horizontal-tail path
     (applied: FIX (ii)); NOTE-3 N8 not needed by the chain (applied: R1); NOTE-4 no reader bypass found; NOTE-5 the non-vacuity set is not
     pinned; NOTE-6 C3 alone does not detect relabelled or mirrored data, C4 does; NOTE-7 the log ends silently when the pinned start stops the
     kernel (closed by the provisional record, round 2); NOTE-8 the pair control tests the comparator (round 2 added PC1, PC2).
   verify-s215 N1 F1 confirmed; N2 O5 confirmed and sharpened (pre-split: the inventory is the operative refusal); N3 the replay is independent
     of the assembler, the rule-T predicates follow the same T1; N4 orb's pin and record; N5 C3a's refusal is the rule-T relation at 0.96766;
     N6 op's per-point rows equal the recomputed ones; N7 report line references; N8 reproducibility.
   attack-s215 N1 what the replay proves (applied); N2 records other than string events are counted, not validated (applied); N3 the orb check's
     label is static; N4 orbsha is a command-line binding, not a pin in the script; N5 a time-of-check/time-of-use gap between FileHash and
     safeGet; N6 ckpt.m is listed but never hashed; N7 the output path is fixed at TCWork/route2e8/o2/s215/data; N8 the identical canonical lists
     are {2, 3', 5} and {2', 4, 6}.
   verify2-scripts N1 the proof that the reruns happened is a consistency proof, not cryptographic; N2 s212's inner budget reads tc-launch's
     Global`limit, MemoryConstrained not demonstrated; N3 orb check 37 true by construction; N4 s215 R2-C14 trivial; N5 s215 binds orb only
     through orbsha (keep the pair: section 3); N6 the "one per remaining check predicate" sentence was in the round-1 script header; N7
     logs/e8-s215-r2-devlast.log is the round-1 run-of-record log, renamed; N8 a string-specification stop reads "STOPPED AT S0"; N9 e8-s213's
     F0 (c) gates follow S0 and S1 only; N10 each s215 mode deletes only its own outputs; N11 the round-1 NOTEs unchanged; N12 the hand-step
     findings belong to the notes.
   verify2-notes NOTE-2 lem:E8IRcert(b) uses W_J for J = (0, 6], not an open interval (as the E7 notes); NOTE-6 N-6 rests on SURVEY lem.txt 3.6,
     marked INFER there ([NUM] is right).  (NOTE-1, -3, -4, -5, -7 were applied in round 3.)
   verify3 NOTE-1 a launcher limit inside endRun's pass branch can leave both <name>.m and an INCOMPLETE FAILED.m (accept an output only when
     FAILED.m is absent and the log ends ALL CHECKS PASSED); NOTE-2 the "provisional record cannot be removed" branch is reviewed by reading only;
     NOTE-3 output-step FAIL lines are not counted in nFail (cosmetic); NOTE-4 MemoryConstrained covered by construction, not demonstrated;
     NOTE-5 lem:E8IRcert(c) wording ("the classes in (a)") against the new sentence that R's entries do not depend on (a); NOTE-6 lem:E8IRcert(a)
     rests on the human items of 7.1, and the number of hairpin-forming single inserts in the E8 run is not stated; NOTE-7 two status-table rows
     of the notes are one column off.
 7.5 Packaging notes (this archive): the whole o2-tree.tar.gz is needed to rerun (the r1/ and r2/ pristine copies are not used by the runs);
   e8-s215 can also be run in mode=oponly (writes data/e8-s215-oponly.m, never e8-s215.m); a script run inside a tree whose data/ holds an
   earlier output first deletes it (F0).

=====================================================================================================================================
8. WHAT IS NOT CLAIMED
=====================================================================================================================================
 - t > 6 and the large-radius link (O1; F/results/VERDICT.txt "link None"): stage 3.
 - PL(b), an explicit t_PL, the E8 write-up of PL(a); the E8 analogue of Lemma P1 (OPEN; needed only where Pi is used as a solution on a tube).
 - The content of the certified events beyond the consistency the replay shows (H-TRUST); anything for a far-end constant K < 50.
 - Anything about S1.13 (waived 13 Oct 2026); the stage-1 thimble numerics of S1.14 are numerical confirmations only (the D5 sign remark, notes
   section 6, is [NUM]).
 - A second ball implementation: every BALL statement rests on the pinned vt-arith.wl (vt-core.wl's Taylor models); the reviewers' exact rational
   (verify-s214 V1, at s = 1/2) and numerical (V2) re-derivations agree but are not certificates.
 - The proof itself: every script CHECKS a statement proved by hand in the notes; none is the proof.

=====================================================================================================================================
9. CONTENTS
=====================================================================================================================================
 README.txt; SHA256SUMS.txt (every file of this folder but itself: sha256sum -c SHA256SUMS.txt from here); OMITTED.txt (every file left out of
 the two tarballs, with its size, sha256 and the identical copy); pack-o2.sh (the packer that made this folder: it checks every pin and binding
 above first, and that the tarballs are the ones the archive rerun tested) and mklist5.pl (its list tool, adapted from S1.14's mklist4.pl:
 an omission rule for copies of project files at every size, a KEEP list, single-file references); BRIEF-O2.txt, BRIEF-O2-R2.txt,
 BRIEF-O2-R3.txt.  (The layout follows work/route2e8/s114, with these changes: the scripts of record sit in one folder per item, as in DEV;
 the workflow journals are in workflows/ beside their scripts; the archive rerun is in audit/.)
 s212/, s213/, orb/, s214/, s215/  the scripts of record (with the bodies, the driver and tamper.pl), the logs of record and the outputs of record,
   byte-identical to DEV (section 2).
 notes/  R-E8-proof.txt, notes-sources.txt; chk/ the notes writer's check e8-notes-k (script, body, log and output of its run of record).
 reports/  all 35 reports and DIFF files of O2 (rounds 1-3), and the archive step's two reports archive-stage-REPORT.txt (the builder) and
   archive-audit-REPORT.txt (the independent auditor; its file names AU/... are the members of audit-indep.tar.gz).
 workflows/  the six workflow scripts <name>-<run id>.js and their journals workflow-journal-<name>.jsonl (section 5).
 o2-tree.tar.gz  (top folder o2-tree/) DEV in its runnable layout: work/TCWORK-ROOT.txt and work/route2e8/o2/{s212, s213, orb, s214, s215}
   with the scripts, the r1/ and r2/ pristine copies, every development log and output, s212/probe, s214/data/dev-runs; less 27 files with a
   byte-identical copy in the project (OMITTED.txt A: s215/classes-back, 18 files of the class tarball: the 17 class files and its inventory;
   s214/data/startcopy, 9 files = F's own).
 o2-records.tar.gz  the rest of the scratchpad's o2/ (b-* the builders' and fixers' folders, the reviewers' folders combined-*, verify-*, attack-*,
   verify2-*, verify3, inputs (in full), notes/chk (the check's tree), notes/r2 (the round-2 notes), log-entry-r1.txt, peek*.py,
   status-log-before-r2.md) and o2s/ (the survey: main/ the readers' and critic's outputs, inputs/, norm/ its unpacks), less the files with a
   byte-identical copy in the project at every size (the copies of F, op, the class files and the thimble bundles that the agents made for their
   runs and controls) and the files of 100 KB or more with a copy earlier in the archive (OMITTED.txt B; section C names the parts kept outside
   it).  Unpack: tar --force-local -xzf o2-records.tar.gz -C <dir>  (gives <dir>/o2/..., <dir>/o2s/...).
 audit/  the archive rerun of section 10: the command block of section 6 as extracted (rerun-commands-README.txt) and as run
   (rerun-commands-run.txt), the transcripts (rerun-transcript-A..D.txt), the rerun logs (s212-run-stdout.txt, s212-run-rerun.log,
   s212-compare-rerun.log, s212-run-manifest-rerun.txt, e8-*-rerun.log) and the two outputs that differ (s212-compare-rerun.m,
   e8-s214b-rerun.m); audit-compare.sh and its output audit-compare.txt (every output and log against the record), nrm.pl (the log normaliser);
   audit-omitted.pl and audit-omitted.out (the two tarballs and OMITTED.txt checked independently of the packer) with its two negative controls
   (audit-omitted-control1.out, -control2.out); project-files-newer-than-0900.txt (the scan of P and tc-local).
 audit-indep.tar.gz  the independent auditor's folder (10.4; unpack: tar --force-local -xzf audit-indep.tar.gz -C <dir>, gives
   <dir>/audit-indep/...), less its fresh unpacks and its rerun's tree and inputs.
 audit-main/  the main session's copy check, scan and literal rerun from P (10.5).

=====================================================================================================================================
10. AUDIT
=====================================================================================================================================
 10.1 THE ARCHIVE BUILDER (14 Oct 2026, 09:05-09:45, desktop, Mathematica 13.0; workflow e8-o2-archive; folder o2arch/ of the session
   scratchpad; nothing in P or <user home>/tc-local was written: a find for files newer than 09:00 found none, audit/
   project-files-newer-than-0900.txt).
 - pack-o2.sh checked, before building anything, every sha256 of the final state (verify3-REPORT.txt; the task's list): the six scripts of record,
   their bodies, the driver and tamper.pl, the seven logs and seven outputs of record, the two startcopy files, the notes and their check, and
   verify3-REPORT.txt itself -- all equal.  It also checked: the six scripts begin with P/work/route2e7/rE7/locblock.txt and s212-compare.wls and
   e8-s215.wls are locblock + body; every output records its script's sha256 and verdict ALL CHECKS PASSED; e8-s215's output records orb's
   b76d0fc5 and e8-orb's records 10df776e (the binding chain); e8-s214b's records its two rerun files; every log of record ends ALL CHECKS PASSED
   (s212-run.log "s212-run.sh: ALL CHECKS PASSED"); no FAILED.m beside an output; the 29 files of the s212 manifest equal the files present.
 - The stage's per-item files are byte-identical to DEV (cmp, 41 files); reports/ to O2/reports (35 files).
 10.2 THE FRESH-UNPACK RERUN (section 6 followed literally; one kernel at a time, through P/work/e6i/run-wl-par.sh)
 - X = o2arch/rerun, created empty.  The command block of section 6 was extracted from this README by a script (audit/rerun-commands-README.txt)
   and run with exactly two substitutions (audit/rerun-commands-run.txt): X filled in, and "$P/work/route2e8/o2/" in the two tarball paths
   replaced by the stage folder, since the archive was not yet in P.  The tarballs run were o2-tree.tar.gz a81cfb99e74a1763... and
   o2-records.tar.gz 83755693915dfe86..., the ones in this folder (section 10.3).
 - Times: steps 1-3 to e8-s214 09:28:27-09:31:06 (the s212 driver 09:28:30-09:30:35); e8-s214b 09:31:14-09:38:37 in the background, its log
   checked between short pauses (run time 438.7 s, the rerun of the pinned start construction 199.6 s); e8-s215 09:38:48-09:39:00; e8-notes-k
   09:39:09-09:39:17.  No log of a script of record has a FAIL line.  Inside the s212 driver the assemblies of the tampered jobs t1 and t2
   fail by design (exit 1, as in the run of record; s212-runs.txt: theory 26.5 s, assemble 10.6 s, t1 9.8 s, t2 10.8 s, t3 10.8 s).
 - Results (audit/audit-compare.txt):
     s212-run.sh      driver checks 20 passed, 0 failed; "s212-run.sh + s212-compare.wls: ALL CHECKS PASSED"
     s212-compare     checks 84 passed (pinned 84), 0 failed; controls 24 of 24; kernel messages 0; ALL CHECKS PASSED; output 08ade67c...
     e8-s213          22 of 22, 14 of 14; ALL CHECKS PASSED; output dffa7f80... BYTE-IDENTICAL
     e8-orb           37 of 37, 16 of 16; ALL CHECKS PASSED; output b76d0fc5... BYTE-IDENTICAL
     e8-s214          37, 7 of 7; ALL CHECKS PASSED; output 57323659... BYTE-IDENTICAL
     e8-s214b         64, 9 of 9; ALL CHECKS PASSED; output 7fd969d6... (start-rerun.m fe9b1028..., vtrack-start-output.txt 0a5c0164...)
     e8-s215          mode full, 47 of 47, 77 of 77, with the fresh orb output (ORBSHA = b76d0fc5..., the record's); ALL CHECKS PASSED; output
                      83a5311a... BYTE-IDENTICAL
     e8-notes-k       15 of 15, 9 of 9; ALL CHECKS PASSED; output ea7f11e9... BYTE-IDENTICAL
   The differences of s212-compare.m and e8-s214b.m and of the logs are exactly those listed under EXPECT in section 6: every differing hash of
   s212-compare.m (11) is the sha256 of a file the two run manifests list with different hashes, or the msha; the rerun start-theory.m differs
   from the record run's only in its "start" path; the regenerated assembly.m is byte-identical to the record run's.  The pinned start
   construction reproduced its 18 balls again, each "identical" (R3), on 13.0.
 - The literal rerun worked at the first attempt; no README command was changed after it.  One step was put into section 6 beforehand, from
   reading the driver: s212-run.sh does not create O2/b-s212 (combined-s212 N4), so step 2 makes X/b-s212.
 10.3 THE ARCHIVE ITSELF
 - audit-omitted.pl (independent of the packer; audit/audit-omitted.out): o2-tree.tar.gz holds 141 files, each byte-identical to its DEV
   source, and its 27 omissions have their named copies (sha256); o2-records.tar.gz holds 1605 files, each byte-identical to its source, and its
   3128 omissions have their named copies; every source file (168 and 4733) is in its tarball or listed in OMITTED.txt (or kept elsewhere,
   OMITTED.txt C).  Negative controls: OMITTED.txt with one sha256 digit changed (control 1) and with one line removed (control 2) both fail.
 - Repacking gives byte-identical tarballs (tar | gzip here is deterministic for unchanged inputs); the final pack-o2.sh run checked that the
   tarballs of this folder are the ones rerun and audited above.
 - SHA256SUMS.txt: every file of this folder but itself; sha256sum -c passes from this folder.
 10.4 THE INDEPENDENT AUDIT (14 Oct 2026, 09:50-10:25, the second agent of workflow e8-o2-archive; reports/archive-audit-REPORT.txt; its
   folder AU = o2arch/audit-indep of the scratchpad, archived as audit-indep.tar.gz less its fresh unpacks)
 - Verdict AUDIT FINDINGS: 0 CRITICAL, 0 MAJOR, 2 MINOR, 9 NOTE; every machine check holds.
 - Its own sha256 of every pin of the final state (DEV), against the task's list and verify3-REPORT.txt: all equal.  sha256sum -c of the stage:
   128 OK; the file list exact; the 41 files of record equal DEV and the copies inside o2-tree.tar.gz (cmp); the binding chain read in the
   outputs (e8-s215.m :225-227, :254-255 orb's b76d0fc5; e8-orb.m its script 10df776e).
 - Its own checker (chk-omitted.py) of both tarballs and ALL 3155 OMITTED.txt entries (not a sample) against their sources and their named
   copies, with six negative controls, each refused: PASS.
 - The command block of section 6, extracted by its own sed, run from a fresh unpack in AU/X with the same two substitutions as 10.2 (one
   kernel at a time; e8-s214b in the background, LIMIT 900): all six scripts of record and e8-notes-k ALL CHECKS PASSED with the pinned counts;
   e8-s213.m, e8-orb.m, e8-s214.m, e8-s215.m and e8-notes-k.m byte-identical to the record; s212-compare.m (11 hashes) and e8-s214b.m differ
   exactly as section 6 EXPECT says; the logs, normalised by its own norm.pl, equal the logs of record except in the fields section 6 lists.
 - Nothing in P or <user home>/tc-local newer than 09:00 (with a positive control); P/work/route2e8/o2 did not exist.
 - MINOR-1 (section 2: two of the 12 O2/b-s212 manifest files are omitted as copies of F, not kept) and MINOR-2 (section 1 read stronger than
   the notes: Pi_0 = 2 T_1 and R as R_E8 without the PL(b) condition; lem:E8Inorm without its status marks): fixed by the main session, 10.5.
   NOTE-1 to NOTE-3 (wording): fixed, 10.5.  NOTE-4 to NOTE-9: no change to the archive; NOTE-8 corrects the builder's report (audit/ holds 27
   files, not 28); NOTE-9 confirms the builder's P2 (the mkdir of X/b-s212) and P3 (the rerun could use only the stage; 10.5 closes it).
 10.5 THE MAIN SESSION'S EDITS AND COPY CHECK
 - Edits to the stage, all in README.txt except the additions listed: section 1 heading and the R_E8 paragraph (the PL(b) condition and
   lem:E8IRcert (a), (b)), the lem:E8Inorm paragraph (status marks, I10 OPEN), section 4 K1 ("given PL(b)"), section 2 the manifest line
   (MINOR-1) and the e8-s214 quote (NOTE-1), section 6 EXPECT the count of 11 hashes (NOTE-3), section 9 classes-back (NOTE-2), section 5 the
   archive workflow's row, sections 9 and 10.4-10.5.  Section 6's command block is unchanged (it is the block that 10.2 and 10.4 ran).
 - Added: reports/archive-stage-REPORT.txt and reports/archive-audit-REPORT.txt (the two agents' reports, verbatim); workflows/
   e8-o2-archive-wf_b3370115-42b.js and workflows/workflow-journal-e8-o2-archive.jsonl (closes the builder's P4); audit-indep.tar.gz (the
   auditor's folder: its tools, controls, transcripts, normalised log diffs, its rerun's logs and the outputs that differ; less its fresh
   unpacks unp/ and ref/ and the rerun's tree and inputs, all reproducible from the tarballs here and in P); audit-main/ (this check).
 - pack-o2.sh reproduces this folder less these additions and edits (its README.txt is o2arch/README.txt, kept equal to this one).
 - Copy into P (10:32): cp -rp of the stage into P/work/route2e8/o2 (which did not exist).  (cd P/work/route2e8/o2 && sha256sum -c
   SHA256SUMS.txt): every entry OK, exit 0; diff -r of the stage and P/work/route2e8/o2: identical (audit-main/copycheck-1.txt).  These two
   checks were repeated after this section and audit-main/ were added (copycheck-2, in the status log entry of 14 Oct).
 - LITERAL RERUN FROM P (closes the builder's P3 and the auditor's NOTE-9): the command block of section 6, extracted from
   P/work/route2e8/o2/README.txt by awk (audit-main/rerun-P-commands-README.txt, equal to audit/rerun-commands-README.txt), run with ONE
   substitution, X filled in (audit-main/rerun-P-commands-run.sh); the tarball paths "$P/work/route2e8/o2/..." were used as written.  10:32:36 -
   10:42:45, exit 0, one kernel at a time (no wolfram.exe ran before), X = o2arch/main/X of the scratchpad.  Results (audit-main/*-rerun.log,
   s212-run-stdout.txt, rerun-P-outputs.txt):
     s212-run.sh      driver checks 20 passed, 0 failed; "s212-run.sh + s212-compare.wls: ALL CHECKS PASSED"
     s212-compare     checks 84 passed (pinned 84), 0 failed; controls 24 of 24; kernel messages 0; ALL CHECKS PASSED; output a992dc73...
     e8-s213          22 of 22, 14 of 14; ALL CHECKS PASSED; output dffa7f80... BYTE-IDENTICAL
     e8-orb           37 of 37, 16 of 16; ALL CHECKS PASSED; output b76d0fc5... BYTE-IDENTICAL
     e8-s214          37, 7 of 7; ALL CHECKS PASSED; output 57323659... BYTE-IDENTICAL
     e8-s214b         64, 9 of 9; kernel messages 0; 426.2 s; R3 PASS; ALL CHECKS PASSED; output b5a2e23c...
     e8-s215          mode full, 47 of 47, 77 of 77, ORBSHA = b76d0fc5... (the record's); ALL CHECKS PASSED; output 83a5311a... BYTE-IDENTICAL
     e8-notes-k       15 of 15, 9 of 9; ALL CHECKS PASSED; output ea7f11e9... BYTE-IDENTICAL
   No log of a script of record has a line starting FAIL.  e8-s214b.m differs from the record only in "rerun"/"seconds", "timing" and the
   sha256 of start-rerun.m and vtrack-start-output.txt, and these two only in the path of the copy and the run time
   (audit-main/rerun-P-diff-s214b.txt).  s212-compare.m differs only in sha256 values (no other line differs): 11 distinct ones, the msha and the
   10 files that the two run manifests list with different hashes (rerun/start-theory.m, screen-ctl/start-theory-bs.m, the five phase-1 kernel
   logs, s212-tamper.txt, s212-runs.txt, s212-run.log); the two manifests list the same 29 files and the regenerated assembly.m with the same
   sha256 9e779d6a... (audit-main/rerun-P-diff-s212-compare-m.txt).  This is section 6 EXPECT.
 - Scan (10:44): no file in P newer than 14 Oct 09:00 other than this folder, none in <user home>/tc-local; positive control: 38 files of
   this folder (cp -p keeps the source times) (audit-main/scan-P-tclocal.txt).
