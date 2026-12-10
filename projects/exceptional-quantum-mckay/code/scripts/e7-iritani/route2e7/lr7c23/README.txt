work/route2e7/lr7c23 -- E7 LARGE RADIUS, STAGES C2, C3, C4 (WORKFLOW 3, 7 Oct 2026, desktop): THE LINK AND STABILITY FOR t >= 5

Copied on 7 Oct 2026 from the session scratchpad folder e7lr3/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e7-stage-c2-c4
(run wf_34627856-781, task wdc283xkm) completed: 5 agents, 0 errors, 3.1 h.  Byte-identical copy (224 files, sha256 lists compared).
BRIEF.txt = the common brief; workflow3-result.json.txt = the structured results of the five agents.

RESULTS
 C2 (c2-link): the E7 analogue of lem:E6Iencl (c), certified at t1 = 5 on the certified run's balls (CERT = cluster/e7-track-final, piece fx-15,
    startBalls = balls of the continued logarithms, principal as t -> 0+), with checks at 5 (fx-14 end), 21/4, 11/2, 23/4 and 6.  Tracker label
    b is the corner of the table: 2 = p1, 4 = C-, 2' = E5&E6, 1 = C+, 1' = p6, 2'' = p7, 3' = E4&E5, 3 = E2&E1; N = (5,4,4,0,4,4,4,4) in tracker
    order; the continued logarithm satisfies the C1 enclosure with this N_b for all t >= 5.  Smallest real-part gap 0.3185 (the C pair), all
    others >= 3.444; lift margin >= 3.1414.  link-a.wls: 163 checks, 99/99 controls; all 31 pinned files of CODE-SHA256SUMS match; the verdict
    re-derived read-only: CERTIFIED (0, 6].
 C3 (c3-one, c3-two): the E7 analogue of thm:E6Istab for every t >= 5, certified twice independently: 1746 conditions ((A) 28 pairs with two
    margins each incl. the same-argument pairs (3, 3'), (2, 2'), (1, 4); (B0); (B1) all (edge, obstacle) pairs in the imaginary windows incl.
    the own starts and the 60 C partners by the foot relation; (B2) 62 non-hairpin turns), each on two complete covers of [5, infinity)
    (unit or half-unit pieces of [5, 20] or [5, 12] plus tail boxes), exact rational interval arithmetic rounded outward (2^-256 resp. 2^-200).
    c3-two reads its expected signs from the bookkeeping skeleton.  c3-one also certifies 59 C-partner side conditions (1805 in all).
 C3 assembly (c3-asm): the two implementations agree as sets (canonical form), in expected signs, weights and leading forms; the hypothesis on N
    is discharged by C2; the theorem with every constant, the margin table and the degenerate conditions (REPORT section 3); the consequence:
    the classes are the canonical ones for all t >= 5/4, and the combinatorial type for t >= 5 equals the bookkeeping type field by field
    (8 starts, 261 crossings, 70 vertices; statements (S1)-(S5) of lr7/b).  asm-a 75 checks 17/17 controls; asm-b 38, 10/10; asm-c 18, 6/6.
 C4 (v-rev3): adversarial review: no CRITICAL or MAJOR finding, eight MINOR ones (F1-F8).  All 13 final kernel runs re-run from unchanged copies
    (rerun/; identical check lines and byte-identical data); a third certification of the 1746 conditions by its own method (vr3-b, 25 checks,
    8/8 controls); the link inequalities with its own arithmetic (vr3-c, 14 checks, 11/11 controls); vr3-a numerical comparison.

FINDINGS FOR THE E7 TEXT (not defects of the proof)
 F1: the E6 clause "every plateau pair has its tabulated sign of c" does not carry over: the partner (4,0) of the C-turn vertex (1,4) changes side
     against the first edge of T[3'] (near t = 5.82) and of T[3] (near t = 11.65), while staying beyond the vertex.  State the C partners by the
     foot relation (behind the vertex on both legs), which is certified; the bookkeeping code reads no plateau side (checked in its source).
 F2: the clause | |theta| - pi/2 | > 1 of (S4) in lr7/b is false at t = 5 for the start of string 3 (0.905); certified instead: > pi/4 for
     every first edge and every t >= 5.
 F3: two hand arguments on certified inputs to be written out: (S3) outside the turn (legs in the open right half-plane, the partner in the
     open left half-plane at -4 r (1 + eps), |eps| <= 0.00574) and the (S4) start wedge.
 F4: t0 = 5 is near the limit of the method: the binding margin T[3] e1 / (3',-1) has its leading form vanishing at t = 4.906.
 Unlike E6, every E7 crossing is regular (C1 != 0 for all 670 crossing pairs) and every turn grows like t.
Cited inputs (unchanged): the certificate (reviewed tracker), D_cert = D (coefficient certificate, RIGOROUS_AFTER_FIXES, given the user input
that the curve is the characteristic polynomial of the 56), the C1 lemma with its hand inputs, lem:E6Itaut (verbatim), the rules of lr7/b.

Failed runs are kept as they were (development: c3-one s1-a-run1 memory abort (a loop variable r captured Global`r; the 796 MB log replaced by a
truncated copy whose header records the original sha256) and s1-a-run2 (the plateau-side finding F1); c3-asm asm-b-run1 (script bug);
v-rev3 vr3-b-run1, vr3-c-run2 (own bugs); c3-two probes).  Audit of 7 Oct (main session): no check weakened; the one changed condition (F1) is
a false E6-style clause replaced by the correct, certified foot relation.

RE-RUNNING: the scripts use the absolute scratchpad path of e7lr3 and/or the absolute project path; adapt them to the location block
(work/README.md) before re-running from here.  Packaging into scripts/ at the end (CLAUDE.md rule 11).
OPEN (stage D): the analytic comparison T_b = V_b + small, the identification on a strip in h (level gap 20), the exact local charts with
|theta_p| small along the model paths (the A3 chart over the full range of offsets; the colliding pairs at E2&E1 and p1 if used).
