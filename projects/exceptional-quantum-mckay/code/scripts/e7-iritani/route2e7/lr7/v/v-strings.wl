(* v-strings.wl -- agent v: critical values at time t (refined on the exact fibre), the canonical strings of e7-defdata.m, and the thimble
   driver.  Requires v-fib.wl and v-thim.wl. *)

vDef = Global`pkgGet[vProj <> "/work/route2e7/cert7/tracker/data/e7-defdata.m"];
vLabs = vDef["labels"];                       (* tracker order 2, 4, 2', 1, 1', 2'', 3', 3 *)
vRef = vDef["ref"];
vRefAt[t_] := SelectFirst[vRef, Abs[#[[1]] - t] < 10^-9 &][[2]];

(* which arm has the double root, or "C": decided on the fibre at the ref value (not from a table) *)
vCritKind[td_, lam_, p_] := Module[{V0, V, J, ok, its, st, cs, seps, sv},
   V0 = td["sigma"]; V0[[3]] = -lam + V0[[3]];
   {V, J, ok, its, st} = vNewton[td, V0, lam, 60];
   sv = Min[SingularValueList[N[J, 20]]];
   cs = vArmCoef[td, V];
   seps = Table[Module[{r = vAllRoots[cs[[a]], p]}, Min[Flatten[Table[If[i < k, Abs[r[[i]] - r[[k]]]/Max[Abs[r[[i]]], Abs[r[[k]]]], Infinity], {i, Length[r]}, {k, Length[r]}]]]], {a, 3}];
   <|"sv" -> sv, "seps" -> seps, "kind" -> If[sv < 10^-1 && Min[seps] > 10^-3, "C", Ordering[seps, 1][[1]]], "newtonOK" -> ok|>];

(* refined critical values at t, in precision pc; ell_j with the branch of the ref table *)
vCriticals[tdc_, t_] := Module[{p = tdc["prec"], L = vRefAt[t], out = {}},
   Do[Module[{lam0 = Exp[SetPrecision[L[[j]], p] - tdc["LkC"]], kd, cr, ell, br},
      kd = vCritKind[tdc, lam0, p];
      cr = If[kd["kind"] === "C",
        vCritC[tdc, Module[{V0 = tdc["sigma"], V, J, ok, its, st}, V0[[3]] = -lam0 + V0[[3]]; {V, J, ok, its, st} = vNewton[tdc, V0, lam0, 60]; V[[3]]], p],
        vCritArm[tdc, kd["kind"], lam0, p]];
      ell = tdc["LkC"] + Log[cr["lam"]];
      br = Round[(Im[SetPrecision[L[[j]], p]] - Im[ell])/(2 Pi)];
      ell = ell + 2 Pi I br;
      AppendTo[out, <|"j" -> j, "label" -> vLabs[[j]], "kind" -> kd["kind"], "crit" -> cr, "ell" -> ell, "dRef" -> N[Abs[ell - L[[j]]], 6], "kindData" -> kd|>]], {j, 8}];
   out];

(* the thimble of the tracker index jb at the data of time t.  tdc: high-precision data (critical points), td: integration data *)
Options[vThimble] = {"RhoT" -> 2.6, "NGL" -> 32, "Lend" -> 250, "RhoArm" -> 1/2, "RhoCfac" -> 1/8, "nLift" -> {-8, 10}, "Strings" -> Automatic};
vThimble[td_, crits_, jb_, hs_, OptionsPattern[]] := Module[{p = td["prec"], s, ells, obs, verts, sides, rhos, V0, F, cr, kind, s1u, pcs, startFn, dir, res, rC, T, nl = OptionValue["nLift"], strs},
   strs = If[OptionValue["Strings"] === Automatic, vDef["strings"], OptionValue["Strings"]];
   s = SelectFirst[strs, #["jo"] == jb &];
   ells = SetPrecision[#["ell"] & /@ crits, p];
   obs = Flatten[Table[ells[[j]] + 2 Pi I n, {j, 8}, {n, nl[[1]], nl[[2]]}]];
   V0 = ells[[jb]] + 2 Pi I s["nStart"];
   F = Log[SetPrecision[50, p]] + Max[Re[ells]] + I Pi s["k0"];
   verts = Join[{V0}, (ells[[#[[1, 1]]]] + 2 Pi I #[[1, 2]]) & /@ s["canon"], {F}];
   sides = s["canon"][[All, 2]];
   rC = Abs[td["r"]];
   rhos = Table[If[crits[[b[[1, 1]]]]["kind"] === "C", OptionValue["RhoCfac"] rC, OptionValue["RhoArm"]], {b, s["canon"]}];
   cr = crits[[jb]]["crit"]; kind = crits[[jb]]["kind"];
   s1u = Module[{d = Min[Abs[N[DeleteCases[obs, o_ /; Abs[N[o - V0]] < 10^-20]] - N[V0]]]}, Min[1, d/4]];
   s1u = SetPrecision[s1u, p];
   pcs = vBuildPieces[verts, sides, SetPrecision[rhos, p], s1u, SetPrecision[OptionValue["Lend"], p]];
   dir = pcs[[1, 3]];
   startFn = If[kind === "C", vStartC[td, cr, dir, V0], vStartArm[td, cr, dir, V0]];
   res = vWithP[p, vIntegrate[Append[td, "lamStart" -> SetPrecision[cr["lam"], p]], pcs, obs, startFn, hs, "RhoT" -> OptionValue["RhoT"], "NGL" -> OptionValue["NGL"]]];
   If[! TrueQ[res["ok"]], Return[res]];
   T = If[res["Aend"] < 0, -res["Traw"], res["Traw"]];
   Join[res, <|"T" -> T, "sign" -> If[res["Aend"] < 0, -1, 1], "label" -> vLabs[[jb]], "verts" -> N[verts, 12], "rhos" -> N[rhos, 6], "s1u" -> N[s1u, 6]|>]];

vWallRoot[td_, y_] := Module[{xp = td["x"] + vCart . y, d},
   d = Table[{b, Module[{xb = b . xp}, Abs[xb - 2 Pi I Round[Im[xb]/(2 Pi)]]]}, {b, vPosR}];
   SortBy[d, Last][[1 ;; 2]]];
vStartArm[td_, crit_, dir_, V0_] := Function[u, Module[{p = td["prec"], lamT, V, J, ok, its, stp, mu, L, y, wr},
    lamT = SetPrecision[crit["lam"], p] Exp[u^2 dir];
    {V, J, ok, its, stp} = vNewton[td, SetPrecision[crit["V"], p], lamT, 30];
    mu = vRootsAt[td, V, p];
    L = {Log[mu[[1]]], Log[mu[[2]]], Log[V[[3]]], Log[mu[[4]]], Log[mu[[5]]], Log[mu[[6]]], Log[mu[[8]]]};
    y = vYofL[td, L];
    wr = vWallRoot[td, y];
    vStartInfo = <|"newtonOK" -> ok, "wall" -> {wr[[1, 1]], N[wr[[1, 2]], 6], wr[[2, 1]], N[wr[[2, 2]], 6]}, "u" -> N[u, 6]|>;
    vMakeState[td, V0 + u^2 dir, lamT, V, J, mu, L, wr[[1, 1]]]]];
vStartC[td_, crit_, dir_, V0_] := Function[u, Module[{p = td["prec"], lamT, del, lam1, dl, Vg, V, J, ok, its, stp, mu, L, y, wr},
    lamT = SetPrecision[crit["lam"], p] Exp[u^2 dir];
    del = Sqrt[(lamT - SetPrecision[crit["lam"], p])/SetPrecision[crit["kappa2"], p]];
    {lam1, dl, Vg} = vLamOfW3[td, SetPrecision[crit["w3"], p] + del, SetPrecision[crit["V"], p]];
    {V, J, ok, its, stp} = vNewton[td, Vg, lamT, 30];
    mu = vRootsAt[td, V, p];
    L = {Log[mu[[1]]], Log[mu[[2]]], Log[V[[3]]], Log[mu[[4]]], Log[mu[[5]]], Log[mu[[6]]], Log[mu[[8]]]};
    y = vYofL[td, L];
    wr = vWallRoot[td, y];
    vStartInfo = <|"newtonOK" -> ok, "wall" -> {wr[[1, 1]], N[wr[[1, 2]], 6], wr[[2, 1]], N[wr[[2, 2]], 6]}, "u" -> N[u, 6], "lamGuessErr" -> N[Abs[lam1 - lamT], 6]|>;
    vMakeState[td, V0 + u^2 dir, lamT, V, J, mu, L, wr[[1, 1]]]]];

(* ---------------------------------------------------------------- the leading-term prediction ---------------------------------------------------------------- *)
(* columns (E2&E1, p1, E4&E5, E5&E6, p6, p7); C level 102, phase -67/12 *)
vColLev = {103, 105, 104, 110, 122, 107}; vColPh = {-137/24, -47/8, -137/24, -47/8, -6, -17/3};
vG1[h_] := Gamma[h] Gamma[-2 h]/Gamma[-h]; vG2[h_] := Gamma[2 h] Gamma[-3 h]/Gamma[-h]; vG3[h_] := Gamma[3 h] Gamma[-4 h]/Gamma[-h];
vColG[h_] := {vG1[h], vG2[h], vG1[h], vG2[h], vG3[h], vG1[h]};
(* row = {C_1..C_6 (Laurent in qq), cplus, cminus} *)
vLeadPred[row_, h_, t_] := Module[{q = Exp[I Pi h], x3 = t - I Pi/6, H = HarmonicNumber[-1 - h], kC = Exp[h (102 t - I Pi 67/12)]},
   Sum[(row[[c]] /. qq -> q) vColG[h][[c]] Exp[h (vColLev[[c]] t + I Pi vColPh[[c]])], {c, 6}] +
    kC ((row[[7]] /. qq -> q) (x3 - 2 H) + (row[[8]] /. qq -> q) (x3 + 2 Pi I - 2 H))];
