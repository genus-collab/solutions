work/route2e8/d0 -- E8 IRITANI FORM, PART A, DAY 0: THE FIRST STANAGE BUNDLES, THE E8 THIMBLE INTEGRATOR, EXACT K1 (9-10 Oct 2026,
desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b)

Workflow e8-day0 (9 Oct, stopped at about 19:48 by the usage limit, partial files only), relaunched as e8-day0-cont (run
wf_592d5f3f-a1a, 22 agents, 0 errors, 6 h 39 min, ended 10 Oct about 05:45): five roles, each built, reviewed adversarially by a separate
agent that re-ran the tests itself, fixed, and reviewed again until 0 BLOCKING and 0 MAJOR (at most two fix rounds).
  role    reviews (B/M/m per round)                  final       delivered
  coef    r1 0/1/9, r2 0/0/6                         READY       e8-coef.tar.gz
  sheet   r1 0/1/7, r2 0/0/4                         READY       e8-sheet.tar.gz (submit only after the user confirms r_c, below)
  track   r1 0/2/13, r2 1/1/5, r3 0/0/3              READY       e8-track.tar.gz
  k1x     r1 0/3/7, r2 0/0/5                         READY       e8-k1x.tar.gz, LEMMA-A-E8.txt (the full chain also ran locally)
  thim    r1 0/3/9, r2 0/0/5                         READY       e8-thim-basis.tar.gz; e8-thim-trk.tar.gz is a SKELETON (needs the class
                                                                 files of row S1.8 and the t-list from e8-track's events scan)
Every final tarball has the sha256 that its last reviewer verified (bundles/; SHA256SUMS.txt).  The remaining MINOR findings are listed at
the end of each final review report (reports/review-<role>-r<N>-REPORT.txt).  Nothing was written under the project folder by any agent
(checked: no project file changed during the run); the E8 root inputs were read in place, never copied.

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt
  BRIEF-D0.txt        the common brief of day 0 (decisions D1-D9 of 9 Oct, bundle anatomy, the roles, the rules)
  LEMMA-A-E8.txt      the hand lemma for E8 (the C*-fixed locus of Z: the curve C = E3 and SEVEN isolated points) with its corollary
  reports/            every REPORT.txt: <role>, review-<role>-r<N>, fix-<role>-r<N> (the build, each review, each fix round)
  bundles/            the six delivered tarballs (the five ready ones are also in PROJECT/scripts/ with .sha256 files)
  d0-records.tar.gz   the whole scratchpad folder e8d0/ (8825 files: scripts, data, logs, test trees, dev folders, the .r1/.r2 copies of
                      every file changed in a fix round), less the 96 files of OMITTED.txt.  Unpack: tar -xzf d0-records.tar.gz -C <dir>
  OMITTED.txt         files of 100 KB or more left out of d0-records.tar.gz because a byte-identical copy (sha256) is in the project
                      (PROJECT/scripts/data/e8/e8lg-asv0.m, curveE8-op.m: 48 copies inside unpacked test bundles) or in the tarball itself.

ERRATA TO THE STAGE 0 AND DAY 0 TEXTS (found by the k1x review, MINOR-1 of round 1; not edited in the archived files)
  BRIEF-D0.txt line 150, work/route2e8/s0/plan/PARALLEL-PLAN.txt line 163 (row S2.22) and work/route2e8/s0/bk/REPORT.txt lines 45 and 220 say
  "eight isolated points".  Correct: SEVEN isolated C*-fixed points besides the curve C (chi(Z) = 9 = chi(C) + 7, e8lg-fix.m); the 8 counts
  the pattern tasks (seven points + C).

DECISIONS FOR THE USER (open at archiving)
  r_c     the clean rays 17, 49 of the sheet lemma: the closed upper half-disc |u| <= 1/25 contains points where Lambda_30 is a double root of
          P(mu, .; y0) (u = i pi/90 on both, u = i pi/150 on ray 49; proved exactly), so the bundle uses the detour radius r_c = 1/75 there as
          a proof device (Part B's numerics are unchanged).  Alternatives with box counts in the e8-sheet README.  Submit after confirmation.
  primes  D6 (20 + 2) was sized on the Stage 0 bound 2^574.8; the exact bound is 2^314.72, so 11 primes suffice and 12 (tasks 0-47, about
          47 kernel-h) are rigorous; 'submit.sh all' runs D6's 22 primes (85 kernel-h).
  thim    review MINOR 9: the reading of "both detour sides" in row S1.10 and the extra -1/10000 ray tasks.
  k1x     run on Stanage (13.2.1) or adopt the local runs (13.0; the full chain ran three times with byte-identical results).
  track   the state-file format (40-digit samples, Put, 23.5 MB, ~34 s per save).

DECIDED BY THE USER (10 Oct 2026, "I'm happy with all your recommendations"): r_c = 1/75 as shipped; 12 primes for e8-coef (bash submit.sh
ids 0-47, also for every resubmission: 'all' and 'todo' select all 22 primes; tasks 48-87 are spares, used only if a prime fails); the
thimble reading of "both detour sides" accepted, the -1/10000 ray tasks kept; e8-k1x run on Stanage as well (13.2.1 beside the local 13.0
result); the track state format kept.
