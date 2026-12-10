#!/usr/bin/perl
# D3 check, EXACT RATIONAL ARITHMETIC (Math::BigRat; no floating point enters a decision).
# Claim: each certified slope ball V_b(0) of the start regime (start.m, key "slopes", tracker order 2, 2'', 2', 1, 1', 1'', 3)
# contains the closed-form slope  udot_b(0) = (Lambda_{0,b}/2) * sum_c w^(b)_c * taudot_c,  taudot = M c,  c = C^{-1}(1,1,1,2,3,4),
# i.e. i*x_b with x_b in Z[sqrt2, sqrt3] as listed below (derived by hand from the character table), and no other of the
# fourteen candidates +-x_a (a any irreducible representation).
# Usage: perl slope-cancoord-check.pl start.m
use strict; use warnings;
use Math::BigRat; use Math::BigInt;
my $file = shift or die "usage: $0 start.m\n";
open my $F, "<", $file or die "cannot open $file\n"; local $/; my $s = <$F>; close $F;
$s =~ s/[\\\r\n ]//g;
$s =~ /"slopes"->\{(.*?)\},"sigma"/ or die "FAIL: no slopes key\n";
my @balls = ($1 =~ /\{([^{}]*)\}/g);
@balls == 7 or die "FAIL: expected 7 balls, found ".scalar(@balls)."\n";
my @labels = ("2","2''","2'","1","1'","1''","3");
# rational enclosures of sqrt2, sqrt3 (certified by squaring)
sub sqrt_encl { my ($n, $digits) = @_;
  my $scale = Math::BigInt->new(10)->bpow($digits);
  my $lo = Math::BigInt->new($n)->bmul($scale->copy->bpow(2))->bsqrt();   # floor(sqrt(n)*10^d)
  my $hi = $lo->copy->binc();
  my $L = Math::BigRat->new($lo, $scale); my $H = Math::BigRat->new($hi, $scale);
  ($L*$L < $n && $H*$H > $n) or die "FAIL: enclosure of sqrt($n)\n";
  return ($L, $H); }
my ($s2l,$s2h) = sqrt_encl(2, 80); my ($s3l,$s3h) = sqrt_encl(3, 80);
# x = a0 + a2*sqrt2 + a3*sqrt3 ; enclosure by monotonicity in each surd
my %cf = ("2" => [68,0,-34], "2''" => [-46,0,16], "2'" => [-64,0,18], "1" => [-178,-54,-68],
          "1'" => [86,-54,36], "1''" => [50,-54,32], "3" => [-14,18,0]);
sub encl { my ($c, $sign) = @_; my ($a0,$a2,$a3) = map { $_*$sign } @$c;
  my ($lo,$hi) = (Math::BigRat->new($a0), Math::BigRat->new($a0));
  if ($a2 >= 0) { $lo += $a2*$s2l; $hi += $a2*$s2h } else { $lo += $a2*$s2h; $hi += $a2*$s2l }
  if ($a3 >= 0) { $lo += $a3*$s3l; $hi += $a3*$s3h } else { $lo += $a3*$s3h; $hi += $a3*$s3l }
  return ($lo,$hi); }
my %L0 = ("2"=>1,"2''"=>1,"2'"=>1,"1"=>1,"1'"=>1,"1''"=>1,"3"=>1);   # the closed forms above already include the factor Lambda_0/2; the other cluster gives -x
my $fail = 0; my $minsep;
for my $i (0..6) {
  my $b = $labels[$i];
  my ($c, $r) = ($balls[$i] =~ /^(.*),([0-9]+\/[0-9]+)$/) or die "FAIL: bad ball $i\n";
  my ($ren,$red,$sgn,$imn,$imd) = ($c =~ /^(-?[0-9]+)\/([0-9]+)([+-])\(([0-9]+)\*I\)\/([0-9]+)$/) or die "FAIL: bad centre $i\n";
  my $re = Math::BigRat->new($ren, $red); my $im = Math::BigRat->new($imn, $imd); $im = -$im if $sgn eq "-";
  my $rad = Math::BigRat->new($r);
  my $nmatch = 0; my $own = 0;
  for my $a (@labels) { for my $sg (1,-1) {
    my ($lo,$hi) = encl($cf{$a}, $sg);
    my $d2max = $re*$re + (($im-$lo)**2 > ($im-$hi)**2 ? ($im-$lo)**2 : ($im-$hi)**2);   # sup of |centre - i x|^2 on the enclosure
    my $d2min; if ($im >= $lo && $im <= $hi) { $d2min = $re*$re } else { my $e = ($im < $lo) ? $lo-$im : $im-$hi; $d2min = $re*$re + $e*$e }
    if ($d2max < $rad*$rad) { $nmatch++; $own = 1 if ($a eq $b && $sg == $L0{$b}); }
    elsif (!($d2min > $rad*$rad)) { print "FAIL: candidate $a sign $sg undecided for ball $b\n"; $fail++; }
    unless ($a eq $b && $sg == $L0{$b}) { my $sep = $d2min; $minsep = $sep if (!defined $minsep || $sep < $minsep); }
  } }
  my $ok = ($nmatch == 1 && $own) ? "PASS" : "FAIL"; $fail++ if $ok eq "FAIL";
  my $rd = $rad->numify; printf "%s  label %-4s: the ball (radius %.2e) contains its closed form, and %d of 14 candidates\n", $ok, $b, $rd, $nmatch;
}
printf "min squared distance from a centre to a foreign candidate: %.4f (> radius^2)\n", $minsep->numify;
# control: a wrong closed form (the slope of 1' with the coefficient of sqrt3 changed by 1) must be excluded
{ my ($lo,$hi) = encl([86,-54,37], 1);
  my ($c) = ($balls[4] =~ /^(.*),[0-9]+\/[0-9]+$/); my ($ren,$red,$sgn,$imn,$imd) = ($c =~ /^(-?[0-9]+)\/([0-9]+)([+-])\(([0-9]+)\*I\)\/([0-9]+)$/);
  my $im = Math::BigRat->new($imn,$imd); $im = -$im if $sgn eq "-";
  my $excluded = ($im < $lo || $im > $hi) ? 1 : 0;
  print $excluded ? "CONTROL detected: a perturbed closed form for 1' is not in its ball\n" : "CONTROL NOT DETECTED\n"; $fail++ unless $excluded; }
print $fail ? "SOME FAIL\n" : "ALL PASS (7 balls, each containing exactly its own closed-form slope; 1 control detected)\n";
exit($fail ? 1 : 0);
