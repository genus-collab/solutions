# minor2-option-i.pl DIR -- PROPOSAL (NOT APPLIED to the reviewed tree; the user decides MINOR-2 of the rule-T review): OPTION (i), "refuse a
# two-label group in T1".  Applies to DIR/vt-events-e8.wl and DIR/vtrack-assemble-src.wls (or a built vtrack-assemble.wls: the same text
# but the pins).  Literal OLD/NEW pairs, each OLD exactly once; marked "minor2-i".
# e8s2 (synthesis round 2, re-review V-4): the assembler part also gets a BUILT-IN control with the targeted tag "twolabel" (a constructed
# two-label rule-T record: string 1, [1:1, 2:0] O 1:5 and its shift by 1, [1:2, 2:1] O 1:6) and its POSITIVE TWIN (the same record with the
# obstacles of a third label, 3:5 and 3:6, is "ok"), so that the refusal is shown to come from the two-label condition alone.
use strict; use warnings;
my $d = shift or die "usage: minor2-option-i.pl DIR\n";
sub patch { my ($f, @pairs) = @_; open(my $fh, "<", $f) or die "open $f"; binmode $fh; local $/; my $c = <$fh>; close $fh; my $n = 0;
  while (@pairs) { my $old = shift @pairs; my $new = shift @pairs; my $k = () = $c =~ /\Q$old\E/g; die "$f: OLD found $k times: $old\n" unless $k == 1; $c =~ s/\Q$old\E/$new/; $n++; }
  open($fh, ">", $f) or die; binmode $fh; print $fh $c; close $fh; print "minor2-option-i: $n replacement(s) in $f\n"; }
patch("$d/vt-events-e8.wl",
  '   If[! AllTrue[trip, DuplicateFreeQ], fail["an edge with equal end ids, or an obstacle equal to an end of its edge"]];',
  '   If[! AllTrue[trip, DuplicateFreeQ], fail["an edge with equal end ids, or an obstacle equal to an end of its edge"]];' . "\n" .
  '   (* minor2-i (MINOR-2 of the rule-T review, option (i)): the members of a rule-T group use THREE labels (BRIEF-T step 3: "three labels, not' . "\n" .
  '      modulus crossings"); a group whose triples use only two labels sits at a modulus crossing of that pair and is NOT a rule-T group (the job' . "\n" .
  '      then meets the e8r1 noRule refusal and stops FAILED) *)' . "\n" .
  '   If[Length[Union[Flatten[trip, 1][[All, 1]]]] <= 2, fail["the members use only the labels " <> ToString[Union[Flatten[trip, 1][[All, 1]]]] <> " (two labels: a modulus crossing): not a rule-T group (minor2-i)"]];');
my $asm = -e "$d/vtrack-assemble-src.wls" ? "$d/vtrack-assemble-src.wls" : "$d/vtrack-assemble.wls";
patch($asm,
  '    If[! AllTrue[trip, DuplicateFreeQ], Throw["degenerate", "tRule"]];',
  '    If[! AllTrue[trip, DuplicateFreeQ], Throw["degenerate", "tRule"]];' . "\n" .
  '    If[Length[Union[Flatten[trip, 1][[All, 1]]]] <= 2, Throw["twolabel", "tRule"]];   (* minor2-i: T1 as the job: a rule-T group uses three labels *)',
  'translateRuleOK[gr_] := translateRuleWhy[gr] === "ok";   (* e8s *)',
  'translateRuleOK[gr_] := translateRuleWhy[gr] === "ok";   (* e8s *)' . "\n" .
  '(* minor2-i (e8s2, re-review V-4): a constructed two-label rule-T record (string 1: [1:1, 2:0] O 1:5 and its shift by 1, [1:2, 2:1] O 1:6) must' . "\n" .
  '   be refused by the targeted condition "twolabel"; its positive twin (the obstacles of a third label, 3:5 and 3:6) is a valid record *)' . "\n" .
  'Module[{cons2 = <|"type" -> "translateGroup", "string" -> VTDefLabels[[1]], "members" -> 2, "bendsBefore" -> {{{1, 1}, 1}, {{2, 0}, 1}, {{1, 2}, 1}, {{2, 1}, 1}},' . "\n" .
  '     "edges" -> {2, 4}, "obstacle" -> {{1, 5}, {1, 6}}, "side" -> {1, 1}, "shift" -> {0, 1}, "reversed" -> {False, False}, "rep" -> 1,' . "\n" .
  '     "tMembers" -> {{1/3, 1/3 + 2^-50}, {1/3, 1/3 + 2^-50}}, "tlo" -> 1/3, "thi" -> 1/3 + 2^-50, "ends" -> {{{1, 1}, {2, 0}}, {{1, 2}, {2, 1}}}, "thull" -> {1/3, 1/3 + 2^-50}|>},' . "\n" .
  '  chk["(e) minor2-i: POSITIVE TWIN: the constructed record with the obstacles of a third label (3:5, 3:6) is a valid rule-T record (\"ok\")",' . "\n" .
  '   translateRuleWhy[Append[cons2, "obstacle" -> {{4, 5}, {4, 6}}]] === "ok", translateRuleWhy[Append[cons2, "obstacle" -> {{4, 5}, {4, 6}}]]];' . "\n" .
  '  ctlWhy["(h) minor2-i (V-4): a constructed two-label rule-T record (string 1, [1:1, 2:0] O 1:5 and its shift by 1)", translateRuleWhy[cons2], "twolabel"]];');
