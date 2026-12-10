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
(* exact-disc.wls -- reviewer coef, step A2: the E6 Weyl discriminant as an EXACT integer polynomial in the orbit sums,
      Delta = prod_beta (1 - e^beta) = sum_{n in S} c_n Y_1^n1 ... Y_6^n6.
   (1) vec(Y^n) (orbit-sum coordinates over P') for all n in P' by a depth-first walk of the tree parent(n) = n - e_i
       (i = first index with n_i > 0 in the order 1, 5, 6, 2, 4, 3), one product vec . N_i per node, modulo 4 primes < 2^31.
   (2) M[kappa, n] = [m_kappa] Y^n (kappa, n in S) is a nonnegative integer <= T_n = prod |W omega_i|^n_i (the Laurent
       polynomial Y^n has T_n terms counted with multiplicity and every orbit sum occurs with all its |W kappa| terms), so
       M is recovered EXACTLY by Chinese remaindering when the product of the primes exceeds max T_n.
   (3) M is unitriangular for the dominance order (checked: M[n.omega, n] = 1, M[kappa, n] = 0 for height(kappa) >= height(n.omega),
       kappa != n.omega); c = M^-1 delta by exact back substitution in decreasing height; the residual is checked to vanish.
   Output data/e6-disc-exact.m = <|"S" -> S, "c" -> c|> (exact integers). *)
t0 = AbsoluteTime[];
$dir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy data/route2/vtrack/final/trule/tracker-v3/coefcert (its data/ holds the shipped inputs); writes go to the same path under scripts/out/e6-iritani *)
Global`pkgGet[$dir <> "e6lie.wl"];
With[{nmatF = Global`pkgW[$dir <> "data/nmat.mx"]}, If[! FileExistsQ[nmatF], Print["FAIL  prerequisite missing: ", nmatF, " -- data/nmat.mx is written by exact-nmat.wls (run-list entry e6i-cc-nmat) and is not shipped: run that step first"]; Exit[3]]; Global`pkgGet[nmatF]];   (* package: the intermediate nmat.mx is read from the output folder *)
npass = 0; nfail = 0;
chk[name_, ok_, info_ : ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s";
nP = Length[Pp]; nS = Length[Sset];
sIdx = ConstantArray[0, nP]; sIdx[[sPos]] = Range[nS];
pIdx = Association[Thread[Pp -> Range[nP]]];
orbSz = Length /@ orbs;
Tn = Times @@ (orbSz^#) & /@ Sset;
primes = Table[NextPrime[2^31, -k], {k, 4}];
chk["primes are distinct primes < 2^31", AllTrue[primes, PrimeQ] && DuplicateFreeQ[primes] && Max[primes] < 2^31];
PP = Times @@ primes;
Print["max T_n over S = 2^", N[Log2[Max[Tn]], 5], ";  product of the primes 2^", N[Log2[PP], 5]];
chk["product of the primes exceeds max T_n (exact CRT of M)", PP > Max[Tn]];
(* ---------- depth-first walk ---------- *)
pref = {1, 5, 6, 2, 4, 3};
MresT = Table[ConstantArray[0, {nS, nS}], {4}];            (* MresT[[k, s(n), s(kappa)]] = M[kappa, n] mod p_k *)
nodes = 0; seenS = 0;
visit[n_, V_] := Module[{q0, allowed},
   nodes++;
   If[sIdx[[pIdx[n]]] > 0, seenS++; Do[MresT[[k, sIdx[[pIdx[n]]]]] = V[[k, sPos]], {k, 4}]];
   q0 = Module[{q = 1}, While[q <= 6 && n[[pref[[q]]]] == 0, q++]; Min[q, 6]];
   allowed = pref[[1 ;; q0]];
   Do[Module[{ch = n + UnitVector[6, i]},
      If[KeyExistsQ[pIdx, ch], visit[ch, Mod[V . Nmat[[i]], primes]]]], {i, allowed}]];
Block[{$RecursionLimit = 10000},
  visit[ConstantArray[0, 6], Table[UnitVector[nP, pIdx[ConstantArray[0, 6]]], {4}]]];
Print["walk: ", nodes, " nodes, ", seenS, " in S  (", tm[], ")"];
chk["the walk visits every node of P' once", nodes == nP && seenS == nS];
(* ---------- unitriangularity ---------- *)
height = Total /@ (Sset . Cinv);
chk["M[n.omega, n] = 1 modulo every prime", AllTrue[Range[4], Union[Diagonal[MresT[[#]]]] === {1} &]];
Module[{bad = 0},
  Do[Module[{hi = Flatten[Position[height, _?(# >= height[[s]] &)]]},
     hi = DeleteCases[hi, s];
     If[AnyTrue[Range[4], Max[Abs[MresT[[#, s, hi]]]] > 0 &], bad++]], {s, nS}];
  chk["M[kappa, n] = 0 for height(kappa) >= height(n.omega), kappa != n.omega", bad == 0, ToString[bad] <> " columns violate"]];
(* ---------- exact M by CRT, exact back substitution ---------- *)
ek = Table[Module[{Q = PP/primes[[k]]}, Q PowerMod[Q, -1, primes[[k]]]], {k, 4}];
colExact[s_] := Mod[Sum[MresT[[k, s]] ek[[k]], {k, 4}], PP];
deltaS = deltaP[[sPos]];
order = Ordering[height, All, Greater];
res = deltaS; cS = ConstantArray[0, nS]; boundBad = 0;
Do[Module[{x = colExact[s]},
    If[Max[x] > Tn[[s]], boundBad++];
    cS[[s]] = res[[s]];
    If[cS[[s]] != 0, res = res - cS[[s]] x]], {s, order}];
chk["CRT values of M within [0, T_n]", boundBad == 0];
chk["exact residual delta - M c vanishes", AllTrue[res, # == 0 &]];
Print["c: ", Count[cS, _?(# != 0 &)], " nonzero of ", nS, ";  max |c| = ", Max[Abs[cS]], " (2^", N[Log2[Max[Abs[cS]]], 4], ")  (", tm[], ")"];
c7 = cS[[sIdx[[pIdx[{0, 0, 7, 0, 0, 0}]]]]];
Print["coefficient of Y_3^7: ", c7, ";  coefficient of Y^(2,..,2): ", cS[[sIdx[[pIdx[ConstantArray[2, 6]]]]]]];
chk["Disc is sigma-symmetric: c_{sigma n} = c_n", cS === cS[[sIdx[[pIdx /@ Sset[[All, {5, 4, 3, 2, 1, 6}]]]]]]];
Global`pkgPut[<|"S" -> Sset, "c" -> cS, "note" -> "E6: prod over the 72 roots of (1 - e^beta) = sum_k c[[k]] prod_i Y_i^S[[k,i]], Y_i = W-orbit sum of omega_i; Cartan matrix and roots of e6-group-data.m; exact integers (reviewer coef, exact-disc.wls)"|>,
  $dir <> "data/e6-disc-exact.m"];
Print["written data/e6-disc-exact.m; checks passed ", npass, ", failed ", nfail, "  (", tm[], ")"];
