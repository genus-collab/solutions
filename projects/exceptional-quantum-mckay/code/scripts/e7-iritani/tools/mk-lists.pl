#!/usr/bin/perl
# mk-lists.pl INVENTORY PROJECT TOOLS
#   Generates the lists of the e7-iritani packer from the merged inventory of the E7 Iritani chain (inventory-merged.tsv, 12 columns:
#   tag kind origin args limit final_log deps reads writes deterministic notes layer) and the decisions below:
#     TOOLS/pkg-list.txt     what pack-e7i.pl puts into scripts/e7-iritani (format in its header)
#     TOOLS/origlogs.txt     tag and final log (relative to work/) of every runnable entry -> e7-iritani/logs-original/<rel>
#     TOOLS/runs-e7i.txt     TAG|SCRIPT|LIMIT|ARGS lines (SCRIPT relative to scripts/), in dependency order (by layer)
#     TOOLS/deps-e7i.tsv     tag, deps, layer, expected verdict (the verdict and FAIL count of the original final log by the rule of
#                            scripts/run-all.sh), logged run time of the original run (s; 0 if the log prints none)
#     TOOLS/outputs-e7i.tsv  tag and every file the original run wrote (relative to work/; project/... and scratchpad/... as in the package)
#   Read only: INVENTORY, PROJECT.  Run: perl mk-lists.pl INVENTORY PROJECT TOOLS
#   Changed 8 Oct 2026 (pkg-fix, after the static review and the user's decisions D1 and D6): the ray limits (%LIMIT), the cited trees
#   (%CITE_T, @EXTRA_C: C rows), the rigour reports tree, the extra records (@EXTRA_X).
use strict; use warnings;
my ($INV, $PROJ, $T) = @ARGV;
die "usage: mk-lists.pl INVENTORY PROJECT TOOLS\n" unless defined $T;
my @COLS = qw(tag kind origin args limit final_log deps reads writes deterministic notes layer);
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t; }
sub spit  { my ($f, $t) = @_; open my $h, '>:raw', $f or die "cannot write $f\n"; print $h $t; close $h; }

# ---------------------------------------------------------------- DECISIONS (see README-e7i.txt, section DECISIONS; the packer's report)
# rel of an origin: work/x -> x;  cluster/x -> project/cluster/x;  SCRATCHPAD:e7rev-R/x -> route2e7/rE7/check/x (the project copy of that
# folder, completed with the two files that were not copied);  tarball members of the rigour review -> scratchpad/<member> (cmp-final.wls
# reads them from the session scratchpad folder e7rev/synth/runs-final).
my %RENAME_D = (
  'SCRATCHPAD:e7rev-R/vt-arith-copy.wl'          => 'data/route2e7/rE7/check/vt-arith-copy.wl',
  'SCRATCHPAD:e7rev-R/e7-sheet-run2-snapshot.m'  => 'data/route2e7/rE7/check/e7-sheet-run2-snapshot.m',
);
# extra data rows (cmp-final.wls reads FC = <scratchpad>/final-check/: two files that exist in the project under other names, same sha256)
my @EXTRA_D = (
  ['cluster/e7-track-final/results/jobs/assembly.m', 'data/scratchpad/final-check/assembly-cluster.m',
   'cmp-final.wls l.17 reads <scratchpad>/final-check/assembly-cluster.m = this file (sha256 4fe82fa1...)', 'SCRATCH:final-check/assembly-cluster.m'],
  ['work/route2e7/cert7/final-check/assembly-desktop.m', 'data/scratchpad/final-check/e7-track-final/results/jobs/assembly.m',
   'cmp-final.wls l.17 reads <scratchpad>/final-check/e7-track-final/results/jobs/assembly.m = this file (the desktop re-assembly, sha256 9d9cd747...)',
   'SCRATCH:final-check/e7-track-final/results/jobs/assembly.m'],
);
# extra trees: the coefficient certificate and the tracker records of cert7 (brief: AS DATA), without rigour/ (see below) and cluster/
# (the build trees of the bundles scripts/e7-coef.tar.gz and scripts/e7-track-final.tar.gz, cited in place, see below)
my @EXTRA_T = (['work/route2e7/cert7', 'rigour,cluster'],
# the reports of the tracker rigour review (decision D6 as decided by the user on 8 Oct 2026: copied)
               ['work/route2e7/cert7/rigour/reports', '']);
# decision D6 (user, 8 Oct 2026): copy the certificate proper, CITE IN PLACE the bulky record trees.  The inventory's T rows of these
# origins are dropped; a C row is written instead (pack-e7i.pl writes e7-iritani/cited/<name>.sha256, a sha256sum list of the files with
# paths relative to the project folder, and one PACKAGE.txt row; nothing is copied).  work/route2e7/cert7/rigour is split: reports/ (T),
# BRIEF.txt and workflow-result.json.txt (X), the review's tarball and synth/ (C), rev-ustruct.wls and its two logs (X, below).
my %CITE_T = map { $_ => 1 } qw(cluster/e7-coef work/route2e7/cert7/rigour);
my @EXTRA_C = qw(cluster/e7-coef work/route2e7/cert7/rigour/e7rev-2026-10-06.tar.gz work/route2e7/cert7/rigour/synth work/route2e7/cert7/cluster);
# extra records: rigour/BRIEF.txt and the review's result; rev-ustruct.wls, the exact check cited by R-E7-proof.txt item 0 [EXACT]
# ("rev-ustruct.wls, rigour/synth/coefcheck"), from rigour/synth/coefcheck (all five copies -- that one, the two tarball members and the two
# session-scratchpad copies -- have the same sha256 11c18f69..., checked by the packer as twins), with the log of its run in the review
# (tarball member e7rev/coef/logs/rev-ustruct.log, REPORT-coef.txt: 42 PASS, 0 FAIL, controls 6/6; = the scratchpad copy) and of the
# synthesis' rerun (synth/logs/spot/rev-ustruct-rerun.log, FINAL-REPORT-synth.txt; = the tarball member and the scratchpad copy);
# the seven c1-pre runs steps156-c/-d on mock data and snapshots that the lr7c1 README lists as final logs (pkg-review MINOR-7).
my $RGTB = 'work/route2e7/cert7/rigour/e7rev-2026-10-06.tar.gz';
my @EXTRA_X = (
  'work/route2e7/cert7/rigour/BRIEF.txt',
  'work/route2e7/cert7/rigour/workflow-result.json.txt',
  "work/route2e7/cert7/rigour/synth/coefcheck/tree/work/route2e7/cert7/rev/rev-ustruct.wls twin=$RGTB\::e7rev/synth/coefcheck/tree/work/route2e7/cert7/rev/rev-ustruct.wls,$RGTB\::e7rev/coef/tree/work/route2e7/cert7/rev/rev-ustruct.wls,SCRATCH:e7rev/synth/coefcheck/tree/work/route2e7/cert7/rev/rev-ustruct.wls,SCRATCH:e7rev/coef/tree/work/route2e7/cert7/rev/rev-ustruct.wls",
  "work/route2e7/cert7/rigour/synth/logs/spot/rev-ustruct-rerun.log twin=$RGTB\::e7rev/synth/logs/spot/rev-ustruct-rerun.log,SCRATCH:e7rev/synth/logs/spot/rev-ustruct-rerun.log",
  "$RGTB\::e7rev/coef/logs/rev-ustruct.log -> route2e7/cert7/rigour/from-tarball/e7rev/coef/logs/rev-ustruct.log twin=SCRATCH:e7rev/coef/logs/rev-ustruct.log",
  map({ "work/route2e7/lr7c1/c1-pre/logs/$_.log" } qw(steps156-c-mock steps156-c-default steps156-c-a3-snapshot steps156-c-snapshot-0917
                                                         steps156-d-mock steps156-d-default steps156-d-snapshot-0917)),
);
# limits that differ from the inventory: decision D1 (user, 8 Oct 2026) packages the CURRENT e7lg-rays.wls, never run for E7 (the Newton
# root at hp = 90 digits, the forward-error check): the eight ray runs get 7200 s instead of 2400 s (pkg-review MAJOR-3)
my %LIMIT = map { ("e7i-eki-rays-$_" => 7200) } 1 .. 8;
# the global verbatim reads (every script): outputs that store machine paths or hashes of rewritten files / of logs; they are compared
# with their originals after normalisation by compare-e7i.pl, and every reader reads the shipped original
my @VERBATIM = qw(
  route2e7/lr7/p3/e7-JZ-leading.m
  route2e7/lr7d4/d12/data/d12-a.m
  route2e7/lr7d4/d12/data/d12.m
  route2e7/lr7d5/w5-rep/data/rep-paths.m
  route2e7/lr7d5/w5-split/data/split.m
  route2e7/lr7m6/m6-K/data/K.m
  route2e7/lr7c23/c2-link/data/link.m
);
# per-script verbatim reads (the record trees of workflow 3, read with their logs and SHA256SUMS.txt by c3-asm and v-rev3)
my %VERB_S = map { $_ => 'route2e7/lr7c23/c2-link/,route2e7/lr7c23/c3-one/,route2e7/lr7c23/c3-two/' }
  qw(work/route2e7/lr7c23/c3-asm/asm-a.wls work/route2e7/lr7c23/c3-asm/asm-b.wls work/route2e7/lr7c23/c3-asm/asm-c.wls
     work/route2e7/lr7c23/v-rev3/vr3-a.wls work/route2e7/lr7c23/v-rev3/vr3-b.wls work/route2e7/lr7c23/v-rev3/vr3-c.wls);
# dependencies added after the regeneration of 8 Oct 2026 (review B, adv-rev MINOR-1): ident-a reads the log of e7i-v-compare as a control
# (ident-a.wls l.79-80; m6 asm-a does not read it) but the inventory did not list it; the scheduler must run v-compare first (it did, by chance, on 8 Oct).
my %ADD_DEPS = ('e7i-d5-identa' => ['e7i-v-compare']);
# per-file pairs
my %PAIRS = ('work/route2e7/lr7d4/v-rev4/v4lib.wl' => 'v4lib-cpdir.txt', 'work/route2e7/lr7c23/c2-link/verdict-recheck.sh' => 'verdict-recheck.txt',
  'work/eki/e7lg-rays.wls' => 'rays-pin.txt');
# arguments: no argument may start with "-" (wolframscript); an absolute scratchpad folder becomes the same folder relative to e7c1Dir
sub mapArg { my ($tag, $a) = @_;
  return "($a)" if $a =~ /^-/;
  if ($a =~ m{^<scratch>/scratchpad/e7lr2/(.+)$}) { return $1; }
  return $a; }

# ---------------------------------------------------------------- read the inventory
open my $fh, '<:raw', $INV or die "no inventory\n"; my $hd = <$fh>; $hd =~ s/\r?\n\z//;
die "inventory header differs\n" unless $hd eq join("\t", @COLS);
my (@rows, %S, @Sorder);
while (my $l = <$fh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*$/; my @f = split /\t/, $l, -1; die "columns: $l\n" unless @f == 12;
  my %r; @r{@COLS} = @f; push @rows, \%r; if ($r{kind} eq 'S') { $S{$r{tag}} = \%r; push @Sorder, $r{tag}; } }
close $fh;
sub paths_in {   # the path tokens of a reads/writes text (inv-critic merge.pl)
  my ($s) = @_; my @p; $s =~ s{SCRATCHPAD/}{SCRATCHPAD:}g;
  while ($s =~ m{(?<![A-Za-z0-9_.\-])((?:work|scripts|cluster)/[A-Za-z0-9_.\-/+~]*[A-Za-z0-9_\-/+~]|SCRATCHPAD:[A-Za-z0-9_.\-/]*[A-Za-z0-9_\-])((?:::[A-Za-z0-9_.\-/]*[A-Za-z0-9_\-])?)((?:,\s*[A-Za-z0-9_\-+][A-Za-z0-9_.\-+]*\.[A-Za-z0-9]+(?![/A-Za-z0-9_]))*)}g) {
    my ($p, $mem, $sib) = ($1, $2, $3); push @p, $p . $mem;
    if ($sib ne '') { (my $dir = $p) =~ s{[^/]*$}{}; push @p, map { $dir . $_ } ($sib =~ /,\s*([A-Za-z0-9_\-+][A-Za-z0-9_.\-+]*\.[A-Za-z0-9]+)/g); } }
  my %u; return grep { !$u{$_}++ } @p; }
sub relOf { my $o = shift;
  return $1 if $o =~ m{^work/(.+)$};
  return "project/$o" if $o =~ m{^cluster/};
  die "no rel for $o\n"; }
sub memberRel { my $o = shift; $o =~ m{::(.+)$} or die; return "scratchpad/$1"; }

# ---------------------------------------------------------------- the original verdict of a log (rule of scripts/run-all.sh)
sub verdictOf { my $txt = shift; my @l = split /\n/, $txt, -1;
  my ($np, $nf) = (scalar(grep { /^PASS/ } @l), scalar(grep { /^FAIL/ } @l));
  my @m = ($txt =~ /(ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT)/g);
  my $v = @m ? $m[-1] : '';
  if ($v eq '') { my @a = ($txt =~ /(ABNORMAL END)/g); $v = $a[-1] // ''; }
  if ($v eq '') { my @s = grep { /^SUMMARY|^checks passed [0-9]+, failed [0-9]+|; checks passed [0-9]+, failed [0-9]+/ } @l;
    if (@s) { my $x = $s[-1]; $x =~ s/\r//g; $x =~ s/[ \t]+/ /g; $x =~ s/ *\[[0-9.]* s\] *$//; $x =~ s/ *\([0-9.]* s\) *$//; $x =~ s/[;,]? *[0-9.]+ s *$//; $v = substr($x, 0, 100); } }
  $v = 'no verdict line' if $v eq '';
  return ($v, $np, $nf); }

# ---------------------------------------------------------------- run times (inv-critic layers.txt: tag(seconds))
my %est;
{ (my $lay = $INV) =~ s{[^/]*$}{layers.txt}; if (-f $lay) { my $t = slurp($lay); while ($t =~ /\b(e7i-[A-Za-z0-9\-]+)\(([0-9?.]+)\)/g) { $est{$1} = $2 eq '?' ? 0 : $2; } } }

# ---------------------------------------------------------------- pkg-list.txt
my (%Torig, @Tlist);
for my $r (@rows) { next unless $r->{kind} eq 'T'; next if $CITE_T{$r->{origin}}; push @Tlist, [$r->{origin}, '']; $Torig{$r->{origin}} = 1; }
push @Tlist, @EXTRA_T; $Torig{$_->[0]} = 1 for @EXTRA_T;
for my $c (@EXTRA_C) { die "cited origin $c missing in the project\n" unless -e "$PROJ/$c"; }
sub inT { my $o = shift; for my $t (@Tlist) { my ($to, $ex) = @$t; next unless index($o, "$to/") == 0;
    my $sub = substr($o, length($to) + 1); my $first = (split m{/}, $sub)[0];
    next if grep { $_ eq $first } split /,/, $ex; return $to; } return ''; }
my @out; my %done;
push @out, <<'EOT';
# pkg-list.txt -- what pack-e7i.pl puts into scripts/e7-iritani.  Generated by tools/mk-lists.pl from the merged inventory of the E7 Iritani
# chain (8 Oct 2026); origins are relative to the project folder (work/..., cluster/..., scripts/data/...), SCRATCH:<x> = the session
# scratchpad of the large-radius workflows, <tarball>::<member> = a member of a project tarball.  <rel> = the origin relative to work/
# (cluster/<x> -> project/cluster/<x>).
#   S  <origin> [pairs=a.txt,..] [verbatim=p1,p2,..]  runnable script: package header + path rewrites -> e7-iritani/<rel>; its verbatim
#                                                      copy -> e7-iritani/data/<rel> (read when a script hashes or reads it as text)
#   L  <origin> [pairs=..]                             library loaded with Get: path rewrites, no header -> e7-iritani/<rel>; verbatim
#                                                      copy -> e7-iritani/data/<rel>
#   D  <origin> [-> <target>] [twin=o1,o2,..]          data, verbatim -> e7-iritani/data/<rel> (or <target>, relative to e7-iritani)
#   T  <origin> [exclude=sub1,sub2]                    tree, verbatim -> e7-iritani/data/<rel>/ (first-level subfolders excluded)
#   X  <origin> [-> <target>] [twin=o1,o2,..]          record, verbatim, not run by the package -> e7-iritani/<rel> (or <target>)
#   C  <origin>                                        a project file or folder CITED IN PLACE, not copied: its list of files and
#                                                      sha256 -> e7-iritani/cited/<name>.sha256 (sha256sum format, paths relative to
#                                                      the project folder; <name> = <rel> with "/" -> "-")
#   V  <rel or rel-prefix/>                            read from the shipped copy by EVERY script (header list pkgVerbatim)
#   P  <scripts/data/...>                              shared data read through pkgData = scripts/data (not copied; checked there)
# A D or X row inside a T tree is covered by the tree (no second copy); an S or L row inside a T tree gets its code copy as usual.
# twin= : other copies (project paths, SCRATCH:<x>, <tarball>::<member>) that must have the same sha256 (checked by the packer).
EOT
push @out, "# ---------------------------------------------------------------- global verbatim reads (pkgVerbatim of every script)\n";
push @out, "V $_\n" for @VERBATIM;
push @out, "# ---------------------------------------------------------------- shared data (scripts/data)\n";
for my $r (@rows) { next unless $r->{kind} eq 'D' && $r->{origin} =~ m{^scripts/data/}; next if $done{"P $r->{origin}"}++; push @out, "P $r->{origin}\n"; }
push @out, "# ---------------------------------------------------------------- runnable scripts (one row per script; the run list has the arguments)\n";
for my $t (@Sorder) { my $o = $S{$t}{origin}; next if $done{"S $o"}++;
  my $x = "S $o"; $x .= " pairs=$PAIRS{$o}" if $PAIRS{$o}; $x .= " verbatim=$VERB_S{$o}" if $VERB_S{$o}; push @out, "$x\n"; }
push @out, "# ---------------------------------------------------------------- libraries\n";
for my $r (@rows) { next unless $r->{kind} eq 'L'; my $o = $r->{origin}; next if $done{"L $o"}++;
  my $x = "L $o"; $x .= " pairs=$PAIRS{$o}" if $PAIRS{$o}; push @out, "$x\n"; }
push @out, "# ---------------------------------------------------------------- trees (verbatim)\n";
for my $t (@Tlist) { my $x = "T $t->[0]"; $x .= " exclude=$t->[1]" if $t->[1] ne ''; push @out, "$x\n"; }
push @out, "# ---------------------------------------------------------------- cited in place, not copied (decision D6; lists in e7-iritani/cited/)\n";
push @out, "C $_\n" for @EXTRA_C;
push @out, "# ---------------------------------------------------------------- data (inputs of the runs and the original outputs; verbatim)\n";
my %dTarget;
for my $r (@rows) { next unless $r->{kind} eq 'D'; my $o = $r->{origin}; next if $o =~ m{^scripts/data/};
  my $tgt;
  if ($RENAME_D{$o}) { $tgt = $RENAME_D{$o}; }
  elsif ($o =~ /::/) { $tgt = 'data/' . memberRel($o); }
  else { if (my $tt = inT($o)) { push @out, "# D $o  (covered by the tree $tt)\n" unless $done{"Dc $o"}++; next; } $tgt = 'data/' . relOf($o); }
  next if $dTarget{$tgt}++;
  my $tw = '';
  $tw = " twin=SCRATCH:$1" if $o =~ m{::(e7rev/synth/runs-final/.+)$};
  $tw = " twin=cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl" if $o eq 'SCRATCHPAD:e7rev-R/vt-arith-copy.wl';
  push @out, "D $o -> $tgt$tw\n"; }
for my $e (@EXTRA_D) { push @out, "D $e->[0] -> $e->[1] twin=$e->[3]\n"; $dTarget{$e->[1]}++; }
push @out, "# ---- original outputs of the runs that are not D rows above (the comparison references of compare-e7i.pl; inputs of standalone runs)\n";
my @outputs;
for my $t (@Sorder) { for my $p (grep { !m{/$} } paths_in($S{$t}{writes})) {
    push @outputs, [$t, $p];
    my $tgt = 'data/' . relOf($p);
    next if $dTarget{$tgt};
    if (my $tt = inT($p)) { next; }
    die "written file missing in the project: $p\n" unless -f "$PROJ/$p";
    push @out, "D $p\n"; $dTarget{$tgt}++; } }
push @out, "# ---------------------------------------------------------------- records (verbatim, not run)\n";
for my $r (@rows) { next unless $r->{kind} eq 'X'; my $o = $r->{origin};
  if (my $tt = inT($o)) { push @out, "# X $o  (covered by the tree $tt)\n"; next; }
  next if $done{"X $o"}++; push @out, "X $o\n"; }
push @out, "# ---- records added by the decisions of 8 Oct 2026 (D6: the rigour review's records and rev-ustruct; MINOR-7: the c1-pre logs)\n";
for my $x (@EXTRA_X) { my ($o) = split /\s+/, $x; die "record $o missing in the project\n" unless $o =~ /::/ || -f "$PROJ/$o";
  if (my $tt = inT($o)) { die "extra record $o lies in the tree $tt\n"; } next if $done{"X $o"}++; push @out, "X $x\n"; }
spit("$T/pkg-list.txt", join('', @out));

# ---------------------------------------------------------------- origlogs.txt, runs-e7i.txt, deps-e7i.tsv, outputs-e7i.tsv
my (@ol, @rl, @dl, @ou);
push @ol, "# origlogs.txt -- tag and the log of its original (final) run, relative to work/; copied verbatim to e7-iritani/logs-original/<path>.\n"
        . "# The package header reads this list: a script that reads one of these logs reads the regenerated log scripts/logs/<tag>.log when\n"
        . "# it exists (written by run-all.sh or run-par-e7i.pl), else e7-iritani/logs-original/<path>.  (Generated by tools/mk-lists.pl.)\n";
push @rl, "# ---------------------------------------------------------------- the Iritani form for E7 (scripts/e7-iritani; inputs in e7-iritani/data,\n"
        . "# outputs in out/e7-iritani).  190 entries in dependency order (layers 0-13 of tools/deps-e7i.tsv).  Generated by tools/mk-lists.pl.\n"
        . "# The entry e7i-c2-verdict is a BASH script (no kernel): tools/run-par-e7i.pl runs it with bash; scripts/run-all.sh runs only Wolfram\n"
        . "# scripts, so do not copy that line into scripts/runs.txt.\n";
push @dl, join("\t", qw(tag deps layer expect est_s)) . "\n";
push @ou, join("\t", qw(tag output)) . "\n";
my @ord = sort { $S{$a}{layer} <=> $S{$b}{layer} } @Sorder;   # stable: inventory order within a layer
my %pos; @pos{@Sorder} = 0 .. $#Sorder;
@ord = sort { $S{$a}{layer} <=> $S{$b}{layer} || $pos{$a} <=> $pos{$b} } @Sorder;
my $curL = -1;
for my $t (@ord) { my $r = $S{$t};
  (my $rel = $r->{origin}) =~ s{^work/}{} or die "origin not under work/: $r->{origin}\n";
  (my $flog = $r->{final_log}) =~ s{^work/}{} or die "final log not under work/: $r->{final_log}\n";
  push @ol, "$t $flog\n";
  my @a = map { mapArg($t, $_) } grep { $_ ne '' } split /\|/, $r->{args}, -1;
  if ($r->{layer} != $curL) { $curL = $r->{layer}; push @rl, "# ---- layer $curL\n"; }
  push @rl, join('|', $t, "e7-iritani/$rel", $LIMIT{$t} // $r->{limit}, @a) . "\n";
  my $lt = slurp("$PROJ/$r->{final_log}"); $lt =~ s/\r//g;
  my $exp;
  if ($rel =~ /\.sh$/) { my ($first) = grep { /^VERDICT:/ } split /\n/, $lt; $first =~ s/ --.*$// if defined $first; $exp = "exit=0;line=" . ($first // 'VERDICT'); }
  else { my ($v, $np, $nf) = verdictOf($lt); $exp = "$v;fail=$nf"; }
  my $deps = join(',', grep { $_ ne '' } split(/,/, $r->{deps}), @{ $ADD_DEPS{$t} // [] });   # review B (adv-rev MINOR-1): added dependencies
  push @dl, join("\t", $t, $deps, $r->{layer}, $exp, $est{$t} // 0) . "\n"; }
for my $o (@outputs) { push @ou, "$o->[0]\t" . relOf($o->[1]) . "\n"; }
spit("$T/origlogs.txt", join('', @ol));
spit("$T/runs-e7i.txt", join('', @rl));
spit("$T/deps-e7i.tsv", join('', @dl));
spit("$T/outputs-e7i.tsv", join('', @ou));
printf "pkg-list.txt: %d lines; origlogs.txt %d; runs-e7i.txt %d entries; outputs %d\n", scalar(@out), scalar(@ol) - 1, scalar(@ord), scalar(@outputs);
