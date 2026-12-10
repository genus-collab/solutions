#!/usr/bin/perl
# compare-e7i.pl TREE [--tags=t1,t2,...] [--report=FILE] [--orig=PROJECT] [--show=K]
#   Compares the regeneration in the scripts tree TREE with the original computations:
#   (1) the regenerated output files under TREE/out/e7-iritani: EVERY output declared in tools/outputs-e7i.tsv (with --tags: those of the
#       given entries) and, without --tags, every other file found under out/e7-iritani too (reported as "not declared"), each with its
#       original TREE/e7-iritani/data/<rel> (the shipped original output), else --orig/work/<rel> (default: none).  A declared output that
#       the regeneration did not write is reported NOT REGENERATED (and counts as a difference);
#   (2) every regenerated log TREE/logs/<tag>.log of an entry of tools/origlogs.txt (with --tags: those) with its original
#       TREE/e7-iritani/logs-original/<rel>: the CHECK LINES only (lines starting with PASS or FAIL) and the verdict (rule of run-all.sh).
#   Each comparison is reported as BYTE-IDENTICAL, IDENTICAL AFTER NORMALISATION, DIFFERENT (with the differing lines or items, at most K
#   per file, default 12), NO ORIGINAL or NOT REGENERATED; a summary follows.  Exit 0 iff nothing is DIFFERENT, NO ORIGINAL or NOT
#   REGENERATED and every control is detected.
#   WOLFRAM DATA FILES (.m, .wl): Put writes InputForm at page width 78 and breaks a long string with "\" + newline INSIDE the string and a
#   long line with "\" + newline outside strings; the regenerated files store other (longer) paths, so their breaks fall elsewhere and a
#   path can be split anywhere.  Both sides are therefore first brought to a canonical text (canonM): every "\" + newline inside a string
#   and outside strings is removed (it has no meaning), and outside strings every run of blanks and newlines is removed next to , { } [ ] ( )
#   (and next to the | of <| and |>) and replaced by one blank elsewhere (layout only: string contents are kept exactly).  The canonical
#   text is cut into items after each comma outside strings, the normalisation below is applied to each item, and the items are
#   compared (the diff lists the items).
#   Other files (logs, .txt) are compared line by line.
#   NORMALISATION (applied to both sides; a difference that survives it is reported): carriage returns removed; backslashes -> "/"; drive
#   letters upper case, /c/... -> C:/...;  path prefixes -> tokens: the tree's virtual folders e7-iritani/@project -> <P>,
#   e7-iritani/@scratchpad -> <SP>, TREE/out/e7-iritani, e7-iritani/data, e7-iritani/logs-original and e7-iritani (the code) -> <P>/work,
#   TREE/data -> <P>/scripts/data, TREE -> <P>/scripts; the original machine paths G:/My Drive/Projects/TypeECRC -> <P>, the session
#   scratchpad -> <SP>, the laptop scratchpad (435e9727) -> <P>/work; then <SP>/e7lr, e7lr2, ..., e7lr6 -> <P>/work/route2e7/lr7, lr7c1,
#   lr7c23, lr7d4, lr7d5, lr7m6, <SP>/e7rev-R -> <P>/work/route2e7/rE7/check, <P>/work/project/x -> <P>/x, <P>/work/scratchpad/x -> <SP>/x;
#   dates (DateString forms such as "Thu 8 Oct 2026 14:03:11", "Oct  8 13:00:35 2026", ISO 2026-10-08T13:00:35, 2026-10-08 13:00:35) ->
#   <DATE>;  RUN TIMES ONLY IN THEIR CONTEXTS: "[12.3 s]", "(12.3 s)" (a number alone in parentheses), and a number + " s" after the words
#   run time, time, took, elapsed, after, in, limit of, limit (e.g. "run time 12.3 s", "time 7.7 s", "hard limit of 540 s") -> <T> s (a
#   bare "<number> s" elsewhere is NOT normalised: it can be the variable s = e^{-t/2} of the asymptotic checks, e.g. "(= 3.8808724 s)",
#   "(1-2s)/3", "at the distance 4 s");  "time" -> 12.3 and "date" -> "..." fields of .m files -> <T>, <DATE>;  tc-<pid>- -> tc-<PID>-;
#   a final " (<DATE>)" is dropped (the date that verdict-recheck.sh appends to its output file but not to its stdout).  For a log without
#   check lines (the bash entry) all non-empty lines are compared.
#   CONTROLS (in memory, run every time and counted; each must come out as stated): a changed number, PASS -> FAIL, another path, three
#   changed "<number> s" quantities of the real logs (asm-c, c1q-a, c3-asm asm-b), a changed hash and a changed file name inside a path
#   string that Put wrapped, must stay DIFFERENT; the same path in both trees, a date and run times in their contexts, the same
#   path-storing data written with different line breaks and tree paths, must become EQUAL.  The normalisation can only make files compare
#   EQUAL that differ in these items; it is reported separately from byte identity.
#   (Changed 8 Oct 2026 by pkg-fix after the static review pkg-review: MAJOR-1 run times in context only, MAJOR-2 canonical .m comparison,
#   MINOR-1 every declared output; five controls added.)
use strict; use warnings; use Digest::SHA; use File::Find;
my ($TREE, %opt);
for my $a (@ARGV) { if ($a =~ /^--(tags|report|orig|show)=(.*)$/) { $opt{$1} = $2 } elsif (!defined $TREE) { $TREE = $a } else { die "unexpected argument $a\n" } }
die "usage: compare-e7i.pl TREE [--tags=..] [--report=FILE] [--orig=PROJECT] [--show=K]\n" unless defined $TREE;
$TREE =~ s{\\}{/}g; $TREE =~ s{/+\z}{};
my $K = $opt{show} // 12; my $PKG = "$TREE/e7-iritani"; my $OUTD = "$TREE/out/e7-iritani";
my $ROOTP  = 'G:/My Drive/Projects/TypeECRC';
my $ROOTSP = '<scratch>/scratchpad';
my $ROOTLP = '<scratch-2>/scratchpad';
sub slurp { my $f = shift; open my $h, '<:raw', $f or return undef; local $/; my $t = <$h>; close $h; return $t; }
sub winform { my $p = shift; $p =~ s{\\}{/}g; $p =~ s{^/([a-zA-Z])/}{uc($1) . ':/'}e; $p =~ s{^([a-z]):/}{uc($1) . ':/'}e; return $p; }
my $TW = winform($TREE); my $PW = "$TW/e7-iritani";
my @MAP = (
  ["$PW/\@project", '<P>'], ["$PW/\@scratchpad", '<SP>'], ["$TW/out/e7-iritani", '<P>/work'], ["$PW/data", '<P>/work'],
  ["$PW/logs-original", '<P>/work'], [$PW, '<P>/work'], ["$TW/data", '<P>/scripts/data'], [$TW, '<P>/scripts'],
  [$ROOTSP, '<SP>'], [$ROOTLP, '<P>/work'], [$ROOTP, '<P>'], ['/g/My Drive/Projects/TypeECRC', '<P>'] );
my @SPMAP = (['e7lr2', 'lr7c1'], ['e7lr3', 'lr7c23'], ['e7lr4', 'lr7d4'], ['e7lr5', 'lr7d5'], ['e7lr6', 'lr7m6'], ['e7lr', 'lr7']);
my $NUM = qr/\d+(?:\.\d*)?(?:`[0-9.]*)?(?:\*\^-?\d+)?/;
sub norm { my $s = shift; $s =~ s/\r//g; $s =~ s{\\\\}{/}g; $s =~ s{\\}{/}g;
  $s =~ s{(?<![A-Za-z0-9])/([a-z])/}{uc($1) . ':/'}ge; $s =~ s{(?<![A-Za-z0-9])([a-z]):/}{uc($1) . ':/'}ge;
  for my $m (@MAP) { my ($from, $to) = @$m; $s =~ s/\Q$from\E/$to/gi; }
  for my $m (@SPMAP) { my ($a, $b) = @$m; $s =~ s{<SP>/$a(?=[/"\s,)\]]|$)}{<P>/work/route2e7/$b}g; }
  $s =~ s{<SP>/e7rev-R(?=[/"\s,)\]]|$)}{<P>/work/route2e7/rE7/check}g;
  $s =~ s{<P>/work/project/}{<P>/}g; $s =~ s{<P>/work/scratchpad/}{<SP>/}g;
  $s =~ s{\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)\s+\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+\d{4}\s+\d{1,2}:\d{2}:\d{2}}{<DATE>}g;
  $s =~ s{\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+\d{1,2}\s+\d{1,2}:\d{2}:\d{2}(?:\s+[A-Z]{2,6})?\s+\d{4}}{<DATE>}g;
  $s =~ s{\b\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}(?:\.\d+)?}{<DATE>}g;
  $s =~ s{"date"\s*->\s*"[^"]*"}{"date" -> "<DATE>"}g; $s =~ s{"time"\s*->\s*[0-9.`*^\-]+}{"time" -> <T>}g;
  # run times, only in their contexts (a bare "<number> s" may be the variable s, pkg-review MAJOR-1)
  $s =~ s{\[\s*$NUM ?s\s*\]}{[<T> s]}g;
  $s =~ s{\(\s*$NUM s\s*\)}{(<T> s)}g;
  $s =~ s{\b(run time|time|took|elapsed|after|in|limit of|limit)(:?\s+)$NUM s\b}{$1$2<T> s}gi;
  $s =~ s{tc-\d+-}{tc-<PID>-}g;
  $s =~ s{ \(<DATE>\)$}{};   # the date that verdict-recheck.sh appends to the copy it writes (its stdout has none)
  return $s; }
# the canonical text of a Wolfram data file, cut into items (see the header); returns the list of items (before norm)
sub canonM { my $t = shift; $t =~ s/\r//g; my $n = length $t; my ($i, $o, $ws) = (0, '', 0); my @items;
  my $flushws = sub { my $next = shift; if ($ws) { $o .= ' ' unless $o eq '' || $o =~ /[,{}\[\]()|]\z/ || $next =~ /^[,{}\[\]()|]/; $ws = 0; } };
  while ($i < $n) { my $c = substr($t, $i, 1);
    if ($c eq '"') { $flushws->('"'); my $s = '"'; $i++;
      while ($i < $n) { my $d = substr($t, $i, 1);
        if ($d eq '\\') { my $e = substr($t, $i + 1, 1); if ($e eq "\n") { $i += 2; next; } $s .= $d . $e; $i += 2; next; }
        $s .= $d; $i++; last if $d eq '"'; }
      $o .= $s; next; }
    if ($c eq '\\' && substr($t, $i + 1, 1) eq "\n") { $i += 2; next; }   # a line continuation outside strings
    if ($c =~ /[ \t\n]/) { $ws = 1; $i++; next; }
    $flushws->($c); $o .= $c; $i++;
    if ($c eq ',') { push @items, $o; $o = ''; } }
  push @items, $o if $o ne '';
  return @items; }
sub verdictOf { my $txt = shift; my @l = split /\n/, $txt, -1;
  my ($np, $nf) = (scalar(grep { /^PASS/ } @l), scalar(grep { /^FAIL/ } @l));
  my @m = ($txt =~ /(ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT)/g);
  my $v = @m ? $m[-1] : ''; if ($v eq '') { my @a = ($txt =~ /(ABNORMAL END)/g); $v = $a[-1] // ''; } $v = 'no verdict line' if $v eq '';
  return ($v, $np, $nf); }
# LCS diff of two line lists (falls back to positional comparison above 4000 x 4000); long items are shortened for the display
sub cut { my $s = shift; return length($s) > 400 ? substr($s, 0, 400) . " ...(" . length($s) . " chars)" : $s; }
sub difflines { my ($a, $b) = @_; my ($n, $m) = (scalar @$a, scalar @$b); my @out;
  if ($n * $m > 16_000_000) { my $x = $n > $m ? $n : $m; for my $i (0 .. $x - 1) { my ($p, $q) = ($a->[$i] // '', $b->[$i] // ''); next if $p eq $q;
      push @out, "  - orig $i: " . cut($p) if $i < $n; push @out, "  + regen $i: " . cut($q) if $i < $m; } return @out; }
  my @L = map { [(0) x ($m + 1)] } 0 .. $n;
  for (my $i = $n - 1; $i >= 0; $i--) { for (my $j = $m - 1; $j >= 0; $j--) {
      $L[$i][$j] = $a->[$i] eq $b->[$j] ? $L[$i + 1][$j + 1] + 1 : ($L[$i + 1][$j] >= $L[$i][$j + 1] ? $L[$i + 1][$j] : $L[$i][$j + 1]); } }
  my ($i, $j) = (0, 0);
  while ($i < $n && $j < $m) { if ($a->[$i] eq $b->[$j]) { $i++; $j++; } elsif ($L[$i + 1][$j] >= $L[$i][$j + 1]) { push @out, "  - orig: " . cut($a->[$i]); $i++; } else { push @out, "  + regen: " . cut($b->[$j]); $j++; } }
  push @out, "  - orig: " . cut($a->[$_]) for $i .. $n - 1; push @out, "  + regen: " . cut($b->[$_]) for $j .. $m - 1;
  return @out; }
# the comparison of two file texts: (result, details); Wolfram data files by canonical items, other files by lines
sub isWl { return $_[0] =~ /\.(m|wl)\z/; }
sub cmpTexts { my ($A, $B, $wl) = @_;
  return ('BYTE-IDENTICAL') if $A eq $B;
  my (@a, @b);
  if ($wl) { @a = map { norm($_) } canonM($A); @b = map { norm($_) } canonM($B); }
  else { @a = map { norm($_) } split /\n/, $A, -1; @b = map { norm($_) } split /\n/, $B, -1; }
  return ('IDENTICAL AFTER NORMALISATION') if join("\n", @a) eq join("\n", @b);
  return ('DIFFERENT', difflines(\@a, \@b)); }
my @rep; my %cnt;
sub result { my ($kind, $what, $res, @det) = @_; $cnt{"$kind $res"}++; push @rep, sprintf("%-4s %-30s %s", $kind, $res, $what);
  if (@det) { my $more = @det > $K ? @det - $K : 0; push @rep, @det[0 .. ($more ? $K - 1 : $#det)]; push @rep, "  ... $more more differing lines" if $more; } }
my %tagsel = map { $_ => 1 } grep { $_ ne '' } split /,/, ($opt{tags} // '');
# ---------------------------------------------------------------- (1) outputs: every declared output (MINOR-1), and the undeclared files found
my (%outs, %declared);
{ open my $oh, '<:raw', "$PKG/tools/outputs-e7i.tsv" or die "no tools/outputs-e7i.tsv\n"; <$oh>;
  while (my $l = <$oh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*$/; my ($t, $rel) = split /\t/, $l; $declared{$rel} = $t;
    $outs{$rel} = 1 if !%tagsel || $tagsel{$t}; } close $oh; }
if (!%tagsel && -d $OUTD) { find({ wanted => sub { if (-f $_) { (my $r = $File::Find::name) =~ s{\A\Q$OUTD\E/}{}; $outs{$r} = 1; } }, no_chdir => 1 }, $OUTD); }
for my $rel (sort keys %outs) {
  my $what = $declared{$rel} ? "$rel ($declared{$rel})" : "$rel (not declared in tools/outputs-e7i.tsv)";
  my $rg = "$OUTD/$rel";
  if (! -f $rg) { result('OUT', $what, 'NOT REGENERATED'); next; }
  my $og = "$PKG/data/$rel"; $og = "$opt{orig}/work/$rel" if ! -f $og && $opt{orig};
  if (! -f $og) { result('OUT', $what, 'NO ORIGINAL'); next; }
  my ($res, @det) = cmpTexts(slurp($og), slurp($rg), isWl($rel));
  $what .= '; compared as canonical Wolfram items' if $res ne 'BYTE-IDENTICAL' && isWl($rel);
  result('OUT', $what, $res, @det); }
# ---------------------------------------------------------------- (2) logs: check lines and verdict
open my $lh, '<:raw', "$PKG/tools/origlogs.txt" or die "no tools/origlogs.txt\n";
while (my $l = <$lh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*(#|\z)/; my ($t, $rel) = split /\s+/, $l;
  next if %tagsel && !$tagsel{$t};
  my $rg = "$TREE/logs/$t.log";
  if (! -f $rg) { result('LOG', "$t ($rel)", 'NOT REGENERATED') if %tagsel || -d "$TREE/logs"; next; }
  my $og = "$PKG/logs-original/$rel"; if (! -f $og) { result('LOG', "$t ($rel)", 'NO ORIGINAL'); next; }
  my ($A, $B) = (slurp($og), slurp($rg)); $A =~ s/\r//g; $B =~ s/\r//g;
  my @a = grep { /^(PASS|FAIL)/ } split /\n/, $A; my @b = grep { /^(PASS|FAIL)/ } split /\n/, $B;
  my ($va, $pa, $fa) = verdictOf($A); my ($vb, $pb, $fb) = verdictOf($B);
  my $what = 'check lines';
  if (!@a && !@b) { @a = grep { /\S/ } split /\n/, $A; @b = grep { /\S/ } split /\n/, $B; $what = 'all lines (no check lines)'; }   # e.g. the bash entry
  push @a, "VERDICT $va"; push @b, "VERDICT $vb";
  my $info = sprintf("%s (%s): original %d PASS / %d FAIL, regenerated %d PASS / %d FAIL; compared: %s", $t, $rel, $pa, $fa, $pb, $fb, $what);
  if (join("\n", @a) eq join("\n", @b)) { result('LOG', $info, 'CHECK LINES BYTE-IDENTICAL'); next; }
  my @na = map { norm($_) } @a; my @nb = map { norm($_) } @b;
  if (join("\n", @na) eq join("\n", @nb)) { result('LOG', $info, 'IDENTICAL AFTER NORMALISATION'); next; }
  result('LOG', $info, 'DIFFERENT', difflines(\@na, \@nb)); }
close $lh;
# ---------------------------------------------------------------- controls (in memory; each must come out as stated)
my @ctl;
{ my $x = "a = {1, 2.5, \"x\"};\nPASS  check one\n"; (my $y = $x) =~ s/2\.5/2.6/;
  push @ctl, ["a number changed in a data line is DIFFERENT after normalisation", (cmpTexts($x, $y, 0))[0] eq 'DIFFERENT'];
  push @ctl, ["a check line changed from PASS to FAIL is DIFFERENT", norm("PASS  c1") ne norm("FAIL  c1")];
  push @ctl, ["a path below another root is DIFFERENT", norm("$ROOTP/work/eki/data/a.m") ne norm("$ROOTP/work/eki/data/b.m")];
  push @ctl, ["the same path in the original and in this tree is EQUAL after normalisation (positive control)", norm("$ROOTP/work/eki/data/a.m") eq norm("$TW/out/e7-iritani/eki/data/a.m")];
  push @ctl, ["a date and run times in their contexts are EQUAL after normalisation (positive control)",
    norm("x Thu 8 Oct 2026 14:03:11 [2.2 s]; run time 1.5 s; ok True  time 7.7 s   [98. s]; (3.1 s)") eq norm("x Wed 7 Oct 2026 09:01:05 [12.25 s]; run time 30.25 s; ok True  time 61.300000000000004 s   [12.2 s]; (40. s)")];
  # MAJOR-1: three "<number> s" quantities of the real check lines must stay DIFFERENT when the quantity changes
  my @s = (['c1-asm/asm-c', 'PASS  S2 t = 5: the C pair gap Re(log u_1 - log u_4) = 0.31856141 (= 3.8808724 s) exceeds the certified lower bound (96/25) s = 0.31520639', '3.8808724 s', '3.9000000 s'],
           ['c1-quart/c1q-a', 'PASS  A3: ... y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3) (identity in s)', '(1-2s)/3', '(1-3s)/3'],
           ['c3-asm/asm-b', 'PASS  I3 PARTNER POSITION: ... and at the distance 4 s (1 +- delta) from (1, k)', 'distance 4 s', 'distance 5 s']);
  for my $c (@s) { (my $y = $c->[1]) =~ s/\Q$c->[2]\E/$c->[3]/; die "control text\n" if $y eq $c->[1];
    push @ctl, ["a changed '<number> s' quantity ($c->[0]: $c->[2] -> $c->[3]) is DIFFERENT after normalisation", norm($c->[1]) ne norm($y)]; }
  # MAJOR-2: path-storing data written by Put with its line breaks (as in the shipped K.m) against the same data written in this tree
  my $orig = "{\"note\" -> \"m6-K (workflow 6, 8 Oct 2026): E7 Part K.  \\\nConventions: h = 2 nu/z.\", \"inputs\" -> \n"
        . "  {\"group\" -> {\"G:/My \\\nDrive/Projects/TypeECRC/scripts/data/e7/e7-group-data.m\", \n"
        . "     \"a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380\"}, \n"
        . "   \"MKexact\" -> \n    {\n     \"G:/My Drive/Projects/TypeECRC/work/route2e7/lr7/p2/data/e7k1x-result.m\"\\\n"
        . ", \"d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d\"}}, \"t\" -> 2.5, \"rest\" -> <| \n   \"a\" -> 1|>}\n";
  my $regen = "{\"note\" -> \"m6-K (workflow 6, 8 Oct 2026): E7 Part K.  Conventions: h = 2 nu/z.\", \n \"inputs\" -> {\"group\" -> \n"
            . "    {\"$PW/\@project/scripts/data/e7/e7-\\\ngroup-data.m\", \"a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380\"}, \n"
            . "   \"MKexact\" -> {\"$PW/\@project/work/route2e7/lr7/p2/\\\ndata/e7k1x-result.m\", \n"
            . "     \"d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d\"}}, \"t\" -> 2.5, \"rest\" -> <|\"a\" -> 1 |>}\n";
  push @ctl, ["the same path-storing data written with other line breaks and the tree's paths is EQUAL after normalisation (positive control)",
    (cmpTexts($orig, $regen, 1))[0] eq 'IDENTICAL AFTER NORMALISATION'];
  (my $r1 = $regen) =~ s/a9d82bee17787f5bbb5f/a9d82bef17787f5bbb5f/ or die "control text\n";
  push @ctl, ["a changed hash next to a wrapped path string is DIFFERENT", (cmpTexts($orig, $r1, 1))[0] eq 'DIFFERENT'];
  (my $r2 = $regen) =~ s/e7-\\\ngroup-data\.m/e7-\\\ngroup-dat4.m/ or die "control text\n";
  push @ctl, ["a changed file name inside a wrapped path string is DIFFERENT", (cmpTexts($orig, $r2, 1))[0] eq 'DIFFERENT'];
  (my $r3 = $regen) =~ s/"t" -> 2\.5/"t" -> 2.6/ or die "control text\n";
  push @ctl, ["a changed number in path-storing data is DIFFERENT", (cmpTexts($orig, $r3, 1))[0] eq 'DIFFERENT']; }
my $nctl = 0; for my $c (@ctl) { push @rep, ($c->[1] ? "CONTROL PASS  " : "CONTROL FAIL  ") . $c->[0]; $nctl++ if $c->[1]; }
push @rep, sprintf("controls: %d of %d as stated", $nctl, scalar(@ctl));
$cnt{'CONTROLS FAILED'} = @ctl - $nctl if $nctl < @ctl;
my @sum = map { sprintf("  %-45s %d", $_, $cnt{$_}) } sort keys %cnt;
my $bad = 0; $bad += $cnt{$_} for grep { /DIFFERENT|NO ORIGINAL|NOT REGENERATED|CONTROLS FAILED/ } keys %cnt;
my $txt = "compare-e7i.pl " . scalar(localtime) . "  tree $TREE" . (%tagsel ? "  tags " . join(',', sort keys %tagsel) : '') . "\n"
        . join("\n", @rep) . "\nSUMMARY\n" . join("\n", @sum) . "\n" . ($bad ? "$bad comparison(s) DIFFERENT / without original / not regenerated / controls failed\n" : "no difference beyond the normalisation\n");
if ($opt{report}) { open my $r, '>:raw', $opt{report} or die "cannot write $opt{report}\n"; print $r $txt; close $r; }
print $txt;
exit($bad ? 1 : 0);
