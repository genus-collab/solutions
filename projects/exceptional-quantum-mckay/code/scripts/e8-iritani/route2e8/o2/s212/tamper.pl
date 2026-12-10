#!/usr/bin/perl
# tamper.pl MODE FILE -- s212 (E8 O2, S2.12 local half): alter EXACTLY ONE BYTE of FILE in place (FILE must be a COPY made by s212-run.sh,
# never a file of the project).  Prints "tamper MODE offset OLD NEW FILE" (bytes in hex) and exits 0; exits 2 if the anchor is not found
# or the byte found is not the expected one (nothing is written then).
#   t1  the first byte of the value of "T1" (a digit) -> 0xB5 (a non-ASCII byte: the e8s2 reader's text screen (1) must refuse the file)
#   t2  the value 3 of "tReached" -> 4 (an ASCII digit; the file stays plain data; the assembler's chain check (b) must refuse the job)
#   t3  the last digit of the first numerator after "startBalls" -> (digit + 1) mod 10 (an ASCII digit, about 1e-110 relative, far below the
#       ball radii: the assembler is not a byte-integrity check; the regenerated assembly.m records the changed sha256, the comparator flags it)
#   bs  the blank after the first "version" key -> a backslash (the text screen (2) must refuse the file)
#   ft  (round 2, M1) the LAST printed digit of the first "feet" Real of an assembly.m (the digit just before its precision mark `12.)
#       -> (digit + 1) mod 10 (about 1e-37 relative: SameQ does not see it, the exact InputForm text does)
use strict; use warnings;
my ($mode, $f) = @ARGV;
die "usage: tamper.pl t1|t2|t3|bs|ft FILE\n" unless defined $f && $mode =~ /^(t1|t2|t3|bs|ft)$/;
open(my $fh, '<:raw', $f) or die "cannot read $f\n"; local $/; my $t = <$fh>; close $fh;
my ($pos, $new);
if ($mode eq 't1') {
  my $a = '"T1" -> '; my $i = index($t, $a); if ($i < 0) { print "anchor not found\n"; exit 2 }
  $pos = $i + length($a); if (substr($t, $pos, 1) !~ /^[0-9]$/) { print "not a digit at $pos\n"; exit 2 } $new = "\xB5";
} elsif ($mode eq 't2') {
  my $a = '"tReached" -> 3,'; my $i = index($t, $a); if ($i < 0) { print "anchor not found\n"; exit 2 }
  $pos = $i + length('"tReached" -> '); if (substr($t, $pos, 1) ne '3') { print "not 3 at $pos\n"; exit 2 } $new = '4';
} elsif ($mode eq 't3') {
  my $a = '"startBalls" -> {{'; my $i = index($t, $a); if ($i < 0) { print "anchor not found\n"; exit 2 }
  my $s = index($t, '/', $i); if ($s < 0) { print "no slash\n"; exit 2 }
  $pos = $s - 1; my $d = substr($t, $pos, 1); if ($d !~ /^[0-9]$/) { print "not a digit at $pos\n"; exit 2 } $new = chr(48 + (($d + 1) % 10));
} elsif ($mode eq 'ft') {
  my $a = '"feet" -> {{'; my $i = index($t, $a); if ($i < 0) { print "anchor not found\n"; exit 2 }
  my $n0 = $i + length($a); my $s = index($t, '`', $n0); if ($s < 0) { print "no precision mark\n"; exit 2 }
  my $num = substr($t, $n0, $s - $n0); if ($num !~ /^[0-9]+\.[0-9]+$/) { print "not one Real between the anchor and the mark: $num\n"; exit 2 }
  if (substr($t, $s, 5) ne '`12.,') { print "the mark is not `12. followed by a comma\n"; exit 2 }
  $pos = $s - 1; my $d = substr($t, $pos, 1); if ($d !~ /^[0-9]$/) { print "not a digit at $pos\n"; exit 2 } $new = chr(48 + (($d + 1) % 10));
} else {
  my $a = '"version" -> '; my $i = index($t, $a); if ($i < 0) { print "anchor not found\n"; exit 2 }
  $pos = $i + length('"version"'); if (substr($t, $pos, 1) ne ' ') { print "not a blank at $pos\n"; exit 2 } $new = "\x5c";
}
my $old = substr($t, $pos, 1); substr($t, $pos, 1) = $new;
open(my $oh, '>:raw', $f) or die "cannot write $f\n"; print $oh $t; close $oh;
printf "tamper %s offset %d old 0x%02X new 0x%02X %s\n", $mode, $pos, ord($old), ord($new), $f;
exit 0;
