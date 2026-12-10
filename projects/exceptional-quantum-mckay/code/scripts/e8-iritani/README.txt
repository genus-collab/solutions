scripts/e8-iritani -- the computations behind the Iritani form of the CRC for E8 (G = 2I): U_K = M_K and symplecticity for [C^2/2I]
=====================================================================================================================================
(THEOREM E8-MAIN, Section 18 of main_E_backup.tex; packaged 20 Oct 2026 by tools/pack-e8i.pl, adapted from the E7 package scripts/e7-iritani
of 8 Oct 2026; revised by pkg-fix after the static review and the user's decisions R1-R3, and after the regenerations (rounds 3-5).
REGENERATED: the full regeneration ran in the run tree <user home>/tc-e8r2 on 21 Oct 2026 (297 of 297 entries as expected, 0 stale
reads; THE REGENERATION RECORD below) and was compared with the originals (no difference beyond the documented expected differences).
The V list (tools/pkg-list.txt V rows, e8pk/pkg-fix/V-LIST.txt: 30 rows) and the final/ folders were decided by the user on 21 Oct 2026:
D-V1, D-V2 (superseded in round 4), D-O4, ROUND 4, under DECISIONS.)

WHAT IS HERE
  The Mathematica scripts of the whole E8 Iritani chain -- the final certified scripts, the numerical sanity scripts and the reviewers'
  independent checks: 297 run-list entries (293 Wolfram, 3 bash, 1 tool) of 205 packaged scripts (3 of them bash; s212-compare.wls is run
  by its bash driver and has no run-list line of its own) and 69 libraries -- with their inputs,
  their original outputs and the logs of their original final runs, packaged so that they run from this folder.  The lists come from the
  inventory of the chain (e8pk/inv/INVENTORY.tsv, 20 Oct 2026) through tools/mk-lists.pl and the user's decisions Q1-Q15 and D5 (DECISIONS
  below).  Every file, its origin, both sha256 and the changes are in PACKAGE.txt; MANIFEST.sha256 lists every file of the folder except
  itself (check: cd scripts/e8-iritani && sha256sum -c --quiet MANIFEST.sha256).  The layout mirrors <project>/work: e8-iritani/<rel> is the
  packaged copy of work/<rel> (and the records), e8-iritani/data/<rel> the verbatim files.  Bulky or shared material is CITED IN PLACE, not
  copied: cited/ holds sha256 lists with paths relative to the project folder; check them with
      cd <project> && for f in scripts/e8-iritani/cited/*.sha256; do sha256sum -c --quiet "$f" && echo "OK $f"; done

  eki/                      Part B and Part K for E8 (argument 8): e8lg-rays.wls (arguments 1 (-10/7+I/7) and the mode: closed = the closed
                            forms and data/e8lg-rays.m; 1..9 = the nine chosen rays numerically, data/e8lg-rays-num<i>.m), eklg-frame.wls,
                            eklg-mkformula.wls, eklg-k2.wls.  e8lg-rays.wls carries the D5 pin (tools/pairs/rays-pin-e8.txt)
  route2e8/s0/              stage 0, only the producers of data read later (Q1): op/e8op-line, e8op-labels (e8op-labels.m, read by O2 and
                            s114); lr/lr-levi-orbits, lr-levi-reduce (e8-levi-*.m, read by lr8c1/lr8d4), lr-nodes (e8-corners-skeleton.m);
                            bk/e8ties.wls (the D5 evidence: the exact ties, the admissible orderings).  The feasibility benches (bk e8sheet-
                            bench, e8k1-patterns; coef e8-size, e8-bound-sketch, e8-modpoint, e8-taskproto; trk m1-m6; op e8op-unique; lr
                            lr-a4) are records (script and log of record)
  route2e8/o2/              R_E8 and lem:E8Inorm: s212 (the driver s212-run.sh = phase 1 in a copy of the certified run + the comparator
                            s212-compare.wls), s213, orb, s214 (e8-s214, e8-s214b), s215, notes/chk (e8-notes-k; it runs as
                            route2e8/notes/e8-notes-k.wls, its place in the tree of its run of record)
  route2e8/s114/            e8-s114.wls with its tree's libraries route2e8/thim/e8thimble.wl, route2e8/coef/e8weights.wl, e8thim-input.m
                            (members of s114/s114-tree.tar.gz, shipped unpacked: decision Q6, see below)
  route2e8/o4/              o4-h1check.wls: o4-stanage (on the run-time unpack of the class tarball) and t2-full (on test-inputs/, Q9)
  route2e8/run1-checks/     cmp-coef.wls; rd2/e8-coef/: the CRT check e8coef-crt.wls FULL in an unpack of scripts/e8-coef-v1.tar.gz (its
                            original unpack SCRATCH:rd2/e8-coef), the 12 coordinate files read in place from cluster/e8-run1/e8-coef
  route2e8/lr8/ ... lr8m6/  workflows 1-6 (WF1 lr8, WF2 lr8c1, WF3 lr8c23, WF4 lr8d4, WF5 lr8d5, WF6 lr8m6) with the reviewers' checks; each
                            workflow's README.txt and the agents' REPORT.txt / SHA256SUMS.txt are kept as records next to the scripts
  bundles/e8-k1x/           the exact K1X chain of the bundle scripts/e8-k1x.tar.gz (Q4): e8k1x-build, e8k1x-pattern 1..8, e8k1x-analyse,
                            e8k1x-lib.wl and the bundle's data, run locally; its result is compared with the D-12 pin 00f05639 of
                            cluster/e8-pilots/e8-k1x (cited in place)
  project/cluster/e8-lr-c1/ the bundle e8-lr-c1's levi-S3.wls (run for levi-S4, Q4) and check-c1.wls (the check job on the copy-back, Q4);
                            their verbatim copy-back is data/project/cluster/e8-lr-c1 (Q2)
  data/                     verbatim, at their work/ paths: the inputs the scripts read, the ORIGINAL output of every run (the comparison
                            references of tools/compare-e8i.pl, and the inputs of a run made on its own), and a verbatim copy of every packaged
                            script and library (read when a script hashes it or reads it as text);
                            data/project/cluster/e8-track-final  THE CERTIFIED TRACKER RUN (VERDICT CERTIFIED (0, 6], its pinned code and
                                CODE-SHA256SUMS.txt; 195 files, decision Q2), data/project/cluster/e8-lr-c1 (the Levi identity S_3, Q2),
                                data/project/cluster/e8-thim-classes-back.tar.gz (the 17 class files, unpacked at run time, Q3);
                            data/route2e8/o2/inputs/  the two O2 inputs that are not in the O2 tree (O2 README section 6): e8op-slopes-d.m
                                (member of scripts/e8-track.tar.gz) and screen.pl (member of work/route2e8/s211/s211-records.tar.gz)
  logs-original/            the log of the original final run of every run-list entry (tools/origlogs.txt), at its work/ path (project/... for
                            the Stanage logs of the Q4 entries; the ten k1x logs of cluster/e8-pilots/e8-k1x/logs, cited in place by Q2,
                            are the ONE exception to "cited material is not copied": they are the logs of record of run-list entries)
  cited/                    CITED IN PLACE, NOT COPIED (one sha256sum list per cited project file or folder, paths relative to the project):
                              the Stanage copy-backs cluster/e8-run1 (182 MB: e8-coef, e8-sheet with the D-12 sheet result e8-sheet.m 666a6ef0,
                                e8-track, e8-thim-basis), cluster/e8-pilots (with e8-k1x and the D-12 M_K e8k1x-result.m 00f05639),
                                cluster/e8-thim-fix2, cluster/e8-thim-trk, -v2, -v3 (Q5; v1 has 20 of 92 logs not passing: it is cited
                                because the text names all three copy-backs), the copy-back tarballs cluster/*-back*.tar.gz and
                                cluster/e8-track-final-out.tar.gz, the bundles scripts/e8-*.tar.gz, the records tarballs of work/route2e8
                                (d0, d1, d2, ruleT, s210, s211, s114 x2, o2 x3);
                              root-input: the E8 inputs of the project root read IN PLACE, never copied: DictFileRed.bin, SolFileE8Red.bin,
                                roots/Weights248.dat, Weights3875.dat, Weights147250.dat (roots/Delta.bin is read by no script);
                              cross-tree: the E6/E7 files that E8 entries read in place (work/eki/data/e7lg-fix.m, e7lg-rays.m, e6lg-*.m,
                                work/e6i/data/*, work/route2e7/lr7/a2/REPORT.txt, work/route2/vtrack/survey/dev/vt-events.wl) (F10);
                              fallback-<folder>.sha256: every file of work/route2e8/{lr8, lr8c1, lr8c23, lr8d4, lr8d5, lr8m6, s0, o2, s114,
                                o4, run1-checks} and work/eki: a file of these folders that the package does not ship is read from
                                <project>/work in place (the header prints "[pkg] read in place <- ..."); the lists bind those bytes.
  tools/                    pack-e8i.pl (the packer), unpack-e8i.pl (its exact inverse: rebuilds every original), mk-lists.pl (the lists from
                            the inventory and the decisions), pkg-list.txt, pkg-header-e8i.wl (the package header), pairs/, locblock-*.txt
                            (the removed location blocks, FOUR variants: 26f753b1 x2, 51a9dedd x7, b8169082 x4, d23abb96 x5), maps-e8i.tsv
                            (the header's path tables), mtimes-e8i.tsv (the original modification times), origlogs.txt, runs-e8i.txt (the
                            run list), deps-e8i.tsv (dependencies, layers, expected outcomes, logged run times, where each ran, class),
                            outputs-e8i.tsv (the files each run writes and their originals), run-par-e8i.pl (the parallel scheduler),
                            compare-e8i.pl (the comparison with the originals), expected-diffs-e8i.txt (the differences a regeneration is
                            expected to show, file by file), orig-hashes-e8i.tsv (the sha256 of the O2
                            driver's run-of-record working copies, from a cited tarball, for the hash rule), pdata-e8i.sha256 (the shared-data read
                            targets and their sha256, for the pre-flight), unpack-classes-e8i.sh + classes-e8i.sha256 (the tool entry e8i-unpack-classes,
                            Q3), README-e8i.txt (this file).
  The shared data are read from scripts/data (e6/, e7/, e8/: every folder that holds a file the code names, whole; tools/pdata-e8i.sha256),
  not copied into e8-iritani (the bundles' own copies of them are byte-identical and are read there
  too: name aliases of maps-e8i.tsv).  Not aliased (review MINOR-6, documented): 14 byte copies of scripts/data/e8 files (e8-group-data.m,
  e8-orbits.m; about 0.3 MB) inside frozen folders that their scripts hash as a whole (lr8c1 c1-asm/final/inputs, c1-asm/dev/bundle-sim,
  post-s3/bind/asm/final/inputs, v-bind controls K1/K2 and inputs, c1-pre/stanage, v-final/bundle, lr8/a1/ref/e8track) stay shipped where
  they are, as the run of record read them.

HOW THE SCRIPTS FIND THEIR FILES
  Each script starts with the package header (tools/pkg-header-e8i.wl; the rest is the original script with the rewrites of PACKAGE.txt).
  From the script's own path it finds scripts/e8-iritani (pkgIRoot), scripts/data (pkgData), e8-iritani/data (pkgSP), scripts/out/e8-iritani
  (pkgOut) and the project folder that is read in place (pkgProjIn: the environment variable PKG_PROJECT, else the folder above scripts/).
  The project folder and the session scratchpad of the original runs become two virtual folders, pkgVProj = e8-iritani/@project and
  pkgVSP = e8-iritani/@scratchpad, which are never created; Global`TCProj = pkgVProj and Global`TCWork = pkgVProj/work replace the location
  block of the archived sources (for the CRT check, which ran inside an unpacked bundle: TCProj = pkgVProj/work/route2e8/run1-checks/rd2/
  e8-coef).  THE SCRIPT SEES ITSELF AT ITS ORIGINAL PLACE: First[$ScriptCommandLine] is rebound to its virtual path pkgVProj/work/<rel>, so
  that the paths it derives from its own location, the relative paths it records (e.g. O2's "work/route2e8/o2/orb/e8-orb.wls") and the
  sha256 it takes of itself (read from its verbatim copy) are those of the original run; arguments that named machine paths are written
  @project/..., @scratchpad/..., @classes/... in the run list and expanded by the header.  Every file operation goes through a wrapper
  (pkgGet, pkgImport, pkgPut, pkgPutAppend, pkgExport, pkgDumpSave, pkgCreateDirectory, pkgOpenWrite, pkgOpenAppend, pkgDeleteFile,
  pkgRenameFile, pkgCopyFile, pkgDeleteDirectory, pkgFileHash, pkgFileExistsQ, pkgDirectoryQ, pkgFileByteCount, pkgFileNames, pkgReadString,
  pkgReadList, pkgOpenRead, pkgBinaryReadList, pkgReadByteArray, pkgFileDate, pkgParentDirectory) which maps the path to <rel> = its path relative to work/
  (the scratchpad folders by the map M of maps-e8i.tsv: lr8 ... lr8m6 = route2e8/lr8 ... lr8m6, e8s0 = route2e8/s0, o2/dev/work = the work/
  root, o2 = route2e8/o2, s114/dev/work = the work/ root, e8o4 = route2e8/o4, e8o4/tfull = route2e8/o4/test-inputs, run1/diag =
  route2e8/run1-checks, rd2 and run1 = route2e8/run1-checks/rd2, run1, s114/classes-back = unpack/e8-thim-classes; project files outside
  work/ are project/<path>), applies the name aliases A (the O2 layout: X/inputs = route2e8/o2/inputs, X/b-s212 = route2e8/o2/b-s212; the
  classes-back folders = unpack/e8-thim-classes; the bundles' scripts/data = pkgData), and then:
    WRITE   -> scripts/out/e8-iritani/<rel> (printed once as "[pkg] write -> ..."); no shipped file and no project file is ever written.
            THE WRITE NET (review MINOR-4): any other path is written only below out/e8-iritani or below the temporary folder OUTSIDE the
            scripts tree (Mathematica's own temporary files; a tree that itself lies under %TEMP%, e.g. a staging copy, gets no exemption for
            its logs-original/, tools/ or scripts/logs); else the write is REFUSED and redirected below out/e8-iritani/outside (an absolute
            path) or out/e8-iritani/relative (a relative path, which would have landed in the current folder), and a deletion or rename there
            is refused (nothing is changed); each printed as "[pkg] ... REFUSED ...".
    DELETE, RENAME, COPY: copy-on-write: a shipped or project file is never deleted or renamed, the run only stops seeing it (the O2
            scripts' F0 deletions of their outputs of record, the tmp -> output renames); files in out/ are changed themselves.
    READ    the first that applies: a file this run deleted -> absent; a file this run wrote -> out/; the shipped original if <rel> is in
            pkgVerbatim (the V rows, tools/pkg-list.txt: outputs that store clock dates, run times, memory, machine paths, line ends or the
            sha256 of regenerated files and are pinned downstream, K.m and its three records, the copied cluster records; decision R2 as decided
            on 21 Oct 2026 and the 11 rows of round 4, e8pk/pkg-fix/V-LIST.txt: 30 rows -- 19 + 11; and the two per-script rows of vbind and
            d8asm-a, the verbatim= of their S rows), or the script is flagged allverb (the two reruns of the Stanage check job check-c1.wls
            read the copy-back as recorded), or the script is flagged verblogs and <rel> is the final log of a run-list entry or another
            .log, .txt or .sha256 file (README, REPORT, SHA256SUMS, copies) that is NOT a declared output of an entry (tools/outputs-e8i.tsv;
            decisions R1 and R1' of 20 Oct 2026, E7's rule D4).  verblogs flags (26 scripts): the audits of Q10 / F2 (ident-a, m6 asm-a,
            asm-b, d8asm-a, bind-s3, vbind, the two asm8-a, c3-asm asm8, v-rev3 vr8-b and vr8-c, cmp-asm) and every reader that pins a final
            log of another entry by sha256 or compares the sha256 printed in one with a file (m6B-num, k8-main, k8-det, k8-iso, k8-data,
            steps156-a, kr2e8-main, d12-c, w8r-a, w8r-b, w8r-c, w8r-d, w8r-e; found by e8pk/pkg-fix/audit/fixscan.pl, section A), and c3-two
            st8-b (decision D-V1: it records the sha256 of the st8-a logs in stab-two.m, so it reads the original logs);
            then the REGENERATED final log if <rel> is the final log of a run-list entry and it exists (scripts/logs/<tag>.log, or for an
            origlogs line with out:<rel> the log of record that the script wrote in out/e8-iritani: the s212 driver's comparator log, the two
            verdict-recheck files; never the log of the run itself, environment variable PKG_TAG); a file an earlier run wrote in
            out/e8-iritani/<rel>; the shipped copy data/<rel> (a log: logs-original/<rel>) -- for a declared output or a final log of an entry
            printed as "[pkg] read shipped original <- <rel>" (review MAJOR-2: in a regeneration such a line means that the consumer computed
            from an original although the regenerated file should exist; compare-e8i.pl counts it when the producer was regenerated); a read
            alias R (a byte copy that the archive omitted -- the reviewers' copies v-ver/copies, v-rev4/copies, v-rev5/rerun, v-rev6/copies,
            OMITTED.txt section A -- read from its archived original, same sha256; and the CRT check's coordinate files -> cluster/e8-run1);
            an in-place read I (the root inputs, the cited cluster copy-backs and bundles, the E6/E7 files) or the in-place fallback W (any
            other file of the E8 work/ folders) -> <project>/... (printed once as "[pkg] read in place <- ...").  Nothing found:
            "[pkg] MISSING <rel>" (or, for a declared output of this run, "[pkg] absent output of this run (not yet written) <- <rel>").
    LOAD    (Get of a .wl/.wls) the packaged copy e8-iritani/<rel> if there is one, else as READ ("[pkg] load (not rewritten) <- ...").
    pkgFileDate of a shipped or in-place file returns the original modification time (tools/mtimes-e8i.tsv: the session scratchpad's copies
            keep the original times), so that the date evidence of d8asm-a (A0, A1) and vbind (A2) is checked against the original files;
            the copies' own dates are not used (they differ from the table for 1118 of the 1767 tabled files -- the work/ archive copies'
            dates -- harmless, tested by stage C with every file of e8-iritani/ touched to the present).  The one real date that a check reads
            is that of scripts/data/e8/e8-group-data.m (d8asm-a A0, through pkgData): scripts/data must keep its dates (run-par's pre-flight
            refuses a tree whose shared data do not).
  A Get of a .wl/.wls loads the packaged copy; a script or library that is hashed or read as text is read from its verbatim copy in data/,
  so the hash checks of the original scripts check the original texts (the code that runs is that text with the rewrites of PACKAGE.txt,
  which tools/unpack-e8i.pl undoes exactly).  A run made on its own reads the shipped originals of its inputs (and prints "[pkg] read
  shipped original" for each declared output or final log it reads); in a regeneration in dependency order (tools/run-par-e8i.pl) each run
  reads the outputs of the runs before it and their regenerated logs, except the V rows (shipped originals) and, for the 26 verblogs
  scripts, the final logs and the other .log/.txt/.sha256 records (original logs).  A static check before the regeneration (e8pk/pkg-fix/
  audit/fixscan.pl, section D) had found no pinned output that stores a clock date, a run time, a machine path or the sha256 of a
  regenerated log; the second regeneration REFUTED it (round 4): 11 pinned outputs varied (run times, memory, line ends, dates) and
  became V rows, one stored path became a pair (p3-stored-path), and two audits that read file dates got per-script rows.  After round 4
  the regeneration in tc-e8r2 shows no pin failing.

HOW TO RUN
  One run, locally, from scripts/ (one kernel; PKG_PROJECT only if scripts/ is not inside the project folder):
      PKG_PROJECT="G:/My Drive/Projects/TypeECRC" bash run-wl-tc.sh 900 e8-iritani/eki/eklg-frame.wls 8
  The whole regeneration (at most N kernels at once, each entry after the entries it depends on; logs in scripts/logs/<tag>.log and rows in
  scripts/logs/SUMMARY.tsv in the format of run-all.sh; the bash entries with bash; PKG_PROJECT set for every run):
      perl e8-iritani/tools/run-par-e8i.pl <scripts folder> 5 [--project=<project folder>] [--skip-long]
      perl e8-iritani/tools/compare-e8i.pl <scripts folder> --report=<file> [--orig=<project folder>]
  run-par-e8i.pl is restartable and invalidates the dependants of an entry that runs again (as run-par-e7i.pl, see its header); the long
  entries (class long: the nine numerical ray runs e8i-eki-e8lg-rays4-1..9 and e8i-eki-e8lg-k2, the laptop runs of Q13, limit 7200 s) are
  started first (longest remaining path first); --skip-long leaves them and their dependants out.  The locked runner run-wl-tc.sh breaks
  locks older than 7200 s: start no other runner call while a long run holds it; run-par-e8i.pl uses the lock-free run-wl-par.sh.
  Before the first run run-par-e8i.pl re-hashes the project files that the package reads in place (PRE-FLIGHT, review MINOR-7: the
  in-place fallback lists cited/fallback-*.sha256 and the cross-tree lists, about 350 MB, by default; --preflight=all every cited list,
  incl. SolFileE8Red.bin; --preflight=none skips it, printed) and refuses to start on a missing or changed file.  Then, always, it checks
  the shared data: every file of tools/pdata-e8i.sha256 must be in scripts/data of the tree and of the project with the listed sha256
  (round 3: the first regeneration's tree had no scripts/data/e7), and with the project's modification times (round 4: d8asm-a reads
  the date of scripts/data/e8/e8-group-data.m; copy trees with cp -rp).  Every run gets the environment variable PKG_TAG (its tag).
  LIMITS (the user's decision R3 of 20 Oct 2026, E7's rule): limit = max(600, 2 x the logged time) rounded up to a multiple of 60 s; the ten
  Q13 long runs 7200 s; rays3-closed 600 s (logged 22.6 s; the laptop's 7200 was its original limit).  levi-S4 runs with its original
  argument budget=5705 (the script's own wall-clock budget) under the limit 600 s: it was logged at 176.6 s, so the budget is not reached.
  The bash entries e8i-o2-s212-run (the s212 driver: six kernels one after the other, about 2.5 min), e8i-lr8c23-verdict-recheck,
  e8i-lr8c23-verdict-recheck-ctl and e8i-unpack-classes run only under run-par-e8i.pl (run-all.sh runs only Wolfram scripts).
  AFTER THE INSTALL the installed out/e8-iritani and logs are the RECORD OF THE RUN IN tc-e8r2 (stage C, MAJOR-2): 37 regenerated outputs
  store tc-e8r2 paths (26 of them not V rows: the m6-jet chain, rep-paths.m, kr8-h1-result.m, check-rerun/check-c1.m, the s212 logs,
  vtrack-start-output.txt).  A single rerun in place of an entry that compares stored paths with its own folder FAILS: e8i-lr8m6-jet-asm-1
  ("all nine read the current data/jop.m, data/curve-pts.m, data/upts.m"), because jet-r<m>.m store the run tree's virtual paths and the
  pair m6-stored-paths-jet maps only the original machine paths.  Rerun the whole m6 jet chain (jop-2, curve-pts-3, upts-4, num0-4,
  jet-a-3, jet-b-3, jet-c-2, jet-asm-1) instead, or regenerate in a fresh tree; bind-s3, rep-b, upts-4, curve-pts-3 and k8-data rerun in
  place and pass (stage C).
  compare-e8i.pl IN PLACE after the install (from scripts/, read only: perl e8-iritani/tools/compare-e8i.pl "$PWD" --report=<file outside
  the project>) reports the 47 path-only items of a relocated record (LOG 10, OUT 37: the tc-e8r2 paths of the record are not the tree's
  own) beside the result of the run tree; the exact comparison (0 counted) is the one on tc-e8r2 (or any tree with the logs and outputs made
  in it).  --lists=<dir> takes the package lists from another folder (a newer stage's tools/) for a tree made with the same scripts.

WHAT THE RUNS SHOULD PRINT (the original runs; logs-original/; tools/deps-e8i.tsv gives the expected outcome of each entry)
  Every run ends with ALL CHECKS PASSED, except (reported as they are; the scheduler counts them as succeeded when they end as expected):
    e8i-lr8c1-a3-b-t4.5-info, e8i-lr8c1-c1qi-b-t3-info, e8i-lr8c1-c1qi-b-t4-info: SOME CHECKS FAILED by design below t0 = 5 (decision Q12;
                      run-par-e8i.pl counts them as succeeded only if verdict, FAIL count AND the FAIL lines themselves are the original
                      log's (review MINOR-8); compare-e8i.pl compares all their check lines)
    e8i-lr8c23-verdict-recheck      (bash) exit 0 and the line "VERDICT: CERTIFIED (0, 6] -- ..."; its log of record is the file it writes,
                      out/e8-iritani/route2e8/lr8c23/c2-link/logs/verdict-recheck.txt (read by c3-asm asm8, compared)
    e8i-lr8c23-verdict-recheck-ctl  (bash) exit 1 and the line "VERDICT: NOT CERTIFIED -- ..." (the control: a wrong ANCHOR, decision Q7)
    e8i-o2-s212-run                 (bash) exit 0 and the line "s212-run.sh + s212-compare.wls: ALL CHECKS PASSED"; the comparator's log of
                      record, out/e8-iritani/route2e8/o2/s212/logs/s212-compare.log, is compared with the original's check lines
  EXPECTED DIFFERENCES (review MAJOR-5): compare-e8i.pl normalises dates, run times in their contexts and machine paths (Wolfram data files are
  compared as canonical items) and then applies, file by file, the rows of tools/expected-diffs-e8i.txt; a file whose only differences are
  those rows is EXPECTED DIFFERENCES ONLY, anything else DIFFERENT with every differing line shown.  The rows:
    the ten ray logs  (D5) the four added check lines of the pin: two PASS lines and two controls (the ray 1, and the sharper ray 4, the best
                      ray outside the tie class at step 9, relative margin 0.018); they must be present.  eki/e8lg-rays.wls (F1, Q14):
                      the CURRENT text is packaged; rays3-closed's original log ran an earlier text whose edits (09:18-09:20Z, 24 Sep)
                      touched only the numerical mode, so the closed run reproduces its other check lines and data/e8lg-rays.m (d7732b22)
                      BYTE-IDENTICALLY (tested).  The nine numerical ray runs are the first runs of the current text for rays 1..9.
    route2e8/o2/s212  the comparator's check lines F0-1 ("[1 deleted]": the shipped original is visible to F0, copy-on-write), S0 (the run
                      manifest's sha256: the hash rule), S2 and S3 (run times inside the brackets), S5 (the backslash control's byte
                      offset, which moves with the path length); s212-compare.m (the hash rule; the run-of-record copies b-s212/... are
                      not shipped: their sha256 are in tools/orig-hashes-e8i.tsv, from the cited tarball o2-records.tar.gz); s212-run.log
                      (F0's list of stale files, run times at line ends, the "written <path>" lines that the driver cuts at a fixed width,
                      the backslash control's offset, the hash rule) -- all checked on a real run of the driver (pkg-fix smoke round 3:
                      EXPECTED DIFFERENCES ONLY; with a planted change beside them: DIFFERENT)
    route2e8/o2/s214  e8-s214b.m: "seconds", "timing" and the sha256 of its working copies (start-rerun.m, vtrack-start-output.txt)
    the k1x build     e8k1x-build.m: "degTimes" (the per-degree run times); e8k1x-result.m: the sha256 of the regenerated file without
                      carriage returns must be the D-12 pin 00f05639ee24fe52... (PIN row: the Stanage original is LF, the desktop writes
                      CRLF, so byte identity is impossible)
    the a1 series     e8-corner-series-*.m: their "time" fields are run times (the "time" rule applies only to these two files: the
                      certified tracker's "time" is the event time t)
    hashes            kraw-squares.m, rep.m (round 5: the other nine rows of this kind were not used by the regeneration and are
                      removed -- their files are V rows whose readers read the originals, or no output): the hash-consistency rule -- a stored sha256 may
                      differ only if the original value is the sha256 of the shipped original of a file X and the regenerated value the
                      sha256 of the regenerated X
    the V files       (pkgVerbatim) regenerate with other dates, run times or paths; their readers read the shipped originals; they are
                      compared after normalisation and the rows above
    k8-data / K.m     K.m stores the absolute scratchpad paths of its three records (finding m1, decision Q15): the regenerated K.m stores
                      the package's paths; K.m 0cf64f7f stays pinned and is read from the shipped copy; the pairs m6-stored-paths and
                      m6-stored-paths-jet map the stored paths at read time
    the Q4 entries    levi-S4 and check-c1 are compared with data/project/cluster/e8-lr-c1; their logs (Stanage, Mathematica 13.2.1) print
                      the Stanage paths (normalised); check-c1.m: the version and the run's own (last) machine; levi-S4-result.m: its run
                      times, memory, version, machine and the seconds of its checkpoints (the block numbers and term counts are compared)
    rounds 3-5        (each with its reason in the file) the m6-jet run times ("seconds", "costs", the per-ray blocks) and input hashes; the
                      O2 driver's undeclared logs (run times, wall times, the tamper offset, the manifest hashes); e8-levi-summary.m and
                      the levi-reduce summary (only the timed entries of its tables) and logs (the orbit-sum times); the a1-levi and
                      a1-sym-norm run times and memory (OUT-KEY); the six s8-cert certTime; VERDICT.txt: CRLF against LF ONLY (OUT-CRLF,
                      no other normalisation); e8-coef.m.prev: the CRT check's rename of the shipped e8-coef.m, which must be that shipped
                      original byte for byte (OUT-RENAMED); bind-s3 K21: T5-T7 added to the rejection list (the regenerated levi-S4 ran on
                      Windows), nothing else; ident-a: the folder abbreviation LR8D5/ <-> ROUTE/lr8d5/; the s212 compare log's quoted
                      header line, cut at a fixed width.  Every row is used by the regeneration in tc-e8r2 (compare-e8i.pl lists any row
                      it does not use).
  compare-e8i.pl also reads the [pkg] lines of every regenerated log (review MAJOR-2): a "[pkg] read shipped original" whose producer is a
  run-list entry that is no dependency of the reader, or was regenerated in the tree, is a counted STALE READ (a missing dependency or a
  race; round 3); a "[pkg] MISSING" outside the allow-list of
  expected-diffs-e8i.txt (PKG-MISSING-OK: the scripts' tests for their own FAILED.m, the TCWORK-ROOT.txt search, ...) is counted; every
  "read outside the package" and "REFUSED" line is counted.  Its 69 in-memory controls (the E7 ones, the review's cmptest cases C1-C10 and
  pkg-fix's: planted changes beside the by-design items, the hash rule both ways and with V rows, the [pkg] classification, FINAL-COPIES,
  and the rows of rounds 4-5 on the shipped originals: a run-time change EXPECTED, any other change beside it DIFFERENT) run every time.

THE PAIRS (tools/pairs/; each OLD text occurs exactly once in the original; tools/unpack-e8i.pl undoes them)
  rays-pin-e8.txt        D5: the nine certified rays pinned in the greedy order {0, 35, 18, 17, 49, 10, 8, 51, 26} (e8ties.log T2, the
                         primary admissible ordering), taken from Range[0, 59] through MaximalBy and sorted as before; before the SUMMARY a
                         check that at each of the 9 steps the pinned ray's 40-digit score equals the best remaining score to a relative
                         1e-30, two controls that must be refused (the ray 1 at step 9, score 0 against 0.067; and the sharp one of
                         e8ties.log T4: the ray 4, the best ray outside the tie class at step 9, score 0.06609 against 0.06730, relative
                         margin 0.018 -- added by pkg-fix, review MINOR-5) and chosen === the certified list.
                         The only pair that changes a computation (the choice of the rays); all other pairs change paths.
  verdict-recheck.txt, verdict-recheck-ctl.txt   the output file -> out/; cd into the package's copy of the certified run (Q2)
  s212-run.txt           the driver's PROJ (the package's data/project), O2 (out/e8-iritani/route2e8/o2), the project's runner (read only),
                         screen.pl (shipped), logs/ and data/ (out/), the manifest hashes of the driver and tamper.pl (their verbatim copies)
  s214b-rerun.txt        the pinned, unrewritten vtrack-start.wls is given the real folder of its copies in out/ (Global`pkgReal)
  m6-stored-paths.txt, m6-stored-paths-jet.txt   Q15 (b): the stored scratchpad paths of K.m's records and of jet-r<m>.m's inputs -> the
                         package (Global`pkgMapStored), at read time; the data files are not edited; path-only (the diff of the pair is
                         limited to the path expressions)
  vbind-projdir.txt      vbind's check A1 compares a library's statement with the project path AS DATA: the literal is kept as data
                         (Global`pkgOrigP), not rewritten to the virtual folder
  vbind-keep.txt         KEEP blocks (no OLD/NEW): 8 line texts of vbind.wls (9 occurrences) that hold file calls AS DATA -- the
                         transcriptions of the frozen libraries' and levi-S3.wls's statements (HoldComplete[... Get[...] ...]) and the
                         pattern HoldPattern[Get[a_]] -- are left unrewritten (the packer replaces them by a placeholder before the generic
                         rewrite and restores them after; they are the original text, so the inverse needs no step)
  The header's SAFETY NET (no pair): a file function given a path in a virtual folder is routed through its wrapper (definitions for
  virtual paths only, made in the header); this covers wrapped functions used as values (writeOut[..., Get], Scan[DeleteFile, ...]) and code
  that the scripts evaluate from text (the e8s2 reader lines of the pinned vtrack-assemble.wls, evaluated by the O2 scripts).  As TESTED
  (the review's header probe, e8pk/pkg-review/probe.log, review MINOR-12): Export given a virtual path IS routed to out/ (with a kernel
  message); Import given a virtual path is NOT (its system definition comes first: the read fails); WriteString to a virtual path fails (no
  file is written).  No packaged script passes a virtual path to Import or WriteString except through the rewritten calls and the streams of
  the wrapped OpenWrite.

DECISIONS (the user's, 20 Oct 2026: e8pk/BRIEF-DECISIONS.txt; "yes go ahead" = all as recommended)
  Q1  stage 0: entries only for the producers of data read later (e8op-line, e8op-labels, lr-levi-orbits, lr-levi-reduce x2, lr-nodes) and
      e8ties (the D5 evidence); the benches are records.
  Q2  copied verbatim: cluster/e8-track-final, cluster/e8-lr-c1; cited in place: cluster/e8-run1, cluster/e8-pilots (e8-k1x, D-12), the
      thimble copy-backs.
  Q3  the class tarball copied and unpacked at run time (tool entry e8i-unpack-classes, before o4-stanage, e8-s215, e8-s114; into
      out/e8-iritani/unpack/e8-thim-classes, never into the project or tc-local); F4: o4-stanage's tc-local paths -> @classes.
  Q4  regenerated locally as entries: the k1x chain (build, pattern 1..8, analyse), levi-S4 and check-c1 of the bundle e8-lr-c1; levi-S3
      and the other cluster runs stay cited data.
  Q5  all three thim-trk copy-backs cited.
  Q6  s114 (a VARIANT of Q6, chosen by the packer: Q6 allowed "unpack at run time, or ship the unpacked tree"; here only the three
      members that e8-s114 reads are shipped unpacked, not the whole tree): e8thimble.wl, e8weights.wl, e8thim-input.m are L/D rows with
      their tarball origins (each verbatim, its sha256 in PACKAGE.txt; the unpack check rebuilds the two libraries byte for byte); the
      tree's copies of scripts/data/e8 are byte-identical to scripts/data and read there; the tarball itself is cited.  So no run-time
      unpack is needed and every file is individually bound.  The O2 scripts need no member of o2-tree.tar.gz: their per-item folders are
      archived in full; the two inputs that are not in the O2 tree are shipped in data/route2e8/o2/inputs (O2 README section 6).
  Q7  verdict-recheck-ctl.sh a second bash entry, expected NOT CERTIFIED (exit 1).
  Q8  rev-ustruct, rev-sheet-indep, the d0 K1X desktop chain, the d1/d2 D8 and CRT runs, e8-coefballs-cert: records (cited in the tarballs;
      rev-sheet-indep.wls, its log and the coefballs-cert log copied as records from the tarballs, as E7 kept rev-ustruct).
  Q9  o4 t2-full an entry; mk-5-L18 a record.
  Q10 reviewer reruns from byte copies: records; the audits read the original logs (verblogs).
  Q11 eklg-clustersp 8: a record.
  Q12 lr8c1 a3-b-pilot-t5, a3-b-t4.5-info, c1qi-b-t3-info, c1qi-b-t4-info entries (three fail by design, expected outcomes recorded); the
      superseded c1-pre / cub-b info / c1a4-b info / c8n-b pilot-diag runs are not entries.
  Q13 the long laptop runs local with the limit 7200 s, class long.
  Q14 the current e8lg-rays.wls with the D5 pin (F1).
  Q15 K.m: option (b), the documented pairs; K.m 0cf64f7f stays pinned.
  D5  the ray pin, pair rays-pin-e8.txt (above).
  THE USER'S DECISIONS ON THE STATIC REVIEW (20 Oct 2026, e8pk/BRIEF-FIX.txt: "yes" to all three as recommended):
  R1  the log rule (E7's D4): a read of a final log of an entry takes the REGENERATED log when it exists, else logs-original; every reader
      that pins a final log by sha256 (or compares the sha256 printed in one with a file) is flagged verblogs and reads logs-original, as
      the Q10 audits (the 26 scripts listed under HOW THE SCRIPTS FIND THEIR FILES, with st8-b of D-V1).
  R1' verblogs applies only to final logs and records, never to a declared output of an entry: regenerated data files (b1/b2 events and
      skeleton .txt, verdict-recheck.txt, check-rerun/VERDICT.txt, ...) are read from out/ when regenerated.  The verblogs readers that pin
      such outputs (c3-asm asm8 and w8r-a..e: b1-events.txt, b1-skeleton.txt, b2-events.txt, b2-skeleton.txt; vbind: the cluster
      VERDICT.txt, a V row since round 4) are listed in e8pk/pkg-fix/V-LIST.txt; the pins are unchanged; the four .txt files store nothing
      that varies (they regenerated byte-identically).
  R2  the V list: file rows only (folder prefixes only for the copied cluster records), dropped where the file stores nothing variable or
      regenerates byte-identically, added where a pinned output would otherwise vary (the a1 corner series Cminus_Cplus_E2nE1_p1_E4nE5);
      e8pk/pkg-fix/V-LIST.txt gives per row what varies, who pins it, what the downstream checks then re-check on the original, and the
      expected comparison result.  DECIDED by the user on 21 Oct 2026 ('yes' to all as recommended), with:
  D-V1 c3-two stab-two.m is NO V row: st8-b is flagged verblogs (it reads the original st8-a-T12/-T20 logs), so the regenerated stab-two.m
      stores the original logs' sha256 and flows downstream (va-sets, vr8-b, vv-n, c3-asm asm8 -> asm8.m -> d12-c and the rep chain);
      expected BYTE-IDENTICAL.
  D-V2 the cluster results/VERDICT.txt is NO V row: regenerated by e8i-lrc1-check-c1 (it stores nothing variable), read by bind-s3,
      ident-a and m6 asm-a, which depend on e8i-lrc1-check-c1 (vbind too, as decided; vbind itself reads its frozen byte copy
      v-bind/inputs/bundle/results/VERDICT.txt); expected BYTE-IDENTICAL.  SUPERSEDED in round 4 (below): the regenerated file differs in
      its line ends (CRLF on Windows), so it became a V row and the four dependencies were dropped.
      So the V list had 19 rows after D-V1 and D-V2 (30 after round 4):
      13 file rows (the two a1 corner series, e8-xijets.m, bind/asm/out/e8-enclosures-t5.m, kraw-squares.m,
      kr2e8-containment.m, d12-a.m, d12.m, rep.m, K.m, K-main.m, K-det.m, K-iso.m) and 6 cluster rows (e8-track-final/, results/check-c1.m,
      results/OUTPUT-SHA256SUMS.txt, results/levi-S3/, results/levi-S3-ctl/, results/levi-S4-ctl/); the verblogs readers that pin data
      outputs (V-LIST.txt section 4) get no V row.
  ROUND 4 (the second regeneration, tc-e8r2; agreed by the user, 21 Oct 2026; V-LIST.txt section 6): 11 rows added -- the two a1 Levi
      proof files a1-levi-7-1-6-8.m, a1-levi-5-2-4.m (run times, memory), the cluster results/VERDICT.txt (CRLF on Windows against the
      Stanage LF; this REPLACES D-V2, whose four dependencies on e8i-lrc1-check-c1 are dropped), the six c3-one s8-cert parts
      (certTime) and the two verdict-recheck outputs (a date) -- 30 rows in all; and two per-script rows (verbatim= of the S row) for the
      audits that read file dates: vbind (e8-levi-3.m) and d8asm-a (its 20 inputs under work/), whose dates come from tools/mtimes-e8i.tsv.
      The stored path of e8-jz-c.wls ("AinvPredSource") is kept as the original text by the pair tools/pairs/p3-stored-path.txt, so
      e8-JZ-leading.m regenerates byte for byte (3f1f791a).  a1-table depends on a1-fibre-t20 and a1-charts (the files of its arguments).
  D-O4 the assembled folders lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final are NOT re-assembled; compare-e8i.pl section (4)
      FINAL-COPIES compares every file of them that is a copy of a declared output or a final log (tools/final-copies-e8i.tsv: 22 copies of
      outputs, 26 of logs, each with its source and its producer; the evidence: sha256 of the shipped copy = sha256 of the source's
      original) with the regenerated source: byte for byte for an output, by check lines for a log (a regenerated log is never
      byte-identical: dates, run times); SOURCE NOT REGENERATED is counted; the other 88 files (copied scripts, records, controls, copies of
      scripts/data) have no regenerated source.
  R3  the limits (above, HOW TO RUN).
  Further choices of the packer and of pkg-fix (reversible in tools/mk-lists.pl): s212-compare is run by the driver s212-run.sh as in the
  run of record (one entry); lr-levi-reduce depends on lr-levi-orbits (it reads its groups files), its mode B on its mode A (both write
  e8-levi-reduce-summary.m; the original is B's); the reviewers' omitted byte copies are read aliases of their originals (not copied); the
  E8 work/ folders are an in-place fallback (cited lists); 51 dependency edges added (review MAJOR-3: 11 edges; pkg-fix's own read
  scan: 39 edges; the levi-reduce order: 1 -- tools/mk-lists.pl %ADD_DEPS, each with the file:line of the read) and 19 removed (pin
  dependencies that came from false writers); the false writers of the inventory removed from
  outputs-e8i.tsv (review MINOR-2: 13 attributions checked in the code and against the original modification times, tools/mk-lists.pl
  @FALSE_W; among them asm8-a and its bundle copy, which do NOT write the c1-asm/final and bind/asm/final folders: those were assembled
  before the runs of record and are read, not regenerated; round 5: a 14th, vv-sample's reviewed-sha256.txt, the v-ver reviewer's own
  record, which no script writes or reads -- stage C MINOR-1).  Checked against the regeneration: every declared output was written.
  Rounds 3-4 added 73 dependency edges for reads of computed names, argument files and FileNames patterns (round 3: 68; round 4:
  a1-table <- a1-fibre-t20, a1-charts; fv-cmp <- the three a1-sym-norm entries) and dropped D-V2's four; 26 dependency layers (0-25).

WHAT IS NOT RUN BY THE PACKAGE
  The certified tracker run and the Stanage runs (data: copied or cited), the coefficient certificate's modular runs, the sheet blocks, the
  thimble bundles, the rigour reviews s210/s211 (records), levi-S3, the development, exploration, probe and diagnostic runs (their logs stay
  in work/), the reviewers' reruns from byte copies, and the records of Q1, Q8, Q9, Q11.  Not regenerated either: the assembled folders
  lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final (copies of the c1 outputs and logs made before the runs of record; asm8-a reads
  them): their readers check the shipped originals; the regenerated c1 outputs (c1-cub, c1-node, c1-a3, c1-a4, c1-quint, c1-pre) are
  compared with the originals and, by the FINAL-COPIES check of compare-e8i.pl (decision D-O4), with the final/ copies.

THE [pkg] LINES OF A LOG (printed by the header; not check lines; compare-e8i.pl reads the ones below that matter, MAJOR-2)
  "[pkg] e8-iritani package: script ... (as <virtual path>) ...; run-list tag <tag>" once at the start; "[pkg] write -> <path>" and
  "[pkg] read <- <path>" once per file written to / read from out/e8-iritani (or a regenerated log); "[pkg] read in place <- <project
  path>" once per project file read in place; "[pkg] original modification time of <rel>" (pkgFileDate); "[pkg] load (not rewritten) <-
  <path>" when a .wl/.wls is loaded that is not a packaged library; "[pkg] read shipped original <- <rel>" when a declared output or a
  final log of an entry is read from its shipped original (counted by compare-e8i.pl when its producer is no dependency of the
  reader or was regenerated in the tree);
  "[pkg] shipped original of an output of this run <- <rel>" and "[pkg] absent output of this run (not yet written) <- <rel>" (the
  scripts' tests before they write; information); "[pkg] MISSING <rel>" when a read finds the file nowhere -- also when a script tests
  for a file that is absent by design (e.g. the O2 scripts' FileExistsQ of their FAILED.m: the allow-list PKG-MISSING-OK); "[pkg] read
  outside the package <- ..." and "[pkg] ... REFUSED ..." should never appear (counted).

THE REGENERATION RECORD (e8pk/pkg-fix/REPORT.txt rounds 3-5, e8pk/stage-c/REPORT.txt)
  - FIRST ATTEMPT, 20 Oct 2026 23:05-23:57, tree <user home>/tc-e8r (run-par-e8i.pl TREE 5): 87 succeeded, 5 not as expected, 205
    blocked -- five package defects (round 3): F1/F2 lr-nodes, lr-levi-orbits: the tree lacked scripts/data/e7 (the runtime copy took only
    the folders of the inventory's D rows; now every scripts/data folder the code names, and a shared-data pre-flight); F3 e8-s214b: the
    pinned e8-def.wl in out/ could not locate work/ (a read alias of TCWORK-ROOT.txt); F4 t2-full: the reference class 5 L8 was not
    shipped; F5 jet-asm-1 ran before jet-a/b/c (computed names; 68 dependency edges added after a scan of computed names, FileNames
    patterns and basenames).  The tree was abandoned.
  - SECOND REGENERATION, 21 Oct 2026 08:57-11:27, a fresh tree <user home>/tc-e8r2 (stage MANIFEST 4313d769): 249 succeeded, 5 not as
    expected, 43 blocked, 0 stale reads -- four defects (round 4): G1 b1-book, b2-book: e8-JZ-leading.m stored the run tree's path of
    e8lg-k2.m (pair p3-stored-path: the original path text); G2 steps156-a: the a1-levi files store run times (V rows); G3 bind-s3: the
    cluster VERDICT.txt is written with CRLF on Windows (V row, D-V2 superseded); G4 vbind: the regenerated e8-levi-3.m has a new date
    (per-script row: the shipped original with its recorded date; d8asm-a likewise for its 20 dated inputs).  The systematic comparison of
    every regenerated file with its original added the s8-cert parts and the verdict-recheck outputs (V rows) and two missing dependencies
    (a1-table's argument files, fv-cmp).  A private rerun of the corrected set on a copy of tc-e8r2 passed 297 of 297.
  - RESTART in tc-e8r2 with the final package (MANIFEST 3c6b8c13), 21 Oct 2026 13:54-15:29, option A (the scheduler's own rule; no log
    date touched): 190 entries run (the 5 failed, the 43 blocked, the 139 that the scheduler invalidated at the start
    through a1-table's new dependency, and the three forced: e8-jz-c-3, s8-c-1, s8-d), 107 kept from the second regeneration:
    297 of 297 as expected, 0 not as expected, 0 blocked, 0 stale.  Stage C showed
    that the 107 kept entries read nothing that the final package resolves differently (none read any of the 11 new V rows).
  - THE COMPARISON (stage C; tc-e8r2 read only).  compare-e8i.pl: controls all as stated; FINAL 22 byte-identical, 26 check lines
    identical; LOGS 243 byte-identical, 15 expected differences only (the ten ray logs' D5 lines, s212-compare, lr-levi-reduce-A/-B,
    bind-s3 K21, ident-a), 38 normalised-identical, 0 different; OUTPUTS 226 byte-identical, 47 expected differences only, 23
    normalised-identical, 0 different; PIN 1 (e8k1x-result.m without CR = the D-12 pin 00f05639); [pkg] lines: 0 read shipped original,
    0 STALE READ, 0 REFUSED, 0 read outside; the two counted items of stage C (a false writer, the e8-coef.m.prev rename) are fixed in
    round 5, so with these tools compare-e8i.pl on tc-e8r2 reports no difference beyond the expected ones and exits 0 (48 expected
    differences only among the outputs; 69 controls; every expected-differences row used).  THE INDEPENDENT COMPARISON (stage C's own
    perl): 266 declared outputs (265 regenerated, the 266th the false writer): 201 byte-identical, 10 CRLF/LF only (the 9 k1x files and
    VERDICT.txt), 16 identical after path/date normalisation, 38 with differences all covered by an expected-differences row, 0
    uncovered; 84 differing stored-hash pairs all hash-consistent, none at a V row; logs: check lines 245 byte-identical, 36 identical
    after normalisation, 15 expected differences only, 0 uncovered; the 30 V files differ from their originals exactly in what V-LIST.txt
    names.  274 of 274 packaged scripts and libraries are the originals up to the documented rewrites and pairs (stage C's own rewrite
    audit, 1388 pins compared, none lost or added).
  - IN PLACE (stage C, MAJOR-3, accepted by the user as documented): 14 entries read 258 files of <project>/work in place (333 "[pkg] read
    in place" lines: d8asm-a, m6 asm-a, ident-a, c3-asm asm8, jz-a-3, the two asm8-a, vatt-mono, fv-cmp, fix-cmp, cmp-asm, vatt-global,
    t2-full, lr-nodes): records of the in-place fallback (dev logs, scripts, REPORTs, SHA256SUMS) and the cross-tree E6/E7 files; none is
    a declared output or a final log; all are bound by the cited lists cited/fallback-*.sha256 and the cross-tree cited lists, which run-par's
    pre-flight re-hashes.  The package is not self-contained with respect to work/: it lives next to it.
  - PROVENANCE (stage C, MINOR-5): the logs of record of e8i-lr8d4-d3a4-d-t12/-t16 (16 Oct 05:28/05:36) ran on the pre-final candidate
    local-p7.m (a0c4e6e6, work/route2e8/lr8d4/d3-a4/data/dev/local-p7-run3-final-candidate.m) before the final d3a4-b wrote local-p7.m
    (1fc59089, 05:40); the regeneration (dependency d3a4-d <- d3a4-b) is the first run on the final file, with the same check lines.
  - NOTES: the [pkg] header line names no package identifier (MINOR-6: which package made a log follows from the scheduler's timing); the
    ten ray logs print the condition number 0.04006232520335129 (laptop) against ...138 (desktop), machine-precision noise in an info line
    (MINOR-8).
  - THE REGENERATION LOCATION (rule): a scripts tree whose scripts/ folder is AT MOST 120 characters from the drive root (tc-e8r2: 31).
    The reason, PATH LENGTH: Mathematica 13.0 on Windows cannot open a path longer than 260 characters.  The longest path below scripts/
    is 138 characters (data/route2e8/lr8/fix-verify/copies/a1/data/a1-sym-norm-E21-401o2_..._E45-401o2.m); the run-time paths below
    scripts/ reach about 120 (out/e8-iritani/...), the in-place reads 165 from the drive root.  Installed at <project>/scripts (38
    characters): longest 176.  A tree under the session scratchpad is too long (a read there falls back to the shipped or in-place copy).
  - TO REGENERATE AGAIN: perl e8-iritani/tools/run-par-e8i.pl <fresh scripts tree> 5 --project=<project> > <file> 2>&1 (background), then
    perl e8-iritani/tools/compare-e8i.pl <tree> --report=<file>.  Logged kernel time 13.6 kernel-hours; the second regeneration took 2.5 h
    with 5 kernels on the desktop, the restart 1.6 h.

INSTALLING INTO THE PROJECT (after the regeneration; the main session, one machine active; the source is the run tree tc-e8r2 -- stage C,
  BLOCKING-1: the staging copy lies under %TEMP% and lost 26 empty files to a clean-up): as E7 (scripts/e7-iritani/README.txt): copy
  scripts/e8-iritani (MANIFEST.sha256 verifies in place, the cited lists from the project), the regenerated out/e8-iritani and logs
  e8i-*.log, the SUMMARY rows, the Wolfram lines of tools/runs-e8i.txt (not the bash entries) into scripts/runs.txt, and regenerate
  scripts/README.md with gen-readme.pl, a new head and version line.
