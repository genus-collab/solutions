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
(* exact-coef.wls [I1 I2] -- reviewer coef, step B: residues of the EXACT coefficients of D(Lambda; t) = Disc(Y(X(t)) - Lambda e_3)
   modulo the primes plist[[I1 .. I2]] (resumable: one file data/res-<p>.m per prime).
   a_m(t) = (-1)^m sum_{n in S} c_n binom(n_3, m) Y_3^(n_3 - m) prod_{i != 3} Y_i^n_i,   Y_i(X(t)) = sum_{c in W omega_i} zeta72^e_c q^f_c,
   q = e^{t/3}, e_c = -3 c.marks mod 72, f_c = 3 c.dd (c in root coordinates; x(t) = 2 pi i (-marks/24) + t dd as in e6-def.wl).
   a_m(t) = sum_M B_{m,M} e^{M t}, B_{m,M} in Z[zeta72].
   METHOD (exact): modulo primes p = 1 mod 1728 (p < 2^26), under the 24 embeddings zeta72 -> g^k (g of order 72, k a unit mod 72),
   the values a_m(q = h^j), j = 0..1727 (h of order 1728 >= 2*852+1: no aliasing, since every monomial of S has |q-exponent| <= 3 <2 rho, d> = 852)
   and the exact inverse transform give sigma_k(B_{m,M}) mod p; a 24x24 Vandermonde solve gives the coordinates in the power basis
   of Z[zeta72].  The number of primes is fixed by a RIGOROUS coordinate bound (every root of unity has coordinates in {-1,0,1} for
   Phi_72 = x^24 - x^12 + 1, so |coordinate| <= B_m = sum_n |c_n| binom(n_3, m) 720^(n_3-m) prod_{i != 3} |W omega_i|^n_i). *)
t0 = AbsoluteTime[];
$dir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy data/route2/vtrack/final/trule/tracker-v3/coefcert (its data/ holds the shipped inputs); writes go to the same path under scripts/out/e6-iritani *)
args = Rest[$ScriptCommandLine];
Global`pkgGet[$dir <> "e6lie.wl"];
With[{nmatF = Global`pkgW[$dir <> "data/nmat.mx"]}, If[! FileExistsQ[nmatF], Print["FAIL  prerequisite missing: ", nmatF, " -- data/nmat.mx is written by exact-nmat.wls (run-list entry e6i-cc-nmat) and is not shipped: run that step first"]; Exit[3]]; Global`pkgGet[nmatF]];   (* package: the intermediate nmat.mx is read from the output folder *)
disc = Global`pkgGet[$dir <> "data/e6-disc-exact.m"]; Sd = disc["S"]; cd = disc["c"];
tm[] := ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s";
dd = {1, 1, 1, 2, 3, 4};
Ks = {284, 246, 208, 169, 129, 88, 46, 0};
orbR3 = Table[orbs[[i]] . C3inv, {i, 6}];                 (* 3 x root coordinates of the orbit weights (integers) *)
ec = Table[Mod[-(orbR3[[i]] . marks), 72], {i, 6}];
fc = Table[orbR3[[i]] . dd, {i, 6}];
units = Select[Range[71], CoprimeQ[#, 72] &];
orbSz = Length /@ orbs;
Bm = Table[Total[MapThread[If[#2[[3]] >= m, Abs[#1] Binomial[#2[[3]], m] 720^(#2[[3]] - m) Times @@ (Delete[orbSz, 3]^Delete[#2, 3]), 0] &, {cd, Sd}]], {m, 0, 7}];
plist = {}; Module[{k = Floor[(2^26 - 2)/1728]}, While[Times @@ plist <= 2 Max[Bm] + 1 || Length[plist] < 2, If[PrimeQ[1728 k + 1], AppendTo[plist, 1728 k + 1]]; k--]];
{i1, i2} = If[Length[args] >= 2, ToExpression /@ args[[1 ;; 2]], {1, Length[plist]}];
Print["coordinate bounds log2 B_m ", N[Log2[Bm], 5], "; primes ", plist, "; this run: ", i1, " .. ", i2];
grp = GroupBy[Transpose[{Sd, cd}], Delete[#[[1]], 3] &];
Do[Module[{pr = plist[[ip]], f = $dir <> "data/res-" <> ToString[plist[[ip]]] <> ".m", r, h, g, G, H, Yv, Ypow, R, am, A, Winv, coef, zeroBad = 0,
    V, Vinv, out, t1 = AbsoluteTime[], lap},
   lap[s_] := Print["   ", s, ": ", Round[AbsoluteTime[] - t1, 0.1], " s"];
   If[FileExistsQ[Global`pkgW[f]], Print["prime ", pr, ": already done"]; Continue[]];   (* package: a residue file counts as done only when it is in scripts/out/e6-iritani *)
   r = PrimitiveRoot[pr]; h = PowerMod[r, (pr - 1)/1728, pr]; g = PowerMod[h, 24, pr];
   If[! (PowerMod[h, 1728, pr] == 1 && PowerMod[h, 864, pr] != 1 && PowerMod[h, 576, pr] != 1), Print["h has wrong order"]; Exit[1]];
   G = PowerMod[g, Range[0, 71], pr]; H = PowerMod[h, Range[0, 1727], pr];
   Yv = Table[Mod[Sum[Outer[Times, G[[Mod[units ec[[i, c]], 72] + 1]], H[[Mod[Range[0, 1727] fc[[i, c]], 1728] + 1]]], {c, orbSz[[i]]}], pr], {i, 6}];
   lap["Y_i"];
   Ypow = Table[NestList[Mod[# Yv[[i]], pr] &, ConstantArray[1, {24, 1728}], 12], {i, 6}];
   R = Table[ConstantArray[0, {24, 1728}], {8}];
   KeyValueMap[Function[{np, lst}, Module[{P = ConstantArray[1, {24, 1728}], nf = Insert[np, 0, 3]},
       Do[If[nf[[i]] > 0, P = Mod[P Ypow[[i, nf[[i]] + 1]], pr]], {i, {1, 2, 4, 5, 6}}];
       Do[R[[e[[1, 3]] + 1]] = Mod[R[[e[[1, 3]] + 1]] + Mod[e[[2]], pr] P, pr], {e, lst}]]], grp];
   lap["sum over S"];
   am = Table[Mod[(-1)^m Sum[Binomial[n3, m] R[[n3 + 1]] Ypow[[3, n3 - m + 1]], {n3, m, 7}], pr], {m, 0, 7}];
   A = Flatten[am, 1];                                       (* rows (m, k) *)
   Winv = Partition[H[[Flatten[Mod[-Outer[Times, Range[0, 1727], Range[0, 1727]], 1728]] + 1]], 1728];
   If[Dimensions[A] =!= {192, 1728} || Dimensions[Winv] =!= {1728, 1728}, Print["dimension error"]; Exit[1]];
   coef = Mod[Mod[A . Winv, pr] PowerMod[1728, -1, pr], pr];
   coef = ArrayReshape[coef, {8, 24, 1728}];
   If[Dimensions[coef] =!= {8, 24, 1728} || ! MatrixQ[Flatten[coef, 1], IntegerQ], Print["transform error"]; Exit[1]];
   lap["inverse transform"];
   (* exact zero checks: exponents not divisible by 3, and |M| > K_m *)
   Do[Module[{fs = Select[Range[0, 1727], Mod[#, 3] != 0 || Abs[If[# > 863, # - 1728, #]/3] > Ks[[m + 1]] &]},
      If[! TrueQ[Max[Abs[Flatten[coef[[m + 1, All, fs + 1]]]]] == 0], zeroBad++]], {m, 0, 7}];
   V = Table[G[[Mod[k j, 72] + 1]], {k, units}, {j, 0, 23}];
   Vinv = Inverse[V, Modulus -> pr];
   If[Mod[Vinv . V, pr] =!= IdentityMatrix[24], Print["Vandermonde inverse error"]; Exit[1]];
   out = Table[Mod[Vinv . coef[[m + 1, All, Mod[3 M, 1728] + 1]], pr], {m, 0, 7}, {M, -Ks[[m + 1]], Ks[[m + 1]]}];
   Global`pkgPut[<|"p" -> pr, "zeroBad" -> zeroBad, "nonzeroEntries" -> Count[Flatten[coef], _?(# != 0 &)], "res" -> out|>, f];
   Print["prime ", pr, ": zero-check violations ", zeroBad, ", nonzero transform entries ", Count[Flatten[coef], _?(# != 0 &)], "  (", Round[AbsoluteTime[] - t1, 0.1], " s, total ", tm[], ")"]],
  {ip, i1, i2}];
