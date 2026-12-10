(* ::Package:: *)
(* e6-def.wl -- the E6 definitions for the validated tracker (group data, family, labels, conventions).  Everything type-specific
   lives here; vt-arith.wl, vt-wall.wl and vt-core.wl are rank-generic.
   Group data: G:/My Drive/Projects/TypeECRC/scripts/data/e6/e6-group-data.m (read only).  Conventions: x_j = <alpha_j, X>,
   X(t) = xi + t d, <alpha_j, xi> = -2 pi i marks_j/24, dd = {1,1,1,2,3,4}; Lambda = Y_3(X) - Y_3(X') (node nu = 3, the trivalent
   node; orbit sizes 27, 216, 720, 216, 27, 72).  Labels (order of route2-track.m / track5.m / the classes agent):
   {2, 2'', 2', 1, 1', 1'', 3}; walls (root coordinates, m): 2: alpha_6; 2'': alpha_2; 2': alpha_4; 1: theta (m = -1); 1': alpha_5;
   1'': alpha_1; 3: alpha_3.  D(Lambda; t) = 2916 prod_b (Lambda - u_b(t)), a_m(t) = sum_{|M| <= 284 - 38 m} B_{m,M} e^{M t}. *)
$VTDefDir = DirectoryName[$InputFileName];
(* bundle-local data files are preferred (a SLURM bundle carries data/e6-group-data.m, data/e6-ref.m, data/e6-trackevents.m, data/e6-start.m) *)
$VTDefGroupFile = If[FileExistsQ[$VTDefDir <> "data/e6-group-data.m"], $VTDefDir <> "data/e6-group-data.m", Global`pkgData <> "/e6/e6-group-data.m"];   (* package: laptop fallback replaced by the shared package data *)
$VTDefTrackFile = Global`pkgSP <> "/route2/track/route2-track.m";   (* package: scratchpad path replaced by pkgSP *)
VTDefLabels = {"2", "2''", "2'", "1", "1'", "1''", "3"};
VTDefWalls = {{{0, 0, 0, 0, 0, 1}, 0}, {{0, 1, 0, 0, 0, 0}, 0}, {{0, 0, 0, 1, 0, 0}, 0}, {{1, 2, 3, 2, 1, 2}, -1}, {{0, 0, 0, 0, 1, 0}, 0}, {{1, 0, 0, 0, 0, 0}, 0}, {{0, 0, 1, 0, 0, 0}, 0}};
VTDefGroup[] := Module[{gd = Get[If[FileExistsQ[$VTDefGroupFile], $VTDefGroupFile, $VTDefDir <> "data/e6-group-data.m"]]},
   <|"Cart" -> ("Cart" /. gd), "qxi" -> -("marks" /. gd)/24, "dd" -> {1, 1, 1, 2, 3, 4}, "nu" -> 3, "labels" -> VTDefLabels, "walls" -> VTDefWalls|>];
VTDefLead[] := 2916;
(* the exponent bound of the coefficient a_m(t) = sum_{|M| <= K_m} B_{m,M} e^{M t}: a_m = (-1)^m sum_{n in S, n_3 >= m} c_n binom(n_3, m)
   Y_3^(n_3 - m) prod_{i != 3} Y_i^n_i, S = {n : 2 rho - sum n_i omega_i in Q_+} (triangular support of Disc in the orbit sums), and
   along X(t) the monomial Y^n has |M| <= <sum n_i omega_i, dd>; so K_m = max_{n in S, n_3 >= m} <sum n_i omega_i, dd> - m <omega_3, dd>
   (computed by VTDefKmCompute[] from the group data; kbound.wls).  For E6: {284, 246, 208, 169, 129, 88, 46, 0} = the sums of the
   7 - m largest levels of the critical values (38, 38, 39, 40, 41, 42, 46), i.e. the bound is sharp. *)
VTDefKmCompute[] := Module[{gd = Get[$VTDefGroupFile], cart, pos, fw, rho2, dd = {1, 1, 1, 2, 3, 4}, nmax, S, w3},
   {cart, pos} = {"Cart", "posRoots"} /. gd; fw = Inverse[cart]; rho2 = Total[pos]; w3 = fw[[3]] . dd;
   nmax = Table[Floor[Min[rho2/fw[[i]]]], {i, 6}];
   S = Select[Tuples[Range[0, #] & /@ nmax], Module[{v = rho2 - # . fw}, AllTrue[v, IntegerQ[#] && # >= 0 &]] &];
   Table[Max[(# . fw . dd) & /@ Select[S, #[[3]] >= m &]] - m w3, {m, 0, 7}]];
$VTDefKmList = {284, 246, 208, 169, 129, 88, 46, 0};
VTDefKm[m_] := $VTDefKmList[[m + 1]];
VTDefDegree = 7;
(* machine-precision start points of the seven critical points at a real t (non-rigorous predictors only): from the small file
   data/e6-start.m if present (made by make-start.wls), else from the stage-1 track *)
VTDefStart[t_] := Module[{f = $VTDefDir <> "data/e6-start.m", samp, j},
   samp = If[FileExistsQ[f], Get[f], Association[Get[$VTDefTrackFile]]["samples"][[All, {1, 2, 3}]]];
   j = First[Ordering[Abs[N[samp[[All, 1]]] - N[t]], 1]];
   Table[VTWCont[samp[[j, 1]], t, b, N[samp[[j, 3, b]]], MachinePrecision]["x"], {b, 7}]];

(* ============================== tracker definitions ============================== *)
(* clusters at t = 0: D(Lambda; 0) = 2916 (Lambda - 2)^4 (Lambda + 2)^3; first-order slopes u_b = Lambda0 + l_b t + O(t^2)
   (stage-1 track, from the group data; they are re-derived rigorously as the roots of the edge polynomials by vtrack-start) *)
VTDefClusters = {<|"Lambda0" -> -2, "labels" -> {1, 2, 3}, "k" -> 3|>, <|"Lambda0" -> 2, "labels" -> {4, 5, 6, 7}, "k" -> 4|>};
VTDefSlopes = {9.1102725 I, -18.2871871 I, -32.8230855 I, -372.1469873 I, 71.9862967 I, 29.0580935 I, 11.4558441 I};
VTDefPairs = Flatten[Table[{a, b}, {a, 7}, {b, a + 1, 7}], 1];
(* the canonical taut strings (agent classes, e6classes-fix3.wl): obstacle j:n = ell_j + 2 pi i n, j = label index;
   start jo:nb, far end Im = pi k0; bends valid on [5/4, 20] (side +1 = obstacle to the left of the directed string) *)
VTDefStrings = {
   <|"label" -> "2", "jo" -> 1, "nStart" -> 0, "k0" -> 1, "canon" -> {{{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "2''", "jo" -> 2, "nStart" -> 1, "k0" -> 1, "canon" -> {{{1, 0}, -1}, {{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "2'", "jo" -> 3, "nStart" -> 1, "k0" -> 1, "canon" -> {{{1, 0}, -1}, {{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "1", "jo" -> 4, "nStart" -> 0, "k0" -> 0, "canon" -> {{{5, -2}, 1}}|>,
   <|"label" -> "1'", "jo" -> 5, "nStart" -> 0, "k0" -> 0, "canon" -> {{{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>,
   <|"label" -> "1''", "jo" -> 6, "nStart" -> 0, "k0" -> 0, "canon" -> {{{1, -1}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>,
   <|"label" -> "3", "jo" -> 7, "nStart" -> 0, "k0" -> 0, "canon" -> {{{1, -1}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>};
VTDefCanonFrom = 5/4;
(* the classes agent's numerical early events (for comparison), and the stage-1 same-argument events *)
VTDefClassesEarly = <|
   "2" -> {{0.028684375, "insert", {4, 1}, 1}, {0.365, "insert", {5, 0}, -1}, {0.5025, "insert", {5, -1}, -1}, {0.5025, "insert", {4, 2}, 1}, {0.61, "insert", {4, 3}, 1}, {1.105, "insert", {5, -1}, 1}},
   "2''" -> {{0.026184375, "insert", {4, 1}, 1}, {0.033684375, "insert", {1, 0}, -1}, {0.365, "insert", {5, 0}, -1}, {0.5025, "insert", {5, -1}, -1}, {0.5025, "insert", {4, 2}, 1}, {0.61, "insert", {4, 3}, 1}, {1.105, "insert", {5, -1}, 1}},
   "2'" -> {{0.026184375, "insert", {4, 1}, 1}, {0.038684375, "insert", {1, 0}, -1}, {0.365, "insert", {5, 0}, -1}, {0.5025, "insert", {5, -1}, -1}, {0.5025, "insert", {4, 2}, 1}, {0.61, "insert", {4, 3}, 1}, {1.105, "insert", {5, -1}, 1}},
   "1" -> {{0.765, "insert", {5, -2}, 1}},
   "1'" -> {{0.068684375, "insert", {4, 1}, 1}, {0.5025, "insert", {5, -1}, -1}, {0.5025, "insert", {4, 2}, 1}},
   "1''" -> {{0.088684375, "insert", {4, 1}, 1}, {0.198684375, "insert", {1, -1}, -1}, {0.43, "insert", {5, -1}, -1}, {0.61, "insert", {4, 2}, 1}},
   "3" -> {{0.096184375, "insert", {4, 1}, 1}, {0.193684375, "insert", {1, -1}, -1}, {0.43, "insert", {5, -1}, -1}, {0.61, "insert", {4, 2}, 1}}|>;
(* stage-1 track: {t, inner, outer, direction(sign of sin(arg u_a - arg u_b) after, a < b in label order)} *)
VTDefTrackEvents := VTDefTrackEvents = If[FileExistsQ[$VTDefDir <> "data/e6-trackevents.m"], Get[$VTDefDir <> "data/e6-trackevents.m"],
    Module[{tr = Association[Get[$VTDefTrackFile]]}, {#["t"], #["pair"], #["inner"], #["outer"], #["direction"]} & /@ tr["events"]]];
(* ---------- non-rigorous start guesses ---------- *)
(* the continued logs at real t: the stage-1 track (|u|, unwrapped args = the continued logs from the principal branch at 1e-4,
   which coincide with the classes convention: principal at 1/1000), carried to t along the numerical roots of D *)
$VTDefRef := $VTDefRef = Module[{f = $VTDefDir <> "data/e6-ref.m", plot},
    plot = If[FileExistsQ[f], Get[f], Association[Get[$VTDefTrackFile]]["plot"]];   (* rows {t, log|u_b| (7), unwrapped arg u_b (7)} *)
    Map[{#[[1]], #[[2 ;; 8]] + I #[[9 ;; 15]]} &, plot]];
(* start guesses: from the reference sample below t, stepped along the numerical roots with a LINEAR PREDICTOR (the C pair 1, 3
   is only e^{-t/2} apart but moves 38 dt per step: nearest-root matching without a predictor can swap or merge them) *)
VTDefLGuess[t_, p_: 40] := Module[{ref = $VTDefRef, j, t0, t1, L0, L1, L, Lp, vel, steps, h},
   j = Max[1, LengthWhile[ref[[All, 1]], # <= t &]]; j = Min[j, Length[ref] - 1];
   {t0, L0} = ref[[j]]; {t1, L1} = ref[[j + 1]];
   vel = (L1 - L0)/(t1 - t0);                         (* the continued logs are continuous: no 2 pi jumps in the table *)
   steps = Max[1, Ceiling[Abs[t - t0]/0.002]]; h = (t - t0)/steps;
   L = N[L0, p];
   Do[Module[{ts = SetPrecision[t0 + h k, p + 30], rts, lr, pred},
      rts = VTCore`VTCRootsNum[ts, p]; lr = Log[rts];
      pred = L + h vel;
      Lp = L;
      L = Table[First[SortBy[Table[lr[[i]] + 2 Pi I Round[(Im[pred[[b]]] - Im[lr[[i]]])/(2 Pi)], {i, Length[lr]}], Abs[# - pred[[b]]] &]], {b, 7}];
      If[k > 1, vel = (L - Lp)/h]],
    {k, 1, steps}];
   If[Length[Union[Round[N[Re[L]], 10^-12] + I Mod[Round[N[Im[L]], 10^-12], N[2 Pi]]]] < 7, Print["VTDefLGuess: WARNING two labels on one root at t = ", N[t]]];
   L];
