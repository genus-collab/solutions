#!/usr/bin/perl
# unpack-e8i.pl -- the inverse of the rewrites of pack-e8i.pl, written separately from the packer as an independent check.
#   unpack-e8i.pl PKGDIR REL            print the original of the packaged script or library PKGDIR/REL (PKGDIR = scripts/e8-iritani)
#   unpack-e8i.pl --check PKGDIR [PROJECT [SCRATCH]]
#        for every script and library of PKGDIR/PACKAGE.txt: rebuild the original from the packaged file and compare its sha256 with
#        the 'origin sha256' column (and, when PROJECT is given and the origin is a file there, with the origin file itself); then three
#        controls that must be detected (an inverse step left out).  One PASS or FAIL line per file; exit 0 iff all pass and the controls
#        are detected.
#   Inverse steps, in this order: (1) remove the package header (Wolfram: from "(* ---- TypeECRC scripts package, folder e8-iritani" to
#   "(* ---- end of the package block; the original script follows ---- *)"; bash: from "# ---- TypeECRC scripts package" to
#   "# ---- end of the package block ----"); (2) (Global`pkgVProj <> "/x") -> "G:/My Drive/Projects/TypeECRC/x", Global`pkgVProj -> the
#   bare literal, the same for Global`pkgVSP and the session scratchpad; (3) Global`pkgF[ -> F[ for the wrapped file functions;
#   (4) [PROJECT], [SCRATCHPAD], [LAPTOP-SCRATCHPAD] -> the machine paths; (5) the location-block comment lines "(* [pkg] location block
#   <id>, line k of 2 ..." -> line k of tools/locblock-<id>.txt; (6) the pairs of tools/pkg-list.txt, NEW -> OLD (each NEW exactly once).
use strict; use warnings; use Digest::SHA;
my $ROOTP  = 'G:/My Drive/Projects/TypeECRC';
my $ROOTSP = '<scratch>/scratchpad';
my $ROOTLP = '<scratch-2>/scratchpad';
my $FNS = 'PutAppend|Put|Export|DumpSave|CreateDirectory|OpenWrite|OpenAppend|DeleteFile|RenameFile|CopyFile|DeleteDirectory|Get|Import|FileHash|FileExistsQ|DirectoryQ|FileByteCount|FileNames|ReadString|ReadList|OpenRead|BinaryReadList|ReadByteArray|FileDate|ParentDirectory';
my $check = 0; if (@ARGV && $ARGV[0] eq '--check') { $check = 1; shift @ARGV; }
my $PKG = shift @ARGV or die "usage: unpack-e8i.pl PKGDIR REL | --check PKGDIR [PROJECT [SCRATCH]]\n";
sub slurp { my $f = shift; open my $h, '<:raw', $f or die "cannot read $f\n"; local $/; my $t = <$h>; close $h; return $t; }
my %pairsOf;   # origin -> [pair files]
{ open my $lh, '<:raw', "$PKG/tools/pkg-list.txt" or die "no tools/pkg-list.txt\n";
  while (my $l = <$lh>) { $l =~ s/\r?\n\z//; next unless $l =~ /^[SL] (\S+).*\bpairs=(\S+)/; $pairsOf{$1} = [split /,/, $2]; } close $lh; }
sub locLine { my ($id, $k) = @_; my $f = "$PKG/tools/locblock-$id.txt"; die "tools/locblock-$id.txt missing\n" unless -f $f;
  my $t = slurp($f); $t =~ s/\n\z//; my @l = split /\n/, $t, -1; die "tools/locblock-$id.txt: not two lines\n" unless @l == 2; return $l[$k - 1]; }
sub unpackText { my ($text, $origin, $skip) = @_; $skip //= '';
  my $isSh = $origin =~ /\.sh$/;
  unless ($skip eq 'header') {
    if ($isSh) { $text =~ s/^# ---- TypeECRC scripts package, folder e8-iritani.*?^# ---- end of the package block ----\n//ms or die "$origin: no bash package block\n"; }
    else { $text =~ s/^\(\* ---- TypeECRC scripts package, folder e8-iritani.*?^\(\* ---- end of the package block; the original script follows ---- \*\)\n//ms
             or ($origin =~ /\.wl$/) or die "$origin: no package header\n"; } }
  unless ($isSh) {
    $text =~ s/\(Global`pkgVProj <> "([^"]*)"\)/"$ROOTP$1"/g; $text =~ s/Global`pkgVProj/"$ROOTP"/g;
    $text =~ s/\(Global`pkgVSP <> "([^"]*)"\)/"$ROOTSP$1"/g;  $text =~ s/Global`pkgVSP/"$ROOTSP"/g;
    $text =~ s/Global`pkg($FNS)\[/$1\[/g unless $skip eq 'RR';
    $text =~ s/\[PROJECT\]/$ROOTP/g; $text =~ s/\[SCRATCHPAD\]/$ROOTSP/g; $text =~ s/\[LAPTOP-SCRATCHPAD\]/$ROOTLP/g;
    unless ($skip eq 'loc') {
      $text =~ s/^\(\* \[pkg\] location block ([0-9a-f]{8}), line ([12]) of 2 [^\n]*\*\)$/locLine($1, $2)/gme; } }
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
  my $h = Digest::SHA::sha256_hex($txt); my $ok = $h eq $osha; my $how = 'the origin sha256 of PACKAGE.txt';
  if ($ok && defined $PROJ && $origin !~ /::/) { my $src = $origin =~ /^SCRATCH(?:PAD)?:(.+)$/ ? "$SCR/$1" : "$PROJ/$origin";
    if (-f $src) { my $s2 = Digest::SHA->new(256); $s2->addfile($src, 'b'); $ok = $s2->hexdigest eq $h; $how = 'the origin file'; } }
  print(($ok ? "PASS  " : "FAIL  "), "$rel: the rebuilt original ", ($ok ? "equals" : "DIFFERS from"), " $how ($origin)\n"); $ok ? $np++ : $nf++;
  push @ctl, $r if $ok && $kind eq 'script' && $origin !~ /\.sh$/ && slurp("$PKG/$rel") =~ /Global`pkg(?:$FNS)\[/; }
# controls: an inverse step left out must give another sha256
my $nc = 0; my $c1 = $ctl[0]; my $c2 = $ctl[-1]; my ($c3) = grep { slurp("$PKG/$_->[0]") =~ /^\(\* \[pkg\] location block /m } @ctl;
if ($c1) { my $t = unpackText(slurp("$PKG/$c1->[0]"), $c1->[3], 'RR'); my $d = Digest::SHA::sha256_hex($t) ne $c1->[4];
  print(($d ? "PASS  CONTROL detected: " : "FAIL  CONTROL NOT detected: "), "$c1->[0] rebuilt without undoing RR differs from the origin\n"); $nc += $d; }
if ($c2) { my $t = eval { unpackText(slurp("$PKG/$c2->[0]"), $c2->[3], 'header') } // ''; my $d = Digest::SHA::sha256_hex($t) ne $c2->[4];
  print(($d ? "PASS  CONTROL detected: " : "FAIL  CONTROL NOT detected: "), "$c2->[0] rebuilt with the header left in differs from the origin\n"); $nc += $d; }
if ($c3) { my $t = unpackText(slurp("$PKG/$c3->[0]"), $c3->[3], 'loc'); my $d = Digest::SHA::sha256_hex($t) ne $c3->[4];
  print(($d ? "PASS  CONTROL detected: " : "FAIL  CONTROL NOT detected: "), "$c3->[0] rebuilt without restoring the location block differs from the origin\n"); $nc += $d; }
my $want = ($c1 ? 1 : 0) + ($c2 ? 1 : 0) + ($c3 ? 1 : 0);
printf "unpack-e8i: %d files rebuilt exactly, %d failed; controls %d of %d detected\n", $np, $nf, $nc, $want;
my $ok = $nf == 0 && $nc == $want && $want == 3 && $np > 0;
print($ok ? "ALL CHECKS PASSED\n" : "SOME CHECKS FAILED\n");
exit($ok ? 0 : 1);
