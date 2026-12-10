(* asm-data.wl : the inputs of the c3-asm scripts and the helpers built on them (load after asm-lib.wl).
   Read only: the agent folders c2-link, c3-one, c3-two and the project files below.  Hashes are checked in asm-a.wls (S0). *)

link = Global`pkgGet[e7c3 <> "/c2-link/data/link.m"];
one = Global`pkgGet[e7c3 <> "/c3-one/data/stab-one.m"];
conds1 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-conds.m"];
cert20 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-cert-T20.m"];
cert12 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-cert-T12.m"];
two = Global`pkgGet[e7c3 <> "/c3-two/data/stab-two.m"];
t12file = e7c3 <> "/c3-two/data/stab-two-T12.m"; t20file = e7c3 <> "/c3-two/data/stab-two-T20.m";
t12 = Global`pkgGet[t12file]; t20 = Global`pkgGet[t20file];
c1file = lr7c1 <> "/c1-asm/data/e7-enclosures-t5.m";
c1 = Global`pkgGet[c1file];
deffile = certDir <> "/work/route2e7/cert7/tracker/data/e7-defdata.m";
def = Global`pkgGet[deffile];
geom = Global`pkgGet[lr7 <> "/b/data/b-geom.m"];
skelText = StringReplace[Global`pkgImport[lr7 <> "/b/data/b-skeleton.txt", "Text"], "\r" -> ""];

(* the canonical strings: vertices V_0 = start, V_1..V_r = bends, V_{r+1} = "far"; edge e = [V_{e-1}, V_e] *)
stringOf = AssociationMap[Function[lab, SelectFirst[def["strings"], #["label"] === lab &]], trk];
vertsOf[lab_String] := Join[{lbl[{stringOf[lab]["jo"], stringOf[lab]["nStart"]}]}, lbl /@ stringOf[lab]["canon"][[All, 1]], {"far"}];
sidesOf[lab_String] := stringOf[lab]["canon"][[All, 2]];
edgeEnds[lab_String, e_Integer] := vertsOf[lab][[{e, e + 1}]];
nEdges[lab_String] := Length[vertsOf[lab]] - 1;

(* corner data: levels, corner of a label, y (link, with N), l coefficients (l = a log 2 + b log 3) *)
Nlink = link["Nlist"]; Nof = link["N"];
cornerOf = link["cornerOfTrackerLabel"];
levOf = AssociationMap[c1["bounds"][#]["level"] &, trk];
yOf = link["y"];
lCoef = <|"2" -> {2, -3}, "4" -> {0, 0}, "2'" -> {2, -3}, "1" -> {0, 0}, "1'" -> {-8, 3}, "2''" -> {-2, 0}, "3'" -> {-2, 0}, "3" -> {-2, 0}|>;
yy[{lab_String, nn_Integer}] := yOf[lab] + 2 nn;
levv[{lab_String, nn_Integer}] := levOf[lab];
kOf[{lab_String, nn_Integer}] := nn + Nof[lab];

(* the conditions of the two implementations *)
condsOne = one["conditions"]; condsTwo = two["conditions"];
byKind[cs_List, k_String] := Select[cs, #["kind"] === k &];
ckOne = condOne /@ condsOne; ckTwo = condTwo /@ condsTwo;
oneByCK = AssociationThread[ckOne -> condsOne]; twoByCK = AssociationThread[ckTwo -> condsTwo];
sgnOne = AssociationThread[ckOne -> (#["expectedSign"] & /@ condsOne)];
sgnTwo = AssociationThread[ckTwo -> (#["expectedSign"] & /@ condsTwo)];
schedOne = AssociationThread[ckOne -> (#["schedule"] & /@ condsOne)];
b1Two = byKind[condsTwo, "B1"]; kB1Two = keyTwo /@ b1Two;
cSignTwo = AssociationThread[kB1Two -> (#["cSign"] & /@ b1Two)];
(* the certified sign of a relation on a key in implementation 1 or 2 (Missing if the implementation does not certify it;
   for c3-one a relation with a two-segment schedule returns its schedule) *)
certSign[1, ck_] := Module[{sc = Lookup[schedOne, Key[ck], Missing[]]}, Which[MissingQ[sc], Missing[], Length[sc] == 1, sc[[1, 3]], True, sc]];
certSign[2, ck_] := Lookup[sgnTwo, Key[ck], Missing[]];
