(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* asym-a.wls -- agent asym, step A: the EXACT algebra behind the enclosure lemma (symbolic identities only).
   A1  the Levi form (agent trop) re-verified: S_i(Q, z) = LeviForm_i(s1e(e), s2e(e), s1f(f), s2f(f), s1g(g), Z) as Laurent polynomials in z,
       with e1 = z1, e2 = Q1 z2/z1, e3 = Q1 Q2 z3/z2, f1 = z5, f2 = Q5 z4/z5, f3 = Q5 Q4 z3/z4, g1 = z6, g2 = Q6 z3/z6, Z = z3.
   A2  the frame monomials of the simple roots: e^{<alpha_j, X'>} = e^{<alpha_j, X>} prod_k z_k^Cart[j,k] equals e1/e2, e2/e3, Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1),
       f2/f3, f1/f2, g1/g2 (j = 1..6), for arbitrary e1, e2, f1, f2, g1, Z (e3, f3, g2 from the products).
   A3  structure of R_i used by the majorants: polynomial in (A1, A2, B1, B2, G1, 1/Z, Q) with non-negative exponents; ep-orders.
   A4  the A2-arm wall: disc_T(T^3 - T^2 + a T - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3); its roots b_-+ = (9a - 2 +- 2 (1-3a)^(3/2))/27;
       h(a) := 4 b_-(a)/a^2 = 1 + a/2 + H2(a) with H2 having positive coefficients bounded by (9/16) a^2/(1 - 3a).
   A5  the corner identities: (denominator) (rho_b - 1) = N_b exactly, for the five arm corners and the C pair.
   A6  the C-corner auxiliary equations: p_e = A2 - Q2 Z A1/p_e + Q1 Q2^2 Z^2/p_e^2 makes e3 = Q1 Q2 Z/p_e a root of the e-cubic and e1 e2 = Q1 p_e;
       the same for f; g1 = G1 - Q6 Z/g1 is a root of the g-quadratic.
   A7  levels and phases of the corner scales kappa_b = e^{<kv_b, X>} along X = xi + t d.
   Controls: a perturbed Levi coefficient breaks A1; a wrong frame monomial breaks A2; the wrong sign in b_- breaks A4; a wrong c_b in A5. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/asym/asym-lib.wl"];
Print["asym-a.wls   ", DateString[]];

asec["A1  the Levi form as an identity of Laurent polynomials in z"];
evz = {zv[1], Qv[1] zv[2]/zv[1], Qv[1] Qv[2] zv[3]/zv[2]};
fvz = {zv[5], Qv[5] zv[4]/zv[5], Qv[5] Qv[4] zv[3]/zv[4]};
gvz = {zv[6], Qv[6] zv[3]/zv[6]};
symRules = {s1e -> Total[evz], s2e -> evz[[1]] evz[[2]] + evz[[1]] evz[[3]] + evz[[2]] evz[[3]], s1f -> Total[fvz],
   s2f -> fvz[[1]] fvz[[2]] + fvz[[1]] fvz[[3]] + fvz[[2]] fvz[[3]], s1g -> Total[gvz], Zv -> zv[3]};
achk["A1: s3e = e1 e2 e3 = Q1^2 Q2 Z, s3f = Q5^2 Q4 Z, s2g = Q6 Z (the substitutions used by the Levi form)",
  Simplify[Times @@ evz - Qv[1]^2 Qv[2] zv[3]] === 0 && Simplify[Times @@ fvz - Qv[5]^2 Qv[4] zv[3]] === 0 && Simplify[Times @@ gvz - Qv[6] zv[3]] === 0];
leviOK = Table[Module[{lhs = Expand[leviRawA[[i]] /. gradeTag -> 1 /. symRules], rhs = SofQz[i], d},
    d = Expand[lhs - rhs];
    Print["  S_", i, ": orbit sum has ", Length[rhs], " terms; difference ", If[d === 0, "0", Short[d, 2]], atm[]];
    d === 0], {i, 6}];
achk["A1: Y_i(X')/E_i = LeviForm_i exactly, i = 1..6 (Laurent polynomial identity in z and Q)", And @@ leviOK];
Module[{bad = Expand[(leviRawA[[3]] + Qv[2] Qv[3] gradeTag/Zv^2 /. gradeTag -> 1 /. symRules) - SofQz[3]]},
  actrl["A1: a perturbed Levi term (+Q2 Q3/Z^2 in S_3) breaks the identity", bad =!= 0]];
achk["A1: the normalised form is S_i = g_i + R_i with g = (A1, A2, Z, B2, B1, G1)",
  Expand[(leviRawA /. gradeTag -> 1 /. normRulesA) - (grade0A + RA)] === {0, 0, 0, 0, 0, 0}];

asec["A2  frame monomials of the simple roots"];
Module[{e1, e2, f1, f2, g1, Z, e3, f3, g2, zf, xAl, mon, claim},
  e3 = Qv[1]^2 Qv[2] Z/(e1 e2); f3 = Qv[5]^2 Qv[4] Z/(f1 f2); g2 = Qv[6] Z/g1;
  zf = {e1, e1 e2/Qv[1], Z, f1 f2/Qv[5], f1, g1};          (* z_j in the frame *)
  (* e^{<alpha_j, X'>} = e^{<alpha_j, X>} e^{<alpha_j, X' - X>} = (1/Q_j) prod_k z_k^{Cart[j,k]}  (alpha_j = sum_k Cart[j,k] omega_k) *)
  mon = Table[(1/Qv[j]) Times @@ (zf^Cart[[j]]), {j, 6}];
  claim = {e1/e2, e2/e3, Z^2 Qv[1] Qv[5]/(Qv[3] e1 e2 f1 f2 g1), f2/f3, f1/f2, g1/g2};
  achk["A2: alpha_j = sum_k Cart[j,k] omega_k (rows of the Cartan matrix in the fundamental-weight basis; fw = Cart^-1)", Cart . fw == IdentityMatrix[6]];
  achk["A2: e^{<alpha_j,X'>} = e1/e2, e2/e3, Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1), f2/f3, f1/f2, g1/g2 (j = 1..6)", Simplify[mon - claim] === {0, 0, 0, 0, 0, 0}];
  actrl["A2: the claim with Q3 missing in the alpha_3 monomial fails", Simplify[mon[[3]] - Z^2 Qv[1] Qv[5]/(e1 e2 f1 f2 g1)] =!= 0];
  (* the torus point of the frame: z_j = e^{<omega_j, X'-X>}, i.e. x' - x = Cart . log z, exists for any z with nonzero entries *)
  achk["A2: e^{<omega_j, X'-X>} = z_j is solved by x' - x = Cart . log z (fw . Cart = 1)", fw . Cart == IdentityMatrix[6]]];

asec["A3  structure of R_i"];
Module[{tl, ok = True},
  Do[Module[{e = Expand[RA[[i]] /. Zv -> 1/wv], vars = Join[bVars, {wv}, QA]},
     If[! PolynomialQ[e, vars], ok = False];
     Module[{cr = CoefficientRules[e, vars], ordAt},
      (* ep-order of each term at the C corner (|1/Z| ~ ep^-1, u ~ 1) and at |Z| >= 1 *)
      ordAt[k_] := Min[(#[[1, 6]] k + #[[1, 7 ;; 12]] . (2 ddA)) & /@ cr];
      Print["  R_", i, ": ", Length[cr], " terms; max power of 1/Z ", Max[cr[[All, 1, 6]]], "; min ep-order at |Z| = ep: ", ordAt[-1], ", at |Z| >= 1: ", ordAt[0],
       "; coefficients ", Union[cr[[All, 2]]]]]], {i, 6}];
  achk["A3: every R_i is a polynomial in (A1, A2, B1, B2, G1, 1/Z, Q1..Q6) with non-negative exponents and integer coefficients", ok]];
achk["A3: sigma_i - 1 has only non-negative Q-exponents and no constant term (sigma_i = S_i(Q, 1))",
  AllTrue[sigA - 1, PolynomialQ[#, QA] && (# /. Qv[_] -> 0) === 0 &]];
Print["  first-order parts: sigma_1 - 1 = Q1 + ", Short[Expand[sigA[[1]] - 1 - Qv[1]], 1], ";  terms of ep-order <= 4 in sigma_i - 1: ",
  Table[Select[List @@ Expand[sigA[[i]] - 1], (Exponent[#, QA] . (2 ddA)) <= 4 &], {i, 6}]];

asec["A4  the A2-arm wall and the function h(a)"];
Module[{disc, bm, bp, hser, cf, ok},
  disc = Discriminant[T^3 - T^2 + aa T - bb, T];
  achk["A4: disc_T(T^3 - T^2 + a T - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3)", Expand[disc + (27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3)] === 0];
  bm = (9 aa - 2 + 2 (1 - 3 aa)^(3/2))/27; bp = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27;
  achk["A4: b_-+ = (9a - 2 +- 2(1-3a)^(3/2))/27 are the two roots in b", Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3 /. bb -> bm)] === 0 && Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3 /. bb -> bp)] === 0];
  achk["A4: b_+ = -4/27 + 2a/3 - b_-", Simplify[bp - (-4/27 + 2 aa/3 - bm)] === 0];
  Module[{bmW = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27}, actrl["A4: the other root is not O(a^2) (b_+(0) = -4/27 != 0)", (bmW /. aa -> 0) =!= 0]];
  (* the series: 2 (1-3a)^(3/2) = 2 - 9a + sum_{k>=2} 2 |binom(3/2,k)| 3^k a^k; h(a) = 4 b_-/a^2 = (8/27) sum_{k>=2} |binom(3/2,k)| 3^k a^(k-2) *)
  cf = Table[(8/27) Abs[Binomial[3/2, k]] 3^k, {k, 2, 40}];
  hser = Series[4 bm/aa^2, {aa, 0, 20}];
  achk["A4: h(a) = sum_k (8/27)|binom(3/2,k)| 3^k a^(k-2): Taylor coefficients to order 20 agree", CoefficientList[Normal[hser], aa] == Take[cf, 21]];
  achk["A4: h = 1 + a/2 + (9/16) a^2 + ...", Take[cf, 3] == {1, 1/2, 9/16}];
  achk["A4: sign: binom(3/2,k) (-1)^k > 0 for 2 <= k <= 40 (two positive factors 3/2, 1/2 then k-2 negative ones)", AllTrue[Range[2, 40], Binomial[3/2, #] (-1)^# > 0 &]];
  (* |binom(3/2,k+1)/binom(3/2,k)| = (k - 3/2)/(k+1) < 1 for k >= 2 (symbolic), so the coefficients (8/27)|binom| 3^k of a^(k-2) are
     <= (8/27)|binom(3/2,4)| 3^k for k >= 4, i.e. H2(a) <= (8/27)(3/128) sum_{k>=4} 3^k |a|^(k-2) = (9/16) |a|^2/(1 - 3|a|) *)
  (* binom(3/2,k+1) = binom(3/2,k) (3/2 - k)/(k+1) is the standard recursion; checked exactly for k <= 60 *)
  achk["A4: binom(3/2,k+1)/binom(3/2,k) = (3/2 - k)/(k+1), of modulus < 1 for k >= 2 (exact, k = 2..60)",
   AllTrue[Range[2, 60], Binomial[3/2, # + 1]/Binomial[3/2, #] == (3/2 - #)/(# + 1) && Abs[(3/2 - #)/(# + 1)] < 1 &]];
  achk["A4: (8/27)(3/128) 81 = 9/16 (the constant of the H2 tail bound)", (8/27) (3/128) 81 == 9/16];
  achk["A4: numerical sanity of the H2 bound at a = 1/100, 1/10 (sampled, not a proof)",
   And @@ Table[Module[{x = a0, h = 4 (9 a0 - 2 + 2 (1 - 3 a0)^(3/2))/(27 a0^2)}, N[h - 1 - x/2, 40] <= N[(9/16) x^2/(1 - 3 x), 40]], {a0, {1/100, 1/10, 3/10}}]];
  (* E1^E2 is the small root: the double root of T^3 - T^2 + a T - b_- tends to 0 as a -> 0; p1: the double root -> 2/3 *)
  achk["A4: at b = b_-(a) the double root is O(a) (e2 = e3, E1^E2); at b = b_+(a) it is 2/3 + O(a) (p1)",
   Module[{rtm = T /. Solve[T^3 - T^2 + (1/1000) T - (bm /. aa -> 1/1000) == 0, T], rtp = T /. Solve[T^3 - T^2 + (1/1000) T - (bp /. aa -> 1/1000) == 0, T]},
    Count[N[rtm, 30], x_ /; Abs[x] < 1/100] == 2 && Count[N[rtp, 30], x_ /; Abs[x - 2/3] < 1/100] == 2]]];

asec["A5  the corner identities (rho_b - 1) x denominator = N_b"];
(* generic symbols: A1, A2, B1, B2, G1, sig3 (sigma_3), R3s (R_3 at the wall point), H2s, hs *)
Module[{aE, hE, Zw, lamC, rho, Nb, den, ok},
  (* p6: Z = G1^2/(4 Q6) *)
  Zw = G1^2/(4 Qv[6]); lamC = sig3 - Zw - R3s; rho = Qv[6] lamC/(-(1/4) (1 + cFirst["p6"]));
  Nb = G1^2 - 4 Qv[6] sig3 + 4 Qv[6] R3s - (1 - 2 Qv[6]); den = 1 - 2 Qv[6];
  achk["A5 p6: (rho - 1)(1 - 2Q6) = G1^2 - 4 Q6 sigma_3 + 4 Q6 R_3 - (1 - 2 Q6)", Together[(rho - 1) den - Nb] === 0];
  (* E12: Z = A1^3 b_-(a)/(Q1^2 Q2), b_- = a^2 h/4, h = 1 + a/2 + H2 *)
  aE = Qv[1] A2/A1^2; hE = 1 + aE/2 + H2s;
  Zw = A1^3 (aE^2 hE/4)/(Qv[1]^2 Qv[2]); lamC = sig3 - Zw - R3s; rho = Qv[2] lamC/(-(1/4) (1 + cFirst["E12"]));
  Nb = A1^2 A2^2 (1 + H2s) + Qv[1] A2^3/2 - A1^3 (4 Qv[2] sig3 - 4 Qv[2] R3s + 1 + cFirst["E12"]); den = A1^3 (1 + cFirst["E12"]);
  achk["A5 E1^E2: (rho - 1) A1^3 (1 + c) = A1^2 A2^2 (1 + H2) + Q1 A2^3/2 - A1^3 (4 Q2 sigma_3 - 4 Q2 R_3 + 1 + c)", Together[(rho - 1) den - Nb] === 0];
  Module[{NbW = Nb /. cFirst["E12"] -> (-Qv[1]/2 - Qv[2])}, actrl["A5 E1^E2: the identity with a wrong c (-Q1/2 - Q2) fails", Together[(rho - 1) den - NbW] =!= 0]];
  (* p1: Z = A1^3 b_+(a)/(Q1^2 Q2), b_+ = -4/27 + 2a/3 - a^2 h/4 (h a symbol hs) *)
  Zw = A1^3 (-4/27 + 2 aE/3 - aE^2 hs/4)/(Qv[1]^2 Qv[2]); lamC = sig3 - Zw - R3s; rho = Qv[1]^2 Qv[2] lamC/((4/27) (1 + cFirst["p1"]));
  Nb = (27/4) A1 Qv[1]^2 Qv[2] sig3 + A1^4 - (9/2) Qv[1] A2 A1^2 + (27/16) Qv[1]^2 A2^2 hs - (27/4) A1 Qv[1]^2 Qv[2] R3s - A1 (1 + cFirst["p1"]); den = A1 (1 + cFirst["p1"]);
  achk["A5 p1: (rho - 1) A1 (1 + c) = (27/4) A1 Q1^2 Q2 sigma_3 + A1^4 - (9/2) Q1 A2 A1^2 + (27/16) Q1^2 A2^2 h - (27/4) A1 Q1^2 Q2 R_3 - A1 (1 + c)", Together[(rho - 1) den - Nb] === 0];
  (* E45 and p5: the arm-12 formulas with (A1, A2, Q1, Q2) -> (B1, B2, Q5, Q4) *)
  aE = Qv[5] B2/B1^2; hE = 1 + aE/2 + H2s;
  Zw = B1^3 (aE^2 hE/4)/(Qv[5]^2 Qv[4]); lamC = sig3 - Zw - R3s; rho = Qv[4] lamC/(-(1/4) (1 + cFirst["E45"]));
  Nb = B1^2 B2^2 (1 + H2s) + Qv[5] B2^3/2 - B1^3 (4 Qv[4] sig3 - 4 Qv[4] R3s + 1 + cFirst["E45"]); den = B1^3 (1 + cFirst["E45"]);
  achk["A5 E4^E5: the arm-45 image of the E1^E2 identity", Together[(rho - 1) den - Nb] === 0];
  Zw = B1^3 (-4/27 + 2 aE/3 - aE^2 hs/4)/(Qv[5]^2 Qv[4]); lamC = sig3 - Zw - R3s; rho = Qv[5]^2 Qv[4] lamC/((4/27) (1 + cFirst["p5"]));
  Nb = (27/4) B1 Qv[5]^2 Qv[4] sig3 + B1^4 - (9/2) Qv[5] B2 B1^2 + (27/16) Qv[5]^2 B2^2 hs - (27/4) B1 Qv[5]^2 Qv[4] R3s - B1 (1 + cFirst["p5"]); den = B1 (1 + cFirst["p5"]);
  achk["A5 p5: the arm-45 image of the p1 identity", Together[(rho - 1) den - Nb] === 0];
  (* C pair: Z = s r sqrt(P), P = pe pf g1, P0 = A2 B2 G1, R_3 = Q3 P0/Z + R3rest; F := sqrt(P) + P0/sqrt(P) - 2 - y, y = P0 - 1 *)
  Do[Module[{lab = If[s == 1, "C-", "C+"], sq, lamCC, y, y1, F, Num, lhs},
     y1 = Qv[2] + Qv[4] + Qv[6]; y = P0 - 1;
     lamCC = sig3 - s rr sq - rr^2 P0/(s rr sq) - R3r;      (* Z = s r sq, Q3 = r^2 *)
     F = sq + P0/sq - 2 - y;
     Num = (sig3 - 1 - rr^2) - s rr (F + y - y1) - R3r - 2 rr^2 y1 + s rr^3 y1;
     lhs = lamCC - lamStar[lab] (1 + (cFirst[lab] /. Qv[3] -> rr^2));
     achk["A5 " <> lab <> ": lambda_C - lambda*(1+c) = (sigma_3 - 1 - Q3) - s r (F + y - y1) - R3rest - 2 Q3 y1 + s r Q3 y1 (s = " <> ToString[s] <> ")", Together[lhs - Num] === 0];
     (* F = T1(x) + (1+y) T2(x) - x y/2 with sqrt(1+x) = 1 + x/2 + T1, (1+x)^(-1/2) = 1 - x/2 + T2 *)
     achk["A5 " <> lab <> ": with sqrt(P) = 1 + x/2 + T1 and 1/sqrt(P) = 1 - x/2 + T2, F = T1 + (1 + y) T2 - x y/2",
      Expand[((1 + xx/2 + T1s) + (1 + yy) (1 - xx/2 + T2s) - 2 - yy) - (T1s + (1 + yy) T2s - xx yy/2)] === 0]],
   {s, {1, -1}}];
  Module[{Num, lamCC, y1 = Qv[2] + Qv[4] + Qv[6]},
   lamCC = sig3 - rr sq - rr^2 P0/(rr sq) - R3r;
   actrl["A5 C-: the identity with the wrong first correction (c = +r y1 at C-) fails",
    Together[(lamCC - (1 - rr)^2 (1 + rr y1)) - ((sig3 - 1 - rr^2) - rr (sq + P0/sq - 2 - (P0 - 1) + (P0 - 1) - y1) - R3r - 2 rr^2 y1 + rr^3 y1)] =!= 0]]];
achk["A5: the binomial-series constants: |binom(1/2,k)| <= 1/8 and |binom(-1/2,k)| <= 3/8 for 2 <= k <= 200 (both decreasing: ratios (k-1/2)/(k+1), (k+1/2)/(k+1))",
  AllTrue[Range[2, 200], Abs[Binomial[1/2, #]] <= 1/8 && Abs[Binomial[-1/2, #]] <= 3/8 &] && Abs[Binomial[1/2, 2]] == 1/8 && Abs[Binomial[-1/2, 2]] == 3/8];

asec["A6  the C-corner auxiliary equations"];
Module[{pe, e3, cub, g1, Z},
  e3 = Qv[1] Qv[2] Z/pe;
  cub = e3^3 - A1 e3^2 + Qv[1] A2 e3 - Qv[1]^2 Qv[2] Z;
  achk["A6: cubic(e3) = Q1 e3 (Q1 Q2^2 Z^2/pe^2 - A1 Q2 Z/pe + A2 - pe), so the fixed-point equation for pe makes e3 a root",
   Together[cub - Qv[1] e3 (Qv[1] Qv[2]^2 Z^2/pe^2 - A1 Qv[2] Z/pe + A2 - pe)] === 0];
  achk["A6: then the other two roots have e1 e2 = s3e/e3 = Q1 pe", Together[Qv[1]^2 Qv[2] Z/e3 - Qv[1] pe] === 0];
  achk["A6: g1 = G1 - Q6 Z/g1 <=> g1^2 - G1 g1 + Q6 Z = 0 (g1 != 0)", Together[(g1 - (G1 - Qv[6] Z/g1)) g1 - (g1^2 - G1 g1 + Qv[6] Z)] === 0];
  achk["A6: the alpha_3 wall in the frame: Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1) = Z^2/(Q3 pe pf g1) = w^2/P for Z = r w, Q3 = r^2",
   Together[Z^2 Qv[1] Qv[5]/(Qv[3] (Qv[1] pe) (Qv[5] pf) g1) - Z^2/(Qv[3] pe pf g1)] === 0]];

asec["A7  levels and phases of kappa_b along X = xi + t d"];
Module[{lv = Map[# . {1, 1, 1, 2, 3, 4} &, kvA], ph = Map[-2 Pi (# . marks)/24 &, kvA]},
  Print["  levels ", lv, ";  Im <kv, xi> ", ph];
  achk["A7: levels C 38, E1^E2 39, E4^E5 40, p1 41, p6 42, p5 46", Values[lv] == {38, 38, 39, 40, 41, 42, 46}];
  achk["A7: phases -11pi/3 (C), -23pi/6 (A1 corners), -4pi (A2 corners)", Values[ph] == {-11 Pi/3, -11 Pi/3, -23 Pi/6, -23 Pi/6, -4 Pi, -23 Pi/6, -4 Pi}];
  achk["A7: omega_3 = (2,4,6,4,2,3) in root coordinates, and kappa_b/E_3 = e^{<kv_b - omega_3, X>} = 1/scaleQ_b (scaleQ = prod Q^(kv - omega_3))",
   fw[[3]] == {2, 4, 6, 4, 2, 3} && AllTrue[Keys[kvA], Module[{m = kvA[#] - fw[[3]]}, AllTrue[m, # >= 0 &] && scaleQ[#] === Times @@ (QA^m)] &]];
  (* Q_k = e^{-x_k} = e^{i pi marks_k/12} e^{-dd_k t}; r = e^{-x_3/2} = e^{i pi/8} e^{-t/2} *)
  achk["A7: along d, Q_k = e^{i pi marks_k/12} e^{-dd_k t} and r = e^{i pi/8} e^{-t/2}", marks == {1, 2, 3, 2, 1, 2} && Exp[-(-2 Pi I 3/24)/2] == Exp[I Pi/8]]];

aSummaryExit[];
