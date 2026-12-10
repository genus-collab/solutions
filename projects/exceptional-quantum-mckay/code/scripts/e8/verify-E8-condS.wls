(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* verify-E8-condS.wls : condition (S) for 2I, the binary icosahedral group -- the E8 analogue of lem:E7S.

   At tau = 0 the product eq:cres is the class algebra of G, with C^0_{gh} = |G| eta_{gh} and C^m_{gh}(0) the
   class-sum structure constants.  Condition (S) asks that the degree-zero eikonal system

        u_g u_k  =  C^0_{gk} + Sum_m C^m_{gk}(0) u_m ,     g, k, m over the EIGHT twisted sectors,

   thirty-six equations in eight unknowns, have exactly the nine solutions w^{(alpha)}, the central characters, and
   that these be distinct -- semisimplicity at the orbifold point, the hypothesis of thm:compat and lem:canonical.

   The system is SOLVED, not merely checked at the expected solutions: the class-sum structure constants are computed
   from the character table (integral, checked), and Solve returns the full solution set, compared with the nine
   central characters.  All classes of 2I are self-inverse, so the pairing is diagonal.
   Controls: a perturbed structure constant; a central character with two entries transposed; the constant vector 1/2.
   Reads only e8-group-data.m (verify-E8-group.wls).  PASS/FAIL; exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
nFail = 0; check[nm_, ok_] := If[TrueQ[ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
data = Get[pkgData <> "/e8/e8-group-data.m"];
{chiW, clSize, nG, invCl, clN, irrN, dims, ccTabW} = {"chi", "clSize", "nG", "invClass", "classNames", "irrNames", "dims", "ccTab"} /. data;
chi = RootReduce[chiW /. w -> Exp[2 Pi I/120]];
Print["group of order ", nG, ", classes ", clN, ", irreducibles ", irrN, "   [", tm[], " s]"];
check["all nine classes of 2I are self-inverse, so the pairing is diagonal", invCl === Range[9]];
check["the character table is orthogonal",
  Simplify[Table[Sum[clSize[[g]] chi[[al, g]] Conjugate[chi[[be, g]]], {g, 9}]/nG, {al, 9}, {be, 9}]] === IdentityMatrix[9]];

(* class-sum structure constants, and the central characters *)
aa[g_, h_, m_] := RootReduce[clSize[[g]] clSize[[h]]/nG Sum[chi[[al, g]] chi[[al, h]] Conjugate[chi[[al, m]]]/chi[[al, 1]], {al, 9}]];
A = Table[aa[g, h, m], {g, 9}, {h, 9}, {m, 9}];
check["the class-sum structure constants are integers", And @@ (IntegerQ /@ Flatten[A])];
check["they agree with the class-sum table computed elementwise in verify-E8-group.wls", A === ccTabW];
check["the unit component is |G| eta: a^1_{gh} = |C_g| delta_{gh} on self-inverse classes",
  And @@ Flatten[Table[A[[g, h, 1]] == If[g == h, clSize[[g]], 0], {g, 9}, {h, 9}]]];
wch = Table[RootReduce[clSize[[g]] chi[[al, g]]/chi[[al, 1]]], {al, 9}, {g, 9}];
Print["central characters on the twisted sectors (cols -1, [4], [3], [6], [5], [5'], [10], [10']):"];
Do[Print["   ", irrN[[al]], ": ", Simplify[wch[[al, 2 ;; 9]]]], {al, 9}];
check["the nine central characters are pairwise distinct", Length[Union[wch[[All, 2 ;; 9]]]] == 9];
check["[1 | w] is invertible, i.e. the algebra at tau = 0 is semisimple",
  Simplify[Det[Table[Prepend[wch[[al, 2 ;; 9]], 1], {al, 9}]]] =!= 0];

(* the degree-zero eikonal system, SOLVED *)
u = Table[Unique["u"], {8}];              (* u[[j]] is the sector j+1 *)
eqs = Flatten[Table[u[[g - 1]] u[[h - 1]] == A[[g, h, 1]] + Sum[A[[g, h, m]] u[[m - 1]], {m, 2, 9}], {g, 2, 9}, {h, g, 9}]];
Print["the system has ", Length[eqs], " equations in ", Length[u], " unknowns   [", tm[], " s]"];
sol = Solve[eqs, u];
solVecs = Union[RootReduce[u /. sol]];
Print["Solve returned ", Length[sol], " solutions, ", Length[solVecs], " distinct   [", tm[], " s]"];
check["the degree-zero eikonal system has exactly NINE solutions", Length[solVecs] == 9];
check["they are exactly the nine central characters, so condition (S) holds for 2I",
  Sort[solVecs] === Sort[RootReduce[wch[[All, 2 ;; 9]]]]];

(* controls *)
Module[{Ap, eqsP, solP},
  Ap = A; Ap[[3, 3, 4]] = Ap[[3, 3, 4]] + 1;
  eqsP = Flatten[Table[u[[g - 1]] u[[h - 1]] == Ap[[g, h, 1]] + Sum[Ap[[g, h, m]] u[[m - 1]], {m, 2, 9}], {g, 2, 9}, {h, g, 9}]];
  solP = Union[RootReduce[u /. Solve[eqsP, u]]];
  Print["control: with a^[3]_{[4][4]} perturbed by 1 the system has ", Length[solP], " solutions"];
  check["control: a perturbed structure constant destroys the solution set", Sort[solP] =!= Sort[RootReduce[wch[[All, 2 ;; 9]]]]]];
Module[{bad},
  bad = Permute[wch[[2, 2 ;; 9]], Cycles[{{5, 6}}]];
  check["control: the central character of V = 2 with its [5], [5'] entries (6/phi and -6 phi) transposed is not a solution",
   ! And @@ (TrueQ[Simplify[#]] & /@ (eqs /. Thread[u -> bad]))]];
Module[{half},
  half = Table[1/2, {8}];
  check["control: the constant vector 1/2 is not a solution", ! And @@ (TrueQ[Simplify[#]] & /@ (eqs /. Thread[u -> half]))]];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
