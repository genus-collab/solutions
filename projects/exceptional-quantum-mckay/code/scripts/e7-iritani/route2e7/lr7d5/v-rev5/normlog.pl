#!/usr/bin/perl
# normlog.pl FILE : print FILE with dates, run times and the rerun folder prefix normalised (v-rev5 log comparison).
use strict; use warnings;
my $f = shift @ARGV;
open(my $fh, '<', $f) or die "cannot open $f";
while (my $l = <$fh>) {
  $l =~ s/\r?\n$//;
  $l =~ s{e7lr5/v-rev5/rerun/}{e7lr5/}g;
  $l =~ s{e7lr5\\v-rev5\\rerun\\}{e7lr5\\}g;
  $l =~ s/\[[0-9.]+ s\]//g;
  $l =~ s/run time [0-9.]+ s//g;
  $l =~ s/(Mon|Tue|Wed|Thu|Fri|Sat|Sun) [0-9]+ Oct 2026 [0-9:]+//g;
  $l =~ s/\b[0-9]+\.[0-9]* s\b/ s/g;
  print "$l\n";
}
close($fh);
