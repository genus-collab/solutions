#!/usr/bin/perl
# pack-e6i.pl SP STAGE TOOLS
#   Builds the package folder e6-iritani (Section 16: the Iritani form for E6) in STAGE/e6-iritani from the session scratchpad SP, as
#   listed in TOOLS/pkg-list.txt (see its header), with the package header TOOLS/pkg-header-e6i.wl, the pairs in TOOLS/pairs/ and the
#   original logs of TOOLS/origlogs.txt.  Writes STAGE/e6-iritani/PACKAGE.txt (every file: kind, sha256, origin, origin sha256, rewrites)
#   and prints an audit; exits 1 (nothing is kept) if any step or the audit fails.  MANIFEST.sha256 and README.txt are made separately.
#
#   Rewrites of S (scripts) and L (libraries), in this order:
#     P   the per-file pairs (literal; each OLD text must occur exactly once in the ORIGINAL file)
#     R3  "G:/My Drive/Projects/TypeECRC/scripts/data/..."  ->  Global`pkgData <> "/..."   (the shared data, scripts/data)
#         "G:/My Drive/Projects/TypeECRC..."                ->  Global`pkgProj <> "..."    (the folder that contains scripts/)
#     R1  "<scratchpad>..."                                  ->  Global`pkgSP <> "..."      (the inputs, e6-iritani/data, same layout)
#     R4  Put[ PutAppend[ Export[ DumpSave[ CreateDirectory[ ->  Global`pkgPut[ ...     (writes redirected to scripts/out/e6-iritani)
#     R5  Get[ Import[                                       ->  Global`pkgGet[ Global`pkgImport[   (read-after-write; packaged libraries)
#     R6  remaining mentions of the two machine paths (comments, printed text) -> "<scratchpad>", "<project>"
#   S files also get the header (after a "#!" line if there is one) with pkgDepth = the number of folders below e6-iritani.
use strict; use warnings;
use File::Path qw(make_path); use File::Copy qw(copy); use File::Find; use Digest::SHA;
my ($SP, $STAGE, $T) = @ARGV;
die "usage: pack-e6i.pl SP STAGE TOOLS\n" unless defined $T;
my $ABS  = '<scratch-2>/scratchpad';
my $PROJ = 'G:/My Drive/Projects/TypeECRC';
my $OUT = "$STAGE/e6-iritani";
die "refusing: $OUT exists (remove it first)\n" if -e $OUT;
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t; }
sub spit  { my ($f, $t) = @_; (my $d = $f) =~ s{/[^/]*\z}{}; make_path($d); open my $h, '>:raw', $f or die "cannot write $f\n"; print $h $t; close $h; }
sub sha   { my $f = shift; my $s = Digest::SHA->new(256); $s->addfile($f, 'b'); return $s->hexdigest; }
sub cpv   { my ($src, $dst) = @_; (my $d = $dst) =~ s{/[^/]*\z}{}; make_path($d); copy($src, $dst) or die "copy $src -> $dst failed: $!\n";
            die "copy check failed: $dst\n" unless sha($src) eq sha($dst); }
my $header = slurp("$T/pkg-header-e6i.wl"); $header =~ s/\r\n/\n/g; $header =~ s/\n*\z/\n/;
my (@rows, %seen, @problems, @report);
sub row { my ($dst, $kind, $src, $notes) = @_;
  die "duplicate target $dst\n" if $seen{$dst}++;
  my $full = "$OUT/$dst";
  push @rows, [$dst, $kind, sha($full), $src, (defined $src && -f "$SP/$src" ? sha("$SP/$src") : '-'), $notes // '-']; }
sub pairs_apply { my ($text, $pfile, $label) = @_;
  my $p = slurp("$T/pairs/$pfile"); $p =~ s/\r\n/\n/g; my $n = 0;
  while ($p =~ /^\@\@\@ OLD ([^\n]*)\n(.*?)\n\@\@\@ NEW\n(.*?)\@\@\@ END[ \t]*$/msg) {
    my ($l, $old, $new) = ($1, $2, $3); $new =~ s/\n\z//;
    my $c = () = $text =~ /\Q$old\E/g;
    if ($c != 1) { push @problems, "$label: pair '$l' ($pfile) matches $c times"; next; }
    my $i = index($text, $old); substr($text, $i, length($old)) = $new; $n++;
  }
  push @problems, "$label: no blocks parsed from $pfile" unless $n;
  return ($text, $n); }
sub rewrite { my ($text, $label) = @_;
  my %c;
  $c{R3} = 0;
  $c{R3} += ($text =~ s/"\Q$PROJ\E\/scripts\/data\//Global`pkgData <> "\//g);
  $c{R3} += ($text =~ s/"\Q$PROJ\E\/scripts\/data"/Global`pkgData/g);
  $c{R3} += ($text =~ s/"\Q$PROJ\E"/Global`pkgProj/g);
  $c{R3} += ($text =~ s/"\Q$PROJ\E\//Global`pkgProj <> "\//g);
  $c{R1} = 0;
  $c{R1} += ($text =~ s/"\Q$ABS\E"/Global`pkgSP/g);
  $c{R1} += ($text =~ s/"\Q$ABS\E\//Global`pkgSP <> "\//g);
  $c{R4} = ($text =~ s/(?<![A-Za-z0-9`\$])(Put|PutAppend|Export|DumpSave|CreateDirectory)\[/Global`pkg$1\[/g);
  $c{R5} = ($text =~ s/(?<![A-Za-z0-9`\$])(Get|Import)\[/Global`pkg$1\[/g);
  $c{R6} = 0;
  $c{R6} += ($text =~ s/\Q$ABS\E/<scratchpad>/g);
  $c{R6} += ($text =~ s/\Q$PROJ\E/<project>/g);
  return ($text, \%c); }
sub notes_of { my ($c, $np) = @_; my @n; push @n, "P x$np" if $np; for my $k (qw(R3 R1 R4 R5 R6)) { push @n, "$k x$c->{$k}" if $c->{$k} } return @n ? join(',', @n) : 'none'; }
# ---------------------------------------------------------------- the list
open my $lh, '<:raw', "$T/pkg-list.txt" or die "no list\n";
my $nS = 0; my $nL = 0; my $nD = 0;
while (my $line = <$lh>) {
  $line =~ s/\r?\n\z//; next if $line =~ /^\s*(#|\z)/;
  my @f = split /\s+/, $line; my $kind = shift @f;
  if ($kind eq 'G') {
    my ($dir, $pat) = @f; (my $re = $pat) =~ s/\./\\./g; $re =~ s/\*/.*/g;
    opendir my $dh, "$SP/$dir" or die "no dir $SP/$dir\n";
    my @m = sort grep { /\A$re\z/ && -f "$SP/$dir/$_" } readdir $dh; closedir $dh;
    die "glob $dir/$pat matches nothing\n" unless @m;
    for my $m (@m) { cpv("$SP/$dir/$m", "$OUT/data/$dir/$m"); row("data/$dir/$m", 'data', "$dir/$m", 'verbatim'); $nD++; }
    next;
  }
  if ($kind eq 'T') {
    my ($dir) = @f; die "no dir $SP/$dir\n" unless -d "$SP/$dir";
    my @files; find({ wanted => sub { push @files, $File::Find::name if -f $_ }, no_chdir => 1 }, "$SP/$dir");
    for my $full (sort @files) { (my $rel = $full) =~ s{\A\Q$SP\E/}{}; cpv($full, "$OUT/data/$rel"); row("data/$rel", 'data', $rel, 'verbatim'); $nD++; }
    next;
  }
  my $src = shift @f; my $dst = $src; my @pf;
  while (@f) { my $x = shift @f; if ($x eq '->') { $dst = shift @f } elsif ($x =~ /^pairs=(.*)/) { @pf = split /,/, $1 } else { die "bad list item '$x' in: $line\n" } }
  die "missing source $SP/$src\n" unless -f "$SP/$src";
  if ($kind eq 'D') { cpv("$SP/$src", "$OUT/data/$dst"); row("data/$dst", 'data', $src, 'verbatim'); $nD++; next; }
  if ($kind eq 'X') { cpv("$SP/$src", "$OUT/$dst"); row($dst, 'record', $src, 'verbatim, not run by the package'); next; }
  if ($kind eq 'S' || $kind eq 'L') {
    my $text = slurp("$SP/$src");
    push @problems, "$src: CRLF line endings" if $text =~ /\r\n/;
    my $np = 0;
    for my $p (@pf) { my $k; ($text, $k) = pairs_apply($text, $p, $src); $np += $k; }
    my $c; ($text, $c) = rewrite($text, $src);
    if ($kind eq 'S') {
      my $depth = () = $dst =~ /\//g;
      (my $h = $header) =~ s/\@\@DEPTH\@\@/$depth/ or die "header placeholder missing\n";
      if ($text =~ /\A#![^\n]*\n/) { $text =~ s/\A(#![^\n]*\n)/$1$h/ } else { $text = $h . $text }
      $nS++;
    } else { $nL++; cpv("$SP/$src", "$OUT/data/$src"); row("data/$src", 'data', $src, 'verbatim copy of a library (for the hash and text checks)'); }
    spit("$OUT/$dst", $text);
    row($dst, $kind eq 'S' ? 'script' : 'library', $src, notes_of($c, $np));
    push @report, sprintf("%-8s %-58s %s", $kind eq 'S' ? 'script' : 'library', $dst, notes_of($c, $np));
    # audit of the rewritten text (comments included)
    for my $pat ('C:/Users', 'G:/My Drive', '435e9727', 'SetDirectory[', 'DirectoryName[First[$ScriptCommandLine]]', 'NotebookDirectory', '$InputFileName') {
      my $n = () = $text =~ /\Q$pat\E/g;
      push @problems, "$dst still contains '$pat' x$n" if $n;
    }
    next;
  }
  die "unknown kind '$kind' in: $line\n";
}
close $lh;
# ---------------------------------------------------------------- the original logs
open my $oh, '<:raw', "$T/origlogs.txt" or die "no origlogs\n";
my $nK = 0;
while (my $l = <$oh>) { $l =~ s/\r?\n\z//; next if $l =~ /^\s*(#|\z)/; my ($tag, $p) = split /\s+/, $l;
  die "missing log $SP/$p\n" unless -f "$SP/$p"; cpv("$SP/$p", "$OUT/logs-original/$p"); row("logs-original/$p", "log ($tag)", $p, 'verbatim'); $nK++; }
close $oh;
# ---------------------------------------------------------------- the packer itself (tools/), for the record
(my $trel = $T) =~ s{\A\Q$SP\E/}{};
for my $f ('pack-e6i.pl', 'pkg-list.txt', 'pkg-header-e6i.wl', 'origlogs.txt', 'runs-e6i.txt', 'mk-tasks.pl', 'scan-deps.pl', 'build-bundle.sh', 'install-to-project.sh', 'finish-stage.sh') {
  cpv("$T/$f", "$OUT/tools/$f"); row("tools/$f", 'tool', "$trel/$f", 'verbatim'); }
opendir my $pd, "$T/pairs" or die "no pairs dir\n";
for my $f (sort grep { /\.txt\z/ } readdir $pd) { cpv("$T/pairs/$f", "$OUT/tools/pairs/$f"); row("tools/pairs/$f", 'tool', "$trel/pairs/$f", 'verbatim'); }
closedir $pd;
# ---------------------------------------------------------------- audit: every library a script loads by name exists in the code tree or the data tree
for my $r (@rows) {
  next unless $r->[1] eq 'script' || $r->[1] eq 'library';
  my $text = slurp("$OUT/$r->[0]");
  while ($text =~ /Global`pkgGet\[Global`pkgSP <> "([^"]*\.wls?)"\]/g) {
    my $rel = $1; $rel =~ s{\A/}{};
    push @problems, "$r->[0]: loads $rel, which is in neither the code tree nor the data tree" unless -f "$OUT/$rel" || -f "$OUT/data/$rel";
  }
}
print "$_\n" for @report;
printf "packed %d scripts, %d libraries, %d data files, %d original logs\n", $nS, $nL, $nD, $nK;
# ---------------------------------------------------------------- PACKAGE.txt
my $pk = "PACKAGE.txt -- every file of scripts/e6-iritani (except PACKAGE.txt, MANIFEST.sha256 and README.txt): its path, its kind, its sha256, its\n"
       . "origin (relative to the scratch folder of the original computations, <scratchpad> =\n"
       . "  <scratch-2>/scratchpad),\n"
       . "the sha256 of the origin, and what was changed.  Written by pack-e6i.pl on " . scalar(localtime) . ".\n"
       . "Kinds: script = runnable (package header + path replacements); library = loaded by the scripts (path replacements, no header);\n"
       . "data = verbatim copy (sha256 equal to the origin's); record = verbatim, not run by the package; tool = the packer (tools/); log (tag) =\n"
       . "the log of the original run of that run-list entry.  Changes: P = the literal pairs (tools/pairs of the packer), R3 / R1 = the shared-data / scratch-folder path\n"
       . "literals, R4 = writes redirected to scripts/out/e6-iritani, R5 = reads through pkgGet / pkgImport, R6 = path mentions in comments or\n"
       . "printed text; each followed by x<number of replacements> (see the header block of any script).  The packer, its list, its pairs and\n"
       . "its header are in tools/.\n\n";
$pk .= join("\t", 'path', 'kind', 'sha256', 'origin', 'origin sha256', 'changes') . "\n";
$pk .= join("\t", @$_) . "\n" for sort { $a->[0] cmp $b->[0] } @rows;
spit("$OUT/PACKAGE.txt", $pk);
for my $r (@rows) { push @problems, "$r->[0]: verbatim copy differs from its origin" if $r->[5] eq 'verbatim' && $r->[2] ne $r->[4]; }
if (@problems) { print "PROBLEM  $_\n" for @problems; print scalar(@problems), " PROBLEM(S)\n"; exit 1; }
print "audit clean; PACKAGE.txt has ", scalar(@rows), " rows\n";
exit 0;
