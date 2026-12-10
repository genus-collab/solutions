work/route2e8/lr8c1 -- E8 LARGE RADIUS (STAGE 3), WORKFLOW 2 = C1: CERTIFIED ENCLOSURES OF THE NINE CRITICAL VALUES (15 Oct 2026, desktop)

Copied on 15 Oct 2026 from the session scratchpad folder lr8c1/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e8-lr8c1-wf2
(run wf_4ceb83e1-d17, task wrsui0snw): 13 agents, 0 errors, 3.8 h; no fix round was needed (0 CRITICAL, 0 MAJOR in review).  Byte-identical
copy of the scratchpad tree LESS the files listed in OMITTED.txt (94 files, 107 MB: regenerable checkpoints *.mx of pilots and dry runs, and
c1-bundle/tmpl/ = read-only template copies of P/cluster bundles; each listed with sha256 and size) and the main session's status-log backup and
log-entry draft; checked by SHA256SUMS.txt and by comparison with the source.
  BRIEF-LR8C1.txt  the common brief (4f347e35)        workflow2-result.json.txt  the structured results     workflows/  script + journal
Each agent folder holds REPORT.txt, its scripts, data/ and logs/.

RESULT (C1, the E8 analogue of lem:E6Iencl (a), (b))
 For every t >= t0 = 5 (s0 = 41043/500000 > e^{-5/2}, certified) and each of the nine labels b there is an explicit polynomial E_b(t) in
 s = e^{-t/2} (non-negative rational coefficients, exponents >= 2 g_b) such that the nine sets D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t)))
 are pairwise disjoint (35 level pairs, smallest slack 3.42054; the C pair by (98/25) s) and each contains exactly one root of D(.; t)
 (degree 9, a_9 = -337500); these are all the roots, simple, continuous in t, with constant lift integers.  E_b(5):
   C- (6) 9.02e-6, C+ (1) 9.02e-6, E2&E1 (4') 5.76e-5, p1 (2') 4.63e-7, p8 (3') 4.15e-9, E4&E5 (5) 2.04e-5, E5&E6 (4) 1.85e-5,
   E6&E7 (3) 2.33e-5, p7 (2) 6.08e-5.
 At the time of the workflow CONDITIONAL on H1 (i = 3): the Levi identity S_3 = w3 + R_3 by full expansion, the task levi-S3 of the Stanage
 bundle e8-lr-c1; DISCHARGED on 15 Oct after the Stanage run (section POST-STANAGE).  Also rests on the cited inputs: Lemma 0 (lr8/a1 F0), lem:E8Icover (a) (Disc(u(X')) = Delta(X'), lr8/pl),
 the Levi forms i != 3 (lr8/a1), the group data, the corner table lr8/a1/e8-corners.m 05571af1, and for D and a_9 the coefficient certificate.
 Files of record: the nine corner files */data/enc-*.m (C- 95fa41bf, C+ 630d4470, E2&E1 a6d4df1e, p1 c4b69da7, p8 66daf3b8, E4&E5 a9630c0b,
 E5&E6 67e5e9d3, E6&E7 71a3cd7a, p7 01ea2293; the enc-p7-info-* files are information runs, not inputs); c1-pre/data/e8-steps156.m 4f80d456;
 the assembly c1-asm/asm8-a.wls 90703e53 (291 checks, 29/29 controls) with c1-asm/final/ (67 files) and its outputs
 c1-asm/data/e8-enclosures-t5.m 40a067c1, e8-enclosures-compact-t5.m 38f9b1b0.

FOLDERS
 c1-node   C-, C+ (node, three arms; 11-component polydisc; GTM to order 5; C-pair separation (98/25) s)
 c1-cub    E2&E1, p1, p8 (port of E7 c1-a12)
 c1-quint  E4&E5 (f4 = f5), E5&E6 (f3 = f4) on the quintic arm (Rouche on circles s, s^3, s^5)
 c1-a3     E6&E7 (E7's A3 map + -al2 z^5, region lemma D6' with big-root separation; contraction 0.0985; c = -(4/3) Q6 - (3/4) Q7 certified)
 c1-a4     p7 (A4; D-3: fixed point P = P' = 0, polydisc at the second iterate with the base frozen at sigma; contraction 6.532e-3; region lemma D_A4)
 c1-pre    Step 1 (exact reduction), D (degree 9, a_9), Step 5 framework (all t0 in {5, 21/4, 11/2, 23/4, 6}), Step 6, the numerical sanity
           script; the Stanage task stanage/levi-S3/ (levi-S3.wls cbd952ba, pilot on 19.7 % of S_3 with checkpoint and resume)
 v-kraw    90 certified Krawczyk squares (9 roots x 10 times in [5, 20]) on F's balls 28904148 with F's pinned vt-arith (kraw-squares.m a8733d32)
 v-kraw2   containment of every square in its enclosure (90/90), N_b = 5 for C-, C+, p1, E5&E6, p7 and 4 for E2&E1, E4&E5, E6&E7, p8 (principal
           log lift); this confirms C1 (a) at the ten times WITHOUT H1 (i = 3)
 v-ver, v-att   verifier and attacker: RIGOROUS (MINORs: status field not tied to the run outcome; Levi input pins not verified in three runs;
           the colliding pairs at E2&E1 and p1 only illustrated; some side conditions without own controls; see their REPORTs)
 c1-asm    assembly (above); stanage/README-DEPENDENT-JOB.txt: run asm8-a.wls mode=bundle with the levi-S3 result after the copy-back
 c1-bundle the Stanage bundle e8-lr-c1 (tarball c1-bundle/e8-lr-c1.tar.gz b9f66341, also in P/scripts/; array of 4 tasks: levi-S3, the
           regression levi-S4 and two must-fail controls; a dependent check job); dry runs dryrun1/, dryrun2/, mockcheck*/
 v-final   final verifier of assembly and bundle: RIGOROUS (one MINOR: the post-Stanage binding of the S_3 result is specified two ways --
           the bundle's check job and asm8-a mode=bundle; the main session runs asm8-a mode=bundle on the desktop after the copy-back)

AFTER THE STANAGE RUN: copy back into P/cluster/e8-lr-c1 (bundle README, THE COPY-BACK); check results/VERDICT.txt = VERIFIED and rerun
check-c1.wls on the copy; then run c1-asm/asm8-a.wls mode=bundle with leviS3 = the result file and its log: H1 (i = 3) is discharged.
DONE on 15 Oct 2026 (section POST-STANAGE below).

POST-STANAGE (15 Oct 2026, night): H1 (i = 3) DISCHARGED; C1 UNCONDITIONAL given the cited inputs I1-I4
 The bundle e8-lr-c1 ran on Stanage (job 11840854, node140, Mathematica 13.2.1) and was copied back by the user into P/cluster/e8-lr-c1
 (tarball P/cluster/e8-lr-c1-results.tar.gz c3b93918, unpacked by the main session).  results/VERDICT.txt = VERIFIED: S_3(Q, w) = w3 + R_3
 EXACTLY by full expansion (12134 monomials, 59,082,082 generated terms, 483840 terms = the orbit sum, difference 0; 1528 s, 1.13 GB);
 levi-S3-result.m cd790280, logs/levi-S3.log 66eea9aa; both must-fail controls failed only on the two L2 lines; levi-S4 regression passed;
 check job 87 checks (70 controls).  Binding workflow e8-lr8c1-bind-s3 (run wf_8780b8e2-d49, 2 agents, 0 errors; bind-result.json.txt):
 post-s3/bind     check-c1.wls rerun on the copy: VERIFIED, lines identical; asm8-a.wls (frozen 90703e53) mode=bundle with the S_3 result:
                  271 checks, 29/29 controls, status UNCONDITIONAL; outputs post-s3/bind/asm/out/e8-enclosures-t5.m 6afcd0bb and
                  e8-enclosures-compact-t5.m 120d2e87 (THE FILES OF RECORD for C1 from now on); cmp-asm.wls: they differ from c1-asm's
                  local-mode files only in the mode and H1-status fields (every bound, t0, s0, ell1, Step 5, root count identical);
                  bind-s3.wls (64 checks, 28/28 controls) ties the Stanage log to the result and the pins (closes v-final F2).
 post-s3/v-bind   independent, RIGOROUS: all twelve certified runs of record that use R_3 read P/work/route2e8/s0/lr/data/e8-levi-3.m (f28d8e18,
                  the bytes levi-S3 proved; last modified 9 Oct, before every run); vbind.wls (252 checks, 36/36 controls) evaluates the six
                  frozen R_3 loaders verbatim and gets an R_3 identical to the proved one (term-list hash af0e4642 = Stanage's); hash-bracketed
                  reruns of c8n-a and c1qi-a (which neither check nor record the Levi sha256: MINOR F1); the proved statement is exactly Step
                  1's (same variables and arm map, s_3 = w3, orbit sum from the group data alone, non-circular).  Closes v-att F2.
 Cited inputs that remain: I1 Lemma 0 (lr8/a1 F0, HAND); I2 lem:E8Icover (a), Disc(u(X')) = Delta(X') (lr8/pl PL-E8-notes 7448dfcc Lemma 1.4);
 I3 the group data 4a106673, the Levi forms i != 3 (lr8/a1) and the corner table 05571af1; I4 the coefficient certificate (6d98e6c6 /
 28904148), only to identify D with the tracked polynomial (C2) and for a_9.  Measured: Stanage was ~1.4x slower per kernel than the desktop
 here (S_4 176.6 s vs 122-128 s).

RE-RUNNING: many scripts contain the absolute scratchpad path <scratch-root>/
982b2be2-b8c5-49bd-9ef9-8b07914ada2b/scratchpad/lr8c1 (temporary): replace it by the location-block form (work/README.md) before re-running.
