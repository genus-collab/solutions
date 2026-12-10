use strict; use warnings;
# brackets.pl FILE : bracket depth of a Wolfram Language file, ignoring strings and (* comments *);
# prints the lines at which the depth returns to 0, the final depth, and the last line at which the depth was 0.
my $f = shift; open my $fh, '<', $f or die "cannot read $f\n"; my @lines = <$fh>; close $fh;
my $depth = 0; my $instr = 0; my $comment = 0; my $lastzero = 0; my @open;
for my $ln (1 .. scalar @lines) {
  my $s = $lines[$ln - 1]; my $i = 0; my $n = length $s;
  while ($i < $n) {
    my $c = substr($s, $i, 1); my $c2 = substr($s, $i, 2);
    if ($comment) { if ($c2 eq '*)') { $comment--; $i += 2; next } if ($c2 eq '(*') { $comment++; $i += 2; next } $i++; next }
    if ($instr) { if ($c eq '\\') { $i += 2; next } if ($c eq '"') { $instr = 0 } $i++; next }
    if ($c2 eq '(*') { $comment = 1; $i += 2; next }
    if ($c eq '"') { $instr = 1; $i++; next }
    if ($c eq '[' || $c eq '{' || $c eq '(') { $depth++; push @open, "$c at line $ln"; }
    elsif ($c eq ']' || $c eq '}' || $c eq ')') { $depth--; pop @open; if ($depth < 0) { print "NEGATIVE depth at line $ln\n"; $depth = 0 } }
    $i++;
  }
  $lastzero = $ln if $depth == 0 && !$instr && !$comment;
}
print "final depth: $depth; in string: $instr; in comment: $comment; last line at depth 0: $lastzero of ", scalar(@lines), "\n";
print "unclosed openers (innermost last):\n"; print "  $_\n" for @open;
