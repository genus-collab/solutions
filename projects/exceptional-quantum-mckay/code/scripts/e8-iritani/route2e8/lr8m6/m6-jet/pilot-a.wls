(* pilot-a.wls -- m6-jet (lr8m6) PILOT, part a (timings; NUM): at the point tau1 of data/jop.m,
   (1) u(X(tau1)) from the weights (jet-lib.wl (B)), 200 digits, timed (enumeration of the 24 Weyl orbits and the evaluation separately);
   (2) the curve P(mu, Lambda; u(X(tau1))) from the user's T_l dictionary, read in place (jet-lib.wl (C)), timed: the read, the exact pass at
       u(xi) = cfpt (must reproduce curveE8-op.m exactly), the numerical pass at u(X(tau1));
   (3) quick consistency: palindromy, A_9 constant, A_0 monic with constant term 1, and H-C3 at the numerical point: A_0(mu) = P(mu, 0; u(X)) =
       prod over the 240 roots of (mu - e^{<beta, X>}) at two values of mu.
   Writes data/pilot-curve1.m (pilot data, not of record).  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
ME = StringReplace[First[$ScriptCommandLine], "\\" -> "/"]; BASE = StringReplace[DirectoryName[ME], "\\" -> "/"]; If[! StringEndsQ[BASE, "/"], BASE = BASE <> "/"];
Get[BASE <> "jet-lib.wl"];
Print["pilot-a.wls   ", DateString[], "   ", $Version];
section["inputs"];
bindInputs[{"gd", "orb", "curve", "dict", "sol"}];
bindLocal[BASE <> "data/jop.m", "data/jop.m"];
loadGroup[]; loadCurve0[];
jop = Get[BASE <> "data/jop.m"]; tau1 = jop["tau1"];
section["(1) u(X(tau1)) from the weights"];
tA = AbsoluteTime[]; buildOrbits[]; tOrb = AbsoluteTime[] - tA;
x1 = N[Minv /. w -> Exp[2 Pi I/120], 230] . tau1;
tA = AbsoluteTime[]; ures = uAt[x1, 200]; tU = AbsoluteTime[] - tA;
{u1, du1} = ures;
Print["  enumeration ", Round[tOrb, 0.1], " s;  evaluation of u at one point ", Round[tU, 0.1], " s;  precision of u ", Round[Min[Precision /@ u1]], " digits"];
Print["  |x|_max = ", sf[Max[Abs[x1]]], ";  |u - y0|_max = ", sf[Max[Abs[du1]]], ";  |du - LW tau|/|LW tau| = ", sf[Max[Abs[du1 - LW . tau1]]/Max[Abs[LW . tau1]]]];
chk["u(X(tau1)) - y0 agrees with the linear part LW tau1 to relative 1e-6 (first order)", Max[Abs[du1 - LW . tau1]]/Max[Abs[LW . tau1]] < 10^-6];
section["(2) the curve from the dictionary"];
tA = AbsoluteTime[]; readDict[]; tRead = AbsoluteTime[] - tA;
tA = AbsoluteTime[]; ex0 = dictExactAt[cfpt]; tEx = AbsoluteTime[] - tA;
chk["the dictionary at u(xi) = cfpt reproduces curveE8-op.m EXACTLY (ten coefficient lists of length 241)", ex0 === A0lists];
tA = AbsoluteTime[]; nres = dictNumAt[u1, 180]; tNum = AbsoluteTime[] - tA;
{lists1, err1, diag1} = nres;
Print["  read ", Round[tRead, 0.1], " s;  exact pass ", Round[tEx, 0.1], " s;  numerical pass ", Round[tNum, 0.1], " s ", diag1];
Print["  max absolute error bound of the coefficients ", sf[Max[err1]], ";  max |coefficient| ", sf[Max[Abs[lists1]]], ";  max |A(tau1) - A(0)| ", sf[Max[Abs[lists1 - A0lists]]]];
chk["palindromy of the ten lists at u(X(tau1)) within the error bound", Max[Abs[lists1 - Map[Reverse, lists1]]] <= 2 Max[err1]];
chk["A_9 is the constant -mu^106 (1+mu)^2 (1+mu+mu^2)^3 (1+..+mu^4)^5 within the error bound", Max[Abs[lists1[[10]] - A9exact]] <= Max[err1]];
chk["A_0 has mu^0 and mu^240 coefficients 1 within the error bound", Abs[lists1[[1, 1]] - 1] <= Max[err1] && Abs[lists1[[1, 241]] - 1] <= Max[err1]];
hc3 = Module[{wv = N[Exp[2 Pi I/120], 220], pr},
   pr[muv_] := Times @@ Table[(muv - wv^Mod[-mB[[r]], 120] Exp[dynR[[r]] . x1]) (muv - wv^Mod[mB[[r]], 120] Exp[-dynR[[r]] . x1]), {r, 120}];
   Table[Abs[(lists1[[1]] . (muv^Range[0, 240]))/pr[muv] - 1], {muv, {2, 3/5 + I/3}}]];
Print["  H-C3 at u(X(tau1)): |A_0(mu)/prod_beta (mu - e^{<beta,X>}) - 1| at mu = 2, 3/5 + i/3: ", sf /@ hc3];
chk["H-C3 at the numerical point: A_0(mu; u(X(tau1))) = prod over the 240 roots, to 1e-100 relative at two values of mu", Max[hc3] < 10^-100];
Put[<|"note" -> "pilot data (not of record): u(X(tau1)) and the curve lists there", "u1" -> u1, "lists1" -> lists1, "errMax" -> Max[err1],
   "timings" -> <|"orbits" -> tOrb, "u" -> tU, "read" -> tRead, "exact" -> tEx, "num" -> tNum|>|>, BASE <> "data/pilot-curve1.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " PASS lines (", nPass - nCtrlSeen, " checks + ", nCtrlSeen, " detected controls), ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  peak memory ", Round[MaxMemoryUsed[]/10^6], " MB"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
