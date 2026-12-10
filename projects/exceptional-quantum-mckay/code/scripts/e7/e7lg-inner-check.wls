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
(* e7lg-inner-check.wls (run 2) : exact checks of the structure of the inner model at mu = i (from e7lg-inner-trans.m) and of
   the one-sided first-order derivatives of the C6 period at mu = i, Lambda = -2, compared with the master identity for V.
   t = v/s, Lambda exact, sigma = Sqrt[2 - Lambda]; on the real contour near the pinch Lambda < -2, i.e. sigma > 2.
   Run 1 had three harness bugs: the name `target` clashes with the launcher's variable (so two checks never evaluated and
   one control was vacuous), a rational-function identity was tested structurally without simplification, and a symbolic
   Integrate did not evaluate.  Prints PASS/FAIL; exit code 1 on failure. *)
dir = pkgData <> "/e7lg/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
zeroQ[x_] := Expand[Numerator[Together[x]]] === 0;
inn = Get[dir <> "e7lg-inner-trans.m"];
cf = inn["coef"] /. w^12 -> I;
check["the degree-4 coefficients are free of w once w^12 = i", FreeQ[Values[cf], w]];
Qin = Sum[If[Total[nq] == 4, cf[nq] t^nq[[1]], 0], {nq, Keys[cf]}];

(* 1. structure of the inner polynomial *)
Mq = a^2 (Lam - 1) + 2 a b + b^2; Kq = a^2 + b^2 + a b Lam; Nq = a^2 (Lam + 1) + 2 a b - b^2;
check["Q = M^2 - 8 c^2 K + 4 c^4 (Lam+2) - 16 i c (Lam-2) N t - 32 (Lam-2)(K + c^2 (Lam+2)) t^2 + 64 (Lam-2)^2 (Lam+2) t^4",
  Expand[Qin - (Mq^2 - 8 c^2 Kq + 4 c^4 (Lam + 2) - 16 I c (Lam - 2) Nq t - 32 (Lam - 2) (Kq + c^2 (Lam + 2)) t^2 + 64 (Lam - 2)^2 (Lam + 2) t^4)] === 0];
Q0 = Expand[Qin /. c -> 0];
check["c = 0: Q is even in t", Coefficient[Q0, t, 1] === 0 && Coefficient[Q0, t, 3] === 0];
check["c = 0: the discriminant in T = t^2 is 256 (Lam-2)^2 (2-Lam) N^2",
  Expand[(Coefficient[Q0, t, 2])^2 - 4 Coefficient[Q0, t, 4] Coefficient[Q0, t, 0] - 256 (Lam - 2)^2 (2 - Lam) Nq^2] === 0];
Q0T = Coefficient[Q0, t, 4] T^2 + Coefficient[Q0, t, 2] T + Coefficient[Q0, t, 0];
gg = a (sg - 1) - b;
check["c = 0: Q vanishes on the C6 inner sheet t^2 = (a(sigma-1) - b)^2/(8 sigma^2 (sigma-2)), Lambda = 2 - sigma^2",
  zeroQ[Q0T /. {T -> gg^2/(8 sg^2 (sg - 2)), Lam -> 2 - sg^2}]];
check["  control: Q does not vanish on t^2 = (a(sigma+1) - b)^2/(8 sigma^2 (sigma-2))",
  ! zeroQ[Q0T /. {T -> (a (sg + 1) - b)^2/(8 sg^2 (sg - 2)), Lam -> 2 - sg^2}]];
check["  the other root in T, t^2 = -(a(sigma+1) + b)^2/(8 sigma^2 (sigma+2)), stays finite at sigma = 2",
  zeroQ[Q0T /. {T -> -(a (sg + 1) + b)^2/(8 sg^2 (sg + 2)), Lam -> 2 - sg^2}]];
check["as sigma -> 2 (Lambda -> -2) the C6 sheet has t^2 (sigma - 2) -> (a-b)^2/32",
  Simplify[((gg^2/(8 sg^2 (sg - 2))) (sg - 2)) /. sg -> 2] === (a - b)^2/32];
check["along [4'] (a = b = 0) the inner polynomial is 4 (Lam+2)(4 (Lam-2) t^2 - 1)^2: the C6 sheet is Lambda = -2",
  Expand[(Qin /. {a -> 0, b -> 0, c -> 1}) - 4 (Lam + 2) (4 (Lam - 2) t^2 - 1)^2] === 0];
check["the c-linear part of Q at c = 0 is -16 i (Lam-2) N t, odd in t",
  Expand[(D[Qin, c] /. c -> 0) + 16 I (Lam - 2) Nq t] === 0];

(* 2. the change of variables sigma = 2 cosh(phi/2), X = -Lambda = sigma^2 - 2 = 2 cosh(phi) *)
sgp = 2 Cosh[phi/2];
check["sigma^2 - 2 = 2 cosh(phi)", FullSimplify[sgp^2 - 2 - 2 Cosh[phi]] === 0];
check["sigma - 2 = 4 sinh(phi/4)^2", FullSimplify[TrigExpand[sgp - 2 - 4 Sinh[phi/4]^2]] === 0];
check["for t = g/(Sqrt[8] sigma Sqrt[sigma-2]) with Sqrt[sigma - 2] = 2 sinh(phi/4): t dX/dphi = g cosh(phi/4)/Sqrt[2]",
  FullSimplify[TrigExpand[(1/(Sqrt[8] sgp 2 Sinh[phi/4])) D[2 Cosh[phi], phi] - Cosh[phi/4]/Sqrt[2]]] === 0];
check["(2 cosh(phi/2) - 1) cosh(phi/4) = cosh(3 phi/4)", FullSimplify[TrigExpand[(2 Cosh[phi/2] - 1) Cosh[phi/4] - Cosh[3 phi/4]]] === 0];

(* 3. the Beta integral: with p = e^{2x}/(1 + e^{2x}), (2 cosh x)^(-s) e^(b x) dx = (1/2) p^((s+b)/2 - 1) (1-p)^((s-b)/2 - 1) dp *)
xp = Log[p/(1 - p)]/2;
check["(2 cosh x)^(-s) e^(b x) dx/dp = (1/2) p^((s+b)/2-1) (1-p)^((s-b)/2-1) at x = Log[p/(1-p)]/2, 0 < p < 1",
  FullSimplify[((2 Cosh[xp])^(-sv) Exp[bv xp] D[xp, p]) / ((1/2) p^((sv + bv)/2 - 1) (1 - p)^((sv - bv)/2 - 1)), 0 < p < 1 && sv > 0 && Element[bv, Reals]] === 1];
Gsb[sv_, bv_] := Gamma[(sv + bv)/2] Gamma[(sv - bv)/2]/(2 Gamma[sv]);
check["  and (1/2) Beta((s+b)/2, (s-b)/2) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s))", FullSimplify[Beta[(sv + bv)/2, (sv - bv)/2]/2 - Gsb[sv, bv]] === 0];

(* 4. comparison with the master identity:  J_8 = Sqrt[2] h int_0^oo (2 cosh phi)^(h-1) cosh(3 phi/4) dphi = (Sqrt[2] h/2) G(1-h, 3/4),
   J_8' = (Sqrt[2] h/2) G(1-h, 1/4), Pi(0) = int_R (2 cosh 6u)^h du = G(-h, 0)/6 *)
J8 = (Sqrt[2] hh/2) Gsb[1 - hh, 3/4]; J8p = (Sqrt[2] hh/2) Gsb[1 - hh, 1/4]; Pi0 = Gsb[-hh, 0]/6;
rhoh = -hh/2; zh = 2/hh;
masterVal[wv_, f1_] := (wv/zh) Gamma[rhoh + f1] Gamma[rhoh + 1 - f1]/(rhoh Gamma[rhoh]^2);
ratioOne[x_] := FullSimplify[x /. Gamma[1 - hh] -> -hh Gamma[-hh], hh < 0] === 1;
check["V cone, direction [8]:  J_8/Pi(0) = (w_[8]/z) Gamma(rho+1/8) Gamma(rho+7/8)/(rho Gamma(rho)^2), w_[8] = 3 Sqrt[2]",
  ratioOne[(J8/Pi0)/masterVal[3 Sqrt[2], 1/8]]];
check["V cone, direction [8']: -J_8'/Pi(0) = (w_[8']/z) Gamma(rho+3/8) Gamma(rho+5/8)/(rho Gamma(rho)^2), w_[8'] = -3 Sqrt[2]",
  ratioOne[(-J8p/Pi0)/masterVal[-3 Sqrt[2], 3/8]]];
check["  control: J_8/Pi(0) is not the value with the ages of [8']", ! ratioOne[(J8/Pi0)/masterVal[3 Sqrt[2], 3/8]]];
check["  control: -J_8'/Pi(0) is not the V' value (w_[8'] = +3 Sqrt[2])", ! ratioOne[(-J8p/Pi0)/masterVal[3 Sqrt[2], 3/8]]];
check["the V cone {a > 0, b < a}: a cosh(3 phi/4) - b cosh(phi/4) > 0 for all phi >= 0",
  Resolve[ForAll[{a, b, phi}, a > 0 && b < a && phi >= 0, a Cosh[3 phi/4] - b Cosh[phi/4] > 0], Reals] === True];

Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
