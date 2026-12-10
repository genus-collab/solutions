#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* ::Package:: *)

(* ==========================================================================
   verify-E6-twist.wls

   The twist by a one-dimensional character, on the RESOLUTION side, for 2T (E6), with D4 as a second case.

   LEMMA.  Let G in SU(2) be finite, chi a one-dimensional character, pi the permutation V_k -> V_k (x) chi of the
   irreducible representations (an automorphism of the affine McKay graph preserving dimensions), and w_chi the map of the
   root lattice alpha_k -> alpha_{pi(k)}, where alpha_0 := -theta stands for the trivial representation.  Then
   (a) w_chi permutes the roots, so w_chi(beta) = eps_beta beta' is a signed permutation of R^+;
   (b) chi(g) chi_beta(g) = chi_{w_chi beta}(g) on every nontrivial class, chi_beta := sum_k b_k chi_k;
   (c) m_{w_chi beta} = m_beta mod |G|;
   (d) hence B_{beta,m} = eps chibar_m B_{beta',m}, A_{g,beta} = eps chi_g A_{g,beta'}, and
       C^m_gh(chibar . tau) = chi_g chi_h chibar_m C^m_gh(tau) for the structure constants eq:cres transported by eq:Mdict,
       where (chibar . tau)_c = chibar(gamma_c) tau_c;
   (e) so tau -> chibar . tau is a symmetry of the QDE: J^OP_c(chibar . tau) = chibar(gamma_c) J^OP_c(tau), and
       d_c A_{alpha (x) chibar}(0; z) = chibar(gamma_c) d_c A_alpha(0; z).

   S0  data.   S1 pi from the character table; affine McKay graph and dimensions preserved.
   S2  (a), (c) and the isometry: w_chi permutes the 72 roots; m_{w beta} = m_beta mod 24.
   S3  (b) for every positive root, every twisted class, both nontrivial characters.
   S4  (d): the relations for A and B and the phases, for all 36 roots, hence the identity term by term.
   S5  (e) against independent data: the structure constants Cup of jop-e6-NJ6.m (degree <= 4) satisfy the twisted identity;
       J^OP of jop-e6-NJ6.m (degree <= 6, all components) satisfies the selection rule; the 42 one-jets of
       e6-jets-NJ6.m (through z^3) satisfy d_c A_{alpha (x) chibar} = chibar_c d_c A_alpha.
   S6  the same lemma for D4 (the three sign characters): this is lem:signinv.
   S7  controls.
   Exact arithmetic in Q(zeta_24): w with w^8 = w^4 - 1.  PASS/FAIL per check; exit 0 iff all pass.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm]]]]]];
E6DIR = pkgData <> "/e6";
inputs = {"e6-group-data.m", "jop-e6-NJ6.m", "e6-jets-NJ6.m"};
Print["verify-E6-twist.wls   ", $Version, "   ", DateString[]];
Print["  script MD5 ", IntegerString[FileHash[pkgScript, "MD5"], 16, 32]];
Do[If[! FileExistsQ[FileNameJoin[{E6DIR, f}]], Print["FAIL  missing input ", f]; Exit[2]];
  Print["  input ", f, " MD5 ", IntegerString[FileHash[FileNameJoin[{E6DIR, f}], "MD5"], 16, 32]], {f, inputs}];

cyc = w^8 - w^4 + 1;
red[e_List] := Map[red, e];
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
conjQ[e_] := red[Expand[e] /. w -> w^23];
zeroQ[e_] := red[e] === 0;

(* ============================== S0 ============================== *)
section["S0  data"];
data = Get[FileNameJoin[{E6DIR, "e6-group-data.m"}]];
{irrNames, classNames, clSize, dims, chi, nodeChar, Cart, marks, posR, mB, M, Minv, eta, invClass} =
  {"irrNames", "classNames", "clSize", "dims", "chi", "nodeChar", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv", "etaJK", "invClass"} /. data;
nG = 24; r7 = 7;
chk["2T data: 7 classes (1, -1, [4], [3], [3'], [6], [6']), irreps " <> ToString[irrNames] <> ", 36 positive roots, M Minv = 1",
  Length[classNames] == 7 && Length[posR] == 36 && red[M . Minv] === IdentityMatrix[6]];
chk["character table: orthogonality with the class sizes over Q(zeta_24)",
  And @@ Flatten[Table[zeroQ[Sum[clSize[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r7}] - nG KroneckerDelta[a, b]], {a, r7}, {b, r7}]]];
oneDim = Select[Range[r7], dims[[#]] == 1 && # =!= 1 &];
chk["the nontrivial one-dimensional characters are 1' and 1'', with values cube roots of unity, equal to 1 on 1, -1, [4]",
  irrNames[[oneDim]] === {"1'", "1''"} &&
   And @@ Flatten[Table[zeroQ[chi[[a, i]]^3 - 1] && If[i <= 3, chi[[a, i]] === 1, True], {a, oneDim}, {i, r7}]]];

(* ============================== S1 ============================== *)
section["S1  the permutation pi of the irreducibles"];
tens[a_, k_] := Module[{prod = red[chi[[a]] chi[[k]]]}, SelectFirst[Range[r7], red[chi[[#]] - prod] === ConstantArray[0, r7] &, $Failed]];
piOf[a_] := Table[tens[a, k], {k, r7}];
adjAff = Table[red[Sum[clSize[[i]] chi[[4, i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r7}]/nG], {a, r7}, {b, r7}];   (* V = the 2-dim rep "2" *)
chk["V (x) rho_a decomposes with nonnegative integer multiplicities (the affine E6 McKay graph, V = irrep " <> irrNames[[4]] <> ")",
  AllTrue[Flatten[adjAff], IntegerQ[#] && # >= 0 &] && Tr[adjAff] == 0];
Do[With[{p = piOf[a]},
   chk["chi = " <> irrNames[[a]] <> ": chi (x) chi_k is irreducible for every k, pi = " <> ToString[irrNames[[p]]] <>
     "; pi preserves dimensions and the affine McKay graph, fixes 3, and moves the trivial representation",
    FreeQ[p, $Failed] && Sort[p] === Range[r7] && dims[[p]] === dims && Table[adjAff[[p[[i]], p[[j]]]], {i, r7}, {j, r7}] === adjAff &&
     p[[7]] === 7 && p[[1]] =!= 1]], {a, oneDim}];

(* ============================== S2 ============================== *)
section["S2  the map w_chi of the root lattice"];
nodeOfIrr = Association[Table[nodeChar[[j]] -> j, {j, 6}]];
theta = marks;                                                     (* the highest root = the marks *)
wImg[a_, j_] := With[{k2 = piOf[a][[nodeChar[[j]]]]}, If[k2 === 1, -theta, UnitVector[6, nodeOfIrr[k2]]]];
wMat[a_] := Transpose[Table[wImg[a, j], {j, 6}]];                   (* columns = images of the simple roots *)
allRoots = Join[posR, -posR];
signedPerm[a_] := Table[With[{img = wMat[a] . posR[[r]]}, Which[MemberQ[posR, img], {1, First[FirstPosition[posR, img]]},
     MemberQ[posR, -img], {-1, First[FirstPosition[posR, -img]]}, True, {0, 0}]], {r, 36}];
Do[With[{W = wMat[a], sp = signedPerm[a]},
   chk["chi = " <> irrNames[[a]] <> ": w_chi preserves the Cartan form, maps the 72 roots bijectively onto the 72 roots, and so is a signed permutation of R^+ (" <>
     ToString[Count[sp[[All, 1]], -1]] <> " sign changes)",
    Transpose[W] . Cart . W === Cart && Sort[(W . #) & /@ allRoots] === Sort[allRoots] && FreeQ[sp, 0] && Sort[sp[[All, 2]]] === Range[36]];
   chk["chi = " <> irrNames[[a]] <> ": m_{w beta} = m_beta mod 24 for all 36 positive roots, i.e. m_beta = eps m_beta' mod 24",
    And @@ Table[Mod[(W . posR[[r]]) . marks - mB[[r]], 24] == 0 && Mod[mB[[r]] - sp[[r, 1]] mB[[sp[[r, 2]]]], 24] == 0, {r, 36}]]], {a, oneDim}];

(* ============================== S3 ============================== *)
section["S3  chi(g) chi_beta(g) = chi_{w beta}(g) on the nontrivial classes"];
chiBeta[b_] := red[Sum[b[[j]] chi[[nodeChar[[j]]]], {j, 6}]];
Do[With[{W = wMat[a]},
   chk["chi = " <> irrNames[[a]] <> ": for all 36 positive roots and all six nontrivial classes (216 identities over Q(zeta_24))",
    And @@ Flatten[Table[zeroQ[chi[[a, i]] chiBeta[posR[[r]]][[i]] - chiBeta[W . posR[[r]]][[i]]], {r, 36}, {i, 2, 7}]]]], {a, oneDim}];
chk["and the identity FAILS at the identity class (it holds only modulo the regular representation): e.g. for the simple root E1",
  Or @@ Table[! zeroQ[chi[[a, 1]] chiBeta[UnitVector[6, 1]][[1]] - chiBeta[wMat[a] . UnitVector[6, 1]][[1]]], {a, oneDim}]];

(* ============================== S4 ============================== *)
section["S4  the relations for A, B and the phases; the identity term by term"];
A = Table[red[(Cart . b) . Minv], {b, posR}];            (* A_{g,beta}, g = twisted index 1..6 = classes 2..7 *)
B = Table[red[M . b], {b, posR}];                        (* B_{beta,m} *)
etaTw = eta[[2 ;; 7, 2 ;; 7]];
invTw = invClass[[2 ;; 7]] - 1;                          (* twisted index of the inverse class *)
chk["A_{g,beta} = -eta_{gbar,g} B_{beta,gbar} (from M^T eta M = -C), all 36 roots and 6 sectors",
  And @@ Flatten[Table[zeroQ[A[[r, g]] + etaTw[[invTw[[g]], g]] B[[r, invTw[[g]]]]], {r, 36}, {g, 6}]]];
chiTw[a_] := chi[[a, 2 ;; 7]];
Do[With[{sp = signedPerm[a], cv = chiTw[a]},
   chk["chi = " <> irrNames[[a]] <> ": B_{beta,m} = eps chibar(gamma_m) B_{beta',m} and A_{g,beta} = eps chi(gamma_g) A_{g,beta'} (all roots, all sectors)",
    And @@ Flatten[Table[zeroQ[B[[r, m]] - sp[[r, 1]] conjQ[cv[[m]]] B[[sp[[r, 2]], m]]] && zeroQ[A[[r, m]] - sp[[r, 1]] cv[[m]] A[[sp[[r, 2]], m]]], {r, 36}, {m, 6}]]];
   chk["chi = " <> irrNames[[a]] <> ": hence u_beta(chibar . tau) = eps u_beta'(tau) as linear forms and q^beta = (q^beta')^eps, so K(Q_beta(chibar . tau)) = eps K(Q_beta'(tau))",
    And @@ Table[red[A[[r]] . (conjQ /@ cv (Array[tt, 6])) - sp[[r, 1]] A[[sp[[r, 2]]]] . Array[tt, 6]] === 0 &&
       Mod[mB[[r]] - sp[[r, 1]] mB[[sp[[r, 2]]]], 24] == 0, {r, 36}]];
   chk["chi = " <> irrNames[[a]] <> ": term by term, A_{g,beta} A_{h,beta} B_{beta,m} eps = chi_g chi_h chibar_m A_{g,beta'} A_{h,beta'} B_{beta',m} for all roots and all (g,h,m) (7776 identities)",
    And @@ Flatten[Table[zeroQ[A[[r, g]] A[[r, h]] B[[r, m]] sp[[r, 1]] - cv[[g]] cv[[h]] conjQ[cv[[m]]] A[[sp[[r, 2]], g]] A[[sp[[r, 2]], h]] B[[sp[[r, 2]], m]]],
       {r, 36}, {g, 6}, {h, 6}, {m, 6}]]]], {a, oneDim}];

(* ============================== S5 ============================== *)
section["S5  consequences, against independent data"];
jd = Get[FileNameJoin[{E6DIR, "jop-e6-NJ6.m"}]];
Cup = "Cup" /. jd; JJ = "J" /. jd; tv = "vars" /. jd;
full[a_] := Prepend[chiTw[a], 1];                        (* character values on the 7 components (unit first) *)
Do[With[{cv = full[a], sub = Thread[tv -> (conjQ /@ chiTw[a]) tv]},
   chk["chi = " <> irrNames[[a]] <> ": the structure constants of jop-e6-NJ6.m (Taylor through degree 4, all 343 entries) satisfy C^m_gh(chibar . tau) = chi_g chi_h chibar_m C^m_gh(tau)",
    And @@ Flatten[Table[zeroQ[(Cup[[g, h, m]] /. sub) - cv[[g]] cv[[h]] conjQ[cv[[m]]] Cup[[g, h, m]]], {g, 7}, {h, 7}, {m, 7}]]];
   chk["chi = " <> irrNames[[a]] <> ": J^OP of jop-e6-NJ6.m (all 7 components, through degree 6) satisfies J_c(chibar . tau) = chibar(gamma_c) J_c(tau)",
    And @@ Table[zeroQ[(JJ[[c]] /. sub) - conjQ[cv[[c]]] JJ[[c]]], {c, 7}]]], {a, oneDim}];
chk["non-vacuity: J^OP has nonzero coefficients in the [3], [3'], [6], [6'] components, and the structure constants are not all twist-invariant (some chi_g chi_h chibar_m =/= 1 entry is nonzero)",
  And @@ Table[JJ[[c]] =!= 0, {c, 4, 7}] && Or @@ Flatten[Table[Cup[[g, h, m]] =!= 0 && ! zeroQ[full[2][[g]] full[2][[h]] conjQ[full[2][[m]]] - 1], {g, 2, 7}, {h, 2, 7}, {m, 2, 7}]]];
jets = Association["results" /. Get[FileNameJoin[{E6DIR, "e6-jets-NJ6.m"}]]];
jetW[al_] := red[jets[irrNames[[al]]]["jets"] /. rh -> w^4];
Do[With[{cvb = conjQ /@ chiTw[a]},
   chk["chi = " <> irrNames[[a]] <> ": the one-jets of e6-jets-NJ6.m (through z^3) satisfy d_c A_{alpha (x) chibar}(0;z) = chibar(gamma_c) d_c A_alpha(0;z) for all seven alpha and six c",
    And @@ Table[With[{al2 = SelectFirst[Range[r7], red[chi[[#]] - red[chi[[al]] conjQ /@ chi[[a]]]] === ConstantArray[0, r7] &]},
       red[jetW[al2] - cvb jetW[al]] === ConstantArray[0, 6]], {al, r7}]]], {a, oneDim}];
chk["hence the branch 3, fixed by the twist, has vanishing jets along [3], [3'], [6], [6'] (and nonzero ones along [-1], [4])",
  red[jetW[7][[3 ;; 6]]] === {0, 0, 0, 0} && jetW[7][[1]] =!= 0 && jetW[7][[2]] =!= 0 && tens[2, 7] === 7];

(* ============================== S6 ============================== *)
section["S6  the same lemma for D4 (lem:signinv)"];
chiD = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1}, {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
nodeD = {5, 2, 3, 4}; CartD = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}}; marksD = {2, 1, 1, 1};
posD = Select[Tuples[Range[0, 3], 4], # . CartD . # == 2 &];
sq2 = red[w^3 + w^21]; iQ = red[w^6];
MD = Table[red[iQ {2, sq2, sq2, sq2}[[j]] chiD[[nodeD[[k]], j + 1]]], {j, 4}, {k, 4}];
BD = Table[red[MD . b], {b, posD}];
tensD[a_, k_] := SelectFirst[Range[5], chiD[[#]] === chiD[[a]] chiD[[k]] &];
nodeOfD = Association[Table[nodeD[[j]] -> j, {j, 4}]];
wD[a_] := Transpose[Table[With[{k2 = tensD[a, nodeD[[j]]]}, If[k2 === 1, -marksD, UnitVector[4, nodeOfD[k2]]]], {j, 4}]];
Do[With[{W = wD[a]},
   Module[{sp = Table[With[{img = W . posD[[r]]}, If[MemberQ[posD, img], {1, First[FirstPosition[posD, img]]}, {-1, First[FirstPosition[posD, -img]]}]], {r, 12}]},
    chk["D4, chi = chi_" <> ToString[a] <> ": w_chi is an isometry permuting the 24 roots; m_beta = eps m_beta' mod 8; B_{beta,m} = eps chi_m B_{beta',m} (chi real)",
     Transpose[W] . CartD . W === CartD && Sort[(W . #) & /@ Join[posD, -posD]] === Sort[Join[posD, -posD]] &&
      And @@ Table[Mod[posD[[r]] . marksD - sp[[r, 1]] posD[[sp[[r, 2]]]] . marksD, 8] == 0 &&
         red[BD[[r]] - sp[[r, 1]] chiD[[a, 2 ;; 5]] BD[[sp[[r, 2]]]]] === {0, 0, 0, 0}, {r, 12}]]]], {a, 2, 4}];

(* ============================== S7 ============================== *)
section["S7  controls (each must be detected)"];
chk["CONTROL: the identity map in place of w_chi breaks the relation for B",
  ! (And @@ Flatten[Table[zeroQ[B[[r, m]] - conjQ[chiTw[2][[m]]] B[[r, m]]], {r, 36}, {m, 6}]])];
chk["CONTROL: the twist by chi instead of chibar breaks the identity for the structure constants",
  ! (And @@ Flatten[Table[zeroQ[(Cup[[g, h, m]] /. Thread[tv -> chiTw[2] tv]) - full[2][[g]] full[2][[h]] conjQ[full[2][[m]]] Cup[[g, h, m]]], {g, 7}, {h, 7}, {m, 7}]])];
chk["CONTROL: a non-character sigma = (1, 1, omega, omega, omega, omega) breaks the selection rule for J^OP",
  Module[{om = red[w^8]}, ! (And @@ Table[zeroQ[(JJ[[c]] /. Thread[tv -> {1, 1, om, om, om, om} tv]) - {1, 1, 1, om, om, om, om}[[c]] JJ[[c]]], {c, 7}])]];
chk["CONTROL: pairing alpha with alpha (x) chi instead of alpha (x) chibar breaks the jet relation",
  ! (And @@ Table[With[{al2 = SelectFirst[Range[r7], red[chi[[#]] - red[chi[[al]] chi[[2]]]] === ConstantArray[0, r7] &]},
      red[jetW[al2] - (conjQ /@ chiTw[2]) jetW[al]] === ConstantArray[0, 6]], {al, r7}])];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
chk["no Mathematica message was displayed during the run (" <> ToString[Length[$msgLog]] <> " recorded)", $msgLog === {}];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
