work/route2e8/lr8c23 -- E8 LARGE RADIUS (STAGE 3), WORKFLOW 3 = C2-C4: THE LINK, STABILITY FOR t >= 5, REVIEW (15-16 Oct 2026, desktop)

Copied on 16 Oct 2026 from the session scratchpad folder lr8c23/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e8-lr8c23-wf3
(run wf_ae4af784-3a9, task wgz3l7h6q): 8 agents, 0 errors, 4.9 h; no fix round (0 CRITICAL, 0 MAJOR in review); everything ran locally (no
Stanage task, so no bundle e8-lr-c3: c3-bundle/NO-BUNDLE.txt).  Byte-identical copy of the scratchpad tree LESS the exact byte duplicates listed
in OMITTED.txt (reviewers' rerun copies and rerun outputs identical to an archived file; each with its sha256, size and the archived file it
equals) and the main session's status-log backup, log-entry draft and digest; checked by SHA256SUMS.txt and by comparison with the source.
  BRIEF-LR8C23.txt  the common brief (0fff4f10)       workflow3-result.json.txt  the structured results     workflows/  script + journal
Each agent folder holds REPORT.txt, its scripts, data/ and logs/.

RESULTS
 c2-link  C2, the E8 lem:E6Iencl (c) (decision D-8: a separate script on F's certified balls).  At t1 = 5, on fx-14's startBalls AND on fx-13's
          endBalls (F = P/cluster/e8-track-final/e8-track-survey, anchor 0e43a0cc and its 33 pinned files verified first): for each tracker
          label b the ball misses ell1_c + 2 pi i Z + disc(0, E_c) for every c != b (C-pair real-part gap >= 0.325986, others >= 3.4438), and
          the lift test holds with N = (0, 8, 7, 7, 7, 8, 7, 7, 7) in tracker order (1, 2, 2', 3, 3', 4, 4', 5, 6) (margin >= 3.1415).  Hence
          (Step 7, HAND) the label map 1 C+, 2 p7, 2' p1, 3 E6&E7, 3' p8, 4 E5&E6, 4' E2&E1, 5 E4&E5, 6 C- and the C1 enclosure of every
          continued logarithm with this N_b for all t >= 5.  Checks at 21/4, 11/2, 23/4, 6 pass.  Reconciliation with lr8c1/v-kraw2's
          principal lifts: N_b - N^pr_b = round(y_b/2) = (-5, 3, 2, 3, 3, 3, 3, 3, 2), proved for all t >= 5.  link-a.wls f7ee3314: 297 checks,
          143/143 controls; data/link.m 744b05d7.  F's large-radius link (VERDICT "link None") is thereby supplied.
 c3-one, c3-two  C3, the E8 thm:E6Istab for every t >= 5, two independent implementations (c3-two's expected signs read from lr8/b2's skeleton):
          (A) 36 pairs, (B0), (B1) 4897 (edge, obstacle) pairs incl. 34 own-start pairs, (B2) 221 turns, (S3), (S4); exact rational interval
          arithmetic, each on two complete covers of [5, oo) with tail boxes, no bisection needed.  c3-one: 5368 conditions (stab-one.m 32c4be4c);
          c3-two: 5497 (stab-two.m 3109e14d).  Tightest: the (A) pairs (4', 5) and (3', 4') at 0.0502 rad (limit pi/60); node pair m/s >= 0.62;
          C pair Re/s >= 3.94; crossings c/t >= 1.20 (T[6] e1 at E5&E6); turns T/t >= 0.6283.  Unlike E7, every plateau side is constant.
 c3-asm   asm8.wls a893d5d9 (149 checks, 24/24 controls; data/asm8.m df918f19): the implementations agree on 4870 common conditions (signs,
          weights, leading forms), the (B1) sets are equal (and equal to a fourth enumeration), the remaining conditions decided (D1-D4); N
          discharged by C2; the E8 stability theorem with every constant; CONSEQUENCE: the type derived from each implementation's certified signs
          equals lr8/b1-geom.m and b2-geom.m, and the 874 events equal b1/b2-events.txt event by event, so lr8/b1's (S1)-(S5) are CERTIFIED for
          t >= 5; with the certificate on [3/2, 6] the classes are the canonical ones for every t >= 3/2.
 v-ver, v-att  review round 1: RIGOROUS (v-ver: reruns from byte copies, an own enumeration, a cover-free certification of all conditions; v-att:
          33 attacks; MINORs on self-protection of c3-one's code (far end, enumeration completeness, window) and the tail lower end, all closed or
          backed in the assembly).  v-ver also records its own process deviation (one chained background loop, one detached run; one kernel kept).
 v-rev3   C4: RIGOROUS.  Reruns of every final run (byte-identical data); a THIRD certification with its own code (vr8-b.wls bf63779b: all 5610
          conditions of its own enumeration on its own cover of [5, 16] plus a tail box, the link at 5 and 6, the type = b1/b2 geom); MINORs:
          packaging; c3-one self-protection (v-att F1, F2, F4); the tail lower end not recorded (F3); the (S3) and (S4) hand arguments still to be
          written into the E8 text (R4).
 Cited inputs: the certificate's theorem under anchor 0e43a0cc (with O2 lem:E8IRcert (a) for the canonical classes on [3/2, 6]); D_cert = D with
 H-C3 an INPUT (D-11); C1 (lr8c1, with I1-I4); lem:E6Itaut (a); lr8/b1's rules (a1)-(a5).  Open (stage D): the identifications I1-I4 under H-b,
 H-theta; the exact local charts (no p7 chart; the 206 -> 210 handover; the band at 203 -> 206); T_b = V_b + small; text corrections (c3-asm 4.4).

RE-RUNNING: the scripts read P by absolute path and many contain the absolute scratchpad path <scratch-root>/
G--My-Drive-Projects-TypeECRC/982b2be2-b8c5-49bd-9ef9-8b07914ada2b/scratchpad/lr8c23 (temporary): adapt to the location-block form (work/README.md).
