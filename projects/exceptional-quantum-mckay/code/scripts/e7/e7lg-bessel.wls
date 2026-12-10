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
(* e7lg-bessel.wls : the model integral of the Laplace track, and the reason it is the RIGHT model.

   In the pinch region the phase is h log Lambda = h(log Lambda_0 + l/Lambda_0 + ...) with
        l = Lambda - Lambda_0 = k v^2 + sigma^2/v^2 + (corrections),
   where k comes from the unperturbed sheet (Lambda_0 = +-2 cosh(K v) gives l = +-K^2 v^2 + O(v^4), so k = +-K^2) and
   sigma^2 s^{-2} is the far-field constant of e7lg-match.wls (F3), i.e.
        kappa = (a+b+2c)^2/16 on C12,   (a+b-2c)^2/16 on C4,   -(a-b)^2/8 on C6,   sigma^2 = kappa s^2 .
   The model integral Int exp((h/2)(k v^2 + sigma^2/v^2)) dv is elementary -- half-integer Bessel -- and its exponent
   is exp(h sigma Sqrt[k]).  Since h = 2/z, that is exp(2 sigma Sqrt[k]/z), so the model reproduces the eikonal
   factor exp(L/z) precisely when
        (T1)   2 sigma Sqrt[k] = (w . d) s,   equivalently   4 kappa k = (w . d)^2 ,
   with w the central character of the branch the contour selects.  THAT is the test of whether the Bessel model is
   the right one, and it is exact algebra.  Checked here for all three clusters, against the w-vectors computed
   independently in e7lg-plus2-check.wls.

   Also verified: the closed form of the model integral, and the moments that generate the correction series, which
   are half-integer Bessel functions and hence elementary.

   PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];

(* (T1) the model exponent against the central characters *)
clusters = {
   <|"name" -> "C12 (branches 1, 1')", "K" -> 12, "sign" -> 1, "kappa" -> (a + b + 2 c)^2/16,
     "w" -> {6, 6, 12}|>,
   <|"name" -> "C4  (branches 3, 3')", "K" -> 4, "sign" -> 1, "kappa" -> (a + b - 2 c)^2/16,
     "w" -> {2, 2, -4}|>,
   <|"name" -> "C6  (the V pair)", "K" -> 6, "sign" -> -1, "kappa" -> -(a - b)^2/8,
     "w" -> {3 Sqrt[2], -3 Sqrt[2], 0}|>};
Do[Module[{cl = cc, k, kap, wd},
   k = cl["sign"] cl["K"]^2;           (* Lambda_0 = sign 2 cosh(K v)  =>  l = sign K^2 v^2 + O(v^4) *)
   kap = cl["kappa"]; wd = cl["w"] . {a, b, c};
   Print["--- ", cl["name"], ":  k = ", k, ",  kappa = ", kap, ",  w.d = ", wd];
   Print["      4 kappa k = ", Expand[4 kap k], "      (w.d)^2 = ", Expand[wd^2]];
   check[cl["name"] <> ": (T1) 4 kappa k = (w.d)^2, so the model exponent is the eikonal increment",
    Expand[4 kap k - wd^2] === 0]], {cc, clusters}];

(* the model integral and its moments *)
Module[{I0, Im, bess},
  I0 = Integrate[Exp[-(A v^2 + B/v^2)], {v, 0, Infinity}, Assumptions -> {A > 0, B > 0}];
  Print["--- model integral Int_0^inf exp(-(A v^2 + B/v^2)) dv = ", I0];
  check["the model integral is (1/2) Sqrt[Pi/A] exp(-2 Sqrt[A B]) in closed form",
   Simplify[I0 - Sqrt[Pi/A] Exp[-2 Sqrt[A B]]/2, {A > 0, B > 0}] === 0];
  Do[Im = Integrate[v^(2 m) Exp[-(A v^2 + B/v^2)], {v, 0, Infinity}, Assumptions -> {A > 0, B > 0}];
   bess = (B/A)^((2 m + 1)/4) BesselK[(2 m + 1)/2, 2 Sqrt[A B]];
   Print["      moment m = ", m, ":  ", Im];
   check["moment m = " <> ToString[m] <> " equals (B/A)^((2m+1)/4) K_{(2m+1)/2}(2 Sqrt[A B])",
    Simplify[Im - bess, {A > 0, B > 0}] === 0], {m, 0, 2}];
  check["the moments are elementary: K_{1/2}, K_{3/2}, K_{5/2} are elementary in x",
   And @@ Table[FreeQ[FunctionExpand[BesselK[(2 m + 1)/2, x]], BesselK], {m, 0, 2}]]];

(* the ratio that controls the correction series, and where it degenerates *)
Module[{r1, r2},
  r1 = FullSimplify[FunctionExpand[BesselK[3/2, x]/BesselK[1/2, x]], x > 0];
  r2 = FullSimplify[FunctionExpand[BesselK[5/2, x]/BesselK[1/2, x]], x > 0];
  Print["--- K_{3/2}/K_{1/2} = ", r1, "      K_{5/2}/K_{1/2} = ", r2];
  check["the moment ratios are polynomials in 1/x, so the correction series is in 1/(h sigma Sqrt[k]) and NOT in z "
     <> "alone: the expansion is uniform only in the Bessel basis",
   PolynomialQ[Simplify[r1 /. x -> 1/y], y] && PolynomialQ[Simplify[r2 /. x -> 1/y], y]];
  Print["   x = 2 Sqrt[A B] = |h| sigma Sqrt[k] = (w.d) s/|z|, so 1/x is z/((w.d) s): the single-saddle expansion "];
  Print["   needs |z| << s, and the Bessel form is what carries the regime |z| ~ s."]];

Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
