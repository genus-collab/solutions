#!/usr/bin/perl
# compare-e8i.pl TREE [--tags=t1,t2,...] [--report=FILE] [--orig=PROJECT] [--show=K] [--expected=FILE] [--lists=DIR]
#   (adapted from tools/compare-e7i.pl of scripts/e7-iritani; rewritten by pkg-fix on 20 Oct 2026 after the static review, MAJOR-2, MAJOR-5,
#   MINOR-3)  Compares the regeneration in the scripts tree TREE with the original computations:
#   (1) OUTPUTS: the regenerated files under TREE/out/e8-iritani: EVERY output declared in tools/outputs-e8i.tsv (with --tags: those of the
#       given entries) and, without --tags, every other file found under out/e8-iritani too (reported as "not declared"; the run-time unpack
#       unpack/ and the runs' own working copies, e.g. route2e8/o2/b-s212/F-copy, are listed once per folder), each with its original: the
#       third column of outputs-e8i.tsv, data/<rel> = TREE/e8-iritani/data/<rel>, logs-original/<rel>, or @P/<path> = the project file
#       <project>/<path> read in place (--orig=PROJECT, default the environment variable PKG_PROJECT or G:/My Drive/Projects/TypeECRC: the
#       k1x outputs, whose originals are cited in place, decision D-12).  A declared output that the regeneration did not write is reported
#       NOT REGENERATED (and counts).
#   (2) LOGS: every regenerated log TREE/logs/<tag>.log of an entry of tools/origlogs.txt (with --tags: those) -- or, for an origlogs line
#       with out:<rel>, the log of record that the script wrote, TREE/out/e8-iritani/<rel> -- with its original TREE/e8-iritani/logs-original/
#       <rel>: the CHECK LINES (lines starting with PASS or FAIL, also indented ones) and the verdict (rule of run-all.sh); a log without
#       check lines (the bash entries) on all its non-empty lines.
#   (3) THE [pkg] LINES of every regenerated log (MAJOR-2): "[pkg] read shipped original <- <rel>" (a declared output or final log read from
#       its shipped original): a STALE READ, counted, when the producer of <rel> is a run-list entry that is no (transitive) dependency of
#       the reader (tools/deps-e8i.tsv; a missing dependency, round 3), or when it was regenerated in this tree (its log exists; a race or a
#       file the producer did not write); otherwise listed as information (a dependency not regenerated here, e.g. a run on its own);  "[pkg] MISSING
#       <rel>": counted unless <rel> matches a PKG-MISSING-OK row of the expected-differences file (files absent by design: the scripts' tests
#       for their own FAILED.m, ...);  every "read outside the package" and every "REFUSED" line: counted.  "[pkg] shipped original of an
#       output of this run" and "[pkg] absent output of this run" are information.
#   (4) FINAL-COPIES (decision D-O4): every file of the assembled folders lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final that is a
#       copy of a declared output or a final log (tools/final-copies-e8i.tsv) against the regenerated source: BYTE-IDENTICAL / DIFFERENT
#       (an output, byte for byte), CHECK LINES IDENTICAL / DIFFERENT (a log), SOURCE NOT REGENERATED; see section (4) below.
#   STATUSES: BYTE-IDENTICAL; NORMALISED-IDENTICAL (equal after the normalisation below); EXPECTED DIFFERENCES ONLY (equal once the rows of
#   tools/expected-diffs-e8i.txt for that file are applied -- the rows used are named); DIFFERENT (counted; ALL differing lines or items
#   are shown, after the expected rows are applied); NOT REGENERATED; NO ORIGINAL (counted).  Exit 0 iff nothing counted and every control
#   comes out as stated.
#   WOLFRAM DATA FILES (.m, .wl): Put writes InputForm at page width 78 and breaks a long string with "\" + newline INSIDE the string and a
#   long line with "\" + newline outside strings; both sides are first brought to a canonical text (every "\" + newline removed, outside
#   strings the blanks next to , { } [ ] ( ) | removed and other runs of blanks collapsed), cut into items after each comma outside strings.
#   Other files (logs, .txt) are compared line by line.
#   NORMALISATION (both sides): carriage returns removed; backslashes -> "/" ONLY inside a Windows path (a token starting with a drive
#   letter, MINOR-3); drive letters upper case, /c/... -> C:/...; path prefixes -> tokens (this tree's virtual folders, out/, data/,
#   logs-original/, the original project folder, the session scratchpad and its map M of tools/maps-e8i.tsv, the laptop scratchpad, the
#   Stanage bundle folders, the tc-local unpack); dates -> <DATE>; run times ONLY in their contexts ("[12.3 s]", "(12.3 s)", "<n> s" after
#   run time | time | took | elapsed | after | in | limit of | limit); "date" -> "..." fields -> <DATE>; the "time" -> <number> fields ONLY in
#   the files with an OUT-TIME row (the a1 corner series store run times there; the certified tracker's "time" is the event time t);
#   the memory used after "peak memory", "max memory", "MaxMemoryUsed" -> <M>;  tc-<pid>- -> tc-<PID>-; a final " (<DATE>)" dropped (verdict-recheck.sh's output file).
#   THE HASH-CONSISTENCY RULE (rows LOG-HASH / OUT-HASH): a stored sha256 (64 hex digits, or an 8- or 16-digit prefix followed by "...") may
#   differ only if the ORIGINAL value is the sha256 of the shipped original of a file X (e8-iritani/data/X, logs-original/X, or a file X of
#   the in-place fallback lists cited/fallback-*.sha256, or a run-of-record file of tools/orig-hashes-e8i.tsv, taken from a cited tarball)
#   and the REGENERATED value is the sha256 of the regenerated X (out/e8-iritani/X, or
#   the regenerated log of record of X).  A file without such a row whose only differences would satisfy it is reported DIFFERENT with a
#   note saying so.  (Round 3:) X is never a V row of tools/pkg-list.txt (every script reads the shipped original of a V row, so its
#   stored sha256 stays the original's), and for an output or log of a verblogs entry X is no .log/.txt/.sha256 file (R1'), of an
#   allverb entry nothing.  An output whose original is not in data/ but in the in-place fallback (cited/fallback-*.sha256) is compared
#   with the project's file when that has the cited sha256.
#   OUT-CRLF rows (round 4): the regenerated file must equal the original byte for byte once carriage returns are removed, with no other
#   normalisation (the cluster VERDICT.txt: the Stanage original is LF, check-c1 on Windows writes CRLF).
#   PIN rows: the sha256 of the regenerated file with carriage returns removed must equal the pin (the D-12 pin 00f05639 of e8k1x-result.m:
#   the Stanage original is LF, the desktop writes CRLF).
#   CONTROLS (in memory, run every time and counted; each must come out as stated): see the end of this file (the first 44: the E7 ones, the
#   review's cmptest cases C1-C10 in memory, and pkg-fix's: planted changes after the by-design items, the hash rule both ways, the [pkg]
#   classification, the backslash, "time" and memory rules, and 5 for FINAL-COPIES; 69 since round 5: round 3 the V-row hash map and the
#   stale-read rule, round 4 the a1-levi / s8-cert / VERDICT.txt rows on the shipped originals, round 5 the narrowed rows and OUT-RENAMED).
#   (Round 5) every expected-differences row the comparison does not use is listed ("row NOT USED by this comparison"); --lists=DIR
#   takes the package lists from DIR (e.g. a newer stage's tools/) for a tree made with the same scripts.
use strict; use warnings; use Digest::SHA; use File::Find;
my ($TREE, %opt);
for my $a (@ARGV) { if ($a =~ /^--(tags|report|orig|show|expected|lists)=(.*)$/) { $opt{$1} = $2 } elsif (!defined $TREE) { $TREE = $a } else { die "unexpected argument $a\n" } }
die "usage: compare-e8i.pl TREE [--tags=..] [--report=FILE] [--orig=PROJECT] [--show=K] [--expected=FILE] [--lists=DIR]\n" unless defined $TREE;
$TREE =~ s{\\}{/}g; $TREE =~ s{/+\z}{};
my $K = $opt{show} // 0;   # 0 = all lines of a DIFFERENT file (MAJOR-5); K > 0 caps them
my $PKG = "$TREE/e8-iritani"; my $OUTD = "$TREE/out/e8-iritani";
my $TL = $opt{lists} // "$PKG/tools";   # (round 5) --lists=DIR: the package lists (outputs, origlogs, pkg-list, runs, deps, final-copies, orig-hashes, maps, expected-diffs) from DIR, e.g. a newer stage's tools/, for a tree made with the same scripts
my $ORIG = $opt{orig} // ($ENV{PKG_PROJECT} // 'G:/My Drive/Projects/TypeECRC');
my $ROOTP  = 'G:/My Drive/Projects/TypeECRC';
my $ROOTSP = '<scratch>/scratchpad';
my $ROOTLP = '<scratch-2>/scratchpad';
sub slurp { my $f = shift; open my $h, '<:raw', $f or return undef; local $/; my $t = <$h>; close $h; return $t; }
sub shaF { my $f = shift; return undef unless -f $f; my $s = Digest::SHA->new(256); $s->addfile($f, 'b'); return $s->hexdigest; }
sub winform { my $p = shift; $p =~ s{\\}{/}g; $p =~ s{^/([a-zA-Z])/}{uc($1) . ':/'}e; $p =~ s{^([a-z]):/}{uc($1) . ':/'}e; return $p; }
my $TW = winform($TREE); my $PW = "$TW/e8-iritani";
my @MAP = (
  ["$PW/\@project", '<P>'], ["$PW/\@scratchpad", '<SP>'], ["$TW/out/e8-iritani", '<P>/work'], ["$PW/data", '<P>/work'],
  ["$PW/logs-original", '<P>/work'], [$PW, '<P>/work'], ["$TW/data", '<P>/scripts/data'], [$TW, '<P>/scripts'],
  [$ROOTSP, '<SP>'], [$ROOTLP, '<P>/work'], [$ROOTP, '<P>'], ['/g/My Drive/Projects/TypeECRC', '<P>'],
  ['/users/<user>/TypeECRC/scripts/e8-lr-c1', '<P>/cluster/e8-lr-c1'], ['/users/<user>/TypeECRC/scripts/e8-k1x', '<P>/work/bundles/e8-k1x'],
  ['<user home>/tc-local/cluster/e8-thim-classes', '<P>/work/unpack/e8-thim-classes'] );
my @SPMAP;
{ my $mt = slurp("$TL/maps-e8i.tsv") // die "no tools/maps-e8i.tsv\n"; $mt =~ s/\r//g;
  for my $l (split /\n/, $mt) { my @f = split /\t/, $l, -1; push @SPMAP, [$f[1], $f[2]] if @f >= 3 && $f[0] eq 'M'; }
  @SPMAP = sort { length($b->[0]) <=> length($a->[0]) } @SPMAP; }
my $NUM = qr/\d+(?:\.\d*)?(?:`[0-9.]*)?(?:\*\^-?\d+)?/;
# ---------------------------------------------------------------- normalisation
sub pathSlash { my $s = shift;   # backslashes -> "/" inside a Windows path only (MINOR-3)
  $s =~ s{(?<![A-Za-z0-9])([A-Za-z]:(?:\\\\|\\|/)[^"\s,;<>|*?\]\)\}]*)}{ my $x = $1; $x =~ s{\\\\|\\}{/}g; $x }ge; return $s; }
sub norm { my ($s, $o) = @_; $o //= {}; $s =~ s/\r//g; $s = pathSlash($s);
  $s =~ s{(?<![A-Za-z0-9])/([a-z])/}{uc($1) . ':/'}ge; $s =~ s{(?<![A-Za-z0-9])([a-z]):/}{uc($1) . ':/'}ge;
  for my $m (@MAP) { my ($from, $to) = @$m; $s =~ s/\Q$from\E/$to/gi; }
  for my $m (@SPMAP) { my ($a, $b) = @$m; (my $a0 = $a) =~ s{/\z}{}; (my $b0 = $b) =~ s{/\z}{}; my $to = $b0 eq '' ? '<P>/work' : "<P>/work/$b0";
    $s =~ s{<SP>/\Q$a0\E(?=[/"\s,;)\]]|$)}{$to}g; }
  $s =~ s{<P>/work/project(?=[/"\s,;)\]]|$)}{<P>}g; $s =~ s{<P>/work/scratchpad/}{<SP>/}g;
  $s =~ s{\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)\s+\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+\d{4}\s+\d{1,2}:\d{2}:\d{2}}{<DATE>}g;
  $s =~ s{\b(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun)\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+\d{1,2}\s+\d{1,2}:\d{2}:\d{2}(?:\s+[A-Z]{2,6})?\s+\d{4}}{<DATE>}g;
  $s =~ s{\b\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}(?:\.\d+)?}{<DATE>}g;
  $s =~ s{"date"\s*->\s*"[^"]*"}{"date" -> "<DATE>"}g;
  $s =~ s{"time"\s*->\s*[0-9.`*^\-]+}{"time" -> <T>}g if $o->{time};
  $s =~ s{\[\s*$NUM ?s\s*\]}{[<T> s]}g;
  $s =~ s{\(\s*$NUM s\s*\)}{(<T> s)}g;
  $s =~ s{\b(run time|time|took|elapsed|after|in|limit of|limit)(:?\s+)$NUM s\b}{$1$2<T> s}gi;
  $s =~ s{\b(peak memory|max memory|MaxMemoryUsed)(:?\s+)\d+(?:\.\d+)? ?(MB|GB|kB|KB)\b}{$1$2<M> $3}g;   # memory used, a run measurement (pkg-fix smoke run of asm-a)
  $s =~ s{tc-\d+-}{tc-<PID>-}g;
  $s =~ s{ \(<DATE>\)$}{};
  return $s; }
# the canonical text of a Wolfram data file (see the header), and its items
sub canonText { my $t = shift; $t =~ s/\r//g; my $n = length $t; my ($i, $o, $ws) = (0, '', 0);
  my $flushws = sub { my $next = shift; if ($ws) { $o .= ' ' unless $o eq '' || index(',{}[]()|', substr($o, -1)) >= 0 || index(',{}[]()|', $next) >= 0; $ws = 0; } };   # last char by substr (a regex on the growing text would be quadratic)
  while ($i < $n) { my $c = substr($t, $i, 1);
    if ($c eq '"') { $flushws->('"'); my $s = '"'; $i++;
      while ($i < $n) { my $d = substr($t, $i, 1);
        if ($d eq '\\') { my $e = substr($t, $i + 1, 1); if ($e eq "\n") { $i += 2; next; } $s .= $d . $e; $i += 2; next; }
        $s .= $d; $i++; last if $d eq '"'; }
      $o .= $s; next; }
    if ($c eq '\\' && substr($t, $i + 1, 1) eq "\n") { $i += 2; next; }
    if ($c =~ /[ \t\n]/) { $ws = 1; $i++; next; }
    $flushws->($c); $o .= $c; $i++; }
  return $o; }
sub cutItems { my $o = shift; my (@items, $cur, $ins); $cur = ''; $ins = 0;
  for (my $i = 0; $i < length $o; $i++) { my $c = substr($o, $i, 1); $cur .= $c;
    if ($ins) { if ($c eq '\\') { $i++; $cur .= substr($o, $i, 1); next; } $ins = 0 if $c eq '"'; next; }
    $ins = 1 if $c eq '"'; if ($c eq ',') { push @items, $cur; $cur = ''; } }
  push @items, $cur if $cur ne ''; return @items; }
# OUT-KEY: "key" -> <balanced expression> replaced by "key" -> <MASKED> in the canonical text
sub maskKey { my ($o, $key, $opt) = @_; my $out = ''; my $pos = 0;   # (round 5) $opt: 'last' = only the last occurrence; else a regex masked inside the value
  my $nOcc = () = $o =~ /"\Q$key\E"\s*->\s*/g; my $iOcc = 0;   # "key" -> (the canonical text writes "key" ->{...} or "key" -> 1)
  while ($o =~ /"\Q$key\E"\s*->\s*/g) { my ($j, $e) = ($-[0], $+[0]); next if $j < $pos; $iOcc++; my $k = $e; my ($d, $ins) = (0, 0);
    while ($k < length $o) { my $c = substr($o, $k, 1);
      if ($ins) { if ($c eq '\\') { $k += 2; next; } $ins = 0 if $c eq '"'; $k++; next; }
      if ($c eq '"') { $ins = 1; $k++; next; }
      if ($c =~ /[\[{(]/ || ($c eq '<' && substr($o, $k + 1, 1) eq '|')) { $d++; $k += ($c eq '<' ? 2 : 1); next; }
      if ($c =~ /[\]})]/ || ($c eq '|' && substr($o, $k + 1, 1) eq '>')) { last if $d == 0; $d--; $k += ($c eq '|' ? 2 : 1); next; }
      last if $c eq ',' && $d == 0; $k++; }
    my $val = substr($o, $e, $k - $e);
    if (defined $opt && $opt eq 'last') { $val = '<MASKED>' if $iOcc == $nOcc; } elsif (defined $opt && $opt ne '') { my $re = qr/$opt/; $val =~ s/$re/<MASKED>/g; } else { $val = '<MASKED>'; }
    $out .= substr($o, $pos, $j - $pos) . "\"$key\" -> " . $val;
    $pos = $k; pos($o) = $k; }
  return $out . substr($o, $pos); }
sub verdictOf { my $txt = shift; my @l = split /\n/, $txt, -1;
  my ($np, $nf) = (scalar(grep { /^PASS/ } @l), scalar(grep { /^FAIL/ } @l));
  my @m = ($txt =~ /(ALL CHECKS PASSED|SOME CHECKS FAILED|[0-9]+ CHECK\(S\) FAILED|HARD TIME LIMIT|MEMORY LIMIT)/g);
  my $v = @m ? $m[-1] : ''; if ($v eq '') { my @a = ($txt =~ /(ABNORMAL END)/g); $v = $a[-1] // ''; } $v = 'no verdict line' if $v eq '';
  return ($v, $np, $nf); }
sub checkLines { return grep { /^\s*(PASS|FAIL)/ } split /\n/, shift; }   # also the indented PASS/FAIL lines (MINOR-3)
sub cut { my $s = shift; return length($s) > 600 ? substr($s, 0, 600) . " ...(" . length($s) . " chars)" : $s; }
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
# ---------------------------------------------------------------- the expected-differences file
my $EXPF = $opt{expected} // "$TL/expected-diffs-e8i.txt";
my (@RULES, @MISSOK, @MISSOKTXT, @SEENMISS, $inCtl);
sub globRe { my $g = shift; my $r = quotemeta($g); $r =~ s/\\\*/[^\/]*/g; return qr/^$r$/; }
if (-f $EXPF) { my $t = slurp($EXPF); $t =~ s/\r//g;
  for my $l (split /\n/, $t) { next if $l =~ /^\s*(#|\z)/; my @f = split /\t/, $l;
    if ($f[0] eq 'PKG-MISSING-OK') { push @MISSOK, qr/$f[1]/; push @MISSOKTXT, $f[1]; next; }
    die "expected-diffs: bad row: $l\n" unless $f[0] =~ /^(LOG-ADD|LOG-MASK|LOG-HASH|OUT-KEY|OUT-MASK|OUT-HASH|OUT-TIME|OUT-CRLF|OUT-RENAMED|PIN)$/ && defined $f[1];
    push @RULES, { kind => $f[0], re => globRe($f[1]), file => $f[1], a => $f[2], b => $f[3], used => 0 }; } }
sub rulesFor { my ($rel, $side) = @_; return grep { $_->{kind} =~ /^\Q$side\E-|^PIN$/ && $rel =~ $_->{re} } @RULES; }
# ---------------------------------------------------------------- the hash maps (for the hash-consistency rule)
my (%origX, %regX, %regXnl, $hashReady);   # original sha256 -> [X], X -> regenerated sha256
my (%flogOf, %logAlt);            # tag -> log rel, tag -> out:<rel>
{ my $ol = slurp("$TL/origlogs.txt") // die "no tools/origlogs.txt\n"; $ol =~ s/\r//g;
  for my $l (split /\n/, $ol) { next if $l =~ /^\s*(#|\z)/; my ($t, $rel, $alt) = split /\s+/, $l; $flogOf{$t} = $rel; $logAlt{$t} = $1 if defined $alt && $alt =~ /^out:(.+)$/; } }
sub regenLogOf { my $t = shift; return defined $logAlt{$t} ? "$OUTD/$logAlt{$t}" : "$TREE/logs/$t.log"; }
sub buildHash { return if $hashReady++;
  for my $top ('data', 'logs-original') { next unless -d "$PKG/$top";
    find({ no_chdir => 1, wanted => sub { return unless -f $_; (my $r = $File::Find::name) =~ s{\A\Q$PKG\E/$top/}{}; push @{$origX{shaF($_)}}, $r; } }, "$PKG/$top"); }
  if (opendir my $cd, "$PKG/cited") { for my $f (grep { /^fallback-.*\.sha256\z/ } readdir $cd) { my $t = slurp("$PKG/cited/$f"); $t =~ s/\r//g;
      for my $l (split /\n/, $t) { push @{$origX{$1}}, $2 if $l =~ /^([0-9a-f]{64}) \*work\/(.+)$/; } } closedir $cd; }
  # the run-of-record files that are not shipped but whose sha256 outputs store (tools/orig-hashes-e8i.tsv: from a cited tarball)
  if (my $oh = slurp("$TL/orig-hashes-e8i.tsv")) { $oh =~ s/\r//g; for my $l (split /\n/, $oh) { push @{$origX{$1}}, $2 if $l =~ /^([0-9a-f]{64})\t(\S+)/; } }
  if (-d $OUTD) { find({ no_chdir => 1, wanted => sub { return unless -f $_; (my $r = $File::Find::name) =~ s{\A\Q$OUTD\E/}{}; $regX{$r} = shaF($_); } }, $OUTD); }
  for my $t (keys %flogOf) { my $f = regenLogOf($t); $regX{$flogOf{$t}} = shaF($f) if -f $f; }
  delete $regX{$_} for grep { isVrow($_) } keys %regX;
  %regXnl = map { $_ => $regX{$_} } grep { !/\.(log|txt|sha256)\z/ } keys %regX; }
# (pkg-fix round 3) the hash rule follows what the consumer READ: a V row (pkgVerbatim) is read from the shipped original by every script,
# so a stored hash of it is never mapped to a regenerated file (the first regeneration: lr8m6 upts.m stores the sha256 of the V row
# lr8/p1/data/e8-xijets.m, 939ae3ac..., although p1-mom regenerated that file); an output or log of a verblogs entry keeps the original
# hashes of the .log/.txt/.sha256 files it read (R1'), of an allverb entry every original hash.
my (@VROW, %vflag, %scriptOf);
my @NOLIST;   # lists absent from the tree (a synthetic test tree): their rules are then not applied, and the report says so
{ my $pl = slurp("$TL/pkg-list.txt") // do { push @NOLIST, 'pkg-list.txt'; '' }; $pl =~ s/\r//g;
  for my $l (split /\n/, $pl) { next if $l =~ /^\s*(#|\z)/; my @f = split /\s+/, $l;
    if ($f[0] eq 'V') { push @VROW, $f[1]; next; }
    next unless $f[0] eq 'S'; my ($o, $rel, $fl) = ($f[1], undef, '');
    for (my $i = 2; $i < @f; $i++) { if ($f[$i] eq '->') { $rel = $f[++$i]; } elsif ($f[$i] =~ /^(verblogs|allverb)=1$/) { $fl = $1 unless $fl eq 'allverb'; } }
    unless (defined $rel) { ($rel = $o) =~ s{^work/}{}; $rel = "project/$o" if $o =~ m{^cluster/}; } $vflag{$rel} = $fl if $fl; }
  my $rl = slurp("$TL/runs-e8i.txt") // do { push @NOLIST, 'runs-e8i.txt'; '' }; $rl =~ s/\r//g;
  for my $l (split /\n/, $rl) { next if $l =~ /^\s*(#|\z)/; my @f = split /\|/, $l; next unless @f >= 2; (my $s = $f[1]) =~ s{^e8-iritani/}{}; $scriptOf{$f[0]} = $s; } }
my %fbSha; my $fbReady;
sub fallbackSha { my $rel = shift; unless ($fbReady++) { if (opendir my $cd, "$PKG/cited") { for my $f (grep { /^fallback-.*\.sha256\z/ } readdir $cd) {
        my $t = slurp("$PKG/cited/$f") // ''; $t =~ s/\r//g; for my $l (split /\n/, $t) { $fbSha{$2} = $1 if $l =~ /^([0-9a-f]{64}) \*work\/(.+)$/; } } closedir $cd; } }
  return $fbSha{$rel}; }
sub renamedOK { my ($src, $sh) = @_; my $p = "$PKG/data/$src"; return (-f $p && defined $sh && shaF($p) eq $sh) ? 1 : 0; }   # (round 5) OUT-RENAMED
sub isVrow { my $r = shift; for my $v (@VROW) { return 1 if $r eq $v || ($v =~ m{/\z} && index($r, $v) == 0); } return 0; }
sub hxFor { my $fl = ''; for my $t (@_) { my $f = $vflag{$scriptOf{$t} // ''} // ''; $fl = $f if $f eq 'allverb' || ($f eq 'verblogs' && $fl eq ''); }
  return $fl eq 'allverb' ? [\%origX, {}] : $fl eq 'verblogs' ? [\%origX, \%regXnl] : [\%origX, \%regX]; }
# the hash-consistency rule applied to the ORIGINAL side: every stored hash that is the sha256 of the shipped original of a file X that was
# regenerated is replaced by the sha256 of the regenerated X (also its 8- and 16-digit prefixes followed by "..."); returns (text, count)
sub hashMapOrig { my ($s, $ox, $rx) = @_; my $n = 0;
  my $rep = sub { my $h = shift; my %cand; for my $x (@{$ox->{$h} || []}) { $cand{$rx->{$x}} = 1 if defined $rx->{$x}; }
    return undef unless keys(%cand) == 1; my ($r) = keys %cand; return $r eq $h ? undef : $r; };
  $s =~ s{(?<![0-9a-f])([0-9a-f]{64})(?![0-9a-f])}{ my $r = $rep->($1); defined $r ? do { $n++; $r } : $1 }ge;
  if ($s =~ /[0-9a-f]{8}(?:[0-9a-f]{8})?\.\.\./) { my %pre; for my $h (keys %$ox) { $pre{substr($h, 0, 8)}{$h} = 1; $pre{substr($h, 0, 16)}{$h} = 1; }
    $s =~ s{(?<![0-9a-f])([0-9a-f]{16}|[0-9a-f]{8})(?=\.\.\.)}{ my $p = $1; my @hs = keys %{$pre{$p} || {}}; my $r = @hs == 1 ? $rep->($hs[0]) : undef;
      defined $r ? do { $n++; substr($r, 0, length $p) } : $p }ge; }
  return ($s, $n); }
# ---------------------------------------------------------------- the comparison of two texts
# returns (status, \@details, \@rulesUsed, $note)
sub cmpTexts { my ($A, $B, $wl, $rel, $side, $hx) = @_; $hx //= [\%origX, \%regX];
  return ('BYTE-IDENTICAL', [], [], '') if $A eq $B;
  my @rs = rulesFor($rel, $side); my %o; $o{time} = 1 if grep { $_->{kind} eq 'OUT-TIME' } @rs;
  # (round 4) OUT-CRLF: the ONLY allowed difference is CRLF against LF line ends; the texts are compared byte for byte after removing the
  # carriage returns, WITHOUT any other normalisation (no dates, run times or paths masked)
  if (my ($cr) = grep { $_->{kind} eq 'OUT-CRLF' } @rs) { (my $x = $A) =~ s/\r//g; (my $y = $B) =~ s/\r//g;
    return ('EXPECTED DIFFERENCES ONLY', [], [$cr], '') if $x eq $y;
    return ('DIFFERENT', [difflines([split /\n/, $x, -1], [split /\n/, $y, -1])], [], ' (OUT-CRLF: compared without normalisation)'); }
  my (@a, @b);
  if ($wl) { @a = cutItems(norm(canonText($A), \%o)); @b = cutItems(norm(canonText($B), \%o)); }
  else { @a = map { norm($_, \%o) } split /\n/, $A, -1; @b = map { norm($_, \%o) } split /\n/, $B, -1; }
  my @timeUsed = ($o{time} && $wl && (join('', @a) ne norm(canonText($A), {}) || join('', @b) ne norm(canonText($B), {}))) ? (grep { $_->{kind} eq 'OUT-TIME' } @rs) : ();   # (round 5)   # one normalisation pass over the canonical text (no rule spans an item comma)
  return ('NORMALISED-IDENTICAL', [], [grep { $_->{kind} eq 'OUT-TIME' } @rs], '') if join("\n", @a) eq join("\n", @b);
  my (@used, @problems); push @used, @timeUsed;
  # apply the expected rows
  for my $r (grep { $_->{kind} eq 'OUT-KEY' } @rs) { next unless $wl; my $ca = maskKey(join('', @a), $r->{a}, $r->{b}); my $cb = maskKey(join('', @b), $r->{a}, $r->{b});
    if ($ca ne join('', @a) || $cb ne join('', @b)) { push @used, $r; } @a = cutItems($ca); @b = cutItems($cb); }
  for my $r (grep { $_->{kind} eq 'OUT-MASK' } @rs) { my $re = qr/$r->{a}/; my $k = 0; for (@a, @b) { $k += s/$re/<MASKED>/g; } push @used, $r if $k; }
  for my $r (grep { $_->{kind} eq 'LOG-MASK' } @rs) { my $re = qr/$r->{b}/; my $k = 0;
    for (@a, @b) { next unless index($_, $r->{a}) == 0; $k += s/$re/<MASKED>/g; } push @used, $r if $k; }
  for my $r (grep { $_->{kind} eq 'LOG-ADD' } @rs) { my @ia = grep { index($_, $r->{a}) == 0 } @a; my @ib = grep { index($b[$_], $r->{a}) == 0 } 0 .. $#b;
    if (@ia || @ib != 1) { push @problems, "  ! the expected added check line \"$r->{a}...\" is in the original " . scalar(@ia) . " time(s) and in the regenerated log " . scalar(@ib) . " time(s) (expected 0 and 1)"; next; }
    splice(@b, $ib[0], 1); push @used, $r; }
  my @hr = grep { $_->{kind} =~ /-HASH$/ } @rs;
  if (@hr) { buildHash() unless defined $hx->[2]; my $k = 0; for (@a) { my ($x, $n) = hashMapOrig($_, $hx->[0], $hx->[1]); $_ = $x; $k += $n; } push @used, @hr if $k; }
  if (!@problems && join("\n", @a) eq join("\n", @b)) { return ('EXPECTED DIFFERENCES ONLY', [], \@used, ''); }
  my @det = (@problems, difflines(\@a, \@b)); my $note = '';
  unless (@hr) { buildHash() unless defined $hx->[2]; my @a2 = map { (hashMapOrig($_, $hx->[0], $hx->[1]))[0] } @a;
    $note = ' (the remaining differences satisfy the hash-consistency rule: add a ' . ($side eq 'OUT' ? 'OUT' : 'LOG') . '-HASH row if they are expected)' if !@problems && join("\n", @a2) eq join("\n", @b); }
  return ('DIFFERENT', \@det, \@used, $note); }
# ---------------------------------------------------------------- the report
my @rep; my %cnt;
sub result { my ($kind, $what, $res, $det, $used, $note) = @_; $cnt{"$kind $res"}++;
  my $u = ($used && @$used) ? '  [expected rows: ' . join('; ', map { "$_->{kind} $_->{file}" . (defined $_->{a} ? " '" . substr($_->{a}, 0, 50) . "'" : '') } @$used) . ']' : '';
  $_->{used}++ for @{$used || []};
  push @rep, sprintf("%-4s %-28s %s%s%s", $kind, $res, $what, $u, $note // '');
  my @d = @{$det || []}; if ($K > 0 && @d > $K) { my $more = @d - $K; @d = (@d[0 .. $K - 1], "  ... $more more differing lines (--show=0 shows all)"); } push @rep, @d; }
my %tagsel = map { $_ => 1 } grep { $_ ne '' } split /,/, ($opt{tags} // '');
# ---------------------------------------------------------------- (1) outputs
my (%outs, %declared, %origOf, %prodOf);
{ open my $oh, '<:raw', "$TL/outputs-e8i.tsv" or die "no tools/outputs-e8i.tsv\n"; <$oh>;
  while (my $l = <$oh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*$/; my ($t, $rel, $orig) = split /\t/, $l; push @{$prodOf{$rel}}, $t; $declared{$rel} = join(',', @{$prodOf{$rel}}); $origOf{$rel} = $orig // "data/$rel";
    $outs{$rel} = 1 if !%tagsel || $tagsel{$t}; } close $oh; }
# a declared output that is the log of record of its entry (out:<rel>) is compared in (2) only
my %isAltLog = map { $logAlt{$_} => 1 } keys %logAlt; delete $outs{$_} for keys %isAltLog;
my %bulk; my @BULK = ('unpack/', 'route2e8/o2/b-s212/', 'route2e8/o2/s214/data/startcopy/', 'project/cluster/e8-lr-c1/results/levi-S4/ckpt/', 'outside/', 'relative/');
if (!%tagsel && -d $OUTD) { find({ wanted => sub { if (-f $_) { (my $r = $File::Find::name) =~ s{\A\Q$OUTD\E/}{}; return if $isAltLog{$r};
      if (!$declared{$r} && (my ($b) = grep { index($r, $_) == 0 } @BULK)) { $bulk{$b}++; return; } $outs{$r} = 1; } }, no_chdir => 1 }, $OUTD); }
push @rep, sprintf("OUT  %-28s %s (%d files; working copies and unpacks of the runs, not compared)", 'NOT COMPARED', $_, $bulk{$_}) for grep { !/^(outside|relative)\// } sort keys %bulk;
for my $b (grep { /^(outside|relative)\// } sort keys %bulk) { push @rep, sprintf("OUT  %-28s %s (%d files: writes the package REFUSED and redirected)", 'DIFFERENT', $b, $bulk{$b}); $cnt{'OUT DIFFERENT'}++; }
for my $rel (sort keys %outs) {
  my $what = $declared{$rel} ? "$rel ($declared{$rel})" : "$rel (not declared in tools/outputs-e8i.tsv)";
  my $rg = "$OUTD/$rel";
  if (! -f $rg) { result('OUT', $what, 'NOT REGENERATED'); next; }
  my $ospec = $origOf{$rel} // "data/$rel";
  my $og = $ospec =~ m{^\@P/(.+)$} ? "$ORIG/$1" : "$PKG/$ospec";
  $what .= "; original $ospec" if $ospec ne "data/$rel";
  my @pins = grep { $_->{kind} eq 'PIN' && $rel =~ $_->{re} } @RULES;
  for my $p (@pins) { my $t = slurp($rg); $t =~ s/\r//g; my $s = Digest::SHA::sha256_hex($t); $p->{used}++;
    if ($s eq $p->{a}) { push @rep, sprintf("PIN  %-28s %s: the sha256 of the regenerated file without carriage returns is the pin %s", 'MATCH', $rel, substr($p->{a}, 0, 16) . '...'); $cnt{'PIN MATCH'}++; }
    else { push @rep, sprintf("PIN  %-28s %s: the sha256 of the regenerated file without carriage returns is %s, NOT the pin %s", 'DIFFERENT', $rel, $s, $p->{a}); $cnt{'PIN DIFFERENT'}++; } }
  if (! -f $og && $ospec eq "data/$rel" && (my $fs = fallbackSha($rel))) {   # (round 3) a file of the in-place fallback (cited/fallback-*.sha256): the project's, if it has the cited sha256
    my $pf = "$ORIG/work/$rel"; if (-f $pf && shaF($pf) eq $fs) { $og = $pf; $what .= "; original in place work/$rel (cited fallback list)"; } }
  # (round 5) OUT-RENAMED <out> <shipped rel>: a file that a run makes by RENAMING the shipped original of <shipped rel> (copy-on-write of
  # the package): it must be byte-identical to that shipped original
  if (! -f $og && (my ($rr) = grep { $_->{kind} eq 'OUT-RENAMED' && $rel =~ $_->{re} } @RULES)) { my $src = "$PKG/data/$rr->{a}";
    if (renamedOK($rr->{a}, shaF($rg))) { result('OUT', $what . "; byte-identical to the shipped original data/$rr->{a}", 'EXPECTED DIFFERENCES ONLY', [], [$rr], ''); }
    else { result('OUT', $what . "; NOT byte-identical to the shipped original data/$rr->{a}", 'DIFFERENT', [], [], ''); } next; }
  if (! -f $og) { result('OUT', $what, 'NO ORIGINAL'); next; }
  my ($res, $det, $used, $note) = cmpTexts(slurp($og), slurp($rg), ($rel =~ /\.(m|wl)\z/ ? 1 : 0), $rel, 'OUT', hxFor(@{$prodOf{$rel} || []}));
  $what .= '; compared as canonical Wolfram items' if $res ne 'BYTE-IDENTICAL' && $rel =~ /\.(m|wl)\z/;
  result('OUT', $what, $res, $det, $used, $note); }
# ---------------------------------------------------------------- (2) logs, (3) their [pkg] lines
my %regenLogTag;   # tags whose log was regenerated in this tree
for my $t (keys %flogOf) { $regenLogTag{$t} = 1 if -f "$TREE/logs/$t.log" || (defined $logAlt{$t} && -f "$OUTD/$logAlt{$t}"); }
my %producersOf; push @{$producersOf{$_}}, @{$prodOf{$_}} for keys %prodOf; for my $t (keys %flogOf) { push @{$producersOf{$flogOf{$t}}}, $t; }
# (round 3) the dependencies of the run list (tools/deps-e8i.tsv), for the STALE READ rule: a producer that is no (transitive) dependency of
# the reader is a missing dependency whether or not it was regenerated in this tree
my %depsOf; { my $dt = slurp("$TL/deps-e8i.tsv") // do { push @NOLIST, 'deps-e8i.tsv'; '' }; $dt =~ s/\r//g;
  for my $l (split /\n/, $dt) { my @f = split /\t/, $l; next if !@f || $f[0] eq 'tag'; $depsOf{$f[0]} = [grep { length } split /,/, ($f[1] // '')]; } }
my %ancOf; sub ancestorsOf { my $t = shift; return $ancOf{$t} if $ancOf{$t}; my %a; my @s = @{$depsOf{$t} || []};
  while (@s) { my $x = shift @s; next if $a{$x}++; push @s, @{$depsOf{$x} || []}; } return $ancOf{$t} = \%a; }
sub pkgLines { my ($t, $txt) = @_; my (@prob, @info);
  for my $l (grep { /^\[pkg\] / } split /\n/, $txt) {
    if ($l =~ /^\[pkg\] read shipped original <- (\S+)/) { my $r = $1; my $anc = ancestorsOf($t);
      my @nd = grep { $_ ne $t && $depsOf{$_} && !$anc->{$_} } @{$producersOf{$r} || []};
      my @p = grep { $_ ne $t && $regenLogTag{$_} } @{$producersOf{$r} || []};
      if (@nd) { push @prob, "  ! STALE READ: $l  (its producer " . join(',', @nd) . " is a run-list entry but NOT a dependency of $t: a missing dependency)"; }
      elsif (@p) { push @prob, "  ! STALE READ: $l  (its producer " . join(',', @p) . " was regenerated in this tree: a race or a file the producer did not write)"; }
      else { push @info, "  . $l  (its producer " . join(',', @{$producersOf{$r} || ['?']}) . " was not regenerated in this tree)"; } next; }
    if ($l =~ /^\[pkg\] MISSING (\S+)/) { my $r = $1; push @SEENMISS, $r unless $inCtl; if (grep { $r =~ $_ } @MISSOK) { push @info, "  . $l  (absent by design: PKG-MISSING-OK)"; } else { push @prob, "  ! $l"; } next; }
    if ($l =~ /read outside the package|REFUSED/) { push @prob, "  ! $l"; next; }
    if ($l =~ /^\[pkg\] (shipped original of an output of this run|absent output of this run)/) { push @info, "  . $l"; next; } }
  return (\@prob, \@info); }
open my $lh, '<:raw', "$TL/origlogs.txt" or die "no tools/origlogs.txt\n";
while (my $l = <$lh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*(#|\z)/; my ($t, $rel, $alt) = split /\s+/, $l;
  next if %tagsel && !$tagsel{$t};
  my $rg = (defined $alt && $alt =~ /^out:(.+)$/) ? "$OUTD/$1" : "$TREE/logs/$t.log";
  if (! -f $rg) { result('LOG', "$t ($rel)", 'NOT REGENERATED') if %tagsel || -d "$TREE/logs"; next; }
  my $og = "$PKG/logs-original/$rel"; if (! -f $og) { result('LOG', "$t ($rel)", 'NO ORIGINAL'); next; }
  my ($A, $B) = (slurp($og), slurp($rg)); $A =~ s/\r//g; $B =~ s/\r//g;
  my @a = checkLines($A); my @b = checkLines($B);
  my ($va, $pa, $fa) = verdictOf($A); my ($vb, $pb, $fb) = verdictOf($B);
  my $what = 'check lines';
  if (!@a && !@b) { @a = grep { /\S/ && !/^\[pkg\] / } split /\n/, $A; @b = grep { /\S/ && !/^\[pkg\] / } split /\n/, $B; $what = 'all lines (no check lines)'; }
  push @a, "VERDICT $va"; push @b, "VERDICT $vb";
  my $info = sprintf("%s (%s): original %d PASS / %d FAIL, regenerated %d PASS / %d FAIL; compared: %s", $t, $rel, $pa, $fa, $pb, $fb, $what);
  my ($res, $det, $used, $note) = cmpTexts(join("\n", @a), join("\n", @b), 0, $rel, 'LOG', hxFor($t));
  result('LOG', $info, $res, $det, $used, $note);
  my @pk = ($B); my $sched = "$TREE/logs/$t.log"; if ($rg ne $sched && -f $sched) { my $s = slurp($sched); $s =~ s/\r//g; push @pk, $s; }
  my (@prob, @inf); for my $x (@pk) { my ($p, $i) = pkgLines($t, $x); push @prob, @$p; push @inf, @$i; }
  my %u; @prob = grep { !$u{$_}++ } @prob; %u = (); @inf = grep { !$u{$_}++ } @inf;
  if (@prob) { push @rep, sprintf("PKG  %-28s %s: %d [pkg] line(s) to look at, %d for information", 'DIFFERENT', $t, scalar(@prob), scalar(@inf)); push @rep, @prob, @inf; $cnt{'PKG DIFFERENT'}++; }
  elsif (@inf) { push @rep, sprintf("PKG  %-28s %s: %d [pkg] line(s) for information", 'INFORMATION ONLY', $t, scalar(@inf)); push @rep, @inf; $cnt{'PKG INFORMATION ONLY'}++; } }
close $lh;
# ---------------------------------------------------------------- (4) FINAL-COPIES (the user's decision D-O4, 21 Oct 2026)
# The assembled folders lr8c1/c1-asm/final and lr8c1/post-s3/bind/asm/final are not re-assembled (their readers check the shipped copies).
# Every file of them that is a byte copy of a declared output or of a final log (tools/final-copies-e8i.tsv: the map, with the evidence
# sha256(shipped final/ copy) = sha256(original of the source) and the source's producer) is compared with the REGENERATED source:
#   an output: BYTE FOR BYTE -> BYTE-IDENTICAL or DIFFERENT;  a final log (a regenerated log never equals its original byte for byte: dates,
#   run times): its check lines and verdict as in (2) -> CHECK LINES IDENTICAL or DIFFERENT;  the source not regenerated in this tree ->
#   SOURCE NOT REGENERATED (counted, like NOT REGENERATED).  Files with no regenerated source (copied scripts, records, controls, copies of
#   scripts/data) are counted once as information.  With --tags: the rows whose source producer is selected.
sub finalStatus { my ($copy, $regen, $kind) = @_;   # returns (status, details)
  if ($kind eq 'output') { return ('BYTE-IDENTICAL') if $copy eq $regen;
    my $i = 0; $i++ while $i < length($copy) && $i < length($regen) && substr($copy, $i, 1) eq substr($regen, $i, 1);
    return ('DIFFERENT', "  ! first differing byte at offset $i (copy " . length($copy) . " bytes, regenerated source " . length($regen) . " bytes)"); }
  (my $A = $copy) =~ s/\r//g; (my $B = $regen) =~ s/\r//g;
  my @a = map { norm($_) } checkLines($A); my @b = map { norm($_) } checkLines($B);
  push @a, 'VERDICT ' . (verdictOf($A))[0]; push @b, 'VERDICT ' . (verdictOf($B))[0];
  return ('CHECK LINES IDENTICAL') if join("\n", @a) eq join("\n", @b);
  return ('DIFFERENT', difflines(\@a, \@b)); }
{ my $fc = slurp("$TL/final-copies-e8i.tsv");
  if (!defined $fc) { push @rep, "FINAL  (no tools/final-copies-e8i.tsv: the check is not made)"; }
  else { $fc =~ s/\r//g; my $nNone = 0;
    for my $l (split /\n/, $fc) { next if $l =~ /^#/ || $l !~ /\t/; my ($frel, $fsha, $kind, $srcs, $prods) = split /\t/, $l, -1;
      if ($kind eq 'none') { $nNone++; next; }
      my @s = split /,/, $srcs; my @p = split /,/, $prods; next if %tagsel && !grep { $tagsel{$_} } @p;
      my $copy = slurp("$PKG/data/$frel"); my $what = "$frel <- " . join(', ', map { "$s[$_] ($p[$_])" } 0 .. $#s);
      if (!defined $copy) { $cnt{'FINAL NO ORIGINAL'}++; push @rep, sprintf("FINAL %-27s %s (the shipped final/ copy is missing)", 'NO ORIGINAL', $what); next; }
      my (@res, @det);
      for my $i (0 .. $#s) { my $rg = $kind eq 'log' ? regenLogOf($p[$i]) : "$OUTD/$s[$i]"; my $r = slurp($rg);
        if (!defined $r) { push @res, 'SOURCE NOT REGENERATED'; next; } my ($st, @d) = finalStatus($copy, $r, $kind); push @res, $st; push @det, @d; }
      my $st = (grep { $_ eq 'DIFFERENT' } @res) ? 'DIFFERENT' : (grep { $_ eq 'SOURCE NOT REGENERATED' } @res) ? 'SOURCE NOT REGENERATED' : $res[0];
      $cnt{"FINAL $st"}++; push @rep, sprintf("FINAL %-27s %s", $st, $what); push @rep, @det; }
    push @rep, sprintf("FINAL %-27s %d files of the two final/ folders (copied scripts, records, controls, copies of scripts/data: nothing regenerates their sources)", 'NOT A COPY OF AN OUTPUT', $nNone) if $nNone && !%tagsel; } }
# ---------------------------------------------------------------- controls (in memory; each must come out as stated)
my %usedByRegen = map { ($_ => $_->{used}) } @RULES; $inCtl = 1;   # (round 5) before the controls, which also use rows
my @ctl;
{ my $st = sub { my ($A, $B, $wl, $rel, $side, $hx) = @_; return (cmpTexts($A, $B, $wl, $rel, $side, $hx // [{}, {}, 1]))[0]; };
  my $x = "a = {1, 2.5, \"x\"};\nPASS  check one\n"; (my $y = $x) =~ s/2\.5/2.6/;
  push @ctl, ["a number changed in a data line is DIFFERENT", $st->($x, $y, 0, 'zz/none.txt', 'OUT') eq 'DIFFERENT'];
  push @ctl, ["a check line changed from PASS to FAIL is DIFFERENT", norm("PASS  c1") ne norm("FAIL  c1")];
  push @ctl, ["a path below another root is DIFFERENT", norm("$ROOTP/work/eki/data/a.m") ne norm("$ROOTP/work/eki/data/b.m")];
  push @ctl, ["the same path in the original and in this tree is EQUAL after normalisation (positive control)", norm("$ROOTP/work/eki/data/a.m") eq norm("$TW/out/e8-iritani/eki/data/a.m")];
  push @ctl, ["a scratchpad path of the original runs (lr8) and the virtual path of this tree are EQUAL after normalisation (positive control)", norm("$ROOTSP/lr8/a1/data/x.m") eq norm("$PW/\@project/work/route2e8/lr8/a1/data/x.m")];
  push @ctl, ["the tc-local unpack of the original o4 run and the run-time unpack of this tree are EQUAL after normalisation (positive control)", norm("<user home>/tc-local/cluster/e8-thim-classes/data/c.m") eq norm("$TW/out/e8-iritani/unpack/e8-thim-classes/data/c.m")];
  push @ctl, ["a scratchpad path in another workflow folder (lr8c1 vs lr8) is DIFFERENT", norm("$ROOTSP/lr8c1/a1/data/x.m") ne norm("$PW/\@project/work/route2e8/lr8/a1/data/x.m")];
  push @ctl, ["a date and run times in their contexts are EQUAL after normalisation (positive control)",
    norm("x Thu 8 Oct 2026 14:03:11 [2.2 s]; run time 1.5 s; ok True  time 7.7 s   [98. s]; (3.1 s)") eq norm("x Wed 7 Oct 2026 09:01:05 [12.25 s]; run time 30.25 s; ok True  time 61.300000000000004 s   [12.2 s]; (40. s)")];
  push @ctl, ["the memory used in its contexts (peak memory, max memory, MaxMemoryUsed) is EQUAL after normalisation, a byte count is not (positive and negative control)",
    norm("run time 39.2 s;  peak memory 142 MB; max memory 157 MB; MaxMemoryUsed 322 MB") eq norm("run time 40.1 s;  peak memory 143 MB; max memory 150 MB; MaxMemoryUsed 300 MB") && norm("(161406 bytes)") ne norm("(161407 bytes)")];
  my @s = (['c1-asm/asm-c', 'PASS  S2 t = 5: the C pair gap Re(log u_1 - log u_4) = 0.31856141 (= 3.8808724 s) exceeds the certified lower bound (96/25) s = 0.31520639', '3.8808724 s', '3.9000000 s'],
           ['c1-quart/c1q-a', 'PASS  A3: ... y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3) (identity in s)', '(1-2s)/3', '(1-3s)/3'],
           ['c3-asm/asm-b', 'PASS  I3 PARTNER POSITION: ... and at the distance 4 s (1 +- delta) from (1, k)', 'distance 4 s', 'distance 5 s']);
  for my $c (@s) { (my $y = $c->[1]) =~ s/\Q$c->[2]\E/$c->[3]/; die "control text\n" if $y eq $c->[1];
    push @ctl, ["a changed '<number> s' quantity ($c->[0]: $c->[2] -> $c->[3]) is DIFFERENT after normalisation", norm($c->[1]) ne norm($y)]; }
  my $orig = "{\"note\" -> \"m6-K (workflow 6, 8 Oct 2026): E7 Part K.  \\\nConventions: h = 2 nu/z.\", \"inputs\" -> \n"
        . "  {\"group\" -> {\"G:/My \\\nDrive/Projects/TypeECRC/scripts/data/e7/e7-group-data.m\", \n"
        . "     \"a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380\"}, \n"
        . "   \"MKexact\" -> \n    {\n     \"G:/My Drive/Projects/TypeECRC/work/route2e7/lr7/p2/data/e7k1x-result.m\"\\\n"
        . ", \"d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d\"}}, \"t\" -> 2.5, \"rest\" -> <| \n   \"a\" -> 1|>}\n";
  my $regen = "{\"note\" -> \"m6-K (workflow 6, 8 Oct 2026): E7 Part K.  Conventions: h = 2 nu/z.\", \n \"inputs\" -> {\"group\" -> \n"
            . "    {\"$PW/\@project/scripts/data/e7/e7-\\\ngroup-data.m\", \"a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380\"}, \n"
            . "   \"MKexact\" -> {\"$PW/\@project/work/route2e7/lr7/p2/\\\ndata/e7k1x-result.m\", \n"
            . "     \"d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d\"}}, \"t\" -> 2.5, \"rest\" -> <|\"a\" -> 1 |>}\n";
  push @ctl, ["the same path-storing data written with other line breaks and the tree's paths is EQUAL after normalisation (positive control)", $st->($orig, $regen, 1, 'zz/k.m', 'OUT') eq 'NORMALISED-IDENTICAL'];
  (my $r1 = $regen) =~ s/a9d82bee17787f5bbb5f/a9d82bef17787f5bbb5f/ or die "control text\n";
  push @ctl, ["a changed hash next to a wrapped path string is DIFFERENT", $st->($orig, $r1, 1, 'zz/k.m', 'OUT') eq 'DIFFERENT'];
  (my $r2 = $regen) =~ s/e7-\\\ngroup-data\.m/e7-\\\ngroup-dat4.m/ or die "control text\n";
  push @ctl, ["a changed file name inside a wrapped path string is DIFFERENT", $st->($orig, $r2, 1, 'zz/k.m', 'OUT') eq 'DIFFERENT'];
  (my $r3 = $regen) =~ s/"t" -> 2\.5/"t" -> 2.6/ or die "control text\n";
  push @ctl, ["a changed number in path-storing data is DIFFERENT", $st->($orig, $r3, 1, 'zz/k.m', 'OUT') eq 'DIFFERENT'];
  # ---- pkg-fix controls (rules installed temporarily for the test files zz-ctl/...)
  my @saved = @RULES;
  push @RULES, { kind => 'LOG-ADD', re => globRe('zz-ctl/ray.log'), file => 'zz-ctl/ray.log', a => 'PASS  [pkg] the pinned rays', used => 0 },
               { kind => 'LOG-ADD', re => globRe('zz-ctl/ray.log'), file => 'zz-ctl/ray.log', a => 'PASS  CONTROL detected: [pkg] the ray 1', used => 0 },
               { kind => 'LOG-MASK', re => globRe('zz-ctl/s212.log'), file => 'zz-ctl/s212.log', a => 'PASS  F0-1: ', b => '\[\d+ deleted\]', used => 0 },
               { kind => 'LOG-MASK', re => globRe('zz-ctl/s212.log'), file => 'zz-ctl/s212.log', a => 'PASS  S2 log: ', b => ';\s+\d+(?:\.\d+)? s\]', used => 0 },
               { kind => 'OUT-KEY', re => globRe('zz-ctl/build.m'), file => 'zz-ctl/build.m', a => 'degTimes', used => 0 },
               { kind => 'OUT-HASH', re => globRe('zz-ctl/h.m'), file => 'zz-ctl/h.m', used => 0 },
               { kind => 'OUT-TIME', re => globRe('zz-ctl/series.m'), file => 'zz-ctl/series.m', used => 0 };
  my $ro = "PASS  one\nPASS  two\nVERDICT ALL CHECKS PASSED"; my $rr = "PASS  one\nPASS  two\nPASS  [pkg] the pinned rays are fine\nPASS  CONTROL detected: [pkg] the ray 1 is refused\nVERDICT ALL CHECKS PASSED";
  push @ctl, ["C1 (review): the D5 lines of a ray log are EXPECTED DIFFERENCES ONLY", $st->($ro, $rr, 0, 'zz-ctl/ray.log', 'LOG') eq 'EXPECTED DIFFERENCES ONLY'];
  (my $rr2 = $rr) =~ s/PASS  two/PASS  two (planted)/;
  push @ctl, ["C1 (review): a planted change of an original check line BESIDE the D5 lines is DIFFERENT", $st->($ro, $rr2, 0, 'zz-ctl/ray.log', 'LOG') eq 'DIFFERENT'];
  (my $rr3 = $rr) =~ s/PASS  CONTROL detected: \[pkg\] the ray 1 is refused\n//;
  push @ctl, ["a missing expected D5 line is DIFFERENT", $st->($ro, $rr3, 0, 'zz-ctl/ray.log', 'LOG') eq 'DIFFERENT'];
  my $bo = "<|\"degTimes\" -> {{0, 0.02}, {1, 0.03}}, \"coef\" -> {1, 2, 3}, \"z\" -> 5|>"; my $bn = "<|\"degTimes\" -> {{0, 0.01}, {1, 0.05}}, \"coef\" -> {1, 2, 3}, \"z\" -> 5|>";
  push @ctl, ["C2 (review): the per-degree run times (degTimes) of the k1x build are EXPECTED DIFFERENCES ONLY", $st->($bo, $bn, 1, 'zz-ctl/build.m', 'OUT') eq 'EXPECTED DIFFERENCES ONLY'];
  (my $bn2 = $bn) =~ s/\{1, 2, 3\}/{1, 2, 4}/;
  push @ctl, ["C2 (review): a planted integer change AFTER the degTimes item is DIFFERENT", $st->($bo, $bn2, 1, 'zz-ctl/build.m', 'OUT') eq 'DIFFERENT'];
  my $so = "PASS  F0-1: none present  [0 deleted]\nPASS  S2 log: reads  [checks passed 81, failed 0;  30 s]\nPASS  S3 other  [7 s]";
  my $sn = "PASS  F0-1: none present  [1 deleted]\nPASS  S2 log: reads  [checks passed 81, failed 0;  21 s]\nPASS  S3 other  [6 s]";
  push @ctl, ["C10 (review): the named s212 check lines (F0-1 count, a run time inside a longer bracket) are EXPECTED DIFFERENCES ONLY", $st->($so, $sn, 0, 'zz-ctl/s212.log', 'LOG') eq 'EXPECTED DIFFERENCES ONLY'];
  (my $sn2 = $sn) =~ s/checks passed 81, failed 0;  21 s/checks passed 80, failed 1;  21 s/;
  push @ctl, ["a changed check count inside the masked s212 bracket is DIFFERENT (only the run time is masked)", $st->($so, $sn2, 0, 'zz-ctl/s212.log', 'LOG') eq 'DIFFERENT'];
  push @ctl, ["the same s212 run-time change in a file WITHOUT the rows is DIFFERENT", $st->($so, $sn, 0, 'zz-ctl/other.log', 'LOG') eq 'DIFFERENT'];
  my ($hA, $hB, $hC) = ('1' x 63 . 'a', '2' x 63 . 'b', '3' x 63 . 'c'); my $hx = [{$hA => ['route2e8/x/data/f.log']}, {'route2e8/x/data/f.log' => $hB, 'route2e8/x/data/g.log' => $hC}, 1];
  my $ho = "{\"f.log\" -> \"$hA\", \"n\" -> 1}"; my $hn = "{\"f.log\" -> \"$hB\", \"n\" -> 1}";
  push @ctl, ["the hash-consistency rule: the original's sha256 of the shipped X against the regenerated X's sha256 is EXPECTED DIFFERENCES ONLY", $st->($ho, $hn, 1, 'zz-ctl/h.m', 'OUT', $hx) eq 'EXPECTED DIFFERENCES ONLY'];
  (my $hn2 = $hn) =~ s/$hB/$hC/;
  push @ctl, ["the hash-consistency rule: the sha256 of ANOTHER regenerated file is DIFFERENT", $st->($ho, $hn2, 1, 'zz-ctl/h.m', 'OUT', $hx) eq 'DIFFERENT'];
  (my $hn3 = $hn) =~ s/"n" -> 1/"n" -> 2/;
  push @ctl, ["the hash-consistency rule does not hide a planted change beside the hash", $st->($ho, $hn3, 1, 'zz-ctl/h.m', 'OUT', $hx) eq 'DIFFERENT'];
  push @ctl, ["the same hash difference in a file WITHOUT an OUT-HASH row is DIFFERENT", $st->($ho, $hn, 1, 'zz-ctl/other.m', 'OUT', $hx) eq 'DIFFERENT'];
  # (round 3) the hash map follows what the consumer read: a V row is never mapped (both sides store the original's sha256); the outputs of a
  # verblogs entry keep the original sha256 of the logs it read, but not of a data file it read
  { my ($vA, $vB, $yA, $yB) = ('4' x 63 . 'd', '5' x 63 . 'e', '6' x 63 . 'f', '7' x 63 . '0');
    my @sV = @VROW; my %sF = %vflag; my %sS = %scriptOf;   # the lists of this test: a file V row, a prefix V row, a verblogs and an allverb script
    @VROW = ('zz/v/data/x.m', 'zz/vtree/'); %vflag = ('zz/s-vl.wls' => 'verblogs', 'zz/s-av.wls' => 'allverb'); %scriptOf = ('e8i-zz-vl' => 'zz/s-vl.wls', 'e8i-zz-av' => 'zz/s-av.wls', 'e8i-zz-n' => 'zz/s-n.wls');
    my %oX = ($vA => ['zz/v/data/x.m'], $yA => ['route2e8/x/data/y.m']); my %rX = ('zz/v/data/x.m' => $vB, 'route2e8/x/data/y.m' => $yB);
    my %rXv = %rX; delete $rXv{$_} for grep { isVrow($_) } keys %rXv;
    my $vo = "{\"v\" -> \"$vA\", \"y\" -> \"$yA\"}"; my $vn = "{\"v\" -> \"$vA\", \"y\" -> \"$yB\"}";
    push @ctl, ["(round 3) isVrow: a file V row and a file below a prefix V row are V rows, another file is not", isVrow('zz/v/data/x.m') && isVrow('zz/vtree/a/b.m') && !isVrow('route2e8/x/data/y.m') && !isVrow('zz/v/data/x.mm')];
    push @ctl, ["(round 3) a stored sha256 of a V row (the original's on both sides) beside a regenerated input is EXPECTED DIFFERENCES ONLY with the V row out of the map", $st->($vo, $vn, 1, 'zz-ctl/h.m', 'OUT', [\%oX, \%rXv, 1]) eq 'EXPECTED DIFFERENCES ONLY'];
    push @ctl, ["(round 3) the same with the V row mapped to its regenerated sha256 (the rule before round 3) is DIFFERENT", $st->($vo, $vn, 1, 'zz-ctl/h.m', 'OUT', [\%oX, \%rX, 1]) eq 'DIFFERENT'];
    push @ctl, ["(round 3) hxFor: a verblogs entry gets the map without .log/.txt/.sha256 files, an allverb entry no map, an ordinary entry the full map",
      hxFor('e8i-zz-vl')->[1] == \%regXnl && !%{hxFor('e8i-zz-av')->[1]} && hxFor('e8i-zz-n')->[1] == \%regX];
    @VROW = @sV; %vflag = %sF; %scriptOf = %sS;
    push @ctl, ["(round 3) the package's own list: lr8/p1/data/e8-xijets.m is a V row of tools/pkg-list.txt" . (@NOLIST ? ' (NOT TESTED: no tools/' . join(', ', @NOLIST) . ' in this tree)' : ''),
      @NOLIST ? 1 : isVrow('route2e8/lr8/p1/data/e8-xijets.m')]; }
  # (round 4) the rows of the second regeneration on the SHIPPED ORIGINALS with the rows of the expected-differences file in force: a change
  # of a run-time / memory field (G2: a1-levi; s8-cert certTime) or of the line ends only (G3: VERDICT.txt) is EXPECTED, a change of
  # anything else in the same file is DIFFERENT
  { my @c4 = (['route2e8/lr8/a1/data/a1-levi-5-2-4.m', qr/"tExpand" -> 6\.8099608/, '"tExpand" -> 16.8099608', qr/"peakPartialTerms" -> 74175/, '"peakPartialTerms" -> 74176'],
              ['route2e8/lr8/a1/data/a1-levi-7-1-6-8.m', qr/"maxMemMB" -> [0-9.]+/, '"maxMemMB" -> 999.9', qr/"identity" -> True/, '"identity" -> False'],
              ['route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m', qr/"certTime" -> [0-9.]+/, '"certTime" -> 243.3344676', qr/"sgn" -> 1\b/, '"sgn" -> -1']);
    for my $c (@c4) { my ($rel, $re1, $new1, $re2, $new2) = @$c; my $o = slurp("$PKG/data/$rel");
      unless (defined $o) { push @ctl, ["(round 4) $rel: NOT TESTED (no shipped original in this tree)", 1]; next; }
      (my $x = $o) =~ s/$re1/$new1/; my $ok1 = $x ne $o;
      push @ctl, ["(round 4) $rel with a run-time/memory field changed is EXPECTED DIFFERENCES ONLY (rows of the expected-differences file)", $ok1 && $st->($o, $x, 1, $rel, 'OUT') eq 'EXPECTED DIFFERENCES ONLY'];
      (my $y = $o) =~ s/$re2/$new2/;
      push @ctl, ["(round 4) $rel with another field changed is DIFFERENT", $y ne $o && $st->($o, $y, 1, $rel, 'OUT') eq 'DIFFERENT']; }
    my $vrel = 'project/cluster/e8-lr-c1/results/VERDICT.txt'; my $v = slurp("$PKG/data/$vrel");
    if (defined $v) { (my $lf = $v) =~ s/\r//g; (my $crlf = $lf) =~ s/\n/\r\n/g; (my $chg = $crlf) =~ s/levi-S3/levi-S9/;
      push @ctl, ["(round 4) VERDICT.txt: the original's LF text written with CRLF is EXPECTED DIFFERENCES ONLY (OUT-CRLF)", $crlf ne $v && $st->($v, $crlf, 0, $vrel, 'OUT') eq 'EXPECTED DIFFERENCES ONLY'];
      push @ctl, ["(round 4) VERDICT.txt: CRLF and one letter changed is DIFFERENT", $chg ne $crlf && $st->($v, $chg, 0, $vrel, 'OUT') eq 'DIFFERENT'];
      (my $dt = $crlf) =~ s/(\d{4})/sprintf('%04d', $1 + 1)/e;
      push @ctl, ["(round 4) VERDICT.txt: CRLF and a number changed is DIFFERENT (OUT-CRLF does not normalise numbers or dates)", $dt ne $crlf && $st->($v, $dt, 0, $vrel, 'OUT') eq 'DIFFERENT']; }
    else { push @ctl, ["(round 4) VERDICT.txt: NOT TESTED (no shipped original in this tree)", 1]; } }
  # (round 5) the narrowed rows (stage C MINOR-3) on the shipped originals: the run-time parts still EXPECTED, the deterministic parts beside
  # them still DIFFERENT; and OUT-RENAMED
  { my @c5 = (['project/cluster/e8-lr-c1/results/levi-S4/out/levi-S4-result.m', qr/\{20, 1\.29, /, '{20, 1.88, ', qr/\{20, 1\.29, 165905, /, '{20, 1.29, 165906, ', 'checkpoints: a run time / a term count'],
              ['route2e8/s0/lr/data/e8-levi-reduce-summary.m', qr/0``7\.451544993495973/, '0``7.451544993495968', qr/\{\{2, 0\}, 1, /, '{{2, 0}, 2, ', 'keyTable: a time / a count'],
              ['project/cluster/e8-lr-c1/results/check-c1.m', qr/"machine" -> "node144"\|>/, '"machine" -> "desktop"|>', qr/"machine" -> "node140"/, '"machine" -> "node141"', 'machine: the run\'s own (last) / a task record\'s']);
    for my $c (@c5) { my ($rel, $re1, $new1, $re2, $new2, $what) = @$c; my $o = slurp("$PKG/data/$rel");
      unless (defined $o) { push @ctl, ["(round 5) $rel: NOT TESTED (no shipped original in this tree)", 1]; next; }
      (my $x = $o) =~ s/$re1/$new1/; (my $y = $o) =~ s/$re2/$new2/;
      push @ctl, ["(round 5) $rel ($what): the first change is EXPECTED DIFFERENCES ONLY", $x ne $o && $st->($o, $x, 1, $rel, 'OUT') eq 'EXPECTED DIFFERENCES ONLY'];
      push @ctl, ["(round 5) $rel ($what): the second change is DIFFERENT", $y ne $o && $st->($o, $y, 1, $rel, 'OUT') eq 'DIFFERENT']; }
    my $lrel = 'route2e8/lr8c1/post-s3/bind/logs/bind-s3.log'; my $lg = slurp("$PKG/logs-original/$lrel");
    if (defined $lg) { $lg =~ s/\r//g; my ($k21) = grep { index($_, 'PASS  CONTROL detected: K21: ') == 0 } split /\n/, $lg;
      (my $more = $k21) =~ s/T4, T8/T4, T5, T6, T7, T8/; (my $less = $k21) =~ s/, V5;/;/;
      push @ctl, ["(round 5) bind-s3 K21: T5, T6, T7 added to the rejection list is EXPECTED DIFFERENCES ONLY", $more ne $k21 && $st->($k21, $more, 0, $lrel, 'LOG') eq 'EXPECTED DIFFERENCES ONLY'];
      push @ctl, ["(round 5) bind-s3 K21: a test dropped from the rejection list (V5) is DIFFERENT", $less ne $k21 && $st->($k21, $less, 0, $lrel, 'LOG') eq 'DIFFERENT']; }
    else { push @ctl, ["(round 5) bind-s3 K21: NOT TESTED (no original log in this tree)", 1]; }
    my $prel = 'route2e8/run1-checks/rd2/e8-coef/work/route2e8/coef/data/e8-coef.m';
    if (-f "$PKG/data/$prel") { my $sh = shaF("$PKG/data/$prel");
      push @ctl, ["(round 5) OUT-RENAMED: the shipped original itself is accepted as the renamed file, another file is not", renamedOK($prel, $sh) && !renamedOK($prel, '0' x 64)]; }
    else { push @ctl, ["(round 5) OUT-RENAMED: NOT TESTED (no shipped original in this tree)", 1]; } }
  my $eo ="{<|\"event\" -> \"ev-02\", \"time\" -> 16.392524`7.666190821677747, \"lift\" -> 3|>}"; (my $en = $eo) =~ s/16\.392524/16.402524/;
  push @ctl, ["C5 (review): an event time \"time\" -> t changed by 0.01 is DIFFERENT (no OUT-TIME row)", $st->($eo, $en, 1, 'zz-ctl/events.m', 'OUT') eq 'DIFFERENT'];
  push @ctl, ["a run time \"time\" -> <number> in a file with an OUT-TIME row is NORMALISED-IDENTICAL (positive control)", $st->($eo, $en, 1, 'zz-ctl/series.m', 'OUT') eq 'NORMALISED-IDENTICAL'];
  push @ctl, ["C9 (review): the string \"a\\nb\" against \"a/nb\" is DIFFERENT", $st->("{\"a\\nb\"}", "{\"a/nb\"}", 1, 'zz-ctl/str.m', 'OUT') eq 'DIFFERENT'];
  push @ctl, ["a Windows path with backslashes and the same path with slashes are EQUAL after normalisation (positive control)", norm("<user home>\\x\\y.m") eq norm("<user home>/x/y.m")];
  my $io = "PASS  B1\n    FAIL pieces 1.5e-3\nVERDICT ALL CHECKS PASSED"; (my $in = $io) =~ s/1\.5e-3/2.5e-3/;
  push @ctl, ["C4 (review): a changed indented FAIL diagnostic line is a check line and is DIFFERENT", scalar(grep { /^    FAIL/ } checkLines($in)) == 1 &&
    $st->(join("\n", checkLines($io)), join("\n", checkLines($in)), 0, 'zz-ctl/other.log', 'LOG') eq 'DIFFERENT'];
  my $po = "{\"inputs\" -> {\"G:/My Drive/Projects/TypeECRC/work/route2e8/lr8/b1/data/b1-book.m\" -> \"aaaa\"}}"; my $pn = "{\"inputs\" -> {\"$PW/data/route2e8/lr8/b1/data/b1-book.m\" -> \"aaaa\"}}";
  push @ctl, ["C6 (review): a stored path of the SHIPPED original (data/) normalises like the regenerated out/ path -- the stale read is caught by the [pkg] lines (next controls)", $st->($po, $pn, 1, 'zz-ctl/paths.m', 'OUT') eq 'NORMALISED-IDENTICAL'];
  my %saveR = %regenLogTag; my %saveP = %producersOf; %regenLogTag = ('e8i-zz-a' => 1); %producersOf = ('route2e8/zz/a.m' => ['e8i-zz-a'], 'route2e8/zz/b.m' => ['e8i-zz-b']);
  my ($p1) = pkgLines('e8i-zz-c', "[pkg] read shipped original <- route2e8/zz/a.m\n");
  push @ctl, ["C3/C6 (review): a read of a shipped original whose producer was regenerated in the tree is a counted STALE READ", @$p1 == 1];
  my ($p2, $i2) = pkgLines('e8i-zz-c', "[pkg] read shipped original <- route2e8/zz/b.m\n");
  push @ctl, ["a read of a shipped original whose producer was NOT regenerated is information only (the producer a dependency of the reader)", @$p2 == 0 && @$i2 == 1];
  { my %sD = %depsOf; my %sA = %ancOf; %ancOf = (); %depsOf = (%depsOf, 'e8i-zz-b' => [], 'e8i-zz-d' => ['e8i-zz-b']);
    my ($p4) = pkgLines('e8i-zz-c', "[pkg] read shipped original <- route2e8/zz/b.m\n");
    push @ctl, ["(round 3) a read of a shipped original whose producer is a run-list entry but no dependency of the reader is a counted STALE READ, also when that producer was not regenerated", @$p4 == 1 && $p4->[0] =~ /NOT a dependency/];
    my ($p5, $i5) = pkgLines('e8i-zz-d', "[pkg] read shipped original <- route2e8/zz/b.m\n");
    push @ctl, ["(round 3) the same read by an entry that depends on the producer (not regenerated) is information only", @$p5 == 0 && @$i5 == 1];
    %depsOf = %sD; %ancOf = %sA; }
  my ($p3) = pkgLines('e8i-zz-c', "[pkg] MISSING route2e8/lr8/b1/data/b1-input-that-the-run-of-record-had.m\n");
  push @ctl, ["C3 (review): a [pkg] MISSING line outside the allow-list is counted", @$p3 == 1];
  my ($p4) = pkgLines('e8i-zz-c', "[pkg] MISSING route2e8/o2/s213/data/e8-s213.FAILED.m\n");
  my $allowed = grep { 'route2e8/o2/s213/data/e8-s213.FAILED.m' =~ $_ } @MISSOK;
  push @ctl, ["a [pkg] MISSING line of a FAILED.m test is in the allow-list (PKG-MISSING-OK) and is not counted", $allowed && @$p4 == 0];
  my ($p5) = pkgLines('e8i-zz-c', "[pkg] write outside the package REFUSED (redirected below pkgOut/outside): C:/x\n[pkg] read outside the package <- D:/y\n");
  push @ctl, ["REFUSED and read-outside lines are counted", @$p5 == 2];
  # FINAL-COPIES (D-O4)
  my $fo = "<|\"enc\" -> {1, 2, 3}|>\r\n";
  push @ctl, ["FINAL-COPIES: a regenerated source equal to the shipped final/ copy is BYTE-IDENTICAL (positive control)", (finalStatus($fo, $fo, 'output'))[0] eq 'BYTE-IDENTICAL'];
  (my $fo2 = $fo) =~ s/3/4/;
  push @ctl, ["FINAL-COPIES: a planted change in the regenerated source is DIFFERENT", (finalStatus($fo, $fo2, 'output'))[0] eq 'DIFFERENT'];
  push @ctl, ["FINAL-COPIES: a CRLF/LF difference alone is DIFFERENT (byte for byte, no normalisation)", (finalStatus($fo, "<|\"enc\" -> {1, 2, 3}|>\n", 'output'))[0] eq 'DIFFERENT'];
  my $lo = "x Thu 8 Oct 2026 14:03:11\nPASS  a [2.1 s]\nALL CHECKS PASSED\n"; my $ln = "x Wed 21 Oct 2026 09:00:00\nPASS  a [3.5 s]\nALL CHECKS PASSED\n";
  push @ctl, ["FINAL-COPIES: a log copy against its regenerated log with the same check lines is CHECK LINES IDENTICAL (positive control)", (finalStatus($lo, $ln, 'log'))[0] eq 'CHECK LINES IDENTICAL'];
  (my $ln2 = $ln) =~ s/PASS  a/PASS  b/;
  push @ctl, ["FINAL-COPIES: a log copy against a regenerated log with a changed check line is DIFFERENT", (finalStatus($lo, $ln2, 'log'))[0] eq 'DIFFERENT'];
  %regenLogTag = %saveR; %producersOf = %saveP; @RULES = @saved; }
my $nctl = 0; for my $c (@ctl) { push @rep, ($c->[1] ? "CONTROL PASS  " : "CONTROL FAIL  ") . $c->[0]; $nctl++ if $c->[1]; }
push @rep, sprintf("controls: %d of %d as stated", $nctl, scalar(@ctl));
push @rep, "NOTE: no tools/" . join(', tools/', @NOLIST) . " in this tree: the V rows, verblogs flags and dependencies are unknown (hash rule without V-row exclusion; STALE READ by regeneration only)" if @NOLIST;
$cnt{'CONTROLS FAILED'} = @ctl - $nctl if $nctl < @ctl;
my @unusedRules = grep { !$_->{used} } @RULES;
for my $i (0 .. $#MISSOK) { my $re = $MISSOK[$i]; push @rep, "expected-differences row NOT USED by this comparison: PKG-MISSING-OK '$MISSOKTXT[$i]'" unless grep { $_ =~ $re } @SEENMISS; }
push @rep, "expected-differences row NOT USED by this comparison: $_->{kind} $_->{file}" . (defined $_->{a} ? " '$_->{a}'" : '') . (($_->{used} // 0) ? ' (used only by the controls)' : '') for grep { !$usedByRegen{$_} } @RULES;
push @rep, "expected-differences rows used: " . scalar(grep { $_->{used} } @RULES) . " of " . scalar(@RULES) . ($EXPF && -f $EXPF ? " ($EXPF)" : ' (no expected-differences file)');
my @sum = map { sprintf("  %-45s %d", $_, $cnt{$_}) } sort keys %cnt;
my $bad = 0; $bad += $cnt{$_} for grep { /DIFFERENT|NO ORIGINAL|NOT REGENERATED|CONTROLS FAILED/ } keys %cnt;
my $txt = "compare-e8i.pl " . scalar(localtime) . "  tree $TREE" . (%tagsel ? "  tags " . join(',', sort keys %tagsel) : '') . "\n"
        . join("\n", @rep) . "\nSUMMARY\n" . join("\n", @sum) . "\n" . ($bad ? "$bad comparison(s) DIFFERENT / without original / not regenerated / [pkg] lines to look at / controls failed\n" : "no difference beyond the normalisation and the expected differences\n");
if ($opt{report}) { open my $r, '>:raw', $opt{report} or die "cannot write $opt{report}\n"; print $r $txt; close $r; }
print $txt;
exit($bad ? 1 : 0);
