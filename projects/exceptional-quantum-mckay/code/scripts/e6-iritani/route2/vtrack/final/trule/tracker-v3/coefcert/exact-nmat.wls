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
(* exact-nmat.wls -- reviewer coef, step A1 of the EXACT recomputation of D(Lambda; t) = Disc(Y(X(t)) - Lambda e_3).
   Representation ring of E6 in the ORBIT-SUM basis m_kappa (kappa dominant):
   (1) P' = dominant kappa with 2 rho - kappa >= 0 in root coordinates (real cone); S = those in the root lattice
       (then 2 rho - kappa in Q_+).  Every Y^n, n in P', has its dominant support in {kappa <= n.omega} (subset of P').
   (2) multiplication by Y_i = m_{omega_i}: for a W-invariant F, [e^kappa](Y_i F) = sum_{c in W omega_i} F_{dom(kappa - c)}.
       N_i[nu, kappa] = #{c in W omega_i : dom(kappa - c) = nu}  (nu, kappa in P'), so vec(Y_i F) = vec(F) . N_i.
   (3) Delta = prod_beta (1 - e^beta) = A_rho^2 (A_rho = sum_w eps(w) e^{w rho}; 36 positive roots) =
       sum_u eps(u) |Stab(rho + u rho)| m_{dom(rho + u rho)}:  delta_kappa = sum_{u : dom(rho + u rho) = kappa} eps(u) |W_J(kappa)|,
       eps(u) = (-1)^#{beta > 0 : <u rho, beta^vee> < 0},  W_J = parabolic subgroup of the zero labels of kappa.
   Output data/nmat.mx. *)
t0 = AbsoluteTime[];
$dir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy data/route2/vtrack/final/trule/tracker-v3/coefcert (its data/ holds the shipped inputs); writes go to the same path under scripts/out/e6-iritani *)
Global`pkgGet[$dir <> "e6lie.wl"];
npass = 0; nfail = 0;
chk[name_, ok_, info_ : ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s";
(* ---------- root system and orbits, independently of the file ---------- *)
rootsDL = Union @@ Table[orbitDL[Cm[[j]]], {j, 6}];
posR = Select[toRoot /@ rootsDL, AllTrue[#, # >= 0 &] &];
chk["72 roots, 36 positive, equal to posRoots of the group-data file", Length[rootsDL] == 72 && Sort[posR] === Sort[posRootsFile]];
chk["highest root = marks", Last[SortBy[posR, Total]] === marks];
orbs = Table[orbitDL[UnitVector[6, i]], {i, 6}];
chk["orbit sizes (27, 216, 720, 216, 27, 72)", Length /@ orbs === {27, 216, 720, 216, 27, 72}];
rho2R = Total[posR];
chk["2 rho has Dynkin labels (2,..,2)", Cm . rho2R === ConstantArray[2, 6]];
(* ---------- P' and S ---------- *)
nmax = Table[Floor[Min[rho2R/Cinv[[i]]]], {i, 6}];
box = Tuples[Range[0, #] & /@ nmax];
lhs = box . C3inv;                                     (* 3 x root coordinates, integers *)
slack = ConstantArray[3 rho2R, Length[box]] - lhs;
inP = UnitStep[Min /@ slack];
Pp = Pick[box, inP, 1];
slackP = Pick[slack, inP, 1];
inS = Boole[Mod[#, 3] === {0, 0, 0, 0, 0, 0} & /@ slackP];
Sset = Pick[Pp, inS, 1];
Print["|P'| = ", Length[Pp], ", |S| = ", Length[Sset], ", nmax ", nmax, "  (", tm[], ")"];
chk["|S| = 4679 (as the builder's kbound/disc-e6)", Length[Sset] == 4679];
base = 13; chk["labels of P' below the key base", Max[Pp] < base];
keyOf[l_] := l . (base^Range[0, 5]);
keyIdx = ConstantArray[0, base^6];
keyIdx[[keyOf[Pp] + 1]] = Range[Length[Pp]];
idxOfRows[W_] := Module[{ok = UnitStep[(base - 1) - Max /@ W] UnitStep[Min /@ W], k},
   k = (W . (base^Range[0, 5])) ok;                       (* rows outside the key box get key 0 and are masked below *)
   keyIdx[[k + 1]] ok];
chk["index map inverts P'", idxOfRows[Pp] === Range[Length[Pp]]];
sPos = Flatten[Position[inS, 1]];                          (* positions of S inside P' *)
(* ---------- N_i ---------- *)
Nmat = Table[Module[{o = orbs[[i]], nu, kap, pairs, tal, t1 = AbsoluteTime[], blocks},
    blocks = Partition[Range[Length[Pp]], UpTo[Ceiling[400000/Length[o]]]];
    nu = Flatten[Table[idxOfRows[domV[Flatten[Outer[Subtract, Pp[[blk]], o, 1], 1]]], {blk, blocks}]];
    kap = Flatten[Table[ConstantArray[k, Length[o]], {k, Length[Pp]}]];
    pairs = Pick[nu 2^20 + kap, UnitStep[nu - 1], 1];
    tal = Tally[pairs];
    Print["N_", i, ": ", Length[nu], " dominant representatives, nnz ", Length[tal], " (", Round[AbsoluteTime[] - t1, 0.1], " s)"];
    SparseArray[Transpose[{Quotient[tal[[All, 1]], 2^20], Mod[tal[[All, 1]], 2^20]}] -> tal[[All, 2]], {Length[Pp], Length[Pp]}]], {i, 6}];
(* column sums: every c in W omega_i gives a dominant weight; those outside P' are dropped, so column sums are <= |W omega_i| *)
chk["N_i column sums <= |W omega_i|", AllTrue[Range[6], Max[Total[Nmat[[#]]]] <= Length[orbs[[#]]] &]];
(* ---------- delta ---------- *)
Worb = orbitDL[ConstantArray[1, 6]];
chk["|W rho| = 51840", Length[Worb] == 51840];
epsU = (-1)^(Total /@ UnitStep[-(Worb . Transpose[posR]) - 1]);
chk["eps: 25920 even, 25920 odd", Count[epsU, 1] == 25920 && Count[epsU, -1] == 25920];
parOrd = Association[Table[Module[{J = Pick[Range[6], IntegerDigits[z, 2, 6], 1]},
     z -> If[J === {}, 1, Length[orbitDL[ConstantArray[1, 6], J]]]], {z, 0, 63}]];
chk["|W_J| for J = all nodes is 51840, for J = {} is 1", parOrd[63] == 51840 && parOrd[0] == 1];
stabOrd[l_] := parOrd[FromDigits[Boole[# == 0] & /@ l, 2]];
domRU = domV[ConstantArray[ConstantArray[1, 6], 51840] + Worb];
idxRU = idxOfRows[domRU];
chk["every dom(rho + u rho) lies in S", AllTrue[idxRU, # > 0 &] && SubsetQ[sPos, Union[idxRU]]];
deltaP = ConstantArray[0, Length[Pp]];
Do[deltaP[[idxRU[[k]]]] += epsU[[k]] stabOrd[domRU[[k]]], {k, 51840}];
orbSizeP = 51840/(stabOrd /@ Pp);
chk["delta_{2 rho} = 1", deltaP[[idxOfRows[{ConstantArray[2, 6]}][[1]]]] == 1];
chk["sum_kappa delta_kappa |W kappa| = Delta(0) = 0", Total[deltaP orbSizeP] == 0];
chk["delta is sigma-symmetric (sigma = (1 5)(2 4))", deltaP === deltaP[[idxOfRows[Pp[[All, {5, 4, 3, 2, 1, 6}]]]]]];
Print["delta: ", Count[deltaP, _?(# != 0 &)], " nonzero entries, max |delta| ", Max[Abs[deltaP]], "  (", tm[], ")"];
(* control for the N-matrix: Y_1 Y_5 must be m_{omega1+omega5} + 6 m_{omega6} + 27 m_0 *)
Module[{e0 = UnitVector[Length[Pp], idxOfRows[{ConstantArray[0, 6]}][[1]]], v, nz},
  v = (e0 . Nmat[[1]]) . Nmat[[5]];
  nz = Select[Transpose[{Pp, Normal[v]}], #[[2]] != 0 &];
  Print["Y_1 Y_5 in orbit sums: ", nz];
  chk["Y_1 Y_5 = m_{w1+w5} + a m_{w6} + b m_0 with a |W w6| + b + |W(w1+w5)| = 27^2", Total[#[[2]] 51840/stabOrd[#[[1]]] & /@ nz] == 27^2]];
System`DumpSave[Global`pkgPrep[$dir <> "data/nmat.mx"], {Pp, Sset, sPos, orbs, posR, rho2R, Nmat, deltaP, orbSizeP, keyIdx, base, parOrd}];   (* package: written to scripts/out/e6-iritani/route2/vtrack/final/trule/tracker-v3/coefcert/data/nmat.mx through the header's pkgPrep (Global`pkgDumpSave has no HoldRest, so it would evaluate the symbol list before DumpSave sees it) *)
Print["written data/nmat.mx; checks passed ", npass, ", failed ", nfail, "  (", tm[], ")"];
