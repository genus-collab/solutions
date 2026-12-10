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
(* e7lg-assemble.wls : the leading order of the Laplace expansion on a pole contour, and the cancellation that fixes
   the normalisation.

   Unperturbed period.  Pi_0 = Int_R Lambda_0^h dv with Lambda_0 - Lambda_0(0) = k v^2 + O(v^4), so
   S_0'' = Lambda_0''(0)/Lambda_0 = 2 k/Lambda_0 and Laplace gives
        Pi_0 ~ Lambda_0^h Sqrt[2 Pi/(-h S_0'')] = Lambda_0^h Sqrt[Pi Lambda_0/(-h k)] .
   Pole contour.  The dominant contribution is the pinch region, where v = Sqrt[s] V, Lambda = Lambda_0 + s L,
   dmu/mu = Sqrt[s] dV and L = k V^2 + j/V^2 exactly at leading order (lem:E7model), so with p = h s/Lambda_0
        Pi^P ~ Lambda_0^h Sqrt[s] Int_R exp(p L) dV = Lambda_0^h Sqrt[s] Sqrt[Pi/(-p k)] exp(2 p Sqrt[k j]) .
   The model integral is EXACT -- there is no series in 1/p -- so the only question is the prefactor.  This script
   checks that the Sqrt[s] cancels identically, for every cluster, leaving

        Pi^P/Pi_0 = exp(2 p Sqrt[k j]) = exp((w.d) s/z) = exp(L_eik/z),   with leading coefficient EXACTLY 1,

   which is the normalisation A_0 = 1 that the extraction requires.  Checked symbolically in (h, s, k, j, Lambda_0)
   and then on the three clusters' data.  PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[nm_, ok_] := If[TrueQ[ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];

(* the two prefactors, with p = h s/L0 *)
pre0 = Sqrt[Pi L0/(-h k)];                         (* Pi_0 / Lambda_0^h *)
preP = Sqrt[s] Sqrt[Pi/(-(h s/L0) k)];             (* Pi^P / (Lambda_0^h exp(...)) *)
Print["Pi_0 prefactor  = ", pre0];
Print["Pi^P prefactor  = ", Simplify[preP, {s > 0}]];
check["the Sqrt[s] cancels: the two prefactors are identically equal, so A_0 = 1",
  Simplify[preP - pre0, {s > 0, h < 0, k > 0, L0 > 0}] === 0];

(* the exponent is the eikonal increment, cluster by cluster *)
cl = {<|"nm" -> "C12, branch 1", "L0" -> 2, "k" -> 144, "j" -> (a + b + 2 c)^2/16, "wd" -> 6 (a + b + 2 c)|>,
   <|"nm" -> "C4,  branch 3", "L0" -> 2, "k" -> 16, "j" -> (a + b - 2 c)^2/16, "wd" -> 2 (a + b - 2 c)|>,
   <|"nm" -> "C6,  the V pair", "L0" -> -2, "k" -> -36, "j" -> -(a - b)^2/8, "wd" -> 3 Sqrt[2] (a - b)|>};
(* The model integral's exponent is -2 Sqrt[A B] with A = -p k, B = -p j, p = h s/Lambda_0.  Since h < 0 and s > 0,
   |h s/Lambda_0| = -h s/2 for BOTH Lambda_0 = +-2, so the exponent is h s Sqrt[k j] in every case.  Writing it as
   2 p Sqrt[k j] is correct only when p < 0, i.e. only at Lambda_0 = +2; that convention fails at Lambda_0 = -2. *)
Do[Module[{c0 = cc, asm, aa, bb, expo},
   asm = {a - b > 0, a + b + 2 c > 0, a + b - 2 c > 0, h < 0, s > 0};
   aa = -(h s/c0["L0"]) c0["k"]; bb = -(h s/c0["L0"]) c0["j"];
   expo = Simplify[-2 Sqrt[aa bb], asm];
   Print["--- ", c0["nm"], ":  A = ", Simplify[aa, asm], ",  B = ", Simplify[bb, asm],
     ",  exponent -2 Sqrt[A B] = ", expo, ",   expected (w.d) s h/2 = ", Simplify[c0["wd"] s h/2, asm]];
   check[c0["nm"] <> ": A and B have positive real part, as the model integral requires",
    Simplify[aa > 0, asm] === True && Simplify[bb > 0, asm] === True];
   check[c0["nm"] <> ": the model exponent equals (w.d) s/z = (w.d) s h/2",
    Simplify[expo - c0["wd"] s h/2, asm] === 0]], {cc, cl}];

(* the two small parameters of the assembly *)
Print["--- the corrections are governed by two parameters:"];
Print["      eps = Sqrt[s]      (the pinch corrections, the first of which is a translation),"];
Print["      1/p = Lambda_0/(h s) ~ |z|/s   (the subleading Laplace terms at the saddle)."];
Print["      so the error is O(Sqrt[s]) + O(|z|/s), which tends to 0 whenever s -> 0 with |z|/s -> 0, for instance"];
Print["      along |z| = s^{3/2}; this is a statement about the shape of the expansion, not a check."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
