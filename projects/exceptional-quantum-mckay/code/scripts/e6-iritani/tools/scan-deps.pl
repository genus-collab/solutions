#!/usr/bin/perl
# scan-deps.pl SPROOT FILE... : static scan of Wolfram code files for scratchpad / project references.
# For every file prints:
#   VAR  name = resolved-prefix            (variables assigned from the scratchpad prefix, possibly chained)
#   REF  kind resolved-path [exists: F/D/-] line
# kind = lit (a literal with the absolute prefix), cat (VAR <> "literal"), g (G:/My Drive literal)
#   DYN  lines with VAR <> ... <> (dynamic names) for manual review
use strict; use warnings;
my $SP = shift @ARGV;
my $ABS = '<scratch-2>/scratchpad';
for my $f (@ARGV) {
  open my $fh, '<:raw', $f or do { print "NOFILE $f\n"; next };
  my @lines = <$fh>; close $fh;
  my %var;   # name -> absolute path (no trailing slash normalisation)
  print "=== $f\n";
  my $ln = 0;
  for my $l (@lines) {
    $ln++;
    # variable assignments  name = "ABS..." ;  name = other <> "rel"
    while ($l =~ /([\$A-Za-z][\$A-Za-z0-9`]*)\s*=\s*"(\Q$ABS\E[^"]*)"/g) { $var{$1} = $2; print "VAR  $1 = $2   (line $ln)\n"; }
    while ($l =~ /([\$A-Za-z][\$A-Za-z0-9`]*)\s*=\s*([\$A-Za-z][\$A-Za-z0-9`]*)\s*<>\s*"([^"]*)"\s*[;\]]/g) {
      if (exists $var{$2}) { $var{$1} = $var{$2} . $3; print "VAR  $1 = $var{$1}   (line $ln, from $2)\n"; }
    }
    while ($l =~ /"(\Q$ABS\E[^"]*)"/g) { my $p = $1; my $e = -f $p ? 'F' : (-d $p ? 'D' : '-'); print "REF  lit $e $p   (line $ln)\n"; }
    while ($l =~ /"(G:\/My Drive[^"]*)"/g) { my $p = $1; print "REF  g $p   (line $ln)\n"; }
    while ($l =~ /([\$A-Za-z][\$A-Za-z0-9`]*)\s*<>\s*"([^"]*)"(\s*<>)?/g) {
      my ($v, $rel, $more) = ($1, $2, $3);
      next unless exists $var{$v};
      my $p = $var{$v} . $rel;
      my $e = -f $p ? 'F' : (-d $p ? 'D' : '-');
      print(($more ? "DYN " : "REF ") . " cat $e $p   (line $ln: $v)\n");
    }
  }
}
