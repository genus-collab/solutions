#!/usr/bin/perl
# unpack-e7i.pl -- the inverse of the rewrites of pack-e7i.pl, written separately from the packer as an independent check.
#   unpack-e7i.pl PKGDIR REL            print the original of the packaged script or library PKGDIR/REL (PKGDIR = scripts/e7-iritani)
#   unpack-e7i.pl --check PKGDIR [PROJECT [SCRATCH]]
#        for every script and library of PKGDIR/PACKAGE.txt: rebuild the original from the packaged file and compare its sha256 with
#        the 'origin sha256' column (and, when PROJECT is given, with the origin file itself); then two controls that must be detected
#        (an inverse step left out).  One PASS or FAIL line per file; exit 0 iff all pass and both controls are detected.
#   Inverse steps, in this order: (1) remove the package header (Wolfram: from "(* ---- TypeECRC scripts package, folder e7-iritani" to
#   "(* ---- end of the package block; the original script follows ---- *)"; bash: from "# ---- TypeECRC scripts package" to
#   "# ---- end of the package block ----"); (2) (Global`pkgVProj <> "/x") -> "G:/My Drive/Projects/TypeECRC/x", Global`pkgVProj -> the
#   bare literal, the same for Global`pkgVSP and the session scratchpad; (3) Global`pkgF[ -> F[ for the wrapped file functions;
#   (4) [PROJECT], [SCRATCHPAD], [LAPTOP-SCRATCHPAD] -> the machine paths; (5) the two location-block comment lines -> the lines kept in
#   tools/locblock-<variant>.txt; (6) the pairs of tools/pkg-list.txt, NEW -> OLD (each NEW exactly once).
use strict; use warnings; use Digest::SHA;
my $ROOTP  = 'G:/My Drive/Projects/TypeECRC';
my $ROOTSP = '<scratch>/scratchpad';
my $ROOTLP = '<scratch-2>/scratchpad';
my $FNS = 'PutAppend|Put|Export|DumpSave|CreateDirectory|OpenWrite|OpenAppend|Get|Import|FileHash|FileExistsQ|DirectoryQ|FileByteCount|FileNames|ReadString|ReadList|OpenRead';
my $check = 0; if (@ARGV && $ARGV[0] eq '--check') { $check = 1; shift @ARGV; }
my $PKG = shift @ARGV or die "usage: unpack-e7i.pl PKGDIR REL | --check PKGDIR [PROJECT [SCRATCH]]\n";
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t; }
my %pairsOf;   # origin -> [pair files]
{ open my $lh, '<:raw', "$PKG/tools/pkg-list.txt" or die "no tools/pkg-list.txt\n";
  while (my $l = <$lh>) { $l =~ s/\r?\n\z//; next unless $l =~ /^[SL] (\S+).*\bpairs=(\S+)/; $pairsOf{$1} = [split /,/, $2]; } close $lh; }
my %LOCB; for my $v (qw(fatal nonfatal)) { $LOCB{$v} = slurp("$PKG/tools/locblock-$v.txt") if -f "$PKG/tools/locblock-$v.txt"; }
sub unpackText { my ($text, $origin, $skip) = @_; $skip //= '';
  my $isSh = $origin =~ /\.sh$/;
  unless ($skip eq 'header') {
    if ($isSh) { $text =~ s/^# ---- TypeECRC scripts package, folder e7-iritani.*?^# ---- end of the package block ----\n//ms or die "$origin: no bash package block\n"; }
    else { $text =~ s/^\(\* ---- TypeECRC scripts package, folder e7-iritani.*?^\(\* ---- end of the package block; the original script follows ---- \*\)\n//ms
             or ($origin =~ /\.wl$/) or die "$origin: no package header\n"; } }
  unless ($isSh) {
    $text =~ s/\(Global`pkgVProj <> "([^"]*)"\)/"$ROOTP$1"/g; $text =~ s/Global`pkgVProj/"$ROOTP"/g;
    $text =~ s/\(Global`pkgVSP <> "([^"]*)"\)/"$ROOTSP$1"/g;  $text =~ s/Global`pkgVSP/"$ROOTSP"/g;
    $text =~ s/Global`pkg($FNS)\[/$1\[/g unless $skip eq 'RR';
    $text =~ s/\[PROJECT\]/$ROOTP/g; $text =~ s/\[SCRATCHPAD\]/$ROOTSP/g; $text =~ s/\[LAPTOP-SCRATCHPAD\]/$ROOTLP/g;
    if ($text =~ /^\(\* \[pkg\] line 1 of the archived source, the work\/ location block \((fatal|nonfatal) variant\)[^\n]*\n\(\* \[pkg\] line 2 of the archived source \(the location block\) was removed by the packer \*\)\n/m) {
      my $v = $1; die "$origin: tools/locblock-$v.txt missing\n" unless defined $LOCB{$v};
      $text =~ s/^\(\* \[pkg\] line 1 of the archived source, the work\/ location block \((?:fatal|nonfatal) variant\)[^\n]*\n\(\* \[pkg\] line 2 of the archived source \(the location block\) was removed by the packer \*\)\n/$LOCB{$v}/m; } }
  for my $pf (reverse @{$pairsOf{$origin} || []}) {
    my $p = slurp("$PKG/tools/pairs/$pf"); $p =~ s/\r\n/\n/g; my @blocks;
    while ($p =~ /^\@\@\@ OLD ([^\n]*)\n(.*?)\n\@\@\@ NEW\n(.*?)\n\@\@\@ END[ \t]*$/msg) { push @blocks, [$1, $2, $3]; }
    for my $b (reverse @blocks) { my ($l, $old, $new) = @$b; my $k = () = $text =~ /\Q$new\E/g;
      die "$origin: pair '$l' NEW occurs $k times in the packaged text\n" unless $k == 1;
      my $i = index($text, $new); substr($text, $i, length($new)) = $old; } }
  return $text; }
if (!$check) { my $rel = shift @ARGV or die "usage\n"; my $origin;
  open my $ph, '<:raw', "$PKG/PACKAGE.txt" or die; while (my $l = <$ph>) { my @f = split /\t/, $l; if (@f >= 6 && $f[0] eq $rel) { $origin = $f[3]; last; } } close $ph;
  die "$rel is not a script or library of PACKAGE.txt\n" unless defined $origin;
  binmode STDOUT; print unpackText(slurp("$PKG/$rel"), $origin); exit 0; }
my ($PROJ, $SCR) = @ARGV;
my ($np, $nf, @ctl) = (0, 0);
open my $ph, '<:raw', "$PKG/PACKAGE.txt" or die "no PACKAGE.txt\n";
my @rows; while (my $l = <$ph>) { $l =~ s/\r?\n\z//; my @f = split /\t/, $l; next unless @f >= 6 && ($f[1] eq 'script' || $f[1] eq 'library'); push @rows, \@f; } close $ph;
for my $r (@rows) { my ($rel, $kind, $s, $origin, $osha) = @$r;
  my $txt = eval { unpackText(slurp("$PKG/$rel"), $origin) };
  if (!defined $txt) { print "FAIL  $rel: $@"; $nf++; next; }
  my $h = Digest::SHA::sha256_hex($txt); my $ok = $h eq $osha;
  if ($ok && defined $PROJ) { my $src = $origin =~ /^SCRATCH(?:PAD)?:(.+)$/ ? "$SCR/$1" : "$PROJ/$origin";
    if (-f $src) { my $s2 = Digest::SHA->new(256); $s2->addfile($src, 'b'); $ok = $s2->hexdigest eq $h; } }
  print(($ok ? "PASS  " : "FAIL  "), "$rel: the rebuilt original ", ($ok ? "equals" : "DIFFERS from"), " $origin\n"); $ok ? $np++ : $nf++;
  push @ctl, $r if $ok && $kind eq 'script' && $origin !~ /\.sh$/ && slurp("$PKG/$rel") =~ /Global`pkg(?:$FNS)\[/; }
# controls: an inverse step left out must give another sha256
my $c1 = $ctl[0]; my $c2 = $ctl[-1]; my $nc = 0;
if ($c1) { my $t = unpackText(slurp("$PKG/$c1->[0]"), $c1->[3], 'RR'); my $d = Digest::SHA::sha256_hex($t) ne $c1->[4];
  print(($d ? "PASS  CONTROL detected: " : "FAIL  CONTROL NOT detected: "), "$c1->[0] rebuilt without undoing RR differs from the origin\n"); $nc += $d; }
if ($c2) { my $t = eval { unpackText(slurp("$PKG/$c2->[0]"), $c2->[3], 'header') } // ''; my $d = Digest::SHA::sha256_hex($t) ne $c2->[4];
  print(($d ? "PASS  CONTROL detected: " : "FAIL  CONTROL NOT detected: "), "$c2->[0] rebuilt with the header left in differs from the origin\n"); $nc += $d; }
printf "unpack-e7i: %d files rebuilt exactly, %d failed; controls %d of 2 detected\n", $np, $nf, $nc;
print(($nf == 0 && $nc == 2 && $np > 0) ? "ALL CHECKS PASSED\n" : "SOME CHECKS FAILED\n");
exit(($nf == 0 && $nc == 2 && $np > 0) ? 0 : 1);
