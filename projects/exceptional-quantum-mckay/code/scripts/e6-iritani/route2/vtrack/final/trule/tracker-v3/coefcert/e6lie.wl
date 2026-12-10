(* e6lie.wl -- reviewer "coef": independent E6 Lie data for the exact recomputation of D(Lambda; t).
   Weights are handled in DYNKIN LABELS l (l_j = <lambda, alpha_j^vee>); root coordinates r = l . Cinv.
   The simple root alpha_j has Dynkin labels = row j of the Cartan matrix C (C symmetric here); s_j(l) = l - l_j C[[j]].
   For a weight mu (Dynkin labels) and a root beta (root coordinates), <mu, beta^vee> = mu . beta (simply laced).
   Everything is exact integer arithmetic.  Nothing from the tracker (vt-*.wl) is loaded. *)
$CoefDir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy (originally the folder of this file) *)
gdat = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];   (* package: the shared group data scripts/data/e6/e6-group-data.m, the same expression as the original folder's data/e6-group-data.m (f4-a.wls, check A1) *)
Cm = "Cart" /. gdat; marks = "marks" /. gdat; posRootsFile = "posRoots" /. gdat;
Cinv = Inverse[Cm]; C3inv = 3 Cinv;                     (* 3 Cinv is an integer matrix for E6 *)
rank = 6;
refl[j_][l_] := l - l[[j]] Cm[[j]];
(* orbit by breadth-first closure under the reflections in the list js *)
orbitDL[l0_, js_ : {1, 2, 3, 4, 5, 6}] := Module[{seen = {l0}, front = {l0}, new},
   While[front =!= {},
    new = Complement[Union[Flatten[Table[refl[j] /@ front, {j, js}], 1]], seen];
    seen = Union[seen, new]; front = new];
   seen];
(* vectorised dominant representative of every row of an integer matrix: in each sweep s_1..s_6 are applied (in turn) to the
   rows whose label j is negative; the height increases strictly at every reflection, so the loop terminates *)
domV[W0_] := Module[{W = W0, act = Range[Length[W0]], sub, col, neg},
   While[act =!= {},
    sub = W[[act]];
    Do[col = sub[[All, j]]; neg = UnitStep[-col - 1];
     sub = sub - KroneckerProduct[neg col, Cm[[j]]], {j, rank}];
    W[[act]] = sub;
    act = Pick[act, UnitStep[Total[UnitStep[-sub - 1], {2}] - 1], 1]];
   W];
toRoot[l_] := l . Cinv;
