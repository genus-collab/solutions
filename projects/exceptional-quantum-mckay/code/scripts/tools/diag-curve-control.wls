#!/usr/bin/env wolframscript
(* diag-curve-control.wls : why the tau-shift control of e6lg-curve.wls does not separate in every direction.
   For each test direction and each branch it prints |L_alpha(tau)| and the change |L_alpha(tau(1+delta)) - L_alpha(tau)|
   for delta = 10^-6 and 10^-3, against the matching tolerance 10^-12. *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
E6DIR = pkgRoot <> "/data/e6";
jets = Association["results" /. Get[E6DIR <> "/e6-jets-NJ6.m"]];
irrNames = {"1", "1'", "1''", "2", "2'", "2''", "3"};
tv = {t1, t2, t3, t4, t5, t6}; prec = 80;
Lnum[al_, tau_] := N[((jets[irrNames[[al]]]["L"]) /. rh -> Exp[I Pi/3]) /. Thread[tv -> tau], prec];
dirs = {{1, -2, 3, 1, -1, 2}/7, {2, 1, -1, 3, 2, -2}/9, {-1, 3, 2, -2, 1, 1}/8};
eps = 10^-3;
Do[Module[{tau = eps dirs[[k]]},
   Print["direction ", k, " = ", InputForm[dirs[[k]]]];
   Do[Module[{L0 = Lnum[al, tau], d6 = Lnum[al, tau (1 + 10^-6)] - Lnum[al, tau], d3 = Lnum[al, tau (1 + 10^-3)] - Lnum[al, tau]},
      Print["   branch ", irrNames[[al]], ":  |L| = ", ScientificForm[N[Abs[L0], 4]],
        "   |dL| at delta = 1e-6: ", ScientificForm[N[Abs[d6], 4]],
        "   at delta = 1e-3: ", ScientificForm[N[Abs[d3], 4]],
        If[Abs[d6] < 10^-12, "   <- below the 1e-12 tolerance", ""]]], {al, 7}]], {k, 3}];
