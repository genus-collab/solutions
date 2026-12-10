#!/usr/bin/perl
# levi-grades.pl: read agent local's normalised Levi form (loc-levi-normalised.m, key "leviN"), split each
# S_i into its terms, and report: the number of terms of R_i = S_i - grade0, the grade-1 part (terms with Qv[3]
# to the first power), the set of Zv exponents, the set of Qv[3] exponents, and whether all coefficients are
# integers. Read-only on the data.
use strict; use warnings;
my $f = "<scratch-2>/scratchpad/route2/lr5/local/data/loc-levi-normalised.m";
open(my $F, "<", $f) or die "$f: $!"; local $/; my $t = <$F>; close $F;
$t =~ s/\\\n//g; $t =~ s/\s+//g;
$t =~ /"leviN"->\{(.*?)\},"/ or die "no leviN";
my $body = $1;
# split the list at top-level commas
my @S; my $depth = 0; my $cur = "";
for my $ch (split //, $body) {
  if ($ch eq '(' || $ch eq '[' || $ch eq '{') { $depth++; }
  if ($ch eq ')' || $ch eq ']' || $ch eq '}') { $depth--; }
  if ($ch eq ',' && $depth == 0) { push @S, $cur; $cur = ""; next; }
  $cur .= $ch;
}
push @S, $cur;
print "number of S_i: ", scalar(@S), "\n";
my @grade0 = ('A1', 'A2', 'Zv', 'B2', 'B1', 'G1');
for my $i (0..$#S) {
  my $s = $S[$i];
  # split into terms at top-level + and -
  my @terms; $depth = 0; $cur = "";
  for my $ch (split //, $s) {
    if ($ch eq '(' || $ch eq '[') { $depth++; }
    if ($ch eq ')' || $ch eq ']') { $depth--; }
    if (($ch eq '+' || $ch eq '-') && $depth == 0 && $cur ne "") { push @terms, $cur; $cur = ($ch eq '-') ? '-' : ''; next; }
    $cur .= $ch;
  }
  push @terms, $cur if $cur ne "";
  my @R = grep { $_ ne $grade0[$i] } @terms;
  my %zexp; my %q3exp; my @g1; my $nonint = 0;
  for my $m (@R) {
    my $q3 = 0; if ($m =~ /Qv\[3\]\^(\d+)/) { $q3 = $1; } elsif ($m =~ /Qv\[3\]/) { $q3 = 1; }
    $q3exp{$q3}++;
    my $z = 0; if ($m =~ /\/Zv\^(\d+)/) { $z = -$1; } elsif ($m =~ /\/Zv/) { $z = -1; } elsif ($m =~ /Zv/) { $z = 'POS'; }
    $zexp{$z}++;
    $nonint++ if $m =~ /\d\/\d|\.\d/;
    push @g1, $m if $q3 == 1;
  }
  printf "S_%d: %d terms, R has %d terms; Zv exponents {%s}; Qv[3] exponents {%s}; non-integer coefficients: %d\n",
    $i+1, scalar(@terms), scalar(@R), join(",", sort keys %zexp), join(",", sort { $a <=> $b } keys %q3exp), $nonint;
  print "   grade-1 part: ", join("  +  ", @g1), "\n";
  my @neg = grep { /^-/ } @R; print "   negative-coefficient terms: ", scalar(@neg), "\n";
}
