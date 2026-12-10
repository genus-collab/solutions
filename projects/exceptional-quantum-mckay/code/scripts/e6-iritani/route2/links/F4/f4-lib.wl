(* f4-lib.wl -- agent F4 (rigour-review link F4): shared definitions for f4-a.wls and f4-b.wls.
   Question: are item 4's discriminant D(Lambda; t) = Disc(Y_1, Y_2, Y_3 - Lambda, Y_4, Y_5, Y_6)(X(t)) (lr4/asym, built on trop-lib.wl)
   and the tracker's polynomial (tracker-v3/data/e6-coef.m, exact form coefcert/data/e6-coef-exact.m) the SAME polynomial in (Lambda, t)?
   Everything here is exact (integers, rationals, Z[zeta72] coordinate vectors, residues modulo primes).
   Inputs: copies in inputs/ (hashes pinned below); item 4's own code is loaded read-only from route2/lr4/asym/asym-lib.wl
   (which loads route2/lr/trop/trop-lib.wl and data/trop-levi.m). *)

f4Dir = Global`pkgSP <> "/route2/links/F4/";
f4In = f4Dir <> "inputs/";
f4R2 = Global`pkgSP <> "/route2/";
f4Item4Lib = f4R2 <> "lr4/asym/asym-lib.wl";
f4LoadItem4[] := Global`pkgGet[f4Item4Lib];

(* ---------- checks ---------- *)
f4T0 = AbsoluteTime[];
ftm[] := "   [" <> ToString[Round[AbsoluteTime[] - f4T0, 0.1]] <> " s]";
fsec[s_] := (Print[""]; Print["=== ", s, ftm[]]);
fPass = 0; fFail = 0; fCtl = 0; fCtlSeen = 0;
fchk[l_, c_, info_ : ""] := Module[{ok = TrueQ[c]}, If[ok, fPass++, fFail++];
   Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "   {" <> ToString[info] <> "}"]]; ok];
fctl[l_, det_, info_ : ""] := Module[{ok = TrueQ[det]}, fCtl++; If[ok, fCtlSeen++; fPass++, fFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l, If[info === "", "", "   {" <> ToString[info] <> "}"]]; ok];
fSummary[] := (fsec["SUMMARY"];
   Print["  checks: ", fPass, " passed, ", fFail, " failed;  controls: ", fCtlSeen, " of ", fCtl, " detected;  run time ", Round[AbsoluteTime[] - f4T0, 0.1], " s"];
   Print[If[fFail == 0 && fCtlSeen == fCtl, "ALL CHECKS PASSED", "SOME CHECKS FAILED"]]);
sha[f_] := IntegerString[FileHash[f, "SHA256"], 16, 64];

(* ---------- pinned inputs ---------- *)
f4Pinned = <|
   "e6-coef-tracker.m" -> "894ab35842c105b5bfea4ab41d985a28c852f4c7819690b1570bc5d31fd047e2",   (* tracker-v3/data/e6-coef.m: the balls every job uses *)
   "e6-coef-exact.m" -> "2c62a7e9be2b654492db00746c47838b07c6af1eefa8f4d3c93f00e6cc3adcae",     (* tracker-v3/coefcert/data: exact B_{m,M} *)
   "e6-disc-exact.m" -> "7518f3014f40619c3614a5d6ae9ae9000489cd7abb1b383ae39d2ff4d9d8e210",     (* tracker-v3/coefcert/data: exact Disc in the Y_i *)
   "e6-def-tracker.wl" -> "dc2c1b61fd88e527d610d5b153a7b4dd7ead83a72501a4baab1672a0822fae22",   (* tracker-v3/e6-def.wl *)
   "asym-bounds-t5.m" -> "e2788011242aaa09b2a54d491903658c27c990da1fe99f7e6dbd7149cde1e58f",    (* item 4's bounds file used by the assembler *)
   "e6-group-data-tracker.m" -> "7dcd1b6d595930c9ab5c96efabde8c20061abd1d6e865a1e3df082256f220522",
   "data/e6-group-data.m" -> "7dcd1b6d595930c9ab5c96efabde8c20061abd1d6e865a1e3df082256f220522",  (* coefcert's copy (rigour/coef/data) *)
   "e6-group-data-G.m" -> "7db9d3909632afca17a3260365cd8dd76ddfaed9b27e517a836065b6b4ce5565",     (* G:/.../scripts/data/e6/e6-group-data.m (item 4) *)
   "e6lie-coefcert.wl" -> "642833c5c002324da52a625f3495f45a0f6c5eac7f5517cff63451b49a451738"|>;
f4Item4Pinned = <|
   f4R2 <> "lr/trop/trop-lib.wl" -> "469939a6a44624e24bdf4308e9dd3b2c276064b6f5c7c91fec2367860f1129f9",
   f4R2 <> "lr/trop/data/trop-levi.m" -> "b29c546f314ca09629996dffb29d92d855a93b367fab58e67c22289856fc944a",
   f4R2 <> "lr4/asym/asym-lib.wl" -> "e61cbadf7f2941bf091735d40fa0a2252d1c27139c3a9817fbc5c18a70ab78c0",
   f4R2 <> "lr4/asym/asym-match.wl" -> "fe8ccea37b396b4da3ac4109dcb27742cc8c9fd98c5f90f917071b7ee5a0879f"|>;
f4CheckHashes[] := (
   KeyValueMap[Function[{k, h}, Module[{hh = sha[f4In <> k]}, fchk["hash of inputs/" <> k <> " = " <> StringTake[h, 8] <> "...", hh === h, If[hh === h, "", hh]]]], f4Pinned];
   KeyValueMap[Function[{k, h}, Module[{hh = sha[k]}, fchk["hash of item 4 file " <> StringReplace[k, f4R2 -> "route2/"] <> " = " <> StringTake[h, 8] <> "...", hh === h, If[hh === h, "", hh]]]], f4Item4Pinned]);

(* ---------- Z[zeta72]: coordinate vectors in the power basis 1, zeta, .., zeta^23, Phi_72 = x^24 - x^12 + 1 ---------- *)
(* reduction: x^d = x^(d-24) x^24 == x^(d-12) - x^(d-24) for d >= 24, applied from the top degree down *)
cycRed[v_List] := Module[{c = PadRight[v, Max[Length[v], 24]], n},
   n = Length[c];
   Do[If[c[[d + 1]] =!= 0, c[[d - 11]] += c[[d + 1]]; c[[d - 23]] -= c[[d + 1]]; c[[d + 1]] = 0], {d, n - 1, 24, -1}];
   Take[c, 24]];
cycMul[a_, b_] := cycRed[ListConvolve[a, b, {1, -1}, 0]];
cycOne = UnitVector[24, 1];
cycZ[e_] := cycRed[UnitVector[72, Mod[e, 72] + 1]];                       (* zeta72^e *)
emb24[b8_] := Module[{v = ConstantArray[0, 24]}, v[[3 Range[0, 7] + 1]] = b8; v];   (* zeta24^l = zeta72^(3 l), 3 l <= 21 *)
conj72[v_] := cycRed[Module[{wv = ConstantArray[0, 72]}, Do[wv[[Mod[-j, 72] + 1]] += v[[j + 1]], {j, 0, 23}]; wv]];  (* zeta -> zeta^-1 *)

(* ---------- item 4's exponents along its line ---------- *)
(* for c in W omega_i (item 4's orbs, root coordinates) and x = xiv + t ddv:  e^{<c, X(t)>} = zeta72^e q^f,
   e = 72 <c, xiv>/(2 pi i), f = 3 <c, ddv>, q = e^{t/3}; both must be integers *)
f4EF[xiv_, ddv_] := Module[{res},
   res = Table[Map[Function[c, {72 (c . xiv)/(2 Pi I), 3 (c . ddv)}], orbs[[i]]], {i, 6}];
   If[! AllTrue[Flatten[res], IntegerQ], Print["f4EF: non-integer exponent"]; $Failed, res]];
