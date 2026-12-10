#!/usr/bin/perl
# mk-tasks.pl RUNLIST ORIGLOGS SP > tasks.tsv
#   The task table of the e6-iritani-packrun bundle: one task per run-list line (TAG|SCRIPT|LIMIT|ARGS..., the format of scripts/runs.txt),
#   with the expected time taken from the original run's log (the last "run time X s", "[X s]", "(X s)" or "X s]" it prints; 60 s if none).
#   Columns (TAB-separated): id  tag  limit  est  origlog  runline
use strict; use warnings;
my ($RL, $OL, $SP) = @ARGV;
die "usage: mk-tasks.pl RUNLIST ORIGLOGS SP\n" unless defined $SP;
my %orig;
open my $oh, '<:raw', $OL or die; while (<$oh>) { s/\r?\n\z//; next if /^\s*(#|\z)/; my ($t, $p) = split /\s+/; $orig{$t} = $p; } close $oh;
print "# tasks.tsv -- e6-iritani-packrun: one task per packaged run (columns: id, tag, in-kernel limit in s, expected time in s from the original\n";
print "# run's log, that log under scripts/e6-iritani/logs-original/, the run-list line TAG|SCRIPT|LIMIT|ARGS as in scripts/runs.txt).  Written by mk-tasks.pl.\n";
open my $rh, '<:raw', $RL or die; my $id = 0; my (%seen);
while (my $l = <$rh>) {
  $l =~ s/\r?\n\z//; next if $l =~ /^\s*(#|\z)/;
  my @f = split /\|/, $l, -1; my ($tag, $script, $limit) = @f[0, 1, 2];
  die "bad line: $l\n" unless defined $limit && $limit =~ /^\d+$/ && $tag =~ /^[A-Za-z0-9._-]+$/ && $script =~ /^e6-iritani\/[A-Za-z0-9._\/-]+\.wls$/;
  die "duplicate tag $tag\n" if $seen{$tag}++;
  my $o = $orig{$tag} // die "no original log for $tag\n";
  open my $lh, '<:raw', "$SP/$o" or die "cannot read $SP/$o\n"; local $/; my $t = <$lh>; close $lh;
  my $est = 60; my @m = ($t =~ /(?:run time |\[|\()([0-9]+(?:\.[0-9]*)?) s[\])]?/g);
  $est = int($m[-1] + 0.999) if @m; $est = 1 if $est < 1;
  print join("\t", $id, $tag, $limit, $est, $o, $l), "\n"; $id++;
}
close $rh;
