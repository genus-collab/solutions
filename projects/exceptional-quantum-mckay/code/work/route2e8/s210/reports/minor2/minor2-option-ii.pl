# minor2-option-ii.pl DIR -- PROPOSAL (NOT APPLIED to the reviewed tree; the user decides MINOR-2 of the rule-T review): OPTION (ii), "admit a
# two-label rule-T group and apply the far-end tie to it in the assembler".  Applies to DIR/vtrack-assemble-src.wls (or a built
# vtrack-assemble.wls).  The job and vt-events-e8.wl are unchanged.  Literal OLD/NEW pairs, each OLD exactly once; marked "minor2-ii".
use strict; use warnings;
my $d = shift or die "usage: minor2-option-ii.pl DIR\n";
my $f = -e "$d/vtrack-assemble-src.wls" ? "$d/vtrack-assemble-src.wls" : "$d/vtrack-assemble.wls";
open(my $fh, "<", $f) or die "open $f"; binmode $fh; local $/; my $c = <$fh>; close $fh; my $n = 0;
sub rep { my ($old, $new) = @_; my $k = () = $c =~ /\Q$old\E/g; die "OLD found $k times: $old\n" unless $k == 1; $c =~ s/\Q$old\E/$new/; $n++; }
rep('(* e7r (finding assembly A3, attack F3): REPLAY -- in every piece and for every string,',
'(* minor2-ii (MINOR-2 of the rule-T review, option (ii)): a rule-T group whose members use only TWO labels sits at a modulus crossing of that pair;
   like a two-label one-edge group it must be tied to a certified far-end switch with the same two labels and an intersecting enclosure.  A
   constructed two-label record (string 1: [1:0, 2:0] O 1:5 and its shift by 1, [1:1, 2:1] O 1:6) is the control and its positive twin. *)
twoLabT[gr_] := Quiet[Check[Union[Flatten[tTriples[gr][[All, All, 1]]]], {}]];
tieTwoT[f_, g_] := AllTrue[Select[g, Length[twoLabT[#]] == 2 &], Function[gr, AnyTrue[f, Function[x, x["tlo"] <= gr["thi"] && gr["tlo"] <= x["thi"] && twoLabT[gr] === Sort[{x["from"], x["to"]}]]]]];
chk["(e) minor2-ii: every rule-T group whose members use only two labels is tied to a certified far-end switch (same two labels, intersecting enclosures)", tieTwoT[fsw, tgrp],
  ToString[Count[tgrp, gr_ /; Length[twoLabT[gr]] == 2]] <> " two-label rule-T group(s)"];
Module[{cons = <|"type" -> "translateGroup", "string" -> VTDefLabels[[1]], "bendsBefore" -> {{{2, 0}, 1}, {{1, 1}, 1}, {{2, 1}, 1}}, "edges" -> {1, 3},
     "obstacle" -> {{1, 5}, {1, 6}}, "tlo" -> 1/3, "thi" -> 1/3 + 2^-50|>, sw},
  sw = <|"type" -> "farSwitch", "from" -> 1, "to" -> 2, "tlo" -> 1/3, "thi" -> 1/3 + 2^-50|>;
  chk["(e) minor2-ii: the constructed two-label record uses exactly the labels {1, 2} (so the tie applies to it)", twoLabT[cons] === {1, 2}, ToString[twoLabT[cons]]];
  chk["(e) minor2-ii: POSITIVE TWIN: the constructed record with a certified switch 1 -> 2 at its instant is tied", tieTwoT[{sw}, {cons}]];
  ctl["(h) minor2-ii: the constructed two-label rule-T record with NO far-end switch", tieTwoT[{}, {cons}]];
  ctl["(h) minor2-ii: the constructed two-label rule-T record with a switch of OTHER labels (1 -> 3)", tieTwoT[{Append[sw, "to" -> 4]}, {cons}]];
  ctl["(h) minor2-ii: the constructed two-label rule-T record with a switch 1 -> 2 at ANOTHER instant", tieTwoT[{Append[sw, <|"tlo" -> 1/2, "thi" -> 1/2 + 2^-50|>]}, {cons}]]];
(* e7r (finding assembly A3, attack F3): REPLAY -- in every piece and for every string,');
open($fh, ">", $f) or die; binmode $fh; print $fh $c; close $fh; print "minor2-option-ii: $n replacement(s) in $f\n";
