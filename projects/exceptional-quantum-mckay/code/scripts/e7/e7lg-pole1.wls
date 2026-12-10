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
(* e7lg-pole1.wls (run 2) : pole contours, piece 1 - facts about the inner curve along the arcs H12, H4, H6.
   Inner curve: zeta -> (t, Lambda), t = (4 a z^2 - 2 Sqrt[2] i c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2)), Lambda = -2 (1 + 8 z^2 + 8 z^4).
   Arcs (psi real): H12 = {z = sinh((-i pi + psi)/4)} = {(Im z)^2 - (Re z)^2 = 1/2, Im z < 0}, Lambda = 2 cosh psi;
                    H4  = {z = sinh(( i pi + psi)/4)} = {(Im z)^2 - (Re z)^2 = 1/2, Im z > 0}, Lambda = 2 cosh psi;
                    H6  = {z = sinh(psi/4)} = real axis, Lambda = -2 cosh psi.
   Base directions d = (a, b, c) with a != 0 in both cones a+b+2c > 0, a+b-2c > 0.  For each base direction and arc:
   (1) no critical point of t on the arc (no ramification of the projection to u);
   (2) no double point of the image curve on the TRUNCATED arc |t| <= T: Lambda(z) = Lambda(w) iff w = -z or
       w^2 = -1 - z^2 (polynomial system).  The far-field points zeta = -+i/Sqrt[2] are excluded: there t = Infinity
       and H12, H4 share the image point (t, Lambda) = (Infinity, 2) in P^1 x P^1, but they lie outside the
       truncation and the two arcs attach there to DIFFERENT outer sheets (C12 and C4).  Run 3 reported them as
       double points, which is why the check now names the truncation; see e7lg-pole1b.wls for the diagnosis;
   (3) the arc is embedded: t(psi) != t(-psi) for real psi != 0;
   (4) no cusp, and at zeta = infinity Lambda t^4 -> -a^4/64 (smooth graph nu = 1/Lambda over t when a != 0).
   Run 1 was stopped: its double-point search passed Sqrt[1 + z^2] to NSolve.  Arc membership is decided with 60-digit
   arithmetic and a margin of 10^-30.  PASS/FAIL; exit code 1 on failure. *)
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
tZ[z_, {a_, b_, c_}] := (4 a z^2 - 2 Sqrt[2] I c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2));
lZ[z_] := -2 (1 + 8 z^2 + 8 z^4);
pcrit[z_, {a_, b_, c_}] := 16 a z^4 - 16 Sqrt[2] I c z^3 + 4 (a - 3 b) z^2 + 2 (a - b);
onArc["H12", z_] := Module[{x = Re[N[z, 60]], y = Im[N[z, 60]]}, Abs[y^2 - x^2 - 1/2] < 10^-30 && y < 0];
onArc["H4", z_] := Module[{x = Re[N[z, 60]], y = Im[N[z, 60]]}, Abs[y^2 - x^2 - 1/2] < 10^-30 && y > 0];
onArc["H6", z_] := Abs[Im[N[z, 60]]] < 10^-30;
distArc["H6", z_] := Abs[Im[N[z, 20]]];
distArc[nm_, z_] := Abs[Im[N[z, 20]]^2 - Re[N[z, 20]]^2 - 1/2];
poleQ[z_] := Abs[N[z (1 + 2 z^2), 40]] < 10^-25;   (* the three poles of t: zeta = 0, -+i/Sqrt[2] *)
phi0 = <|"H12" -> -I Pi, "H4" -> I Pi, "H6" -> 0|>;
dirs = {{1, 0, 1/4}, {1, 1/2, -1/8}};
T0 = AbsoluteTime[];
Do[Module[{crit, cand},
   Print["--- direction (a, b, c) = ", d, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
   check["a != 0; a+b+2c = " <> ToString[d[[1]] + d[[2]] + 2 d[[3]]] <> " > 0; a+b-2c = " <> ToString[d[[1]] + d[[2]] - 2 d[[3]]] <> " > 0",
    d[[1]] != 0 && d[[1]] + d[[2]] + 2 d[[3]] > 0 && d[[1]] + d[[2]] - 2 d[[3]] > 0];
   crit = z /. NSolve[pcrit[z, d] == 0, z, WorkingPrecision -> 60];
   Do[check[nm <> ": no critical point of t on the arc (" <> ToString[Length[crit]] <> " critical points; smallest distance to the arc " <>
      ToString[N[Min[distArc[nm, #] & /@ crit], 4]] <> ")", NoneTrue[crit, onArc[nm, #] &]], {nm, {"H12", "H4", "H6"}}];
   cand = Join[
     z /. NSolve[Numerator[Together[tZ[z, d] - tZ[-z, d]]] == 0, z, WorkingPrecision -> 60],
     z /. NSolve[{Numerator[Together[tZ[z, d] - tZ[w, d]]] == 0, w^2 + 1 + z^2 == 0}, {z, w}, WorkingPrecision -> 60]];
   Do[Module[{on = Select[cand, onArc[nm, #] &], fin},
      fin = Select[on, ! poleQ[#] &];
      check[nm <> ": no double point of the image curve on the truncated arc (" <> ToString[Length[cand]] <>
        " candidates, " <> ToString[Length[on]] <> " of them on the arc, " <> ToString[Length[on] - Length[fin]] <>
        " of those the far-field pole of t with t = Infinity, leaving " <> ToString[Length[fin]] <> " with finite t)",
       Length[fin] == 0]], {nm, {"H12", "H4", "H6"}}];
   Do[Module[{q0 = Exp[phi0[nm]/4], zy, fn, ys},
      zy = (q0 y - 1/(q0 y))/2;
      fn = Numerator[Together[tZ[zy, d] - tZ[zy /. y -> 1/y, d]]];
      ys = y /. NSolve[fn == 0, y, WorkingPrecision -> 60];
      check[nm <> ": embedded - the only positive real y = e^(psi/4) with t(psi) = t(-psi) is y = 1",
       AllTrue[ys, (Abs[Im[#]] > 10^-30 || Re[#] <= 0 || Abs[# - 1] < 10^-30) &]]], {nm, {"H12", "H4", "H6"}}]],
  {d, dirs}];
check["no cusp: Lambda'(zeta) = 0 only at zeta = 0, -+i/Sqrt[2], the poles of t", Sort[z /. Solve[D[lZ[z], z] == 0, z]] === Sort[{0, -I/Sqrt[2], I/Sqrt[2]}]];
check["at zeta = infinity: Lambda t^4 -> -a^4/64", Limit[lZ[z] tZ[z, {a, b, c}]^4, z -> Infinity] === -a^4/64];
Print["done in ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
