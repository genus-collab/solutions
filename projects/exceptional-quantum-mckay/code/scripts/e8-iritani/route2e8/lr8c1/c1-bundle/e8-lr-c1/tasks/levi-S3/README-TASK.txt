STANAGE TASK levi-S3 (workflow lr8c1, E8 Iritani form, stage 3, C1; prepared by agent c1-pre, 15 Oct 2026) -- FOR THE BUNDLE AGENT (bundle e8-lr-c1)
===================================================================================================================================================
NOT SUBMITTED.  The bundle agent wraps this task (CLAUDE.md rule 13: paths from SLURM_SUBMIT_DIR, run-guarded.sh, MODULE_LOAD / WOLFRAMSCRIPT, command -v
check, submit and resume scripts, README); the user submits.

1. WHAT IT PROVES
  The eighth Levi identity of E8 (LR8/a1 item (1), open item O1):
      S_3(Q, w) = w3 + R_3(a1, a2, b1, b2, b3, b4, g, w3)      as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8],
  S_3(Q, w) := sum over omega in W(omega_3) (483840 weights) of Q^(omega_3 - omega) w^(Cart . omega), and the Levi symbols replaced by the arm
  variables (a1 = e_1(e), a2 = e_2(e)/Q1, b_k = e_k(f)/(Q7^(k-1) Q6^(k-2) ..), g = g1 + g2, written as Laurent monomials in w; a1-lib.wl's leviToW,
  verbatim).  Method: full expansion of the 12134 monomials of w3 + R_3 in blocks, summation, exact comparison with the orbit sum (the method of
  a1-levi.wls L2 and of E7's steps156-a A2).  It is the input "S_3 = w3 + R_3" of Step 1 (the formula Lambda = e^{<omega_3, X>} (sigma_3 - w3 - R_3)
  used by every corner agent for the critical VALUE); the seven identities i != 3 are proved by LR8/a1 (bound by sha256 in c1-pre steps156-a A2).

2. FILES (all in this folder)
  levi-S3.wls          the task script, sha256 cbd952bac8a7c3544bf65908db654034787fbb5dc13df27138bc7374001ba13a (FROZEN: every run below used it)
  data/e8-levi-3.m     agent lr's Levi form of S_3, copied byte for byte from P/work/route2e8/s0/lr/data/e8-levi-3.m,
                       sha256 f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a (= LR8/a1 REPORT section 1)
  data/e8-group-data.m the E8 group data, copied byte for byte from P/scripts/data/e8/e8-group-data.m,
                       sha256 4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550
  The script checks both sha256 before reading, and refuses (exit 2) otherwise.  It reads nothing else and writes only OUTDIR and CKPTDIR.
  pilot/out/levi-S3-pilot-3000.m   the desktop pilot's record (section 5); pilot/ckpt/ (the pilot's last checkpoint; NOT to be shipped).

3. THE COMMAND (one task; one kernel; Mathematica 13.2.1 on Stanage)
      wolframscript -file tc-launch.wls 5400 levi-S3.wls orbit=3 block=500 maxswell=200000 merge=10 ckpt=2000 budget=4800 \
           datadir=$SLURM_SUBMIT_DIR/<task>/data outdir=$SLURM_SUBMIT_DIR/<task>/out ckptdir=$SLURM_SUBMIT_DIR/<task>/ckpt
  (through run-guarded.sh, as the other bundles; tc-launch.wls = the bundles' launcher with its in-kernel hard limit; the memory guard of the
  launcher should be lowered below the request, e.g. 6.5 GB for --mem 8G).  Arguments are key=value, none starts with "-".
  RESUME: run exactly the same command again.  The script resumes from the newest valid checkpoint in CKPTDIR (it checks the orbit, the block
  parameters, the sha256 of the Levi file, a hash of the monomial list, and a hash and the term count of the stored partial sum; a mismatching
  checkpoint is refused and the run starts from block 1).  Start with an EMPTY ckpt folder.
  EXIT CODES: 0 = ALL CHECKS PASSED (the identity is proved); 1 = SOME CHECKS FAILED (the identity is FALSE or a count differs: report, do not
  rerun blindly); 2 = bad input (sha256 mismatch, missing file); 3 = soft budget reached, checkpoint written: RESUME; 5 = pilot mode done (limit=);
  6 = test stop (stopAfter=); 4 = run-guarded.sh start-up failure; 124 / 125 = tc-launch.wls time / memory limit (resume: the last checkpoint is at
  most CKPT monomials old).

4. EXPECTED OUTPUT
  OUTDIR/levi-S3-result.m, an Association with "identity" -> True, "monomials" -> 12134, "orbitTerms" -> 483840, "expandedTerms" -> 483840,
  "swell" -> 59082082, "leviSha" -> "f28d8e18...", "groupSha" -> "4a106673...", "scriptSha" -> "cbd952ba...", "monHash" -> "af0e4642...", timings,
  memory, "checkpoints".  The log contains the lines
      PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)
      PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)
      ALL CHECKS PASSED
  and no FAIL line.  The consumer (c1-asm, later stages) binds the result by: identity True, scriptSha cbd952ba..., leviSha f28d8e18..., the log.

5. MEASURED PILOT COST (desktop, Mathematica 13.0, one kernel, 3-4 other kernels of the workflow running; logs in c1-pre/logs/)
  The true size: S_3 = w3 + R_3 has 12134 monomials and its expansion generates 59,082,082 terms before collection (the exact sum over the
  monomials of the product of the term counts of their expanded arm factors); the largest monomial generates 52,497, the mean 4,869.
  Pilot = the first 3000 monomials (11,644,351 generated terms = 19.7 % of the total) in two runs, testing checkpoint and resume ON S_3:
    part 1  limit=3000 ckpt=1000 stopAfter=2000: blocks 1-32 (2003 monomials), checkpoints after blocks 12 and 32 (95417 / 166075 terms,
            4.8 / 8.6 MB, written in 0.9 / 1.1 s), test stop: 127.6 s run time, about 1.9e-5 s per generated term, max memory 317 MB
            (logs/levi-S3-pilot-part1.log, sha256 75d9d9f5..)
    part 2  the same command without stopAfter: RESUMED at block 33 (checkpoint read and verified in 3.5 s), blocks 33-60 (997 monomials,
            5,384,861 generated terms) in 111.3 s = 2.07e-5 s per generated term (adding the block results 11.3 s, merging into the partial sum
            2.9 s, both included), partial sum 207681 terms (largest 213286), max memory 370 MB (logs/levi-S3-pilot-part2-resume.log, 3c5629a5..)
    The resumed run reproduces the uninterrupted state: its partial sums (166075 -> 154509 at block 50 -> 207681) are identical to those of
    an earlier development run of the same blocks without the stop (logs/dev-levi-r1/levi-S3-pilot-part2-resume.log).
  Validation of the script on orbits whose identity a1 proved (same frozen script; logs/levi-S*-local.log, levi-S4-*.log):
    S_4 (3855 monomials, 6,829,475 generated): part 1 stopAfter=2000 (checkpoints after blocks 8, 19; exit 6, 68.7 s wall), part 2 resumed at
            block 20: difference 0, PASS L2 (both), ALL CHECKS PASSED, 73.4 s, max memory 587 MB;
    S_4 CONTROL control=skip resume=no (block 2, monomials 276..434, deliberately skipped): the difference has 31453 terms, both L2 checks FAIL,
            SOME CHECKS FAILED, exit 1 (as required); 129.5 s, max memory 632 MB;
    S_1, S_2, S_5, S_6, S_7, S_8: PASS L2, ALL CHECKS PASSED (2.4-24.4 s each); the swell counts equal a1's (3108, 922911, 480369, 16995, 244, 62448).
  Rates over all runs: 1.69e-5 to 2.07e-5 s per generated term (expansion including adds and merges).

6. PROJECTION (stated with its assumption)
  Expansion of S_3: 59,082,082 x (1.9e-5 .. 2.1e-5) s = 1120-1240 s, ASSUMING time linear in the generated terms at the rate measured on the
  first 19.7 % of S_3 (the merge cost grows with the partial sum: the final sum has 483840 terms against <= 213286 in the pilot; allowing +25 %
  for this gives <= 1550 s); plus the orbit sum of 483840 weights and the comparison (S_4: 10.4-16.8 s and 1.9-2.8 s for 241920; so about
  25-40 s for S_3), start-up 6-10 s and about six checkpoints of 1-5 s.  TOTAL about 19-27 min of desktop-kernel time.  The Stanage per-kernel
  speed relative to the desktop was not measured for this computation (for the e8-coef units Stanage took 0.76 x the desktop time).
  Memory: pilot <= 370 MB, S_4 complete <= 632 MB; S_3 complete (two sums of about 483840 terms plus the larger partial sums) is expected at
  1-2 GB (INFERENCE from the S_4 figures, not measured).  The memory of one Expand call is about 4 KB per generated term on 13.0 (a 500-monomial
  block of S_4 with about 1.2 million generated terms took 4-5 GB in a first test): this is why the blocks are capped at maxswell = 200000.
  RECOMMENDED RESOURCES: one task, 1 cpu, --mem 8G (launcher guard 6.5 GB), --time 01:45:00, tc-launch hard limit 5400 s, soft budget=4800 s
  (so a slow node checkpoints and exits 3 before the hard limit; resubmit to continue).  That is 3.5x the upper projection.  The 4-block split
  of a1 (O1) is not needed at this size.

7. WHY NOT a1-levi.wls WITH ARGUMENTS 3, noL1, 500 (the form proposed in LR8/a1 REPORT section 6)
  a1-levi.wls (b76da8b5) forms its monomial list as MonomialList[Expand[S /. W3 -> 1/wI], {levi symbols, wI, Q}].  For i = 3 the form contains
  s_3 = W3 itself, which becomes 1/wI, not a polynomial in wI: MonomialList then returns the WHOLE of S_3 as ONE element (reproduced: the
  "[record]" line of logs/levi-S3-pilot-part1.log).  Consequences: (a) a1-levi.wls would expand all of S_3 in one Expand call (59 million
  generated terms at about 4 KB each: far beyond --mem 8G); (b) its swell count 113,721,769 for S_3 (LR8/a1 REPORT 2.1, section 6; brief section
  2) is the product of the arm counts at the MAXIMAL exponents of that one element, not the sum over the monomials (the true count is
  59,082,082), so the 34-41 min projection was computed from a wrong number.  For i != 3 no W3 occurs with a positive exponent, the list is the
  list of monomials, and a1's seven identities and swell counts are unaffected (levi-S3.wls reproduces all seven counts).  levi-S3.wls takes the
  monomials as the terms of the expanded Laurent polynomial (checked: 12134 terms, each free of Plus, summing to the form).
