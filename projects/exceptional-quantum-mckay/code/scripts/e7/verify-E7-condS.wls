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
(* verify-E7-condS.wls : condition (S) for 2O, the binary octahedral group -- the E7 analogue of lem:D4S and lem:E6S.

   At tau = 0 the product eq:Ctau is the class algebra of G, with C^0_{gh} = |G| eta_{gh} and C^m_{gh}(0) the
   class-sum structure constants.  Condition (S) asks that the degree-zero eikonal system

        u_g u_k  =  C^0_{gk} + Sum_m C^m_{gk}(0) u_m ,     g, k, m over the SEVEN twisted sectors,

   twenty-eight equations in seven unknowns, have exactly the eight solutions w^{(alpha)}, the central characters,
   and that these be distinct -- which is what semisimplicity at the orbifold point means and what thm:equiv requires.

   The system is SOLVED here, not merely checked at the expected solutions: the class-sum structure constants are
   computed from the character table (they come out integral, which is checked), and Solve returns the full solution
   set, which is then compared with the eight central characters.  All classes of 2O are self-inverse, so the pairing
   is diagonal and no conjugation subtleties arise, unlike 2T.

   Controls, each of which must be detected: a perturbed structure constant; a central character with two entries
   transposed; and the vector of ages in place of a character.

   Reads only e7-group-data.m (verify-E7-group.wls).  PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; check[nm_, ok_] := If[TrueQ[ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
data = Get[dir <> "e7/e7-group-data.m"];
{chiW, clSize, nG, invCl, clN, irrN, dims} =
  {"chi", "clSize", "nG", "invClass", "classNames", "irrNames", "dims"} /. data;
chi = RootReduce[chiW /. w -> Exp[I Pi/24]];
Print["group of order ", nG, ", classes ", clN, ", irreducibles ", irrN, "   [", tm[], " s]"];
check["all eight classes of 2O are self-inverse, so the pairing is diagonal", invCl === Range[8]];
check["the character table is orthogonal",
  Simplify[Table[Sum[clSize[[g]] chi[[al, g]] Conjugate[chi[[be, g]]], {g, 8}]/nG, {al, 8}, {be, 8}]] ===
   IdentityMatrix[8]];

(* class-sum structure constants, and the central characters *)
aa[g_, h_, m_] := RootReduce[clSize[[g]] clSize[[h]]/nG *
    Sum[chi[[al, g]] chi[[al, h]] Conjugate[chi[[al, m]]]/chi[[al, 1]], {al, 8}]];
A = Table[aa[g, h, m], {g, 8}, {h, 8}, {m, 8}];
check["the class-sum structure constants are integers", And @@ (IntegerQ /@ Flatten[A])];
check["the unit component is |G| eta: a^1_{gh} = |C_g| delta_{gh} on self-inverse classes",
  And @@ Flatten[Table[A[[g, h, 1]] == If[g == h, clSize[[g]], 0], {g, 8}, {h, 8}]]];
wch = Table[RootReduce[clSize[[g]] chi[[al, g]]/chi[[al, 1]]], {al, 8}, {g, 8}];
Print["central characters on the twisted sectors:"];
Do[Print["   ", irrN[[al]], ": ", Simplify[wch[[al, 2 ;; 8]]]], {al, 8}];
check["the eight central characters are pairwise distinct", Length[Union[wch[[All, 2 ;; 8]]]] == 8];
check["[1 | w] is invertible, i.e. the algebra at tau = 0 is semisimple",
  Simplify[Det[Table[Prepend[wch[[al, 2 ;; 8]], 1], {al, 8}]]] =!= 0];

(* the degree-zero eikonal system, SOLVED *)
u = Table[Unique["u"], {7}];              (* u[[j]] is the sector j+1 *)
eqs = Flatten[Table[u[[g - 1]] u[[h - 1]] == A[[g, h, 1]] + Sum[A[[g, h, m]] u[[m - 1]], {m, 2, 8}],
    {g, 2, 8}, {h, g, 8}]];
Print["the system has ", Length[eqs], " equations in ", Length[u], " unknowns   [", tm[], " s]"];
sol = Solve[eqs, u];
solVecs = Union[RootReduce[u /. sol]];
Print["Solve returned ", Length[sol], " solutions, ", Length[solVecs], " distinct   [", tm[], " s]"];
check["the degree-zero eikonal system has exactly EIGHT solutions", Length[solVecs] == 8];
check["they are exactly the eight central characters, so condition (S) holds for 2O",
  Sort[solVecs] === Sort[RootReduce[wch[[All, 2 ;; 8]]]]];

(* controls *)
Module[{Ap, eqsP, solP},
  Ap = A; Ap[[3, 3, 4]] = Ap[[3, 3, 4]] + 1;
  eqsP = Flatten[Table[u[[g - 1]] u[[h - 1]] == Ap[[g, h, 1]] + Sum[Ap[[g, h, m]] u[[m - 1]], {m, 2, 8}],
     {g, 2, 8}, {h, g, 8}]];
  solP = Union[RootReduce[u /. Solve[eqsP, u]]];
  Print["control: with a^4_{[4][4]} perturbed by 1 the system has ", Length[solP], " solutions"];
  check["control: a perturbed structure constant destroys the solution set",
   Sort[solP] =!= Sort[RootReduce[wch[[All, 2 ;; 8]]]]]];
Module[{bad},
  bad = Permute[wch[[8, 2 ;; 8]], Cycles[{{1, 2}}]];
  check["control: a central character with two entries transposed is not a solution",
   ! And @@ (TrueQ[Simplify[#]] & /@ (eqs /. Thread[u -> bad]))]];
Module[{ages},
  ages = Table[1/2, {7}];
  check["control: the constant vector 1/2 is not a solution",
   ! And @@ (TrueQ[Simplify[#]] & /@ (eqs /. Thread[u -> ages]))]];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
