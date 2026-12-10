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
(* e7lg-plus2-check.wls : the one-sided first-order derivatives of the periods at mu = i on C12 and C4 (Lambda = +2, clusters
   {1,1'} and {3,3'}), and again on C6 (Lambda = -2, cluster {V,V'}), from the inner model of e7lg-inner-trans.m, compared with
   the master identity (w_c/z) Delta_0/Delta_c.  Transverse direction d = a e_[8] + b e_[8'] + c e_[4'], t = v/s.
   The inner curve Q(Lambda, t) = 0 is rational: Lambda = -(q^4 + q^-4), t = (a(sigma-1) - b - Sqrt[2] i c rho)/(Sqrt[8] sigma rho),
   sigma = q^2 + q^-2, rho = q - q^-1.  With q = e^(phi/4) and X = -Lambda = 2 cosh(phi):
     t dX/dphi = B(phi)/Sqrt[2],   B = a cosh(3phi/4) - b cosh(phi/4) - Sqrt[2] i c sinh(phi/2).
   The first-order increment J = int_R (Lambda(t)^h - Lambda_0^h) dt equals orient h int_R t Lambda^(h-1) dLambda/dpsi dpsi along the
   line phi = phi0 + psi whose end psi -> 0 is the cluster (phi0 = 0: C6; -i pi: C12; i pi: C4), orient = sign of lim psi t.
   (The deformation from the real t-axis to that line is not checked here.)  Prints PASS/FAIL; exit code 1 on failure. *)
dir = pkgData <> "/e7lg/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
zeroQ[x_] := Expand[Numerator[Together[x]]] === 0;
inn = Get[dir <> "e7lg-inner-trans.m"];
cf = inn["coef"] /. w^12 -> I;
Qin = Sum[If[Total[nq] == 4, cf[nq] t^nq[[1]], 0], {nq, Keys[cf]}];

(* 1. the rational parametrisation of the inner curve *)
sgq = q^2 + q^-2; rhq = q - q^-1; lamq = -(q^4 + q^-4);
xq = a (sgq - 1) - b - Sqrt[2] I c rhq;
tq = xq/(Sqrt[8] sgq rhq);
check["Q(Lambda, t) = 0 on Lambda = -(q^4+q^-4), t = (a(sigma-1) - b - Sqrt[2] i c rho)/(Sqrt[8] sigma rho)", zeroQ[Qin /. {Lam -> lamq, t -> tq}]];
check["  control: 2 i c rho in place of Sqrt[2] i c rho is rejected", ! zeroQ[Qin /. {Lam -> lamq, t -> (a (sgq - 1) - b - 2 I c rhq)/(Sqrt[8] sgq rhq)}]];
check["Lambda - 2 = -sigma^2 and Lambda + 2 = -rho^2 (q + 1/q)^2", zeroQ[lamq - 2 + sgq^2] && zeroQ[lamq + 2 + rhq^2 (q + 1/q)^2]];

(* 2. the ends of the three clusters *)
ends = {{"C12", Exp[-I Pi/4], (a + b + 2 c)^2}, {"C12", Exp[5 I Pi/4], (a + b + 2 c)^2},
   {"C4", Exp[I Pi/4], (a + b - 2 c)^2}, {"C4", Exp[3 I Pi/4], (a + b - 2 c)^2}};
Do[check[e[[1]] <> " end q = " <> ToString[e[[2]], InputForm] <> ": Lambda = 2 and 16 (Lambda-2) t^2 = " <> ToString[e[[3]], InputForm],
   FullSimplify[(lamq /. q -> e[[2]]) - 2] === 0 && FullSimplify[ExpandAll[(-2 xq^2/rhq^2 /. q -> e[[2]]) - e[[3]]]] === 0], {e, ends}];
check["C6 end q = 1: Lambda = -2 and 8 (Lambda+2) t^2 = -(a-b)^2",
  (lamq /. q -> 1) === -2 && FullSimplify[(-(q + 1/q)^2 xq^2/sgq^2 /. q -> 1) + (a - b)^2] === 0];

(* 3. the change of variables *)
tphi = tq /. q -> Exp[phi/4];
Bphi = a Cosh[3 phi/4] - b Cosh[phi/4] - Sqrt[2] I c Sinh[phi/2];
check["X = -Lambda = 2 cosh(phi) at q = e^(phi/4)", FullSimplify[(-lamq /. q -> Exp[phi/4]) - 2 Cosh[phi]] === 0];
check["t dX/dphi = (a cosh(3phi/4) - b cosh(phi/4) - Sqrt[2] i c sinh(phi/2))/Sqrt[2]", FullSimplify[ExpToTrig[tphi D[2 Cosh[phi], phi] - Bphi/Sqrt[2]]] === 0];

(* 4. line integrals: int_R (2 cosh psi)^(h-1) B(phi0 + psi) dpsi = sum_k c_k G(1-h, k/4), c_k the coefficient of e^(k psi/4) *)
Gsb[sv_, bv_] := Gamma[(sv + bv)/2] Gamma[(sv - bv)/2]/(2 Gamma[sv]);
lineInt[phi0_] := Module[{ex = Expand[PowerExpand[TrigToExp[Bphi /. phi -> phi0 + 4 Log[yy]]]], ck},
   ck = Table[k -> FullSimplify[Coefficient[ex, yy, k]], {k, -3, 3}];
   If[FullSimplify[(k /. ck) /. k -> 0] =!= 0 && Coefficient[ex, yy, 0] =!= 0, Print["  (nonzero constant term in B)"]];
   Sum[FullSimplify[Coefficient[ex, yy, k] + Coefficient[ex, yy, -k]] Gsb[1 - hh, k/4], {k, 1, 3}]];
orientLim[phi0_] := FullSimplify[Normal[Series[psi (tphi /. phi -> phi0 + psi), {psi, 0, 0}]]];
Pi0base = Gsb[-hh, 0];   (* int_R (2 cosh x)^h dx *)
rhoh = -hh/2; zh = 2/hh;
masterVal[wv_, f1_] := (wv/zh) Gamma[rhoh + f1] Gamma[rhoh + 1 - f1]/(rhoh Gamma[rhoh]^2);
ratioOne[x_] := Module[{r = FullSimplify[x /. Gamma[1 - hh] -> -hh Gamma[-hh], hh < 0]}, r === 1];

(* case data: {name, phi0, expected lim psi t, Pi(0) (up to the common phase), sign of Lambda on the line, branch, w on ([8],[8'],[4']) } *)
cases = {
   {"C6  (V, cone a > b)", 0, (a - b)/(2 Sqrt[2]), Pi0base/6, -1, "V", {3 Sqrt[2], -3 Sqrt[2], 0}},
   {"C12 (1, cone a+b+2c > 0)", -I Pi, (a + b + 2 c)/4, Pi0base/12, 1, "1", {6, 6, 12}},
   {"C12 (1), second copy phi0 = 5 i pi", 5 I Pi, (a + b + 2 c)/4, Pi0base/12, 1, "1", {6, 6, 12}},
   {"C4  (3, cone a+b-2c > 0)", I Pi, (a + b - 2 c)/4, Pi0base/4, 1, "3", {2, 2, -4}},
   {"C4  (3), second copy phi0 = 3 i pi", 3 I Pi, (a + b - 2 c)/4, Pi0base/4, 1, "3", {2, 2, -4}}};
ages = {1/8, 3/8, 1/4};
Do[Module[{nm = cs[[1]], phi0 = cs[[2]], lim, orient, Jlin, Jv},
   lim = orientLim[phi0];
   (* orient = +1 if lim psi t is the given positive multiple of the cone form, -1 if it is its negative *)
   orient = Which[FullSimplify[lim - cs[[3]]] === 0, 1, FullSimplify[lim + cs[[3]]] === 0, -1, True, 0];
   check[nm <> ": lim_{psi->0} psi t = " <> If[orient == -1, "-", ""] <> ToString[cs[[3]], InputForm] <> "  (orientation " <> ToString[orient] <> ")", orient != 0];
   Jlin = lineInt[phi0];
   (* J = orient h int t Lambda^(h-1) Lambda' dpsi; Lambda' = -dX/dpsi and t dX/dpsi = B/Sqrt[2];
      Lambda > 0: Lambda^(h-1) = (2 cosh psi)^(h-1);  Lambda < 0: Lambda^(h-1) = -e^(i pi h) (2 cosh psi)^(h-1), and Pi(0) carries e^(i pi h) *)
   Jv = If[cs[[5]] == 1, -orient hh Jlin/Sqrt[2], orient hh Jlin/Sqrt[2]];
   Do[Module[{dirn = {a, b, c}[[k]], lab = {"[8]", "[8']", "[4']"}[[k]], val},
      val = Coefficient[Expand[Jv], dirn]/cs[[4]];
      If[cs[[7, k]] === 0,
       check[nm <> ", direction " <> lab <> ": derivative 0 = w_c", FullSimplify[val] === 0],
       check[nm <> ", direction " <> lab <> ": z d log Pi = w_c Gamma(rho+" <> ToString[ages[[k]], InputForm] <> ")Gamma(rho+" <> ToString[1 - ages[[k]], InputForm] <> ")/(rho Gamma(rho)^2), w_c = " <> ToString[cs[[7, k]], InputForm],
        ratioOne[val/masterVal[cs[[7, k]], ages[[k]]]]]]], {k, 3}]],
  {cs, cases}];

(* controls *)
Module[{Jv = -hh lineInt[I Pi]/Sqrt[2], val},
  val = Coefficient[Expand[Jv], a]/(Pi0base/4);
  check["  control: C4 along [8] does not give branch 1's value (w = 6)", ! ratioOne[val/masterVal[6, 1/8]]]];
Module[{Jv = -hh lineInt[-I Pi]/Sqrt[2], val},
  val = Coefficient[Expand[Jv], c]/(Pi0base/12);
  check["  control: C12 along [4'] does not have the ages (1/8, 7/8)", ! ratioOne[val/masterVal[12, 1/8]]]];

Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
