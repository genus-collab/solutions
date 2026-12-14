(* Run from the package root using math -script verify.wls *)
$HistoryLength = 0;
assert[condition_, message_] := If[!TrueQ[condition], Print["FAIL ", message]; Exit[1]];
Print[$Version];
assert[$VersionNumber >= 13.2, "Requires Mathematica 13.2 or newer"];
primes = {536870909,536870879,536870869,536870849,536870839,
          536870837,536870819,536870813,536870791,536870779};
assert[AllTrue[Append[primes,536870767],PrimeQ] && DuplicateFreeQ[Append[primes,536870767]] &&
  Times@@primes > 2^267, "CRT primes"];
entries = Import["data/stencil.tsv","Table"];
u = Flatten[Import["data/norm-witness.txt","Table"]];
assert[Dimensions[entries] == {870,5} && Length[u] == 248 && Min[u]>0 &&
  VectorQ[u,IntegerQ] && MatrixQ[entries,IntegerQ], "stencil or witness"];
limits = {3,12,40,21,10,5,2,7,1};
rows = ConstantArray[0,248];
Do[
  {i,j,c,a,b} = entry;
  rows[[i+1]] += (c limits[[a+1]] limits[[b+1]])^2 u[[j+1]],
  {entry,entries}];
bound = Total[Ceiling[2^24 rows/u]]/2^24;
assert[bound < 536 && (536-8+240)/120 < (253/100)^2, "norm bound"];
assert[Max[CoefficientList[Expand[(1+t)^8 (1+253 t/100+t^2)^120],t]] < 2^266,
  "coefficient majorant"];
Print["Coefficient certificate passed. Frobenius bound ",bound];
folder = Environment["E8_CHECK_FOLDER"];
If[StringQ[folder] && StringLength[folder]>0,
  Get["ExteriorCharacters.wl"];
  E8Open[folder];
  assert[ExteriorCharacter[1] === x[7], "first character"];
  assert[ExteriorCharacter[2] === x[6]+x[7], "second character"];
  assert[ExteriorCharacter[3] === x[5]-x[7]+x[7]^2, "third character"];
  assert[ExteriorCoefficient[6,{3,0,0,0,0,0,0,0}] === -1, "sixth character"];
  Print["Binary readback passed for ",folder];
];
Print["E8_CHECK_OK"];
Exit[0];

