work/route2e8/lr8 -- E8 LARGE RADIUS (STAGE 3), WORKFLOW 1 (14-15 Oct 2026, desktop)

Copied on 15 Oct 2026 from the session scratchpad folder lr8/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after
  - the workflow e8-lr8-wf1 (run wf_898e4107-cbf, task wataaasx5): 11 agents, 0 errors, 3.7 h; and
  - the fix round e8-lr8-fix2 (run wf_90fcbfc9-ce0, task wvsyaxjni): fixer + verifier, 0 errors, 2.0 h.
Byte-identical copy of the scratchpad tree (less the main session's status-log backups and log-entry drafts), checked by SHA256SUMS.txt
and by comparison with the source.  The plan (agreed with the user on 14 Oct: "plan agreed -- all D-1 to D-12") is in the status log
(context/plans/zippy-conjuring-pnueli.md, entries of 14-15 Oct) and in the brief.
  BRIEF-LR8.txt        the common brief (names, programme, decisions D-1..D-12, O2 consumer checks, rules)
  BRIEF-LR8-FIX.txt    the fix-round brief (the six MINOR findings F1-F4, M1, M2)
  workflow1-result.json.txt, fix-result.json.txt   the structured results of the agents
  workflows/           the two workflow scripts and their journals
Each agent folder holds REPORT.txt (statements with kind HAND/EXACT/BALL/NUM, proofs, checks, open items), scripts/, data/, logs/.
Files changed by the fix round keep their originals in <role>/r1/ (superseded logs in <role>/r1/logs/); fix/ holds the DIFF files.

RESULTS (kinds as in the reports)
 p1  E8 Lemma P1 (HAND + EXACT, on the certified sheet lemma e8-sheet.m 666a6ef0 and the input H-C3): Part B's nine ray periods
     (m = 0, 8, 10, 17, 18, 26, 35, 49, 51 on C_30) satisfy eq:QDEtau in all eight twisted directions near tau = 0 and continue into
     V_W(h) (dim 9) on the wall-free tube.  New for E8: the Cauchy step moving the clean rays 17, 49 onto the 1/75 detour (fix F1: the
     needed bound Re > 7/5 by hand, check p1-disc), the constant c = 2 with its sign.  151 + 12 checks.
 p3  J^Z for E8 (HAND + EXACT): fixed locus C = E_3 plus seven points; the nine J^Z_e = columns of A^-1_pred (e8lg-k2.m 75efd75d);
     leading terms (p3/e8-JZ-leading.m 3f1f791a); instanton corrections with bounds.  NUM thimble check deferred (D-6).
 a1  Levi identities S_i = s_i + R_i for i = 1, 2, 4, 5, 6, 7, 8 by full expansion (EXACT); S_3 (1.137e8 generated terms, 34-41 min at the
     measured rate, linear assumption) is a Stanage task.  Exact charts; exact overlap test at the handovers: 200 -> 204 overlap on
     (200, 202); 201 -> 203 overlap on (201, 202), narrow, exact at L = 201.5 for all nonzero coefficients (fix F2, a1-sym), the open
     interval on the hand rate functions; 203 -> 206 NO overlap (exact: 3 al' iota' -> -1/4): a band; 206 -> 210 OPEN (p7 has no chart).
     Series to s^16 at all nine corners; a_9 = -337500 = -1/prod lambda* (EXACT); the node pair the only same-argument pair (EXACT).
     Corner table a1/e8-corners.m 05571af1.  Labels and N_b = (0,8,7,7,7,8,7,7,7) NUM (certified in C2).
 a2  Corner integrals exact in h (a2/e8-corner-integrals.m 50b75013): A1, A2, A3 re-verified; the A4 corner p7 (v^5 - v^4 + lambda = 0,
     lambda* = 256/3125): K, K^in, P_n, relabelling of period 20, relations, hairpins, passages of all 120 roots, all multiples of G4;
     the node plateau at x_3 = t - i pi/10 (HAND).  188 checks, 60 controls; A2b quadrature NUM (17 kernel-min).
 a4d A4 design survey (no certified run): C1 at p7 by P = P' = 0 works, contraction ~1.25 s^2, t0 = 5 reachable with the polydisc centred at
     the second iterate; p7 region lemma exact with margin 1.5; E6&E7 needs no deflation for C1; D3 at p7 by a rescaled chart.
 pl  PL(b) and the E8 PL lemmas (lem:E8Icover, lem:E8Icurve, lem:E8Iorb, lem:E8IPL (a) = PL(a), (b) = PL(b), lem:E8Icont,
     prop:E8Idecomp) as hand transfers: pl/PL-E8-notes.txt 7448dfcc (536 lines); reviewed line by line by v-rev; its exact checks
     N-1..N-5 run by v-rev (v-pl-chk: 31 checks, 7/7).
 b1, b2  Bookkeeping along the nine canonical strings, two independent implementations; canonical chart with identifications I1-I4 (I4 new:
     E6&E7 top labels = p7 small bottom labels), the A4 rule at p7, eps_b = +1 for all labels; skeleton 9 starts, 582 crossings, 229
     vertices, 874 events (NUM: same at all 281 samples in [6, 20] and in the exact limit; certified in C3).
     GO: R(q) M(h) = A^-1_pred(h) EXACTLY in all 81 entries (b1/e8-M.m 92263c06, b2/e8-M.m 6282605e; the r1 file 6daf941b differs only in a
     provenance field).  O2 consumer checks on e8-s215.m passed.
 v-int  V-a: the A4 integrals, plateau and corner table re-derived independently: agreement <= 3.7e-42; RIGOROUS.
 v-book V-c: b1 = b2 entry by entry and on all 874 events; a third engine gives the same; 63 single wrong rules, 36 row swaps, 465 pairs of
        wrong rules all break the identity; RIGOROUS.
 v-rev  Review of p1, p3, a1, a4d, pl with reruns from byte copies; RIGOROUS (4 MINOR, 7 NOTE).
 fix, fix-verify  The six MINORs F1-F4, M1, M2 fixed; verifier RIGOROUS, 0 CRITICAL, 0 MAJOR, one record-only MINOR V1 (b2-book's check
        B6a has no own control; settled by fix-verify/fv-b2: the switch alters all 108 U-turn events).  M2: the U-turn-only gap exchange is an
        exact symmetry (now check B6a); the new U-turn control uLift breaks 50 of 81 entries.

STATUS AND OPEN ITEMS (for WF2-WF6)
 R = op's R is EXACT; "R is the ray matrix R_E8" is CONDITIONAL on lem:E8Inorm and PL(b) (PL(b) now written by hand, pl).  GO is a necessary
 test of the bookkeeping, not the proof of N = M (stage D).  Open: S_3 Levi identity (Stanage, WF2); C1 (enclosures, t0), C2 (labels, N_b),
 C3 ((S1)-(S5) for t >= t0, start-wedge radius as in b1's (S4)); the p7 chart and the 206 -> 210 handover; the band at 203 -> 206 (WF5);
 H-b, H-theta; H-C3 is an INPUT (D-11).  Later stages bind b2/e8-M.m to 6282605e (or compare fields).

RE-RUNNING
24 of the scripts (.wls, .wl, .sh, .py) contain the absolute scratchpad path
  <scratch>/scratchpad/lr8
(temporary, not backed up): replace it by the location-block form (work/README.md) before re-running from here.  The others locate
themselves from First[$ScriptCommandLine].  Packaging into scripts/ is done at the end with an adapted packer (CLAUDE.md rule 11).
