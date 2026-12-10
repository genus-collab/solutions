THE DEPENDENT ASSEMBLY JOB OF BUNDLE e8-lr-c1 (for the bundle agent c1-bundle; written by c1-asm, lr8c1, 15 Oct 2026).  NOT SUBMITTED.

WHAT IT DOES.  It runs the exact assembly of stage C1 for E8, c1-asm/asm8-a.wls (the same script as the local run of record), after the
Stanage task levi-S3 (c1-pre/stanage/levi-S3, the S_3 Levi identity) has finished, and binds that task's result.  With the result bound,
the C1 statement is UNCONDITIONAL (given the cited inputs I1-I4); without it, it stays CONDITIONAL on H1(i = 3).  No corner is pending:
all nine corner files are CERTIFIED-LOCAL and frozen.

WHAT TO SHIP (from LR8C1/c1-asm, byte copies; check with final/SHA256-final.txt):
  asm8-a.wls                    the script (sha256 in c1-asm/SHA256SUMS.txt; the local run of record logs/asm8-a.log prints it)
  final/                        67 files, 1.6 MB: data/ (the nine pinned corner files), inputs/ (corner table, group data, c1-pre's
                                e8-steps156.m), scripts/ (the agents' frozen scripts), logs/ (logs of record and the reviewers'
                                regeneration logs), controls/ (inputs of the controls), SHA256-final.txt
  The script must sit next to final/ (it reads ROOT/final/, ROOT = its own folder unless root=DIR is given).

THE COMMAND (one task, 1 cpu, after the levi-S3 job succeeded: sbatch --dependency=afterok:<levi-S3 job id>):
  wolframscript -file tc-launch.wls 540 asm8-a.wls mode=bundle out=$SLURM_SUBMIT_DIR/<asm>/out \
      leviS3=$SLURM_SUBMIT_DIR/<levi-S3 task>/out/levi-S3-result.m leviS3log=<the log of the levi-S3 run that wrote that file>
  (through run-guarded.sh and with the MODULE_LOAD / WOLFRAMSCRIPT handling of CLAUDE.md rule 13; arguments are key=value and none starts
  with "-").  If levi-S3 needed several runs (exit 3 = budget, resumed), leviS3log is the LAST run's log: it contains the lines
  "difference: 0", "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY ...", "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)",
  "wrote .../levi-S3-result.m" and "ALL CHECKS PASSED".
  mode=bundle skips only the provenance comparisons with the agents' folders and the project originals (made in the local run of record);
  every pin, every log-of-record check, every exact Step-5 inequality and all controls run unchanged.

EXPECTED OUTPUT.  The log ends ALL CHECKS PASSED with 271 checks (269 + the two S_3 binding checks) and 29 of 29 controls, the line
  "C1 STATEMENT STATUS: UNCONDITIONAL, given the cited inputs I1-I4 ..." and two files in out/: e8-enclosures-t5.m and
  e8-enclosures-compact-t5.m.  Compared with the local files of record (c1-asm/data) they differ ONLY in the fields statementStatus,
  S3 (now BOUND, with the sha256 of the result and the log), assemblyMode, the notes and statement texts that quote the status, and
  (exact file) the S_3 hypothesis line; every number is the same.  Exit codes: 0 = ALL CHECKS PASSED; 1 = SOME CHECKS FAILED (report; a
  failed S_3 binding leaves C1 CONDITIONAL); 124 / 125 = tc-launch time / memory limit.

MEASURED COST (desktop, Mathematica 13.0, one kernel): 3.0-3.4 s run time, 115.5 MB (logs/asm8-a.log, logs/asm8-a-bundle-sim.log).
  Recommended: --time 00:15:00, --mem 2G (the launcher's guard below that), hard limit 540 s.  Nothing to split.

TESTS MADE HERE (logs in c1-asm/logs):
  asm8-a-bundle-sim.log   mode=bundle from a relocated copy (dev/bundle-sim/c1-asm): 269 checks, 29/29 controls, ALL CHECKS PASSED; the
                          output files differ from the local ones only in the assemblyMode field.
  asm8-a-negS3-test.log   leviS3 = the S_4 result and log of the same task script: the two binding checks FAIL, SOME CHECKS FAILED, exit 1,
                          the status stays CONDITIONAL (as required).
  asm8-a-synthS3-test.log leviS3 = a SYNTHETIC record and log (dev/s3-synthetic, labelled; nowrite): the binding path passes and the status
                          becomes UNCONDITIONAL.  A test of the script only; it proves nothing.
