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
Global`pkgDepth = 6;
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
(* exact-cert.wls -- reviewer coef, steps C-D: Chinese remaindering of the residues of exact-coef.wls, the exact structural checks,
   the exact file data/e6-coef-exact.m, and the RIGOROUS containment test of every ball of the tracker's data/e6-coef.m. *)
t0 = AbsoluteTime[];
$dir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy data/route2/vtrack/final/trule/tracker-v3/coefcert (its data/ holds the shipped inputs); writes go to the same path under scripts/out/e6-iritani *)
Global`pkgGet[$dir <> "e6lie.wl"];
With[{nmatF = Global`pkgW[$dir <> "data/nmat.mx"]}, If[! FileExistsQ[nmatF], Print["FAIL  prerequisite missing: ", nmatF, " -- data/nmat.mx is written by exact-nmat.wls (run-list entry e6i-cc-nmat) and is not shipped: run that step first"]; Exit[3]]; Global`pkgGet[nmatF]];   (* package: the intermediate nmat.mx is read from the output folder *)
disc = Global`pkgGet[$dir <> "data/e6-disc-exact.m"]; Sd = disc["S"]; cd = disc["c"];
npass = 0; nfail = 0;
chk[name_, ok_, info_ : ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s";
dd = {1, 1, 1, 2, 3, 4};
Ks = {284, 246, 208, 169, 129, 88, 46, 0};
orbR3 = Table[orbs[[i]] . C3inv, {i, 6}]; posR3 = 3 posR; orbSz = Length /@ orbs;
(* ---------- (0) sanity of the exact Disc at random torus points (independent of the orbit-sum machinery; probabilistic) ---------- *)
SeedRandom[93017];
Module[{bad = 0, ctl = 0},
  Do[Module[{p = RandomPrime[{2^40, 2^41}], z, Yv, del, dv, mono},
     z = RandomInteger[{2, p - 2}, 6];
     mono[e_] := Mod[Times @@ MapThread[PowerMod[#1, #2, p] &, {z, e}], p];
     Yv = Table[Mod[Total[mono /@ orbR3[[i]]], p], {i, 6}];
     del = Mod[Times @@ (Mod[1 - mono[#], p] & /@ Join[posR3, -posR3]), p];
     dv = Mod[Total[MapThread[Mod[#1 Times @@ MapThread[PowerMod[#1, #2, p] &, {Yv, #2}], p] &, {cd, Sd}]], p];
     If[dv != del, bad++];
     If[Mod[dv + Times @@ MapThread[PowerMod[#1, #2, p] &, {Yv, Sd[[17]]}], p] == del, ctl++]], {6}];
  chk["exact Disc(Y(X)) = Delta(X) at 6 random points modulo random 40-bit primes (probabilistic sanity check)", bad == 0, ToString[bad] <> " mismatches"];
  chk["CONTROL: Disc with one coefficient changed by 1 differs from Delta at every one of these points", ctl == 0]];
Kchk = Table[Max[(# . C3inv . dd) & /@ Select[Sd, #[[3]] >= m &]]/3 - m (UnitVector[6, 3] . C3inv . dd)/3, {m, 0, 7}];
chk["K_m from S (max <n.omega, d> - m <omega_3, d> over n in S, n_3 >= m) equals the tracker's list", Kchk === Ks, ToString[Kchk]];
Bm = Table[Total[MapThread[If[#2[[3]] >= m, Abs[#1] Binomial[#2[[3]], m] 720^(#2[[3]] - m) Times @@ (Delete[orbSz, 3]^Delete[#2, 3]), 0] &, {cd, Sd}]], {m, 0, 7}];
(* ---------- (1) CRT ---------- *)
resFiles = FileNames["res-*.m", $dir <> "data"];
resD = Get /@ resFiles; plist = resD[[All, "p"]];
Print["residue files: ", plist];
chk["residue primes: distinct primes = 1 mod 1728, below 2^26, product > 2 max_m B_m + 1", DuplicateFreeQ[plist] && AllTrue[plist, PrimeQ[#] && Mod[#, 1728] == 1 && # < 2^26 &] && Times @@ plist > 2 Max[Bm] + 1,
  "log2 product " <> ToString[N[Log2[Times @@ plist], 5]] <> ", log2 (2 max B_m + 1) " <> ToString[N[Log2[2 Max[Bm] + 1], 5]]];
chk["every prime: all q-exponents not divisible by 3 and all |M| > K_m have coefficient 0 (exact sharp exponent bound)", AllTrue[resD[[All, "zeroBad"]], # == 0 &],
  "nonzero transform entries per prime " <> ToString[resD[[All, "nonzeroEntries"]]]];
PPc = Times @@ plist;
ekc = Table[Module[{Q = PPc/plist[[k]]}, Q PowerMod[Q, -1, plist[[k]]]], {k, Length[plist]}];
b72 = Table[Module[{x = Mod[Sum[resD[[k, "res", m + 1, M + Ks[[m + 1]] + 1]] ekc[[k]], {k, Length[plist]}], PPc]}, If[# > PPc/2, # - PPc, #] & /@ x],
   {m, 0, 7}, {M, -Ks[[m + 1]], Ks[[m + 1]]}];
chk["all B_{m,M} lie in Z[zeta24] (coordinates of zeta72^j, j not divisible by 3, vanish)", AllTrue[Flatten[Table[b72[[m + 1, All, Complement[Range[24], Range[1, 24, 3]]]], {m, 0, 7}]], # == 0 &]];
b24 = Table[b72[[m + 1, All, Range[1, 24, 3]]], {m, 0, 7}];       (* coordinates in the basis zeta24^0 .. zeta24^7 *)
Print["max |coordinate| ", Max[Abs[Flatten[b24]]], " (2^", N[Log2[Max[Abs[Flatten[b24]]]], 4], "), far below the bounds 2^", N[Log2[Bm], 4], "  (", tm[], ")"];
Print["zero coefficients B_{m,M}: ", Flatten[Table[If[b24[[m + 1, M + Ks[[m + 1]] + 1]] === ConstantArray[0, 8], {{m, M}}, {}], {m, 0, 7}, {M, -Ks[[m + 1]], Ks[[m + 1]]}], 2]];
(* ---------- (2) exact structure ---------- *)
z24 = Exp[I Pi/12];
powCoord[e0_] := Module[{e = Mod[e0, 24]}, Which[e < 8, UnitVector[8, e + 1], e < 12, UnitVector[8, e - 3] - UnitVector[8, e - 7],
    e < 20, -UnitVector[8, e - 11], True, -(UnitVector[8, e - 15] - UnitVector[8, e - 19])]];
galois[v_, s_] := Sum[v[[i + 1]] powCoord[s i], {i, 0, 7}];      (* image under zeta24 -> zeta24^s *)
conjCoord[v_] := galois[v, -1];
chk["powCoord: coordinates of zeta24^e for e = 0..23 (exact)", AllTrue[Range[0, 23], FullSimplify[powCoord[#] . (z24^Range[0, 7]) - z24^#] == 0 &]];
chk["conjCoord is complex conjugation on the basis (exact)", AllTrue[Range[0, 7], FullSimplify[conjCoord[UnitVector[8, # + 1]] . (z24^Range[0, 7]) - z24^(-#)] == 0 &]];
chk["B_{m,-M} = conj(B_{m,M}) for all m, M (exact)", AllTrue[Range[0, 7], Function[m, AllTrue[Range[0, Ks[[m + 1]]], b24[[m + 1, -# + Ks[[m + 1]] + 1]] === conjCoord[b24[[m + 1, # + Ks[[m + 1]] + 1]]] &]]]];
chk["a_7 = 2916 exactly (constant)", b24[[8]] === {{2916, 0, 0, 0, 0, 0, 0, 0}}];
chk["B_{m, -K_m} != 0 for every m (the bounds K_m are attained)", AllTrue[Range[0, 7], b24[[# + 1, 1]] =!= ConstantArray[0, 8] &]];
at0 = Table[Total[b24[[m + 1]]], {m, 0, 7}];
target0 = UnitVector[8, 1] # & /@ CoefficientList[2916 (\[FormalL] - 2)^4 (\[FormalL] + 2)^3, \[FormalL]];
chk["D(Lambda; 0) = 2916 (Lambda - 2)^4 (Lambda + 2)^3 exactly", at0 === target0];
chk["CONTROL: D(Lambda; 0) differs from 2916 (Lambda - 2)^3 (Lambda + 2)^4", at0 =!= (UnitVector[8, 1] # & /@ CoefficientList[2916 (\[FormalL] - 2)^3 (\[FormalL] + 2)^4, \[FormalL]])];
(* a_0 directly: prod over the 72 roots of (1 - zeta24^e w^h), e = -beta.marks mod 24, h = beta.dd (h != 0), as an array of
   Z[zeta24]-coordinate vectors indexed by the w-exponent -284..284 (every partial product stays in this range) *)
Module[{A = ConstantArray[0, {569, 8}], cl, bad, Mz, hs},
  Mz[e_] := Transpose[Table[powCoord[e + i], {i, 0, 7}]];          (* matrix of multiplication by zeta24^e on coordinates *)
  chk["multiplication matrices: zeta24^3 * zeta24^7 = zeta24^10 (coordinates)", Mz[3] . UnitVector[8, 8] === powCoord[10]];
  A[[285]] = UnitVector[8, 1];
  hs = {};
  Do[Module[{e = Mod[-(b . marks), 24], h = b . dd, T, S2 = ConstantArray[0, {569, 8}]},
     AppendTo[hs, h];
     T = A . Transpose[Mz[e]];
     If[h > 0, S2[[h + 1 ;; 569]] = T[[1 ;; 569 - h]], S2[[1 ;; 569 + h]] = T[[1 - h ;; 569]]];
     If[h > 0 && Max[Abs[T[[569 - h + 1 ;; 569]]]] != 0 || h < 0 && Max[Abs[T[[1 ;; -h]]]] != 0, Print["range overflow"]; Exit[1]];
     A = A - S2], {b, Join[posR, -posR]}];
  chk["no root has h = <beta, d> = 0 (d regular)", FreeQ[hs, 0]];
  cl = A;
  bad = Count[Transpose[{cl, b24[[1]]}], {x_, y_} /; x =!= y];
  chk["a_0 = prod over the 72 roots of (1 - e^beta) at X(t), expanded directly in Z[zeta24][w]: all 569 coefficients equal (exact)", bad == 0, ToString[bad] <> " differ"]];
Global`pkgPut[<|"K" -> Ks, "basis" -> "zeta24^0 .. zeta24^7, zeta24 = e^{i pi/12}", "B" -> b24,
   "note" -> "E6, X(t) = xi + t d (e6-def.wl conventions): D(Lambda; t) = Disc(Y(X(t)) - Lambda e_3) = sum_m a_m(t) Lambda^m, a_m(t) = sum_{M=-K_m}^{K_m} (B[[m+1, M+K_m+1]] . zeta24^Range[0,7]) e^{M t}; EXACT integers (reviewer coef: exact-disc.wls, exact-coef.wls, exact-cert.wls)"|>,
  $dir <> "data/e6-coef-exact.m"];
Print["written data/e6-coef-exact.m  (", tm[], ")"];
(* ---------- (3) the tracker's balls against the exact values: rigorous containment ---------- *)
isqrt[n_Integer] := Module[{x = Floor[Sqrt[N[n, Ceiling[BitLength[n] 0.31] + 30]]]}, While[x^2 > n, x--]; While[(x + 1)^2 <= n, x++]; x];
kb = 2500;
sq[n_] := Module[{s = isqrt[n 4^kb]}, {s/2^kb, (s + 1)/2^kb}];
{s2, s3, s6} = sq /@ {2, 3, 6};
chk["square-root enclosures (exact rational squares)", s2[[1]]^2 <= 2 <= s2[[2]]^2 && s3[[1]]^2 <= 3 <= s3[[2]]^2 && s6[[1]]^2 <= 6 <= s6[[2]]^2];
iv[a_] := {a, a}; ivScale[q_, a_] := If[q >= 0, q a, q Reverse[a]];
m62 = {s6[[1]] - s2[[2]], s6[[2]] - s2[[1]]}/4; p62 = (s6 + s2)/4;
cosIv = {iv[1], p62, s3/2, s2/2, iv[1/2], m62, iv[0], -Reverse[m62]};
sinIv = {iv[0], m62, iv[1/2], s2/2, s3/2, p62, iv[1], p62};
chk["cos/sin enclosures contain cos(pi i/12), sin(pi i/12) (numerical sanity, 50 digits)",
  AllTrue[Range[0, 7], cosIv[[# + 1, 1]] - 10^-40 <= N[Cos[Pi #/12], 50] <= cosIv[[# + 1, 2]] + 10^-40 && sinIv[[# + 1, 1]] - 10^-40 <= N[Sin[Pi #/12], 50] <= sinIv[[# + 1, 2]] + 10^-40 &]];
reIm[v_] := {Total[MapThread[ivScale, {v, cosIv}]], Total[MapThread[ivScale, {v, sinIv}]]};
contains[v_, {cen_, rad_}] := Module[{ri = reIm[v], dr, di},
   dr = Max[Abs[ri[[1]] - Re[cen]]]; di = Max[Abs[ri[[2]] - Im[cen]]]; dr^2 + di^2 <= rad^2];
excludes[v_, {cen_, rad_}] := Module[{ri = reIm[v], dr, di},
   dr = If[ri[[1, 1]] <= Re[cen] <= ri[[1, 2]], 0, Min[Abs[ri[[1]] - Re[cen]]]];
   di = If[ri[[2, 1]] <= Im[cen] <= ri[[2, 2]], 0, Min[Abs[ri[[2]] - Im[cen]]]]; dr^2 + di^2 > rad^2];
coefFile = Global`pkgGet[Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/data/e6-coef.m"]; Bball = coefFile["B"];   (* package: the tracker's ball file, shipped in tracker-v3/data (sha256 894ab358..., the file the original run read) *)
chk["ball file: K = the exact K_m, lengths K_m + 1, exact rational centres and radii", coefFile["K"] === Ks && Length /@ Bball === Ks + 1 &&
   AllTrue[Flatten[Bball, 1], MatchQ[#, {c_, r_} /; (Head[r] === Integer || Head[r] === Rational) && r >= 0 && FreeQ[c, _Real]] &]];
Module[{fails = {}, ratios = {}, devs = {}},
  Do[Module[{v = b24[[m + 1, M + Ks[[m + 1]] + 1]], ball = Bball[[m + 1, M + 1]], val},
     If[! contains[v, ball], AppendTo[fails, {m, M}]];
     val = N[v . (z24^Range[0, 7]), 200];
     AppendTo[devs, {N[Abs[val - ball[[1]]]], N[Abs[val]]}];
     AppendTo[ratios, If[ball[[2]] == 0, If[Abs[val - ball[[1]]] < 10^-150, 0, Infinity], N[Abs[val - ball[[1]]]/ball[[2]]]]]],
   {m, 0, 7}, {M, 0, Ks[[m + 1]]}];
  chk["every ball of e6-coef.m (1178 balls, M = 0..K_m) contains the exact B_{m,M} (rigorous rational interval test)", fails === {}, "failures " <> ToString[Take[fails, UpTo[10]]]];
  Print["max |B_exact - centre| / radius over all balls: ", ScientificForm[Max[ratios], 3], ";  median ", ScientificForm[Median[ratios], 3],
   ";  max |B_exact - centre| = ", ScientificForm[Max[devs[[All, 1]]], 3]];
  Print["per m: max radius / max |B|: ", Table[ScientificForm[N[Max[Bball[[m + 1, All, 2]]]/Max[Abs[N[b24[[m + 1]] . (z24^Range[0, 7]), 30]]]], 2], {m, 0, 7}]]];
(* controls *)
Module[{v = b24[[4, 50 + Ks[[4]] + 1]]},
  chk["CONTROL: B_{3,50} with its first coordinate changed by 1 is excluded from its ball", excludes[v + UnitVector[8, 1], Bball[[4, 51]]]]];
Module[{bad = 0, n = 0},
  Do[Module[{v = b24[[m + 1, M + Ks[[m + 1]] + 1]], w},
     w = galois[v, 5];
     If[w =!= v, n++; If[! excludes[w, Bball[[m + 1, M + 1]]], bad++]]], {m, 0, 6}, {M, 0, Ks[[m + 1]], 7}];
  chk["CONTROL: the Galois-conjugate family (zeta24 -> zeta24^5) is excluded from the balls wherever it differs", n > 0 && bad == 0, ToString[n] <> " tested, " <> ToString[bad] <> " not excluded"]];
Module[{pert = Global`pkgGet[Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/data/e6-coef-pert.m"]["B"], nEx = 0, nTot = 0},   (* package: shipped in tracker-v3/data (sha256 88272c5b..., the file the original run read) *)
  Do[If[pert[[m + 1, M + 1]] =!= Bball[[m + 1, M + 1]], nTot++; If[excludes[b24[[m + 1, M + Ks[[m + 1]] + 1]], pert[[m + 1, M + 1]]], nEx++]], {m, 0, 7}, {M, 0, Ks[[m + 1]]}];
  chk["CONTROL: every changed ball of the builder's perturbed file e6-coef-pert.m (a_1 x (1 + 1e-6)) excludes the exact value", nTot > 0 && nEx == nTot, ToString[nEx] <> " of " <> ToString[nTot]]];
Print["checks passed ", npass, ", failed ", nfail, "  (", tm[], ")"];
