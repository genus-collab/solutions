#!/usr/bin/perl
# mk-lists.pl INVENTORY PROJECT TOOLS SCRATCH
#   Generates the lists of the e8-iritani packer (scripts/e8-iritani, the Iritani form of the CRC for E8, G = 2I) from the inventory of the
#   E8 Iritani chain (e8pk/inv/INVENTORY.tsv, 15 columns: tag kind path sha8 producer args final_log time_s where reads writes deps layer
#   named_by notes) and the user's decisions Q1-Q15 of 20 Oct 2026 (e8pk/BRIEF-DECISIONS.txt) and D5 (BRIEF.txt), coded in the DECISIONS
#   block below.  Writes:
#     TOOLS/pkg-list.txt     what pack-e8i.pl puts into scripts/e8-iritani (format in its header)
#     TOOLS/origlogs.txt     tag, the log of its original (final) run (relative to work/; project/... for project files outside work/), and
#                            (bash drivers) out:<rel> = where the regenerated log of record is written (compared instead of the scheduler log)
#     TOOLS/runs-e8i.txt     TAG|SCRIPT|LIMIT|ARGS lines (SCRIPT relative to scripts/), by dependency layer; "# long:" comment before the long runs
#     TOOLS/deps-e8i.tsv     tag, deps, layer, expected outcome, logged time (s), where it ran, class (short | long | bash | tool)
#     TOOLS/outputs-e8i.tsv  tag, every file the run writes (rel, as in out/e8-iritani), and its original (rel in data/, or @P/<project path>)
#     TOOLS/maps-e8i.tsv     the header's path tables (M scratchpad map, A name aliases, R read aliases, I in-place reads, W in-place fallback)
#     TOOLS/mtimes-e8i.tsv   rel and the original modification time (Unix seconds) of the files whose dates the audits read (pkgFileDate)
#   Read only: INVENTORY, PROJECT, SCRATCH (the session scratchpad still holds the originals with their mtimes; only stat and sha256 are used).
use strict; use warnings; use Digest::SHA; use File::Find;
my ($INV, $PROJ, $T, $SCR) = @ARGV;
die "usage: mk-lists.pl INVENTORY PROJECT TOOLS SCRATCH\n" unless defined $SCR;
s{\\}{/}g for ($INV, $PROJ, $T, $SCR);
my $ROOTP  = 'G:/My Drive/Projects/TypeECRC';
my $ROOTSP = '<scratch>/scratchpad';
my $TCLOCAL = '<user home>/tc-local/cluster/e8-thim-classes';
my $STANAGE = '/users/<user>/TypeECRC/scripts';
my @COLS = qw(tag kind path sha8 producer args final_log time_s where reads writes deps layer named_by notes);
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t; }
sub spit  { my ($f, $t) = @_; open my $h, '>:raw', $f or die "cannot write $f\n"; print $h $t; close $h; }
sub sha   { my $f = shift; my $s = Digest::SHA->new(256); $s->addfile($f, 'b'); return $s->hexdigest; }
sub tarsha { my ($tb, $m) = @_; open my $h, '-|', 'tar', '--force-local', '-xzf', $tb, '-O', $m or die "tar $tb\n"; binmode $h; local $/; my $t = <$h>; close $h;
  die "member $m of $tb is empty or missing\n" unless defined $t && length $t; return Digest::SHA::sha256_hex($t); }

# ======================================================================================================================================
# DECISIONS (the user's Q1-Q15 of 20 Oct 2026 and D5; see README-e8i.txt, section DECISIONS)
# ======================================================================================================================================
# Q1 (stage 0: entries only for the producers of data read later and e8ties), Q11 (clustersp-8): these runs become RECORDS (script and log)
my %TO_RECORD = map { $_ => 'record: feasibility bench (Q1)' } qw(e8i-s0-e8sheet-bench e8i-s0-e8k1-patterns e8i-s0-e8-bound-sketch e8i-s0-e8-modpoint
  e8i-s0-e8-size e8i-s0-e8-taskproto e8i-s0-trk-m1 e8i-s0-trk-m2 e8i-s0-trk-m3 e8i-s0-trk-m4-1 e8i-s0-trk-m4-5 e8i-s0-trk-m5 e8i-s0-trk-m6);
$TO_RECORD{'e8i-s0-e8op-unique'} = 'record: stage 0, its output is read by no entry (Q1)';
$TO_RECORD{'e8i-s0-lr-a4'} = 'record: stage 0, its output is read by no entry (Q1)';
$TO_RECORD{'e8i-eki-eklg-clustersp-8'} = 'record: the F_p clusters, superseded by the exact K1X, read by no entry (Q11)';
# s212-compare is run by the driver s212-run.sh (phase 2), as in the run of record: one entry, the driver; its comparator log is compared
my %FOLDED = ('e8i-o2-s212-compare' => 'e8i-o2-s212-run');
# Q13: the long laptop runs, regenerated locally with the limit 7200 s, marked long
my %LONG = map { ("e8i-eki-e8lg-rays4-$_" => 7200) } 1 .. 9; $LONG{'e8i-eki-e8lg-k2'} = 7200;
# Q14 / F1: rays3-closed runs the current text; D5: the pin pairs (pairs/rays-pin-e8.txt)
# per-script pairs (origin -> pair files)
my %PAIRS = (
  'work/eki/e8lg-rays.wls'                                  => 'rays-pin-e8.txt',
  'work/route2e8/lr8c23/c2-link/verdict-recheck.sh'         => 'verdict-recheck.txt',
  'work/route2e8/lr8c23/c2-link/dev/verdict-recheck-ctl.sh' => 'verdict-recheck-ctl.txt',
  'work/route2e8/o2/s212/s212-run.sh'                       => 's212-run.txt',
  'work/route2e8/o2/s214/e8-s214b.wls'                      => 's214b-rerun.txt',
  'work/route2e8/lr8m6/m6-asm/asm-a.wls'                    => 'm6-stored-paths.txt',
  'work/route2e8/lr8m6/m6-jet/jet-asm.wls'                  => 'm6-stored-paths-jet.txt',
  'work/route2e8/lr8c1/post-s3/v-bind/scripts/vbind.wls'    => 'vbind-projdir.txt,vbind-keep.txt',
  'work/route2e8/lr8/p3/scripts/e8-jz-c.wls'                => 'p3-stored-path.txt',        # round 4, G1 (e8-JZ-leading.m 3f1f791a)
);
# F2 / Q10: the audits read the VERBATIM ORIGINAL logs (and README/REPORT/sha256 lists) -- header flag verblogs
my %VERBLOGS = map { $_ => 1 } qw(work/route2e8/lr8d5/w5-ident/ident-a.wls work/route2e8/lr8m6/m6-asm/asm-a.wls work/route2e8/lr8m6/m6-asm/asm-b.wls
  work/route2e8/lr8d4/d3-asm/d8asm-a.wls work/route2e8/lr8c1/post-s3/bind/scripts/bind-s3.wls work/route2e8/lr8c1/post-s3/v-bind/scripts/vbind.wls
  work/route2e8/lr8c1/c1-asm/asm8-a.wls work/route2e8/lr8c1/post-s3/bind/asm/asm8-a.wls work/route2e8/lr8c23/c3-asm/asm8.wls
  work/route2e8/lr8c23/v-rev3/vr8-b.wls work/route2e8/lr8c23/v-rev3/vr8-c.wls work/route2e8/lr8c1/post-s3/bind/scripts/cmp-asm.wls);
# R1 (the user's decision of 20 Oct 2026, E7's rule D4): the readers that PIN a final log of another entry by sha256 (or read the sha256
# printed in such a log and compare it with a file) read the original logs too (pkg-fix/audit/fixscan.txt section A; each checked in the code)
$VERBLOGS{$_} = 1 for qw(work/route2e8/lr8m6/m6-K/k8-main.wls work/route2e8/lr8m6/m6-K/k8-det.wls work/route2e8/lr8m6/m6-K/k8-iso.wls
  work/route2e8/lr8m6/m6-K/k8-data.wls work/route2e8/lr8m6/m6-B/m6B-num.wls work/route2e8/lr8c1/c1-pre/steps156-a.wls
  work/route2e8/lr8c1/v-kraw2/kr2e8-main.wls work/route2e8/lr8d4/d12/d12-c.wls work/route2e8/lr8d5/w5-rest/w8r-a.wls
  work/route2e8/lr8d5/w5-rest/w8r-b.wls work/route2e8/lr8d5/w5-rest/w8r-c.wls work/route2e8/lr8d5/w5-rest/w8r-d.wls
  work/route2e8/lr8d5/w5-rest/w8r-e.wls);
# the user's decision D-V1 (21 Oct 2026): st8-b reads the ORIGINAL st8-a-T12/-T20 logs, so stab-two.m stores their original sha256 and needs
# no V row (it regenerates byte-identically when the computations do)
$VERBLOGS{'work/route2e8/lr8c23/c3-two/st8-b.wls'} = 1;
# the reruns of the Stanage check job on the copy-back read the copy-back as recorded (every read from the shipped original) -- flag allverb
my %ALLVERB = map { $_ => 1 } ('work/route2e8/lr8c1/post-s3/bind/scripts/check-c1.wls', 'cluster/e8-lr-c1/check-c1.wls');
# vbind.wls compares parsed library statements with transcriptions in its own code (HoldComplete / HoldPattern[Get[...]] as DATA): those
# lines are KEEP blocks of the pair file vbind-keep.txt (left unrewritten); no script is flagged norw (the flag remains available)
my %NORW = ();
# the global verbatim reads (V): outputs that store dates, run times or machine paths and are pinned by sha256 downstream (audit/vcand.tsv),
# the copied cluster records, K.m (Q15: the pinned K.m 0cf64f7f is kept)
# pkg-fix (the user's decision R2 of 20 Oct 2026; pkg-fix/V-LIST.txt, the list put to the user): file rows only (no folder prefix except the
# copied cluster records); DROPPED: the c1-asm/final/ and bind/asm/final/ prefixes (nothing in the run list writes those folders: false
# writers, MINOR-2), c1-asm e8-enclosures-t5.m, c1-cub enc-E2E1/p1/p8.m, d3-a3 local-E6E7-supp.m, w5-band band.m, w5-ident ident.m,
# m6-asm asm.m (they store no clock date, run time or machine path, only fixed dates and the sha256 of outputs that are stable once the
# a1 corner series are V rows); ADDED: the a1 series file Cminus_Cplus_E2nE1_p1_E4nE5 (run times; its sha256 is stored in a1/e8-corners.m,
# pinned in 50 files).  AS DECIDED by the user (21 Oct 2026, D-V1, D-V2): no V row for c3-two stab-two.m (st8-b is flagged verblogs instead)
# nor for the cluster results/VERDICT.txt (regenerated by e8i-lrc1-check-c1, nothing variable): 13 file rows + 6 cluster rows.
my @VERBATIM = qw(
  route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m
  route2e8/lr8/p1/data/e8-xijets.m route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m
  route2e8/lr8c1/v-kraw/data/kraw-squares.m route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m
  route2e8/lr8d4/d12/data/d12-a.m route2e8/lr8d4/d12/data/d12.m route2e8/lr8d5/w5-rep/data/rep.m
  route2e8/lr8m6/m6-K/data/K.m route2e8/lr8m6/m6-K/data/K-main.m route2e8/lr8m6/m6-K/data/K-det.m route2e8/lr8m6/m6-K/data/K-iso.m
  project/cluster/e8-track-final/ project/cluster/e8-lr-c1/results/check-c1.m
  project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt project/cluster/e8-lr-c1/results/levi-S3/ project/cluster/e8-lr-c1/results/levi-S3-ctl/
  project/cluster/e8-lr-c1/results/levi-S4-ctl/
  route2e8/lr8/a1/data/a1-levi-7-1-6-8.m route2e8/lr8/a1/data/a1-levi-5-2-4.m
  project/cluster/e8-lr-c1/results/VERDICT.txt
  route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m
  route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m
  route2e8/lr8c23/c2-link/logs/verdict-recheck.txt route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt);
# ROUND 4 (the second regeneration, tc-e8r2; pkg-fix/round4, V-LIST.txt V20-V30): the two a1 Levi proof files (run times and memory: tExpand,
# tCompare, tOrbitSum, maxMemMB, rates, secondsAt*; pinned dd7b1025 / b70a4b0b by steps156-a A2(b)); the cluster VERDICT.txt (the Stanage
# original is LF, check-c1 writes CRLF on Windows; pinned f376ff2a by results/OUTPUT-SHA256SUMS.txt (bind-s3 V3) and vbind) -- this
# replaces decision D-V2; the six s8-cert parts (certTime; pinned by vv-n, listed in v-att/orig-hashes.txt that asm8 S0 checks, their
# sha256 stored by s8-d in stab-one.m); the two verdict-recheck outputs (a date; listed in v-att/orig-hashes.txt)
# per-script V rows (the S row's verbatim=): audits of the runs of record that read FILE DATES of their inputs (pkgFileDate returns the
# original modification time of tools/mtimes-e8i.tsv for a shipped file, the real time of a regenerated one): vbind A2 (e8-levi-3.m
# before the twelve runs of 15 Oct; G4) and d8asm-a A0 (its 20 inputs under work/ before workflow 4, 16 Oct 03:50)
my %SVERB = ('work/route2e8/lr8c1/post-s3/v-bind/scripts/vbind.wls' => ['route2e8/s0/lr/data/e8-levi-3.m'],
  'work/route2e8/lr8d4/d3-asm/d8asm-a.wls' => [(map { "route2e8/s0/lr/data/e8-levi-$_.m" } 1 .. 8), 'route2e8/lr8/a1/e8-corners.m',
     'route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m', 'route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m',
     (map { "route2e8/lr8c1/$_" } qw(c1-node/data/enc-Cminus.m c1-node/data/enc-Cplus.m c1-cub/data/enc-E2E1.m c1-cub/data/enc-p1.m
        c1-cub/data/enc-p8.m c1-quint/data/enc-E4E5.m c1-quint/data/enc-E5E6.m c1-a3/data/enc-E6E7.m c1-a4/data/enc-p7.m))]);
# Q2: copied verbatim trees; Q3: the class tarball copied (unpacked at run time by the tool entry e8i-unpack-classes)
my @TREES = ('cluster/e8-track-final', 'cluster/e8-lr-c1');
my $CLASSES_TB = 'cluster/e8-thim-classes-back.tar.gz';
# Q2, Q5: cited in place (C): the inventory's C rows except the copied ones, plus the in-place reads (root inputs, cross-tree files)
my %NOT_CITED = map { $_ => 1 } (@TREES, $CLASSES_TB);
# the scratchpad map (FOLDER-MAP.txt; longest prefix first is applied by the header): scratchpad <x>/ -> rel
my @SPMAP = (['lr8/', 'route2e8/lr8/'], ['lr8c1/', 'route2e8/lr8c1/'], ['lr8c23/', 'route2e8/lr8c23/'], ['lr8d4/', 'route2e8/lr8d4/'],
  ['lr8d5/', 'route2e8/lr8d5/'], ['lr8m6/', 'route2e8/lr8m6/'], ['o2/dev/work/', ''], ['o2/', 'route2e8/o2/'], ['e8s0/', 'route2e8/s0/'],
  ['e8o4/tfull/classes/', 'route2e8/o4/test-inputs/'], ['e8o4/tfull/', 'route2e8/o4/test-inputs/'], ['e8o4/', 'route2e8/o4/'],
  ['run1/diag/', 'route2e8/run1-checks/'], ['run1/', 'route2e8/run1-checks/run1/'], ['rd2/', 'route2e8/run1-checks/rd2/'],
  ['s114/dev/work/', ''], ['s114/classes-back/', 'unpack/e8-thim-classes/'], ['s114/', 'route2e8/s114/'], ['thimfix/', 'route2e8/thimfix2/']);
# name aliases (reads and writes): the O2 layout (X = the session's o2/ folder = the package's route2e8/o2/), the classes-back folders
my @ALIAS = (['inputs/', 'route2e8/o2/inputs/'], ['b-s212/', 'route2e8/o2/b-s212/'],
  ['route2e8/o2/s215/classes-back/', 'unpack/e8-thim-classes/'], ['route2e8/s114/classes-back/', 'unpack/e8-thim-classes/']);
# in-place reads (I): rel prefix -> project path prefix (read only; each covered by a cited list)
my @INPLACE = (['project/DictFileRed.bin', 'DictFileRed.bin'], ['project/SolFileE8Red.bin', 'SolFileE8Red.bin'], ['project/roots/', 'roots/'],
  ['eki/data/e7lg-', 'work/eki/data/e7lg-'], ['eki/data/e6lg-', 'work/eki/data/e6lg-'], ['e6i/', 'work/e6i/'], ['route2e7/', 'work/route2e7/'],
  ['route2/', 'work/route2/'],
  ['project/cluster/', 'cluster/'], ['project/scripts/e8-', 'scripts/e8-']);   # the cited copy-backs and bundles (the copied trees are found in data/ first)
my @ROOT_INPUTS = ('DictFileRed.bin', 'SolFileE8Red.bin', 'roots/Weights248.dat', 'roots/Weights3875.dat', 'roots/Weights147250.dat');
# the in-place fallback (W): any other file of these work/ folders is read from <project>/work in place (cited lists F)
my @FALLBACK = qw(route2e8/lr8 route2e8/lr8c1 route2e8/lr8c23 route2e8/lr8d4 route2e8/lr8d5 route2e8/lr8m6 route2e8/s0 route2e8/o2 route2e8/s114
  route2e8/o4 route2e8/run1-checks eki);
# the trees whose omitted byte copies (OMITTED.txt section A: "<copy> = <archived original>") are read aliases R
my @OMIT = qw(lr8c23 lr8d4 lr8d5 lr8m6);
# the D rows of the inventory that are mis-resolved names (copies of the same name in E7 records) and are not read
my @DROP_D = (qr{^work/e7pk/});
# the tree roots (TCWork = <project>/work/<tree>/work for scripts packaged inside an unpacked bundle tree)
my %TREE_OF = ('route2e8/run1-checks/rd2/e8-coef' => 1);
# ---------------------------------------------------------------- Q4, Q7, Q9, Q3: entries added to the inventory's
my $K1X = 'scripts/e8-k1x.tar.gz'; my $COEF1 = 'scripts/e8-coef-v1.tar.gz'; my $S114T = 'work/route2e8/s114/s114-tree.tar.gz';
my @ADD;   # [tag, origin, rel, args, limit, final_log (project-relative), deps, where, time, note]
push @ADD, ['e8i-k1x-build', "$K1X\::e8-k1x/work/route2e8/k1x/e8k1x-build.wls", 'bundles/e8-k1x/work/route2e8/k1x/e8k1x-build.wls', [], 600,
  'cluster/e8-pilots/e8-k1x/logs/build.log', [], 'Stanage', 34.7, 'Q4: the k1x chain regenerated locally (bundle scripts/e8-k1x.tar.gz)'];
for my $i (1 .. 8) { push @ADD, ["e8i-k1x-pattern-$i", "$K1X\::e8-k1x/work/route2e8/k1x/e8k1x-pattern.wls", 'bundles/e8-k1x/work/route2e8/k1x/e8k1x-pattern.wls',
  ["$i"], 600, "cluster/e8-pilots/e8-k1x/logs/pattern-$i.log", ['e8i-k1x-build'], 'Stanage', undef, 'Q4'] }
push @ADD, ['e8i-k1x-analyse', "$K1X\::e8-k1x/work/route2e8/k1x/e8k1x-analyse.wls", 'bundles/e8-k1x/work/route2e8/k1x/e8k1x-analyse.wls', [], 600,
  'cluster/e8-pilots/e8-k1x/logs/analyse.log', [map { "e8i-k1x-pattern-$_" } 1 .. 8], 'Stanage', 18.9, 'Q4; its e8k1x-result.m is compared with the D-12 pin 00f05639 (cited in place)'];
push @ADD, ['e8i-lrc1-levi-S4', 'cluster/e8-lr-c1/tasks/levi-S3/levi-S3.wls', undef,
  ['orbit=4', 'block=500', 'maxswell=200000', 'merge=10', 'ckpt=1000', 'datadir=@project/cluster/e8-lr-c1/tasks/levi-S3/data',
   'outdir=@project/cluster/e8-lr-c1/results/levi-S4/out', 'ckptdir=@project/cluster/e8-lr-c1/results/levi-S4/ckpt', 'budget=5705'], 900,
  'cluster/e8-lr-c1/logs/levi-S4.log', [], 'Stanage', 176.6, 'Q4: levi-S4 of the bundle e8-lr-c1, regenerated locally (levi-S3 stays cited data)'];
push @ADD, ['e8i-lrc1-check-c1', 'cluster/e8-lr-c1/check-c1.wls', undef, ['root=@project/cluster/e8-lr-c1'], 600,
  'cluster/e8-lr-c1/logs/check-c1.log', [], 'Stanage', 1.4, 'Q4: the bundle check job on the copy-back (reads the copy-back as recorded)'];
push @ADD, ['e8i-lr8c23-verdict-recheck-ctl', 'work/route2e8/lr8c23/c2-link/dev/verdict-recheck-ctl.sh', undef, [], 0,
  'work/route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt', [], 'desktop', 2, 'Q7: the control of verdict-recheck.sh (a wrong ANCHOR): must print NOT CERTIFIED'];
push @ADD, ['e8i-o4-t2-full', 'work/route2e8/o4/o4-h1check.wls', undef,
  ['dir=@scratchpad/e8o4/tfull/classes', 'coll=@scratchpad/e8o4/tfull/coll-test.m', 'pairs=5:8:18'], 600,
  'work/route2e8/o4/logs/t2-full.log', [], 'desktop', 8.2, 'Q9: the test of o4-h1check.wls on the reference class (inputs in o4/test-inputs)'];
push @ADD, ['e8i-unpack-classes', 'TOOL:unpack-classes-e8i.sh', 'tools/unpack-classes-e8i.sh', [], 0, '', [], 'desktop', 3,
  'Q3: unpacks the copied class tarball into out/e8-iritani/unpack/e8-thim-classes (no original run)'];
my %ADD_DEPS = ('e8i-s0-lr-levi-reduce-A' => ['e8i-s0-lr-levi-orbits'], 'e8i-s0-lr-levi-reduce-B' => ['e8i-s0-lr-levi-orbits'],
  'e8i-o4-o4-stanage' => ['e8i-unpack-classes'], 'e8i-o2-e8-s215' => ['e8i-unpack-classes'], 'e8i-s114-e8-s114-4' => ['e8i-unpack-classes'],
  'e8i-run1-checks-cmp-coef' => ['e8i-run1-checks-crt-desktop'],
  # pkg-fix (review MAJOR-3): read dependencies missing from the inventory (each confirmed in the code; pkg-fix/REPORT.txt)
  'e8i-lr8-b1-chart' => ['e8i-lr8-a1-table'],                      # b1-chart.wls reads a1/e8-corners.m (written by a1-table.wls)
  'e8i-lr8-vb-book' => ['e8i-lr8-b2-book'],                        # vb-book reads b2/data/b2-book.m and b2/e8-M.m (b2-book.wls)
  'e8i-lr8c23-s8-n' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-c-2' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-c-3' => ['e8i-lr8c23-s8-a'],   # c3-one/data/s8-conds.m
  'e8i-lr8d4-d3a4-d-t12' => ['e8i-lr8d4-d3a4-b'], 'e8i-lr8d4-d3a4-d-t16' => ['e8i-lr8d4-d3a4-b'],   # d3-a4/data/local-p7.m (d3a4-b, t = 8)
  'e8i-lr8d4-d3a4-f-t8' => ['e8i-lr8d4-d3a4-e'], 'e8i-lr8d4-d3a4-f-t12' => ['e8i-lr8d4-d3a4-e'], 'e8i-lr8d4-d3a4-f-t16' => ['e8i-lr8d4-d3a4-e'],   # local-p7-top.m
  'e8i-lr8c23-asm8' => ['e8i-lr8c23-verdict-recheck'],             # asm8 S0 reads c2-link/logs/verdict-recheck.txt
  # pkg-fix's own read-dependency scan (pkg-fix/audit/fixscan.txt section C; each read confirmed in the code, file:line in pkg-fix/REPORT.txt)
  'e8i-lr8-e8-jz-b-3-n4' => ['e8i-eki-e8lg-frame'],                # e8-jz-b.wls l.32 reads work/eki/data/e8lg-fix.m
  'e8i-lr8c1-c1a4-b' => ['e8i-lr8-a1-table'], 'e8i-lr8c1-c1a4-c' => ['e8i-lr8-a1-table'],   # c1a4-lib.wl l.33 reads lr8/a1/e8-corners.m
  'e8i-lr8c1-c1qi-b-t5' => ['e8i-lr8-a1-table'], 'e8i-lr8c1-c1qi-b-t3-info' => ['e8i-lr8-a1-table'], 'e8i-lr8c1-c1qi-b-t4-info' => ['e8i-lr8-a1-table'],   # c1qi-b.wls l.30
  'e8i-lr8c1-vv-sample' => ['e8i-lr8c1-c8n-b', 'e8i-lr8c1-a3-b-t5'],   # vv-sample.wls l.54, 83: c1-node enc-Cminus/plus.m, c1-a3 enc-E6E7.m
  'e8i-lr8c1-vv-asm' => ['e8i-lr8c1-steps156-b'],                  # vv-asm.wls l.135 reads c1-pre/data/e8-steps156.m
  # D-V2 (21 Oct 2026) made bind-s3, ident-a, m6 asm-a and vbind wait for e8i-lrc1-check-c1 (the producer of the cluster VERDICT.txt);
  # ROUND 4 (G3): VERDICT.txt is a V row, every reader reads the shipped original, so those four dependencies are dropped
  'e8i-lr8c1-bind-s3' => ['e8i-lrc1-levi-S4'],                     # bind-s3.wls l.33, 271: cluster/e8-lr-c1/results/levi-S4/out/levi-S4-result.m
  'e8i-lr8-b1-book' => ['e8i-lr8-b1-geom'],                        # b1-book.wls l.35 reads b1/data/b1-geom.m
  'e8i-s0-e8ties' => ['e8i-eki-e8lg-rays3-closed'],                # e8ties.wls l.100 reads eki/data/e8lg-rays.m
  'e8i-lr8m6-jet-a-3' => ['e8i-lr8m6-jop-2', 'e8i-lr8m6-curve-pts-3', 'e8i-lr8m6-upts-4'],   # jet.wls l.39-40: data/jop.m, curve-pts.m, upts.m
  'e8i-lr8m6-jet-b-3' => ['e8i-lr8m6-jop-2', 'e8i-lr8m6-curve-pts-3', 'e8i-lr8m6-upts-4'],
  'e8i-lr8m6-jet-c-2' => ['e8i-lr8m6-jop-2', 'e8i-lr8m6-curve-pts-3', 'e8i-lr8m6-upts-4'],
  'e8i-lr8m6-jet-asm-1' => ['e8i-lr8m6-curve-pts-3', 'e8i-lr8m6-num0-4', 'e8i-lr8m6-upts-4'],   # jet-asm.wls l.14-20
  'e8i-lr8m6-k8-data' => ['e8i-lr8m6-k8-main', 'e8i-lr8m6-k8-det', 'e8i-lr8m6-k8-iso'],   # k8-data.wls l.2-3 reads data/K-main.m, K-det.m, K-iso.m
  'e8i-lr8c23-s8-b-A-p1of3' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-b-A-p2of3' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-b-A-p3of3' => ['e8i-lr8c23-s8-a'],
  'e8i-lr8c23-s8-b-B-p1of3' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-b-B-p2of3' => ['e8i-lr8c23-s8-a'], 'e8i-lr8c23-s8-b-B-p3of3' => ['e8i-lr8c23-s8-a'],   # s8-b.wls l.31
  'e8i-lr8c23-st8-b' => ['e8i-lr8c23-st8-a-T12', 'e8i-lr8c23-st8-a-T20'],   # st8-b.wls l.10, 25: stab-two-T12/T20.m and their logs
  'e8i-lr8d5-rep-b' => ['e8i-lr8d5-rep-a'],                         # rep-b.wls l.17 reads data/rep-paths.m
  'e8i-lr8d5-rep-table' => ['e8i-lr8d5-rep-b'],                     # rep-table.wls l.8 reads data/rep.m
  'e8i-lr8d5-loc-a' => ['e8i-lr8d5-loc-b'],                         # loc-a.wls l.56 reads data/loc-b.m
  'e8i-lr8d5-loc-d' => ['e8i-lr8d5-loc-a'],                         # loc-d.wls l.11 reads data/loc.m
  # both modes of lr-levi-reduce.wls write data/e8-levi-reduce-summary.m (l.98); the original is B's (its mtime = B's log end, A ended
  # 131 s earlier): B runs after A, as in the run of record, so that the last writer is the same
  'e8i-s0-lr-levi-reduce-B' => ['e8i-s0-lr-levi-orbits', 'e8i-s0-lr-levi-reduce-A'],
);
# ROUND 3 of pkg-fix (the first regeneration, 20 Oct 2026, <user home>/tc-e8r): read dependencies on files with COMPUTED names, which the
# static scan of complete literal paths could not see (pkg-fix/round3: pkglines.txt = the [pkg] lines of the 92 logs, scan-computed.txt =
# the name pieces before a digit run that end a string literal, globreads.txt = the FileNames reads, scan-basenames.txt; every read below
# confirmed in the code; the original output of each producer is older than the consumer's final log, round3/new-deps-mtimes.txt).
# Merged into %ADD_DEPS (a key of both keeps both lists).
my %ADD_DEPS_R3 = (
  # F5: jet-asm.wls l.16-18 reads data/jet-r<m>.m of the nine rays (written by jet.wls with the rays "0,8,10", "17,18,26", "35,49,51")
  'e8i-lr8m6-jet-asm-1' => ['e8i-lr8m6-jet-a-3', 'e8i-lr8m6-jet-b-3', 'e8i-lr8m6-jet-c-2'],
  # the Levi forms work/route2e8/s0/lr/data/e8-levi-<i>.m, i = 1..8 (levi-reduce-A writes i = 7, 1, 6, 8, 5, B i = 2, 4, 3), read through
  # leviFile[i] / leviDat[i] of a1-lib.wl l.72, c1qi-lib.wl l.94, c1a4-lib.wl l.34, c8n-lib.wl l.86, d3qi-lib.wl l.85 (the regeneration:
  # c8n-a and d3qi-c, which ran at layer 0, read all eight from the shipped originals -- STALE READS); every entry whose script loads one of
  # these libraries
  (map { $_ => ['e8i-s0-lr-levi-reduce-A', 'e8i-s0-lr-levi-reduce-B'] } qw(e8i-lr8-a1-charts e8i-lr8-a1-charts-E7 e8i-lr8-a1-fibre-t10
     e8i-lr8-a1-fibre-t20 e8i-lr8-a1-levi e8i-lr8-a1-levi-B e8i-lr8-a1-series-A e8i-lr8-a1-series-B e8i-lr8-a1-sym-norm-A
     e8i-lr8-a1-sym-norm-E45-403o2 e8i-lr8-a1-sym-norm-E56-203 e8i-lr8-a1-table e8i-lr8c1-c1a4-b e8i-lr8c1-c1a4-c e8i-lr8c1-c1qi-a
     e8i-lr8c1-c1qi-b-t3-info e8i-lr8c1-c1qi-b-t4-info e8i-lr8c1-c1qi-b-t5 e8i-lr8c1-c8n-b e8i-lr8c1-c8n-c e8i-lr8d4-d3qi-b
     e8i-lr8d4-d3qi-c e8i-lr8d4-d3qi-d)),
  # c8n-a: the Levi forms (as above) and lr8/a1/e8-corners.m (the regeneration's STALE READ; c8n-lib.wl: corn8 = Get[lr8a1 <> "/e8-corners.m"])
  'e8i-lr8c1-c8n-a' => ['e8i-s0-lr-levi-reduce-A', 'e8i-s0-lr-levi-reduce-B', 'e8i-lr8-a1-table'],
  # c1qi-c.wls l.123 reads lr8/a1/data/a1-fibre-<t>_o1-2-3-4-5-6-7-8.m, t = 10, 20
  'e8i-lr8c1-c1qi-c' => ['e8i-s0-lr-levi-reduce-A', 'e8i-s0-lr-levi-reduce-B', 'e8i-lr8-a1-fibre-t10', 'e8i-lr8-a1-fibre-t20'],
  # check-c1.wls l.155 reads results/<name>/out/levi-S<orbit>-result.m and logs/<name>.log of the four tasks of tasks.tsv (levi-S4 among them)
  'e8i-lrc1-check-c1' => ['e8i-lrc1-levi-S4'], 'e8i-lr8c1-check-c1-rerun' => ['e8i-lrc1-levi-S4'],
  # steps156-c.wls l.109 and steps156-d.wls l.28 read every bounds file enc-*.m of c1-node, c1-cub, c1-quint, c1-a3, c1-a4 (FileNames)
  (map { $_ => ['e8i-lr8c1-c8n-b', 'e8i-lr8c1-cub-b-t5', 'e8i-lr8c1-c1qi-b-t5', 'e8i-lr8c1-a3-b-t5', 'e8i-lr8c1-c1a4-b'] }
     qw(e8i-lr8c1-steps156-c-final e8i-lr8c1-steps156-d-final)),
);
# ROUND 4: a1-table reads the files named by its ARGUMENTS (NBFILE = lr8/a1/data/a1-fibre-20_o1-2-3-4-5-6-7-8.m, CHARTFILE =
# lr8/a1/data/a1-charts.m; a1-table.wls l.1, 9-13 of the original: args = Rest[$ScriptCommandLine]), which no scan of the code could
# see (pkg-fix/round4/argreads.pl: the only argument reads of other entries' outputs; the second regeneration printed both as STALE
# READS of a1-table; the two files regenerate byte-identically, a372d5d5 and 6685336d)
$ADD_DEPS_R3{'e8i-lr8-a1-table'} = [@{$ADD_DEPS_R3{'e8i-lr8-a1-table'} // []}, 'e8i-lr8-a1-fibre-t20', 'e8i-lr8-a1-charts'];
# ROUND 4: fv-cmp.wls l.35-43 of the original compares the a1 symmetry-norm files of record LR8/a1/data/<f> (every field but the
# seconds) with its fix-verify copies; the private rerun of round 4 printed the STALE READ (the round-3 basename scan had listed it and
# it was wrongly set aside as a read of the copies)
$ADD_DEPS_R3{'e8i-lr8-fv-cmp'} = [@{$ADD_DEPS_R3{'e8i-lr8-fv-cmp'} // []}, 'e8i-lr8-a1-sym-norm-A', 'e8i-lr8-a1-sym-norm-E45-403o2', 'e8i-lr8-a1-sym-norm-E56-203'];
for my $k (keys %ADD_DEPS_R3) { my %u; $ADD_DEPS{$k} = [grep { !$u{$_}++ } @{$ADD_DEPS{$k} // []}, @{$ADD_DEPS_R3{$k}}]; }
# pkg-fix (review MINOR-2): FALSE WRITERS of the inventory's G rows (static-scan or mtime attributions; each checked in the code and against
# the original modification times, pkg-fix/audit/writers-mtime.txt): the entry reads the file or writes another one.  Dropped from
# outputs-e8i.tsv and from the producers used for the pin dependencies.  [tag, regex on the project path]
my @FALSE_W = (
  ['e8i-lr8-a1-charts-E7', qr{^work/route2e8/lr8/a1/data/a1-charts\.m$}],               # mode E7 writes data/a1-charts-E7.m only (a1-charts.wls l.189)
  ['e8i-lr8-a1-levi-B', qr{^work/route2e8/lr8/a1/data/a1-levi-7-1-6-8\.m$}],             # its pilot 5,2,4 writes a1-levi-5-2-4.m (a1-levi.wls l.14, 152)
  ['e8i-lr8-e8a2-gapn', qr{^work/route2e8/lr8/a2/data/e8a2-quad-a4-set2\.m$}],           # reads it (e8a2-gapn.wls l.116)
  ['e8i-lr8d4-d12-c-4', qr{^work/route2e8/lr8d4/d12/data/d12-a\.m$}],                    # reads it (d12-c.wls l.39); writes d12.m
  ['e8i-lr8d4-d3a4-c', qr{^work/route2e8/lr8d4/d3-a4/data/local-p7\.m$}],                # d3a4-c.wls does not name local-p7 (d3a4-b.wls l.459 writes it)
  ['e8i-lr8d5-loc-a', qr{^work/route2e8/lr8d5/w5-loc/data/loc-b\.m$}],                   # reads it (loc-a.wls l.56)
  ['e8i-lr8d5-loc-d', qr{^work/route2e8/lr8d5/w5-loc/data/loc\.m$}],                     # reads it (loc-d.wls l.11)
  ['e8i-lr8d5-rep-b', qr{^work/route2e8/lr8d5/w5-rep/data/rep-paths\.m$}],               # reads it (rep-b.wls l.17); rep-a.wls l.377 writes it
  ['e8i-lr8d5-rep-table', qr{^work/route2e8/lr8d5/w5-rep/data/rep\.m$}],                 # reads it (rep-table.wls l.8); writes rep-table.txt
  ['e8i-lr8d5-w8r-e', qr{^work/route2e8/lr8d5/w5-rest/data/rest\.m$}],                   # reads it (w8r-e.wls l.30); w8r-b.wls l.614 writes it
  ['e8i-lr8m6-jet-asm-1', qr{^work/route2e8/lr8m6/m6-jet/data/(curve-pts|num0|upts)\.m$}],   # reads them (jet-asm.wls l.14-20)
  # asm8-a.wls writes only <out>/e8-enclosures-t5.m and e8-enclosures-compact-t5.m (l.470, 518); the final/ folders were assembled before
  # the runs of record (original mtimes 1.6-5.2 h before them) and are read, not written; the K14-K18 results are bind-s3's (714 s after)
  ['e8i-lr8c1-asm8-a', qr{^work/route2e8/lr8c1/c1-asm/(final|dev/bundle-sim)/}],
  ['e8i-lr8c1-asm8-a-bundle-S3', qr{^work/route2e8/lr8c1/post-s3/bind/(asm/final|controls)/}],
  # ROUND 5 (stage C, MINOR-1): vv-sample.wls writes no reviewed-sha256.txt (no write call names it); the file is the v-ver reviewer's
  # own record of 15 Oct ("the sha256 of the 134 reviewed files", v-ver/REPORT.txt l.286); no packaged script reads it
  ['e8i-lr8c1-vv-sample', qr{^work/route2e8/lr8c1/v-ver/reviewed-sha256\.txt$}],
);
sub falseW { my ($t, $p) = @_; for my $f (@FALSE_W) { return 1 if $f->[0] eq $t && $p =~ $f->[1]; } return 0; }
# the run-list entry of the CRT check: the bundle script e8coef-crt.wls in an unpack of scripts/e8-coef-v1.tar.gz (the original unpack
# SCRATCH:rd2/e8-coef), its 12 coordinate files read from the copy-back cluster/e8-run1/e8-coef in place (read aliases)
my %REL_S = ('e8i-run1-checks-crt-desktop' => 'route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/e8coef-crt.wls');
my %TREE_S = ('e8i-run1-checks-crt-desktop' => 'route2e8/run1-checks/rd2/e8-coef');
# e8-notes-k ran as work/route2e8/notes/e8-notes-k.wls inside the tree o2/notes/chk of o2-records.tar.gz (O2 README section 6, step 4)
my %VREL = ('work/route2e8/o2/notes/chk/e8-notes-k.wls' => 'route2e8/notes/e8-notes-k.wls');
# the output folders of record that a script writes under a virtual name other than its archived folder (for compare-e8i.pl)
my %OUTMAP = ('route2e8/notes/data/' => 'route2e8/o2/notes/chk/data/');
# extra libraries and data from bundle members and tree tarballs (origin, rel)
my @EXTRA_L = (["$K1X\::e8-k1x/work/route2e8/k1x/e8k1x-lib.wl", 'bundles/e8-k1x/work/route2e8/k1x/e8k1x-lib.wl'],
  ["$COEF1\::e8-coef/work/route2e8/coef/e8coef-lib.wl", 'route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/e8coef-lib.wl'],
  ["$COEF1\::e8-coef/work/route2e8/coef/e8weights.wl", 'route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/e8weights.wl'],
  ["$S114T\::s114-tree/work/route2e8/thim/e8thimble.wl", 'route2e8/thim/e8thimble.wl'],
  ["$S114T\::s114-tree/work/route2e8/coef/e8weights.wl", 'route2e8/coef/e8weights.wl']);
my @EXTRA_D = (
  (map { ["$K1X\::e8-k1x/work/$_", "data/bundles/e8-k1x/work/$_"] } qw(eki/data/e8lg-clustersp.m eki/data/e8lg-fix.m eki/data/e8lg-frame.m
     eki/data/e8lg-k2.m eki/data/e8lg-mkformula.m eki/data/e8lg-rays.m e6i/data/e6lg-clusters.m e6i/data/e6lg-fix.m)),
  ["$K1X\::e8-k1x/work/TCWORK-ROOT.txt", 'data/bundles/e8-k1x/work/TCWORK-ROOT.txt'],
  (map { ["$COEF1\::e8-coef/work/route2e8/coef/data/$_", "data/route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/$_"] } qw(e8-bound.m e8-size.m)),
  ["$COEF1\::e8-coef/work/TCWORK-ROOT.txt", 'data/route2e8/run1-checks/rd2/e8-coef/work/TCWORK-ROOT.txt'],
  ["$S114T\::s114-tree/work/route2e8/thim/data/e8thim-input.m", 'data/route2e8/thim/data/e8thim-input.m'],
  ['scripts/e8-track.tar.gz::e8-track/work/route2e8/track/data/e8op-slopes-d.m', 'data/route2e8/o2/inputs/e8-track/e8-track/work/route2e8/track/data/e8op-slopes-d.m'],
  ['work/route2e8/s211/s211-records.tar.gz::fix/s2/screen.pl', 'data/route2e8/o2/inputs/s211rec/fix/s2/screen.pl'],
  [$CLASSES_TB, 'data/project/cluster/e8-thim-classes-back.tar.gz'],
  ['work/MANIFEST.sha256', 'data/MANIFEST.sha256'],
  # tamper.pl, the one-byte tool of the s212 driver: beside the driver (it runs perl "$D/tamper.pl") and its verbatim copy (the manifest hash)
  ['work/route2e8/o2/s212/tamper.pl', 'route2e8/o2/s212/tamper.pl'], ['work/route2e8/o2/s212/tamper.pl', 'data/route2e8/o2/s212/tamper.pl'],
  # the s212 driver's phase-1 log of record (an output of the driver entry, compared by compare-e8i.pl)
  ['work/route2e8/o2/s212/logs/s212-run.log', 'data/route2e8/o2/s212/logs/s212-run.log'],   # the archive list of work/ (read by m6 asm-a S10 and m6B-num; found by the smoke run of asm-a)
  ['SCRATCH:rd2/e8-coef/work/route2e8/coef/data/e8-coef.m', 'data/route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/e8-coef.m'],
  # (round 3, F4) the reference class 5 L8 of e8i-o4-t2-full: the run of record read SCRATCH:e8o4/tfull/classes/e8thim-class-5-L8.m
  # (13881d2e...), a byte copy of the bundle's reference class (o4 README: "the shipped reference 5 L8 (13881d2e...)"); the inventory
  # listed only 5 L18 of test-inputs/ (the folder of the project holds only that one), so the package had no 5 L8
  ['scripts/e8-thim-classes.tar.gz::e8-thim-classes/work/route2e8/thim/data/e8thim-class-reference-5-L8.m', 'data/route2e8/o4/test-inputs/e8thim-class-5-L8.m'],
);
{ my $s = tarsha("$PROJ/scripts/e8-thim-classes.tar.gz", 'e8-thim-classes/work/route2e8/thim/data/e8thim-class-reference-5-L8.m');
  die "the reference class 5 L8 is not 13881d2e...\n" unless $s eq '13881d2e5ab7e63d260bdac127d077ef358b1bcafef964d022170aba291dcb83';
  my $o = "$SCR/e8o4/tfull/classes/e8thim-class-5-L8.m"; die "SCRATCH:e8o4/tfull/classes/e8thim-class-5-L8.m differs from the reference class\n" if -f $o && sha($o) ne $s; }
# bundle-internal copies of scripts/data: name aliases to the shared data (pkgData) when byte-identical (checked below)
my @PDATA_ALIAS = (['bundles/e8-k1x/scripts/data/', "$K1X\::e8-k1x/scripts/data/", ['e8/e8-group-data.m', 'e6/e6-group-data.m']],
  ['route2e8/run1-checks/rd2/e8-coef/scripts/data/', "$COEF1\::e8-coef/scripts/data/", ['e8/e8-group-data.m', 'e8/e8-orbits.m']],
  ['scripts/data/', "$S114T\::s114-tree/scripts/data/", ['e8/e8-group-data.m', 'e8/e8-orbits.m']]);
# arguments: machine paths -> the tokens the header expands (@project, @scratchpad, @classes); "-x" -> "(-x)" (wolframscript)
sub mapArg { my $a = shift;
  return "($a)" if $a =~ /^-/;
  for my $pre ('', $a =~ /^([A-Za-z][A-Za-z0-9]*=)/ ? ($1) : ()) {
    next unless index($a, $pre) == 0; my $v = substr($a, length $pre);
    if ($v eq $ROOTP || index($v, "$ROOTP/") == 0) { return $pre . '@project' . substr($v, length $ROOTP); }
    if ($v eq $ROOTSP || index($v, "$ROOTSP/") == 0) { return $pre . '@scratchpad' . substr($v, length $ROOTSP); }
    if (index($v, $TCLOCAL) == 0) { return $pre . '@classes' . substr($v, length $TCLOCAL); } }
  return $a; }

# ======================================================================================================================================
# read the inventory
# ======================================================================================================================================
open my $fh, '<:raw', $INV or die "no inventory\n"; my $hd = <$fh>; $hd =~ s/\r?\n\z//;
die "inventory header differs\n" unless $hd eq join("\t", @COLS);
my (@rows, %S, @Sorder);
while (my $l = <$fh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*$/; my @f = split /\t/, $l, -1; die "columns: $l\n" unless @f == 15;
  my %r; @r{@COLS} = @f; push @rows, \%r; if ($r{kind} eq 'S') { $S{$r{tag}} = \%r; push @Sorder, $r{tag}; } }
close $fh;
sub relOf { my $o = shift;
  return $1 if $o =~ m{^work/(.+)$}; return "project/$o" if $o =~ m{^cluster/}; return "scratchpad/$1" if $o =~ m{^SCRATCH:(.+)$};
  return "project/$o"; }
# the [tc-launch] line of a log: script name and arguments (split at ", " as tc-launch prints a list)
sub launchOf { my $f = shift; my $t = slurp($f); $t =~ s/\r//g;
  my ($ln) = grep { /^\[tc-launch\] running / } split /\n/, $t; return undef unless defined $ln;
  $ln =~ /^\[tc-launch\] running (\S+) with args \{(.*)\} under a hard limit of (\d+) s/ or die "tc-launch line: $ln\n";
  my ($sc, $as, $lim) = ($1, $2, $3); my @a = $as eq '' ? () : split /, /, $as, -1; return [$sc, \@a, $lim]; }
sub verdictOf { my $txt = shift; $txt =~ s/\r//g; my @l = split /\n/, $txt, -1;
  my ($np, $nf) = (scalar(grep { /^PASS/ } @l), scalar(grep { /^FAIL/ } @l));
  my @m = ($txt =~ /(ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT)/g);
  my $v = @m ? $m[-1] : '';
  if ($v eq '') { my @a = ($txt =~ /(ABNORMAL END)/g); $v = $a[-1] // ''; }
  if ($v eq '') { my @s = grep { /^SUMMARY|^checks passed [0-9]+, failed [0-9]+|; checks passed [0-9]+, failed [0-9]+/ } @l;
    if (@s) { my $x = $s[-1]; $x =~ s/[ \t]+/ /g; $x =~ s/ *\[[0-9.]* s\] *$//; $x =~ s/ *\([0-9.]* s\) *$//; $x =~ s/[;,]? *[0-9.]+ s *$//; $v = substr($x, 0, 100); } }
  $v = 'no verdict line' if $v eq '';
  return ($v, $np, $nf); }

# ======================================================================================================================================
# the entries
# ======================================================================================================================================
my (%E, @Eorder, @records);
for my $t (@Sorder) { my $r = $S{$t};
  if ($TO_RECORD{$t}) { push @records, [$r->{path}, $TO_RECORD{$t}], [$r->{final_log}, "$TO_RECORD{$t}: its log of record"]; next; }
  next if $FOLDED{$t};
  my %e = (tag => $t, origin => $r->{path}, flog => $r->{final_log}, where => $r->{where}, time => $r->{time_s}, note => '',
           deps => [grep { $_ ne '' } split /,/, $r->{deps}]);
  $e{rel} = $REL_S{$t} // relOf($r->{path}); $e{tree} = $TREE_S{$t} // '';
  if ($r->{path} =~ /\.sh$/) { $e{args} = []; $e{limit} = 0; $e{bash} = 1; }
  else { my $L = launchOf("$PROJ/$r->{final_log}") or die "$t: no tc-launch line in $r->{final_log}\n";
    $e{args} = [map { mapArg($_) } @{$L->[1]}]; $e{limit} = $L->[2]; }
  $E{$t} = \%e; push @Eorder, $t; }
for my $a (@ADD) { my ($t, $o, $rel, $args, $lim, $flog, $deps, $where, $time, $note) = @$a;
  my %e = (tag => $t, origin => $o, rel => $rel // relOf($o), args => $args, limit => $lim, flog => $flog, deps => [@$deps], where => $where,
           time => $time, note => $note, tree => '', added => 1);
  $e{bash} = 1 if ($rel // $o) =~ /\.sh$/;
  $e{tool} = 1 if $o =~ /^TOOL:/;
  if (!defined $time && $flog ne '') { my $lt = slurp("$PROJ/$flog"); $lt =~ s/\r//g; $e{time} = $1 if $lt =~ /run time ([0-9.]+) s/; $e{time} //= 0; }
  if (!$e{bash} && $flog ne '') { my $L = launchOf("$PROJ/$flog"); die "$t: no tc-launch line in $flog\n" unless $L;   # cross-check of the arguments
    my @oa = @{$L->[1]}; my @want = map { my $x = $_; $x =~ s{^(datadir|outdir|ckptdir|root)=$STANAGE/e8-lr-c1}{$1=\@project/cluster/e8-lr-c1}; $x } @oa;
    @want = map { mapArg($_) } @want;
    die "$t: arguments @{$args} differ from the original @want\n" unless join("\x01", @want) eq join("\x01", @$args); }
  $E{$t} = \%e; push @Eorder, $t; }
for my $k (sort keys %ADD_DEPS) { die "ADD_DEPS: $k is not an entry\n" unless $E{$k}; for my $d (@{$ADD_DEPS{$k}}) { die "ADD_DEPS: $k <- $d: not an entry\n" unless $E{$d}; } }
for my $f (@FALSE_W) { die "FALSE_W: $f->[0] is not an entry\n" unless $E{$f->[0]}; }
for my $t (@Eorder) { my $e = $E{$t}; my %d = map { $_ => 1 } @{$e->{deps}}, @{$ADD_DEPS{$t} // []};
  for my $x (keys %d) { if ($FOLDED{$x}) { delete $d{$x}; $d{$FOLDED{$x}} = 1 unless $FOLDED{$x} eq $t; } }
  my @drop = grep { !$E{$_} } keys %d; delete @d{@drop}; $e->{dropdeps} = [sort @drop];
  $e->{deps} = [sort keys %d]; }
# PIN DEPENDENCIES (the audit "every pinned input's producer is a dependency"): a full sha256 in the text of an entry's script or of a library
# of its agent folder that is the sha256 of an original output (a G row) makes the output's producer a dependency of the entry; where that
# would close a cycle, the output is read from the shipped original by every script instead (an automatic V row).  The inventory's
# dependencies came from the reads of a static scan and the mtimes; these come from the pins.
my (@AUTO_V, @PINDEP);
{ my %gsha;
  for my $r (@rows) { next unless $r->{kind} eq 'G'; my $f = "$PROJ/$r->{path}"; next unless -f $f;
    push @{$gsha{sha($f)}}, [$r->{path}, [grep { $E{$_} && !falseW($_, $r->{path}) } split /,/, $r->{producer}]]; }
  my %libsOf; for my $r (@rows) { next unless $r->{kind} eq 'L'; my $rel = relOf($r->{path}); push @{$libsOf{agentOf($rel)}}, "$PROJ/$r->{path}"; }
  sub agentOf { my $rel = shift; return $1 if $rel =~ m{^(route2e8/[^/]+/[^/]+)/}; return $1 if $rel =~ m{^(bundles/[^/]+)/}; return $1 if $rel =~ m{^(project/cluster/[^/]+)/};
    return $1 if $rel =~ m{^([^/]+)/}; return ''; }
  sub reach { my ($from, $to, $seen) = @_; return 1 if $from eq $to; return 0 if $seen->{$from}++; for my $d (@{$E{$from}{deps}}) { return 1 if reach($d, $to, $seen); } return 0; }
  for my $t (@Eorder) { my $e = $E{$t}; next if $e->{tool} || $e->{bash};
    my $o = $e->{origin}; my $txt;
    if ($o =~ m{^(.+?)::(.+)$}) { open my $h, '-|', 'tar', '--force-local', '-xzf', "$PROJ/$1", '-O', $2 or die; binmode $h; local $/; $txt = <$h>; close $h; }
    else { $txt = slurp("$PROJ/$o"); }
    $txt .= slurp($_) for @{$libsOf{agentOf($e->{rel})} || []};
    my %seenH;
    for my $h ($txt =~ /(?<![0-9a-f])([0-9a-f]{64})(?![0-9a-f])/g) { next if $seenH{$h}++; next unless $gsha{$h};
      for my $g (@{$gsha{$h}}) { my ($p, $prods) = @$g; next if grep { $_ eq $t } @$prods;
        for my $q (@$prods) { next if grep { $_ eq $q } @{$e->{deps}};
          if (reach($q, $t, {})) { (my $vr = relOf($p)) =~ s{^project/}{project/}; push @AUTO_V, [$vr, "$t pins $p, written by $q, which depends on $t"]; next; }
          push @{$e->{deps}}, $q; push @PINDEP, "$t <- $q (pins " . substr($h, 0, 8) . " $p)"; } } }
    $e->{deps} = [sort { $a cmp $b } do { my %u; grep { !$u{$_}++ } @{$e->{deps}} }]; } }
push @VERBATIM, map { $_->[0] } @AUTO_V;
# layers (acyclic check)
my %layer; my $guard = 0;
sub layerOf { my ($t, $seen) = @_; return $layer{$t} if defined $layer{$t}; die "dependency cycle at $t\n" if $seen->{$t}++;
  my $m = -1; for my $d (@{$E{$t}{deps}}) { my $l = layerOf($d, $seen); $m = $l if $l > $m; } delete $seen->{$t}; return $layer{$t} = $m + 1; }
layerOf($_, {}) for @Eorder;
# expected outcomes (from the original logs, the rule of scripts/run-all.sh; bash entries: exit code and a line)
for my $t (@Eorder) { my $e = $E{$t};
  if ($e->{tool}) { $e->{expect} = 'ALL CHECKS PASSED;fail=0'; next; }
  my $lt = slurp("$PROJ/$e->{flog}"); $lt =~ s/\r//g;
  if ($t eq 'e8i-o2-s212-run') { $e->{expect} = 'exit=0;line=s212-run.sh + s212-compare.wls: ALL CHECKS PASSED'; next; }
  if ($e->{bash}) { my ($first) = grep { /^VERDICT:/ } split /\n/, $lt; die "$t: no VERDICT line\n" unless defined $first;
    $first =~ s/ --.*$//; $e->{expect} = ($first =~ /NOT CERTIFIED/ ? 'exit=1' : 'exit=0') . ";line=$first"; next; }
  my ($v, $np, $nf) = verdictOf($lt); $e->{expect} = "$v;fail=$nf"; }
# limits (the user's decision R3 of 20 Oct 2026, E7's rule): limit = max(600, 2 x the logged time) rounded up to a multiple of 60 s; the ten
# Q13 long runs 7200 s; rays3-closed 600 s (it is not a Q13 run: logged 22.6 s; the laptop's 7200 was its original limit)
my %LIMIT_FIX = ('e8i-eki-e8lg-rays3-closed' => 600);
for my $t (@Eorder) { my $e = $E{$t}; next if $e->{bash};
  $e->{origlimit} = $e->{limit};
  if ($LONG{$t}) { $e->{limit} = $LONG{$t}; $e->{class} = 'long'; next; }
  if ($LIMIT_FIX{$t}) { $e->{limit} = $LIMIT_FIX{$t}; $e->{class} = 'short'; next; }
  my $tw = 2 * ($e->{time} || 0); my $lim = $tw > 600 ? $tw : 600; $lim = 60 * int(($lim + 59.999999) / 60); $e->{limit} = $lim; $e->{class} = 'short'; }
for my $t (@Eorder) { my $e = $E{$t}; $e->{class} //= $e->{tool} ? 'tool' : 'bash'; }

# ======================================================================================================================================
# pkg-list.txt
# ======================================================================================================================================
my @out; my (%done, %dTarget);
push @out, <<'EOT';
# pkg-list.txt -- what pack-e8i.pl puts into scripts/e8-iritani.  Generated by tools/mk-lists.pl from the inventory of the E8 Iritani chain
# (e8pk/inv/INVENTORY.tsv, 20 Oct 2026) and the user's decisions Q1-Q15 / D5.  Origins are relative to the project folder (work/...,
# cluster/..., scripts/...); SCRATCH:<x> = the session scratchpad of the E8 workflows; <tarball>::<member> = a member of a project tarball;
# TOOL:<x> = a tool written for the package (tools/<x>).  <rel> = the origin relative to work/ (other project paths: project/<path>).
#   S  <origin> [-> <rel>] [pairs=a,b] [verbatim=p1,p2] [tree=<rel>] [vrel=<rel>] [verblogs=1] [allverb=1]
#        runnable script: package header + path rewrites -> e8-iritani/<rel>; its verbatim copy -> e8-iritani/data/<rel>.  tree = the folder of
#        an unpacked bundle it ran in (TCWork = <tree>/work); vrel = the virtual location of the script as it ran (default <rel>);
#        verblogs = reads the ORIGINAL final logs and the other .log/.txt/.sha256 files (READMEs, REPORTs, sha256 lists, copies), never the
#        original of a declared output of an entry (R1, R1'); allverb = every read from the shipped originals
#   L  <origin> [-> <rel>] [pairs=..]              library loaded with Get: path rewrites, no header -> e8-iritani/<rel>; verbatim copy in data/
#   D  <origin> [-> <target>] [twin=o1,..]         data, verbatim -> e8-iritani/data/<rel> (or <target>, relative to e8-iritani)
#   T  <origin> [exclude=sub1,..]                  tree, verbatim -> e8-iritani/data/<rel>/
#   X  <origin> [-> <target>]                      record, verbatim, not run -> e8-iritani/<rel> (or <target>)
#   C  <origin> [note=<word>]                      CITED IN PLACE, not copied: cited/<name>.sha256 (sha256sum list, paths relative to the project)
#   F  <work folder>                               the in-place fallback area of a work/ folder: cited/fallback-<name>.sha256 (every file)
#   V  <rel or rel-prefix/>                        read from the shipped copy by EVERY script (header list pkgVerbatim)
#   P  <scripts/data/...>                          shared data read through pkgData = scripts/data (not copied; checked there)
#   M  <scratchpad prefix> <rel prefix>            the scratchpad map of the header (paths of the original runs in the session scratchpad)
#   A  <rel prefix> <rel prefix | pdata:<path>>    a name alias of the header (reads and writes)
#   R  <rel> <rel>                                 a read alias (a byte copy that the archive omitted -> its archived original, same sha256)
#   I  <rel prefix> <project path prefix>          read in place from the project (read only; covered by a cited list)
#   W  <rel prefix>                                the in-place fallback: a file of the folder not shipped is read from <project>/work in place
EOT
push @out, "# ---------------------------------------------------------------- global verbatim reads (pkgVerbatim of every script)\n";
push @out, "V $_\n" for @VERBATIM;
push @out, "# ---------------------------------------------------------------- shared data (scripts/data)\n";
for my $r (@rows) { next unless $r->{kind} eq 'D' && $r->{path} =~ m{^scripts/data/}; next if $done{"P $r->{path}"}++; push @out, "P $r->{path}\n"; }
for my $p ('scripts/data/e6/e6-group-data.m') { push @out, "P $p\n" unless $done{"P $p"}++; }
# SHARED-DATA READ TARGETS (round 3 of pkg-fix, regeneration failures F1/F2: lr-nodes and lr-levi-orbits read scripts/data/e7/, which no D row
# named, so the runtime copy lacked it): every scripts/data/<folder>/<file> that the code of an S or L row names -- literal paths, and the
# computed group-data name "/scripts/data/e" <> T <> "/e" <> T <> "-group-data.m" (eklg-*.wls, e8k1-patterns.wls; T = 6, 7, 8) -- and then
# EVERY file of each folder that holds a target (a script may build other names in it, e.g. pkgData <> "/x.m").  The packer's --runtime
# copies those folders whole; tools/pdata-e8i.sha256 lists every P row with the sha256 of PROJECT/scripts/data, and run-par-e8i.pl checks
# it before the first run (the runtime copy and the project's file must both have that sha256).
my (%PT, @PSHA);
{ my @src = map { $_->{path} } grep { $_->{kind} =~ /^[SL]$/ } @rows; push @src, map { $_->[0] } @EXTRA_L;
  for my $o (@src) { my $txt;
    if ($o =~ m{^(.+?)::(.+)$}) { open my $h, '-|', 'tar', '--force-local', '-xzf', "$PROJ/$1", '-O', $2 or die "tar $o\n"; binmode $h; local $/; $txt = <$h>; close $h; }
    elsif ($o =~ m{^SCRATCH:(.+)$}) { $txt = slurp("$SCR/$1"); } else { $txt = slurp("$PROJ/$o"); }
    $PT{"scripts/data/$1/$2"} = 1 while $txt =~ m{scripts/data/([A-Za-z0-9_]+)/([A-Za-z0-9_.+-]+\.(?:m|wl|mx|txt))}g;
    if ($txt =~ m{/scripts/data/e"\)? <> ToString\[\w+\] <> "/e" <> ToString\[\w+\] <> "-group-data\.m"}) { $PT{"scripts/data/e$_/e$_-group-data.m"} = 1 for 6, 7, 8; } }
  my %pdirs; for my $p (keys %PT, grep { /^scripts\/data\// } map { substr($_, 2) } grep { /^P / } keys %done) { $pdirs{(split m{/}, $p)[2]} = 1; }
  for my $d (sort keys %pdirs) { my $dir = "$PROJ/scripts/data/$d"; die "shared data folder $dir not found\n" unless -d $dir;
    find({ no_chdir => 1, wanted => sub { return unless -f $_; (my $rel = $File::Find::name) =~ s{\A\Q$PROJ\E/}{}; $PT{$rel} = 1; } }, $dir); }
  for my $p (sort keys %PT) { die "shared data read target $p not found in the project\n" unless -f "$PROJ/$p"; push @out, "P $p\n" unless $done{"P $p"}++; }
  for my $p (sort map { substr($_, 2) } grep { /^P / } keys %done) { push @PSHA, sha("$PROJ/$p") . "  $p\n"; } }
spit("$T/pdata-e8i.sha256", join('', @PSHA));
push @out, "# ---------------------------------------------------------------- the header's path tables\n";
push @out, "M $_->[0] $_->[1]\n" for @SPMAP;
push @out, "A $_->[0] $_->[1]\n" for @ALIAS;
for my $pa (@PDATA_ALIAS) { my ($rp, $tm, $files) = @$pa; my ($tb, $mp) = split /::/, $tm;
  for my $f (@$files) { my $s1 = tarsha("$PROJ/$tb", "$mp$f"); my $s2 = sha("$PROJ/scripts/data/$f");
    die "the bundle copy $tm$f differs from scripts/data/$f\n" unless $s1 eq $s2;
    push @out, "A $rp$f pdata:$f\n"; } }
push @out, "I $_->[0] $_->[1]\n" for @INPLACE;
push @out, "W $_/\n" for @FALLBACK;
my @RALIAS;
for my $d (@OMIT) { my $t = slurp("$PROJ/work/route2e8/$d/OMITTED.txt"); $t =~ s/\r//g;
  for my $l (split /\n/, $t) { next unless $l =~ /^([0-9a-f]{64})  (\d+)  \.\/(\S+)  = \.\/(\S+)\s*$/; my ($s, $b, $c, $o) = ($1, $2, $3, $4);
    push @RALIAS, ["route2e8/$d/$c", "route2e8/$d/$o", $s]; } }
# the CRT check's 12 coordinate files: the copy-back's, read in place (checked equal to the original unpack's)
{ my $cd = "$PROJ/cluster/e8-run1/e8-coef/work/route2e8/coef/data"; opendir my $dh, $cd or die; my @cf = sort grep { /^coord-p\d+\.m$/ } readdir $dh; closedir $dh;
  die "expected 12 coordinate files, found " . scalar(@cf) . "\n" unless @cf == 12;
  for my $f (@cf) { my $s = sha("$cd/$f"); my $o = "$SCR/rd2/e8-coef/work/route2e8/coef/data/$f";
    die "the original unpack's $f differs from the copy-back's\n" if -f $o && sha($o) ne $s;
    push @RALIAS, ["route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/$f", "project/cluster/e8-run1/e8-coef/work/route2e8/coef/data/$f", $s]; }
  my $b = "$PROJ/cluster/e8-run1/e8-coef/work/route2e8/coef/data/e8-coef.m"; my $o = "$SCR/run1/e8-coef/work/route2e8/coef/data/e8-coef.m";
  die "SCRATCH:run1's e8-coef.m differs from the copy-back's\n" if -f $o && sha($o) ne sha($b);
  push @RALIAS, ['route2e8/run1-checks/run1/e8-coef/work/route2e8/coef/data/e8-coef.m', 'project/cluster/e8-run1/e8-coef/work/route2e8/coef/data/e8-coef.m', sha($b)]; }
# (round 3, F3) work/TCWORK-ROOT.txt, the marker of the work/ root: the pinned unrewritten e8-def.wl that e8-s214b reruns from its copies in
# out/ (data/startcopy) locates work/ by its [work] location block; no folder above the copies holds the marker, so the block falls back to
# Global`TCWork (the header's virtual @project/work) and requires TCWork/TCWORK-ROOT.txt.  In the run of record the copies lay in the O2
# tree SCRATCH:o2/dev/work/route2e8/o2/s214/data/startcopy, and the walk found SCRATCH:o2/dev/work/TCWORK-ROOT.txt (de73633b..., the
# project's marker).  The read alias makes the virtual marker resolve to the shipped byte copy of the k1x bundle (same sha256); no real file
# named TCWORK-ROOT.txt is added, so no unrewritten code is ever located in data/ or out/ (it would write there).
{ my $m = sha("$PROJ/work/TCWORK-ROOT.txt"); die "work/TCWORK-ROOT.txt differs from the k1x bundle's copy\n" unless $m eq tarsha("$PROJ/$K1X", 'e8-k1x/work/TCWORK-ROOT.txt');
  my $o = "$SCR/o2/dev/work/TCWORK-ROOT.txt"; die "the O2 tree's TCWORK-ROOT.txt differs from the project's\n" if -f $o && sha($o) ne $m;
  push @RALIAS, ['TCWORK-ROOT.txt', 'bundles/e8-k1x/work/TCWORK-ROOT.txt', $m]; }
# (round 3, systematic part (a)) e8-notes-k.wls sees itself at its virtual name route2e8/notes/e8-notes-k.wls (VREL) and hashes itself
# there; the verbatim copy is shipped at its archived place route2e8/o2/notes/chk/e8-notes-k.wls (the regeneration printed MISSING and
# recorded "script sha256 missing" in data/e8-notes-k.m, where the run of record has a981270f...)
{ my $s = sha("$PROJ/work/route2e8/o2/notes/chk/e8-notes-k.wls"); push @RALIAS, ['route2e8/notes/e8-notes-k.wls', 'route2e8/o2/notes/chk/e8-notes-k.wls', $s]; }
push @out, "R $_->[0] $_->[1] $_->[2]\n" for @RALIAS;
push @out, "# ---------------------------------------------------------------- runnable scripts (one row per script; the run list has the arguments)\n";
my %scriptRow;
for my $t (@Eorder) { my $e = $E{$t}; next if $e->{tool}; my $o = $e->{origin}; my $key = "$o -> $e->{rel}"; next if $scriptRow{$key}++;
  my $x = "S $o"; $x .= " -> $e->{rel}" if $e->{rel} ne relOf($o);
  $x .= " pairs=$PAIRS{$o}" if $PAIRS{$o}; $x .= " tree=$e->{tree}" if $e->{tree} ne ''; $x .= " vrel=$VREL{$o}" if $VREL{$o};
  $x .= " verbatim=" . join(',', @{$SVERB{$o}}) if $SVERB{$o}; $x .= " verblogs=1" if $VERBLOGS{$o}; $x .= " allverb=1" if $ALLVERB{$o}; $x .= " norw=1" if $NORW{$o}; push @out, "$x\n"; }
# the scripts of the folded entries (run by their driver: s212-compare.wls by s212-run.sh) are packaged too, without a run-list line
for my $t (sort keys %FOLDED) { my $o = $S{$t}{path}; push @out, "S $o" . ($PAIRS{$o} ? " pairs=$PAIRS{$o}" : '') . "\n" unless $scriptRow{"$o -> " . relOf($o)}++; }
for my $k (keys %PAIRS) { die "pair for $k: no such script\n" unless grep { $E{$_}{origin} eq $k } @Eorder; }
for my $k (keys %SVERB) { die "SVERB for $k: no such script\n" unless grep { $E{$_}{origin} eq $k } @Eorder; }
for my $k (keys %VERBLOGS, keys %ALLVERB) { die "flag for $k: no such script\n" unless grep { $E{$_}{origin} eq $k } @Eorder; }
push @out, "# ---------------------------------------------------------------- libraries\n";
# the libraries of the remaining entries (libs.tsv of the inventory names the logs that load each library)
my %flog = map { $E{$_}{flog} => 1 } @Eorder;
{ (my $libs = $INV) =~ s{[^/]*$}{libs.tsv}; my $t = slurp($libs); $t =~ s/\r//g;
  for my $l (split /\n/, $t) { my ($o, $s8, $logs) = split /\t/, $l; next unless defined $o && $o ne '';
    my @lg = grep { $_ ne '' } split / /, ($logs // ''); my $used = grep { $flog{$_} } @lg;
    my $inScope = $o =~ m{^work/route2e8/} || $o =~ m{^cluster/e8-track-final/} || $o =~ m{^work/eki/};
    if (!$used && !$inScope) { push @out, "# L $o  (not loaded by a run-list entry: " . (@lg ? 'its loaders are records' : 'no loader') . ")\n"; next; }
    next if $done{"L $o"}++; push @out, "L $o\n"; } }
for my $x (@EXTRA_L) { push @out, "L $x->[0] -> $x->[1]\n"; }
push @out, "# ---------------------------------------------------------------- trees (verbatim; Q2)\n";
push @out, "T $_\n" for @TREES;
push @out, "# ---------------------------------------------------------------- cited in place, not copied (Q2, Q5, D-12; lists in e8-iritani/cited/)\n";
my %cited;
for my $r (@rows) { next unless $r->{kind} eq 'C'; my $o = $r->{path}; next if $NOT_CITED{$o};
  next if $o =~ m{^cluster/e8-lr-c1/} || $o =~ m{^cluster/e8-track-final/};   # inside the copied trees
  next if $o =~ m{^cluster/e8-pilots/e8-k1x/work/}; next if $o =~ m{^cluster/e8-run1/e8-sheet/work/};   # group rows: the folders are cited
  next unless -e "$PROJ/$o"; next if $cited{$o}++; push @out, "C $o\n"; }
for my $o ('cluster/e8-run1', 'cluster/e8-pilots', 'cluster/e8-thim-fix2', 'cluster/e8-thim-trk', 'cluster/e8-thim-trk-v2', 'cluster/e8-thim-trk-v3') {
  next if $cited{$o}; die "cited $o missing\n" unless -e "$PROJ/$o"; $cited{$o}++; push @out, "C $o\n"; }
# cited folders that contain other cited rows: keep only the outermost (pack-e8i.pl audits nesting)
{ my @cr = map { /^C (\S+)/ ? $1 : () } grep { /^C / } @out; my %inner; for my $a (@cr) { for my $b (@cr) { $inner{$a} = $b if $a ne $b && index($a, "$b/") == 0; } }
  @out = map { (/^C (\S+)\n\z/ && $inner{$1}) ? "# C $1  (inside the cited $inner{$1}: covered by its list)\n" : $_ } @out; delete $cited{$_} for keys %inner; }
push @out, "C $_ note=root-input\n" for @ROOT_INPUTS;
# the cross-tree files read in place (I rows): every file of the inventory under those prefixes that an entry reads
my @xfiles;
for my $r (@rows) { next unless $r->{kind} eq 'D'; my $o = $r->{path}; next if grep { $o =~ $_ } @DROP_D;
  my $rel = $o =~ m{^work/(.+)$} ? $1 : next;
  for my $ip (@INPLACE) { next unless index($rel, $ip->[0]) == 0 && $ip->[1] =~ m{^work/}; push @xfiles, $o unless grep { $_ eq $o } @xfiles; } }
push @out, "C $_ note=cross-tree\n" for sort @xfiles;
push @out, "# ---------------------------------------------------------------- the in-place fallback areas (cited lists of every file)\n";
push @out, "F work/$_\n" for @FALLBACK;
push @out, "# ---------------------------------------------------------------- data (inputs of the runs and the original outputs; verbatim)\n";
sub inTree { my $o = shift; for my $tr (@TREES) { return $tr if index($o, "$tr/") == 0; } return ''; }
sub citedIn { my $o = shift; for my $c (keys %cited) { return $c if $o eq $c || index($o, "$c/") == 0; } return ''; }
sub inplaceRel { my $rel = shift; for my $ip (@INPLACE) { return 1 if index($rel, $ip->[0]) == 0; } return 0; }
my $nDdrop = 0;
for my $r (@rows) { next unless $r->{kind} eq 'D' || $r->{kind} eq 'G'; my $o = $r->{path};
  next if $o =~ m{^scripts/data/}; next if $o =~ /::/;
  if (grep { $o =~ $_ } @DROP_D) { push @out, "# D $o  (a mis-resolved name of the static scan, not read: dropped)\n"; $nDdrop++; next; }
  if (my $tr = inTree($o)) { next; }
  if (my $c = citedIn($o)) { next; }
  my $rel = relOf($o);
  if (inplaceRel($rel)) { next; }
  if ($o =~ m{^(?:DictFileRed|SolFileE8Red)\.bin$} || $o =~ m{^roots/}) { next; }
  if (! -f "$PROJ/$o") { push @out, "# D $o  (not a file of the project: not shipped)\n"; next; }
  my $tgt = "data/$rel"; next if $dTarget{$tgt}++; push @out, "D $o\n"; }
for my $x (@EXTRA_D) { my ($o, $tgt) = @$x; next if $dTarget{$tgt}++; push @out, "D $o -> $tgt\n"; }
# the original outputs of the added entries that are not in the copied trees (the comparison references): the k1x outputs are cited in place
push @out, "# ---------------------------------------------------------------- records (verbatim, not run)\n";
for my $r (@rows) { next unless $r->{kind} eq 'X'; my $o = $r->{path};
  if ($o =~ m{^(.+?)::(.+)$}) { my ($tb, $m) = ($1, $2); (my $tbr = relOf($tb)) =~ s{\.tar\.gz$}{}; push @out, "X $o -> $tbr-member/$m\n" unless $done{"X $o"}++; next; }
  next if inTree($o) || citedIn($o) || ! -f "$PROJ/$o"; next if $done{"X $o"}++; push @out, "X $o\n"; }
push @out, "# ---- the runs that became records by the decisions Q1 and Q11 (script and log of record)\n";
for my $x (@records) { my ($o, $why) = @$x; next if $done{"X $o"}++; push @out, "X $o\n"; }
spit("$T/pkg-list.txt", join('', @out));

# ======================================================================================================================================
# maps-e8i.tsv (read by the header), mtimes-e8i.tsv
# ======================================================================================================================================
my @mp = ("# maps-e8i.tsv -- the path tables of the package header (generated by tools/mk-lists.pl).  kind<TAB>a<TAB>b:\n"
  . "#   ORIGP / ORIGSP  the project folder and the session scratchpad of the original runs (pkgMapStored maps stored paths from them)\n"
  . "#   M  scratchpad prefix -> rel prefix;  A  rel prefix -> rel prefix or pdata:<path> (name alias);  R  rel -> rel (read alias, a byte copy\n"
  . "#   = its original);  I  rel prefix -> project path prefix (read in place);  W  rel prefix (in-place fallback to <project>/work)\n");
push @mp, "ORIGP\t$ROOTP\t\n", "ORIGSP\t$ROOTSP\t\n";
push @mp, "M\t$_->[0]\t$_->[1]\n" for @SPMAP;
push @mp, "A\t$_->[0]\t$_->[1]\n" for @ALIAS;
for my $l (grep { /^A \S+ pdata:/ } @out) { my (undef, $a, $b) = split /\s+/, $l; push @mp, "A\t$a\t$b\n"; }
push @mp, "R\t$_->[0]\t$_->[1]\n" for @RALIAS;
push @mp, "I\t$_->[0]\t$_->[1]\n" for @INPLACE;
push @mp, "W\t$_/\t\n" for @FALLBACK;
spit("$T/maps-e8i.tsv", join('', @mp));
# mtimes: every file of the scope folders of route2e8 that the session scratchpad still holds (the original mtimes), else the project's
my %spOf = ('lr8' => 'lr8', 'lr8c1' => 'lr8c1', 'lr8c23' => 'lr8c23', 'lr8d4' => 'lr8d4', 'lr8d5' => 'lr8d5', 'lr8m6' => 'lr8m6', 's0' => 'e8s0');
my @mt = ("# mtimes-e8i.tsv -- rel<TAB>Unix time (s) of the last modification of the original file (the session scratchpad's copy, which keeps the\n"
        . "# original times; else the project's).  Read by pkgFileDate for a file read from the shipped copies (generated by tools/mk-lists.pl).\n");
my $nmt = 0;
for my $d (sort keys %spOf) { my $pd = "$PROJ/work/route2e8/$d"; my $sd = "$SCR/$spOf{$d}"; my %seenR;
  my @pf; find({ wanted => sub { push @pf, $File::Find::name if -f $_ }, no_chdir => 1 }, $pd);
  for my $f (sort @pf) { (my $sub = $f) =~ s{\A\Q$pd\E/}{}; my $sf = "$sd/$sub"; my $m = -f $sf ? (stat $sf)[9] : (stat $f)[9];
    push @mt, "route2e8/$d/$sub\t$m\n"; $seenR{$sub} = 1; $nmt++; }
  for my $ra (grep { index($_->[0], "route2e8/$d/") == 0 } @RALIAS) { (my $sub = $ra->[0]) =~ s{\Aroute2e8/\Q$d\E/}{}; next if $seenR{$sub};
    my $sf = "$sd/$sub"; next unless -f $sf; push @mt, "route2e8/$d/$sub\t" . (stat $sf)[9] . "\n"; $nmt++; } }
spit("$T/mtimes-e8i.tsv", join('', @mt));

# ======================================================================================================================================
# origlogs.txt, runs-e8i.txt, deps-e8i.tsv, outputs-e8i.tsv
# ======================================================================================================================================
my (@ol, @rl, @dl, @ou);
push @ol, "# origlogs.txt -- tag and the log of its original (final) run, relative to work/ (project files outside work/: project/<path>); copied\n"
        . "# verbatim to e8-iritani/logs-original/<path>.  A third column out:<rel> names where a bash driver writes the regenerated log of record\n"
        . "# (compared instead of the scheduler's log; also for the two verdict-recheck entries, which write their log of record there, while the\n"
        . "# scheduler's log holds their stdout).  The package header reads this list (decision R1 of 20 Oct 2026, E7's rule D4): a script that\n"
        . "# reads one of these logs reads the regenerated log (scripts/logs/<tag>.log, or out/e8-iritani/<out rel>) when it exists, else\n"
        . "# logs-original/<path>; a script flagged verblogs (the audits and every reader that pins a final log) always reads logs-original/.\n";
my $nE = scalar(@Eorder); my $maxL = 0; $maxL = $layer{$_} > $maxL ? $layer{$_} : $maxL for @Eorder;
push @rl, "# ---------------------------------------------------------------- the Iritani form for E8 (scripts/e8-iritani; inputs in e8-iritani/data,\n"
        . "# outputs in out/e8-iritani).  $nE entries in dependency order (layers 0-$maxL of tools/deps-e8i.tsv).  Generated by tools/mk-lists.pl.\n"
        . "# BASH entries (e8i-o2-s212-run, e8i-lr8c23-verdict-recheck, e8i-lr8c23-verdict-recheck-ctl, e8i-unpack-classes) run with bash under\n"
        . "# tools/run-par-e8i.pl only; scripts/run-all.sh runs only Wolfram scripts, so do not copy those lines into scripts/runs.txt.  The LONG\n"
        . "# entries (a '# long:' line before each) are the laptop runs of Q13, limit 7200 s.  LIMITS (decision R3 of 20 Oct 2026, E7's rule):\n"
        . "# max(600, 2 x the logged time) rounded up to a multiple of 60 s; the ten Q13 long runs 7200 s; rays3-closed 600 s.\n";
push @dl, join("\t", qw(tag deps layer expect est_s where class)) . "\n";
push @ou, join("\t", qw(tag output original)) . "\n";
my %pos; @pos{@Eorder} = 0 .. $#Eorder;
my @ord = sort { $layer{$a} <=> $layer{$b} || $pos{$a} <=> $pos{$b} } @Eorder;
my $curL = -1;
for my $t (@ord) { my $e = $E{$t};
  if ($e->{flog} ne '') { my $fl = $e->{flog}; $fl =~ s{^work/}{} or $fl = "project/$e->{flog}";
    # the s212 driver: its log of record is the comparator's log (written by the driver, phase 2); the driver's phase-1 log s212-run.log is
    # a declared output (outputs-e8i.tsv)
    $fl = 'route2e8/o2/s212/logs/s212-compare.log' if $t eq 'e8i-o2-s212-run';
    my $x = "$t $fl"; $x .= " out:route2e8/o2/s212/logs/s212-compare.log" if $t eq 'e8i-o2-s212-run';
    # the verdict-recheck entries write their log of record into out/ (pairs verdict-recheck, verdict-recheck-ctl: OUTF -> PKG_OUT/<rel>)
    $x .= " out:$fl" if $t eq 'e8i-lr8c23-verdict-recheck' || $t eq 'e8i-lr8c23-verdict-recheck-ctl'; push @ol, "$x\n"; }
  if ($layer{$t} != $curL) { $curL = $layer{$t}; push @rl, "# ---- layer $curL\n"; }
  push @rl, sprintf("# long: %s (logged %s s on the %s; limit %d s)\n", $t, $e->{time}, $e->{where}, $e->{limit}) if ($e->{class} // '') eq 'long';
  if ($e->{expect} ne 'ALL CHECKS PASSED;fail=0') {
    my $why = $e->{expect} =~ /^SOME CHECKS FAILED/ ? 'by design below t0 = 5, as the original log (decision Q12)'
            : $e->{expect} =~ /NOT CERTIFIED/ ? 'the control of verdict-recheck.sh: a wrong ANCHOR (decision Q7)' : 'a bash entry: exit code and a line of its log';
    push @rl, "# expect: $t $e->{expect} ($why)\n"; }
  push @rl, join('|', $t, "e8-iritani/$e->{rel}", $e->{limit}, @{$e->{args}}) . "\n";
  push @dl, join("\t", $t, join(',', @{$e->{deps}}), $layer{$t}, $e->{expect}, $e->{time} || 0, $e->{where}, $e->{class}) . "\n"; }
# outputs: the writes of the inventory's entries (G rows by producer), the added entries' outputs
my %prod; for my $r (@rows) { next unless $r->{kind} eq 'G'; push @{$prod{$_}}, $r->{path} for grep { $_ ne '' && !falseW($_, $r->{path}) } split /,/, $r->{producer}; }
for my $t (@ord) { my $e = $E{$t}; my @w = @{$prod{$t} // []};
  if ($t eq 'e8i-o2-s212-run') { push @w, @{$prod{'e8i-o2-s212-compare'} // []}; }
  for my $p (@w) { next if $p =~ m{^cluster/}; my $rel = relOf($p); my $orig = "data/$rel"; my $rr = $rel;
    for my $k (keys %OUTMAP) { if (index($rel, $OUTMAP{$k}) == 0) { $rr = $k . substr($rel, length $OUTMAP{$k}); } }
    push @ou, "$t\t$rr\t$orig\n"; } }
for my $i (1 .. 8) { push @ou, "e8i-k1x-pattern-$i\tbundles/e8-k1x/work/route2e8/k1x/data/e8k1x-pattern-$i.m\t\@P/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-pattern-$i.m\n"; }
push @ou, "e8i-k1x-build\tbundles/e8-k1x/work/route2e8/k1x/data/e8k1x-build.m\t\@P/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-build.m\n";
push @ou, "e8i-k1x-analyse\tbundles/e8-k1x/work/route2e8/k1x/data/e8k1x-result.m\t\@P/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-result.m\n";
push @ou, "e8i-lrc1-levi-S4\tproject/cluster/e8-lr-c1/results/levi-S4/out/levi-S4-result.m\tdata/project/cluster/e8-lr-c1/results/levi-S4/out/levi-S4-result.m\n";
push @ou, "e8i-lrc1-check-c1\tproject/cluster/e8-lr-c1/results/check-c1.m\tdata/project/cluster/e8-lr-c1/results/check-c1.m\n";
push @ou, "e8i-lrc1-check-c1\tproject/cluster/e8-lr-c1/results/VERDICT.txt\tdata/project/cluster/e8-lr-c1/results/VERDICT.txt\n";
push @ou, "e8i-run1-checks-crt-desktop\troute2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/e8-coef.m\tdata/route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/e8-coef.m\n";
push @ou, "e8i-o2-s212-run\troute2e8/o2/s212/logs/s212-run.log\tdata/route2e8/o2/s212/logs/s212-run.log\n";
push @ou, "e8i-lr8c23-verdict-recheck\troute2e8/lr8c23/c2-link/logs/verdict-recheck.txt\tlogs-original/route2e8/lr8c23/c2-link/logs/verdict-recheck.txt\n";
push @ou, "e8i-lr8c23-verdict-recheck-ctl\troute2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt\tlogs-original/route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt\n";
my %ouSeen; @ou = grep { !$ouSeen{$_}++ } @ou;
spit("$T/origlogs.txt", join('', @ol));
spit("$T/runs-e8i.txt", join('', @rl));
spit("$T/deps-e8i.tsv", join('', @dl));
spit("$T/outputs-e8i.tsv", join('', @ou));
# final-copies-e8i.tsv (the user's decision D-O4, 21 Oct 2026): the assembled folders lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final are
# not re-assembled; compare-e8i.pl checks every file of them against the regenerated output it was copied from.  The source of a final/ file
# = every declared output (the corrected G rows, producer a run-list entry, outside the two folders) or final log of an entry whose ORIGINAL
# has the same sha256 as the final/ copy (the evidence); a file with no such source is listed with kind "none" (scripts, records, controls,
# the copies of scripts/data -- nothing regenerates their sources).  Columns: final rel, its sha256, kind (output | log | none), the source
# rels (comma-separated), their producers (comma-separated, in the same order).
{ my @FINALS = ('work/route2e8/lr8c1/c1-asm/final', 'work/route2e8/lr8c1/post-s3/bind/asm/final');
  my %src;   # sha -> [[kind, rel, tag]]
  for my $r (@rows) { next unless $r->{kind} eq 'G'; my $p = $r->{path}; next if grep { index($p, "$_/") == 0 } @FINALS; my $f = "$PROJ/$p"; next unless -f $f;
    my @tg = grep { $_ ne '' && $E{$_} && !falseW($_, $p) } split /,/, $r->{producer}; next unless @tg; my $s = sha($f);
    push @{$src{$s}}, ['output', relOf($p), $_] for @tg; }
  for my $t (@Eorder) { my $fl = $E{$t}{flog}; next if !defined $fl || $fl eq ''; my $f = "$PROJ/$fl"; next unless -f $f;
    my $rel = $fl; $rel =~ s{^work/}{} or $rel = "project/$fl"; push @{$src{sha($f)}}, ['log', $rel, $t]; }
  my @fc = ("# final-copies-e8i.tsv -- the files of the assembled folders lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final (not re-assembled,\n"
    . "# decision D-O4) and the regenerated outputs they are byte copies of (evidence: the sha256 of the shipped final/ copy = the sha256 of the\n"
    . "# source's original).  Generated by tools/mk-lists.pl; read by tools/compare-e8i.pl (section FINAL-COPIES).\n"
    . "# final_rel<TAB>sha256<TAB>kind (output|log|none)<TAB>source rels<TAB>source producers\n");
  my %nk;
  for my $d (@FINALS) { my @ff; find({ wanted => sub { push @ff, $File::Find::name if -f $_ }, no_chdir => 1 }, "$PROJ/$d");
    for my $f (sort @ff) { (my $p = $f) =~ s{\A\Q$PROJ\E/}{}; my $s = sha($f); my @c = @{$src{$s} || []};
      my %u; @c = grep { !$u{"$_->[0] $_->[1]"}++ } @c;
      my $kind = !@c ? 'none' : (grep { $_->[0] eq 'output' } @c) ? 'output' : 'log'; @c = grep { $_->[0] eq $kind } @c if $kind ne 'none';
      $nk{$kind}++; push @fc, join("\t", relOf($p), $s, $kind, join(',', map { $_->[1] } @c), join(',', map { $_->[2] } @c)) . "\n"; } }
  spit("$T/final-copies-e8i.tsv", join('', @fc));
  printf "final-copies: %s\n", join(', ', map { "$_ $nk{$_}" } sort keys %nk); }
# orig-hashes-e8i.tsv (pkg-fix, for compare-e8i.pl's hash-consistency rule): the sha256 of the run-of-record working copies of the O2 driver
# s212-run.sh (the session's o2/b-s212/, not shipped: members o2/b-s212/... of the cited records tarball work/route2e8/o2/o2-records.tar.gz),
# so that a stored sha256 of such a copy can be matched with the regenerated copy in out/e8-iritani/route2e8/o2/b-s212/
{ my $tb = "$PROJ/work/route2e8/o2/o2-records.tar.gz"; my @oh = ("# orig-hashes-e8i.tsv -- sha256<TAB>rel<TAB>source: the sha256 of run-of-record files that the package does not ship but that outputs\n"
    . "# store the sha256 of (read by tools/compare-e8i.pl, hash-consistency rule).  Generated by tools/mk-lists.pl from the cited tarball\n"
    . "# work/route2e8/o2/o2-records.tar.gz (members o2/b-s212/...; rel = route2e8/o2/b-s212/...).\n");
  my $tmp = "$T/.orig-hashes-tmp"; system('rm', '-rf', $tmp); mkdir $tmp or die "mkdir $tmp\n";
  system('tar', '--force-local', '-xzf', $tb, '-C', $tmp, 'o2/b-s212') == 0 or die "tar -x $tb\n";
  my @mem; find({ wanted => sub { push @mem, $File::Find::name if -f $_ }, no_chdir => 1 }, "$tmp/o2/b-s212");
  for my $f (sort @mem) { (my $m = $f) =~ s{\A\Q$tmp\E/}{}; (my $r = $m) =~ s{^o2/}{route2e8/o2/}; push @oh, sha($f) . "\t$r\twork/route2e8/o2/o2-records.tar.gz::$m\n"; }
  system('rm', '-rf', $tmp); die "no b-s212 members\n" unless @mem;
  spit("$T/orig-hashes-e8i.tsv", join('', @oh)); }
# the member list of the class tarball (after --strip-components=1), checked by tools/unpack-classes-e8i.sh
{ open my $th, '-|', 'tar', '--force-local', '-tvzf', "$PROJ/$CLASSES_TB" or die; my @mem;
  while (my $l = <$th>) { chomp $l; next unless $l =~ /^-/; my @w = split /\s+/, $l, 6; push @mem, $w[5]; } close $th;
  my $cl = ''; for my $m (sort @mem) { (my $r = $m) =~ s{^[^/]+/}{}; $cl .= tarsha0("$PROJ/$CLASSES_TB", $m) . " *$r\n"; }
  spit("$T/classes-e8i.sha256", $cl); }
sub tarsha0 { my ($tb, $m) = @_; open my $h, '-|', 'tar', '--force-local', '-xzf', $tb, '-O', $m or die "tar $tb\n"; binmode $h; local $/; my $t = <$h>; close $h;
  return Digest::SHA::sha256_hex($t // ''); }
# a summary of the decisions applied (for the packer's report)
my @rep;
push @rep, sprintf("entries %d (inventory S %d; records by Q1/Q11 %d; folded %d; added %d); layers 0-%d", $nE, scalar(@Sorder), scalar(grep { $TO_RECORD{$_} } @Sorder),
  scalar(keys %FOLDED), scalar(@ADD), $maxL);
for my $t (@ord) { my $e = $E{$t}; push @rep, "  dropped deps of $t on records: @{$e->{dropdeps}}" if @{$e->{dropdeps}}; }
push @rep, sprintf("read aliases R %d; mtimes %d; dropped mis-resolved D rows %d; cross-tree in-place files %d", scalar(@RALIAS), $nmt, $nDdrop, scalar(@xfiles));
push @rep, sprintf("pin dependencies added: %d; automatic V rows (a producer that depends on its reader): %d", scalar(@PINDEP), scalar(@AUTO_V));
push @rep, "  AUTO-V $_->[0]  ($_->[1])" for @AUTO_V;
push @rep, "  PIN-DEP $_" for @PINDEP;
spit("$T/mk-lists-summary.txt", join("\n", @rep) . "\n");
printf "pkg-list.txt: %d lines; origlogs %d; runs-e8i.txt %d entries; outputs %d; maps %d; mtimes %d\n", scalar(@out), scalar(@ol) - 1, $nE, scalar(@ou) - 1, scalar(@mp), $nmt;
