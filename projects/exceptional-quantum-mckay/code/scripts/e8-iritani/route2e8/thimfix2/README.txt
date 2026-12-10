work/route2e8/thimfix2 -- FIX ROUND 2 of the Stanage bundle e8-thim-basis (10 Oct 2026, session 982b2be2; the user: "yes, go ahead with the fix")

WHY.  In the first full Stanage run (PROJECT/cluster/e8-run1) 133 of 136 thimble tasks passed.  Tasks 81, 97, 100 (label 4 at t = 1/1000: the
basis thimble and the ray thimbles m = 35, 51) failed only the per-task comparison with Part B's closed-form 1-jet, which ran where
|slope_L t| <= 1/50 and assumed the second-order term to be ~ (slope t)^2.  For label 4 (slope 9.54 along d) the second-order coefficient is
|e2/e0| ~ 6159, measured alike at 1/10000 and 1/1000, so at 1/1000 the second order is 80% of the first and the test could not pass with the
correct value.  PROJECT/work/route2e8/run1-checks/diag-label4.wls showed the values are right (T[4](1/1000) equals the expansion fitted from
the eight small-t label-4 thimbles to 1.25e-9).

WHAT CHANGED (the fix approved by the user; fix2.diff = diff -ru of the shipped bundle against the fixed one, 5 files):
  e8thim-drv.wl            jetApplies = the old rule AND |t| <= 1/10000 (the per-task comparison only on the Richardson set); new
                           jetNotApplicableReason (the NOT APPLICABLE line names C4 only for the labels C4 tests).
  e8thim-basis.wls, e8thim-ray.wls   header text and the NOT APPLICABLE line.
  e8thim-collect-basis.wls new check C4: for the labels with |slope t1| <= 1/5 at t1 = 1/1000 (2', 3, 3', 4, 4', 5, 6) the basis thimble
                           T(t1) equals the expansion fitted from the label's four smallest +-t pairs (degree 3 in t^2 for the even and odd
                           parts, as C3) to 1e-6 relative; controls: the closed-form 1-jet and the expansion cut after t^2 miss by > 1e-6;
                           labels 1, 2 printed for information; "c4" in the data file.
  README.txt               the fix-round-2 note, the Stanage commands, C4.
  e8thimble.wl (library v4) is byte-identical, so the panel checkpoints of the run stay valid.  The rule changes for tasks 81, 97, 100 only.

FILES.  e8-thim-basis.tar.gz (the full fixed bundle, also PROJECT/scripts/), e8-thim-basis-fix2.tar.gz (the 5 changed files, to unpack on
Stanage over the existing bundle directory; also PROJECT/scripts/), their .sha256; fix2.diff; review-r1-REPORT.txt + review-r1-logs/ (the
adversarial review: READY, 0 blocking, 0 major, 5 minor; minors 1-4 (wording, the unpack command) fixed afterwards, minor 5 = packaging, below);
logs/ (the builder's tests); tools/ (the edit scripts, the perturbation helper perturb.wls, the unit test body unit-reason.body).

TESTS (desktop, Mathematica 13.0, one kernel at a time through scripts/run-wl-tc.sh, on copies of the bundle with the copied-back run-1 data):
  logs/t0-orig-task81.log    the ORIGINAL driver resumed from the run-1 checkpoint of task 81 reproduces the Stanage FAIL (17 s, same T)
  logs/t1-fix-task*.log      the fixed drivers (before the minor wording edits) pass 81, 97, 100 from the checkpoints (about 18 s each)
  logs/t2-collect.log        the fixed collection on the complete data: ALL CHECKS PASSED (C1 136 done; C2 51 rays, 1.8e-59; C3; C4 max 8.1e-8)
  logs/t3-*.log              negative test: T[4](1/1000) x (1 + 1e-5) fails C4 (1.0e-5) and C2
  logs/t4-unit-reason.log    the final drv: over all 136 tasks the rule changes for 81, 97, 100 only (True -> False), the new rule is the old one
                             restricted to |t| <= 1/10000, every reason is a string, C4 is named exactly where it tests
  logs/t4-task*.log, t4-collect.log   the FINAL bundle on the run-1 state including the .failed.m files: 81, 97, 100 resume, pass, remove the
                             stale .failed.m and the checkpoint; the collection ALL CHECKS PASSED (9 checks, 4 controls)
  review-r1-logs/            the reviewer's own runs (jetApplies on all tasks with a mutated-rule control; the Stanage path with stand-in
                             sbatch/squeue: submit.sh todo selects exactly 81, 97, 100 and chains the collection; perturbations of label 3 by
                             2e-6 fail only C4, by 1e-7 pass; deleting a value fails C1 and C4; the threshold 1e-8 fails on the real data)

STILL TO DO (review minor 5): the e8-thim-trk skeleton (work/route2e8/d0/bundles) ships the ORIGINAL e8thim-drv.wl (harmless: e8thim-trk.wls
never calls jetApplies), and the day-0 development sources in work/route2e8/d0/d0-records.tar.gz are pre-fix: build e8-thim-trk from this
bundle's driver files.  work/route2e8/d0/bundles keeps the day-0 tarball as shipped (the record).
