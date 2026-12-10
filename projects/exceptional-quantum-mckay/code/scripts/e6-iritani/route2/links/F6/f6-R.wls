(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* f6-R.wls -- agent F6 (links): EXACT recomputation of R(Q) (rays 0..6 x thimbles {1, 1', 1'', 3, 2, 2', 2''}) from
   (i)   the exact orbifold-point data of stage 1 (op: Phi_*(k), m_beta, omega_+-; re-derived / re-checked here exactly),
   (ii)  the CERTIFIED data of the final tracker run (route2/vtrack/final-out, copied byte-identically to cert/): the start regime
         (straight strings and the principal branch as t -> 0+), every certified string event (inserts, the t* group inserts) in
         certified order, the bend lists at every task boundary, the switch at 5/4 to the canonical lists, the fixed pieces to 6,
         and the link at t1 = 5 to item 4 (lifts N),
   (iii) the rules of the taut-string formulation (header of the report): string events re-represent the SAME homotopy class;
         same-argument events are not string events; the level-k thimble is the level-k0 one shifted by (k - k0)/2 lifts (factor
         Q^(k - k0)); the canonical thimble is normalised by a positive tail coefficient A, the far-lift thimble with root beta has
         A = <beta, v>/6, hence T^(k)_beta = sign<beta, v> Q^(k - k0) T_b.
   R[k, b] = m_beta(k, b) * sign(<beta(k, b), v>) * Q^(k - kStart(b)),  beta(k, b) = the root of Phi_*(k) carrying label b,
   kStart(b) = sigma_jo + 2 nStart (certified level of the start vertex at t -> 0+), applied to the class reached at 5/4.
   Exact arithmetic only (rationals, integers, symbols); the ball checks of part E use vt-arith.wl (certified ball arithmetic).
   Controls: every alteration of the data must change the computed R or be refused.  Output: data/f6-R-result.m.            *)
t00 = AbsoluteTime[];
SCR = Global`pkgSP <> "/";
F = SCR <> "route2/links/F6/";
OUTD = SCR <> "route2/vtrack/final-out/";
TRD = SCR <> "route2/vtrack/final/trule/tracker-v3/";
npass = 0; nfail = 0; nctl = 0; nctlOK = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlOK++; Print["PASS  CONTROL detected: ", name, "  ", info],
     nfail++; Print["FAIL  CONTROL NOT detected: ", name, "  ", info]]);
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
sec[s_] := Print["\n======== ", s, " ========"];

(* ======================================================================================================== *)
sec["0. INTEGRITY: inputs are byte-identical copies of the certified files; bindings"];
taskNames = Select[FileNames["*", F <> "cert", 1], DirectoryQ];
taskNames = FileNameTake /@ taskNames;
pairs = Join[
   Table[{F <> "cert/" <> d <> "/result.m", OUTD <> "results/" <> d <> "/result.m"}, {d, taskNames}],
   {{F <> "cert/start.m", OUTD <> "results/start.m"}, {F <> "cert/start-theory.m", OUTD <> "results/start-theory.m"},
    {F <> "cert/assembly.m", OUTD <> "results/assembly.m"},
    {F <> "def/e6-def.wl", TRD <> "e6-def.wl"}, {F <> "def/vt-arith.wl", TRD <> "vt-arith.wl"},
    {F <> "def/data/e6-group-data.m", TRD <> "data/e6-group-data.m"}, {F <> "def/data/e6-trackevents.m", TRD <> "data/e6-trackevents.m"},
    {F <> "def/link/asym-match.wl", TRD <> "link/asym-match.wl"}, {F <> "def/link/data/asym-bounds-t5.m", TRD <> "link/data/asym-bounds-t5.m"},
    {F <> "stage1/route2-op.m", SCR <> "route2/op/route2-op.m"}, {F <> "stage1/even-analysis.m", SCR <> "route2/even/data/even-analysis.m"},
    {F <> "stage1/c-check.m", SCR <> "route2/s2/classes/data/c-check.m"}, {F <> "stage1/v-assemble.m", SCR <> "route2/lr/verify/data/v-assemble.m"}}];
chk["0.1 every input is a byte-identical copy of its source (sha256)", Length[taskNames] == 30 && AllTrue[pairs, sha[#[[1]]] === sha[#[[2]]] &],
  ToString[Length[pairs]] <> " files, " <> ToString[Length[taskNames]] <> " task results"];
known = {{"def/e6-def.wl", "dc2c1b61fd88e527d610d5b153a7b4dd7ead83a72501a4baab1672a0822fae22"},
   {"def/data/e6-trackevents.m", "396ed679b57d1c7244602826d4b5a5e9ec5eb593e584cb0e3d055cd31f72936f"},
   {"def/data/e6-group-data.m", "7dcd1b6d595930c9ab5c96efabde8c20061abd1d6e865a1e3df082256f220522"},
   {"def/link/asym-match.wl", "fe8ccea37b396b4da3ac4109dcb27742cc8c9fd98c5f90f917071b7ee5a0879f"},
   {"def/link/data/asym-bounds-t5.m", "e2788011242aaa09b2a54d491903658c27c990da1fe99f7e6dbd7149cde1e58f"}};
chk["0.2 DEF (dc2c1b61), group data, stage-1 event list (396ed679), item 4's asym-match.wl and bounds file have the certified hashes",
  AllTrue[known, sha[F <> #[[1]]] === #[[2]] &]];
as = Global`pkgGet[F <> "cert/assembly.m"];
chk["0.3 the assembly is CERTIFIED on (0, 6]: 204 checks, 0 failed, 13 of 13 controls refused",
  as["certified"] === True && as["checks"] === {204, 0} && as["controls"] === {13, 13} && as["range"] === {0, 6}];
chk["0.4 the assembly bound exactly these DEF, vt-arith.wl, group data and stage-1 event list (its manifest)",
  as["manifest"]["DEF"] === sha[F <> "def/e6-def.wl"] && as["manifest"]["vt-arith.wl"] === sha[F <> "def/vt-arith.wl"] &&
   as["manifest"]["groupData"] === sha[F <> "def/data/e6-group-data.m"] && as["manifest"]["trackEvents"] === sha[F <> "def/data/e6-trackevents.m"]];

Global`pkgGet[F <> "def/vt-arith.wl"];
Global`pkgGet[F <> "def/e6-def.wl"];
labels = VTDefLabels; strs = VTDefStrings; nLab = 7; canon = strs[[All, "canon"]];
st = Global`pkgGet[F <> "cert/start.m"]; th = Global`pkgGet[F <> "cert/start-theory.m"];
jobs = SortBy[Get /@ Table[F <> "cert/" <> d <> "/result.m", {d, taskNames}], #["T1"] &];
chk["0.5 every job result and the start regime carry the assembly's code/coefficient hashes (manifest binding)",
  AllTrue[jobs, Function[j, AllTrue[Keys[j["manifest"]], j["manifest"][#] === as["manifest"][#] &]]] &&
   AllTrue[Keys[st["manifest"]], st["manifest"][#] === as["manifest"][#] &]];
chk["0.6 start-theory: ok, labels identified rigorously (part B), bound to this start.m (sha256)",
  th["ok"] === True && th["labelsOK"] === True && th["startSha"] === sha[F <> "cert/start.m"], ToString[th["checks"]]];

(* ======================================================================================================== *)
sec["A. CLASS TRANSPORT: the certified string events applied to the straight strings at t = 1/1000"];
nsReal = strs[[All, "nStart"]]; k0s = strs[[All, "k0"]]; jos = strs[[All, "jo"]];
chk["A0 the strings are indexed by their own label (jo = 1..7 in the order 2, 2'', 2', 1, 1', 1'', 3)", jos === Range[7] && strs[[All, "label"]] === labels];
kStartOf[sig_, ns_] := Table[sig[[jos[[s]]]] + 2 ns[[s]], {s, nLab}];
kStart = kStartOf[st["sigma"], nsReal];
chk["A1 start regime: ok, R = 1/500, certified on (0, 1/1000], strings straight (empty bend lists), 50 checks 0 failed",
  st["ok"] === True && st["R"] === 1/500 && st["tEnd"] === 1/1000 && st["endBends"] === Table[{}, {nLab}] && st["checks"] === {50, 0}];
chk["A1 principal branch as t -> 0+: sigma = (1, -1, -1, 0, 0, 0, 0) (Im ell_b -> pi sigma_b; +2 cluster 0, -2 cluster sign Im V_b)",
  st["sigma"] === {1, -1, -1, 0, 0, 0, 0}];
chk["A2 the start vertex of every string is at level kStart = sigma_jo + 2 nStart = k0 (the far-end level)", kStart === k0s,
  "kStart = " <> ToString[kStart]];
chk["A3 the 30 jobs chain exactly from 1/1000 to 6, all CERTIFIED, tReached = T2",
  Length[jobs] == 30 && jobs[[1, "T1"]] === st["tEnd"] && AllTrue[Range[Length[jobs] - 1], jobs[[#, "T2"]] === jobs[[# + 1, "T1"]] &] &&
   jobs[[-1, "T2"]] === 6 && AllTrue[jobs, #["status"] === "CERTIFIED" && #["tReached"] === #["T2"] &]];
chk["A3 evolve pieces exactly on [1/1000, 5/4], fixed pieces exactly on [5/4, 6] (the switch at 5/4)",
  AllTrue[jobs, If[#["T2"] <= 5/4, #["mode"] === "evolve", #["T1"] >= 5/4 && #["mode"] === "fixed"] &] && MemberQ[jobs[[All, "T2"]], 5/4]];
stringEventsOf[j_] := Select[j["events"], MemberQ[{"insert", "release"}, #["type"]] &];
chk["A3 every recorded event is one of: sameArg, farSwitch (not string events), insert, release",
  AllTrue[Flatten[Table[j["events"][[All, "type"]], {j, jobs}]], MemberQ[{"sameArg", "farSwitch", "insert", "release"}, #] &],
  ToString[Tally[Flatten[Table[j["events"][[All, "type"]], {j, jobs}]]]]];
(* the event rule: insert on edge e (vertex e -> vertex e + 1, vertex 1 = start): the obstacle becomes bend e on the side it came from;
   a group insert (t*, two-label rule) puts its k obstacles at e .. e + k - 1 in foot order; a release of bend k removes it *)
applyEvent[bl_, e_] := Catch[Module[{ed},
    Which[
     e["type"] === "insert" && KeyExistsQ[e, "simultaneous"],
      ed = e["edge"];
      If[! (ListQ[e["obstacle"]] && ListQ[e["side"]] && Length[e["obstacle"]] == Length[e["side"]] && Length[e["side"]] == e["simultaneous"] &&
          e["simultaneous"] >= 2 && IntegerQ[ed] && 1 <= ed <= Length[bl] + 1), Throw[{bl, False, "malformed group insert"}, "ev"]];
      {Join[Take[bl, ed - 1], Transpose[{e["obstacle"], e["side"]}], Drop[bl, ed - 1]], True, ""},
     e["type"] === "insert",
      ed = e["edge"];
      If[! (MatchQ[e["obstacle"], {_Integer, _Integer}] && MemberQ[{1, -1}, e["side"]] && IntegerQ[ed] && 1 <= ed <= Length[bl] + 1),
       Throw[{bl, False, "malformed insert"}, "ev"]];
      {Insert[bl, {e["obstacle"], e["side"]}, ed], True, ""},
     e["type"] === "release",
      If[! (IntegerQ[e["bend"]] && 1 <= e["bend"] <= Length[bl] && bl[[e["bend"], 1]] === e["obstacle"]), Throw[{bl, False, "malformed release"}, "ev"]];
      {Delete[bl, e["bend"]], True, ""},
     True, {bl, False, "not a string event: " <> ToString[e["type"]]}]], "ev"];
(* transport: checked = True also verifies the recorded start/end lists, the bendsBefore of every event and the certified order *)
transport[start_, jobList_, checked_] := Module[{L = start, ok = True, log = {}, bnd = {}, nApplied = 0},
   Do[Module[{se = stringEventsOf[j]},
      If[checked && j["startBends"] =!= L, ok = False; AppendTo[log, "start lists of the piece at " <> ToString[j["T1"]] <> " differ from the running lists"]];
      If[j["mode"] === "fixed",
       If[checked && (se =!= {} || j["startBends"] =!= canon || j["endBends"] =!= canon), ok = False;
        AppendTo[log, "fixed piece at " <> ToString[j["T1"]] <> ": string events or non-canonical lists"]],
       Do[Module[{evs = SortBy[Select[se, #["string"] === labels[[s]] &], #["tlo"] &]},
          If[checked && ! AllTrue[evs, j["T1"] <= #["tlo"] <= #["thi"] <= j["T2"] &], ok = False; AppendTo[log, "event outside its piece"]];
          If[checked && ! AllTrue[Range[Length[evs] - 1], evs[[#, "thi"]] < evs[[# + 1, "tlo"]] &], ok = False;
           AppendTo[log, "string " <> labels[[s]] <> ": order of events not certified in the piece at " <> ToString[j["T1"]]]];
          Do[Module[{r},
             If[checked && Lookup[e, "bendsBefore", L[[s]]] =!= L[[s]], ok = False;
              AppendTo[log, "string " <> labels[[s]] <> ": recorded bendsBefore differs from the running list at t ~ " <> ToString[N[e["tlo"], 8]]]];
             r = applyEvent[L[[s]], e];
             If[! r[[2]], ok = False; AppendTo[log, "string " <> labels[[s]] <> ": " <> r[[3]]]];
             L[[s]] = r[[1]]; nApplied++], {e, evs}]], {s, nLab}]];
      If[checked && j["endBends"] =!= L, ok = False; AppendTo[log, "end lists of the piece ending at " <> ToString[j["T2"]] <> " differ"]];
      AppendTo[bnd, {j["T2"], L}]], {j, jobList}];
   <|"final" -> L, "ok" -> ok, "log" -> log, "bnd" -> bnd, "n" -> nApplied, "at54" -> SelectFirst[bnd, #[[1]] === 5/4 &, {None, None}][[2]]|>];
tr = transport[st["endBends"], jobs, True];
chk["A4 the 28 certified string events, applied by the rule in certified order (pairwise disjoint enclosures per string) to the straight " <>
   "strings, reproduce every recorded bendsBefore, every piece's end lists and the next piece's start lists", tr["ok"] && tr["n"] == 28,
  ToString[tr["n"]] <> " events applied; " <> ToString[tr["log"]]];
Print["  lists at every boundary (t, lists in the order 2, 2'', 2', 1, 1', 1'', 3):"];
Do[Print["    t = ", b[[1]], ": ", b[[2]]], {b, Select[tr["bnd"], #[[1]] <= 5/4 &]}];
chk["A5 the class reached at 5/4 is the canonical one: evolved lists at 5/4 = VTDefStrings canon (e6-def.wl dc2c1b61) for all 7 strings",
  tr["at54"] === canon];
chk["A6 fixed pieces [5/4, 6]: no string event, start and end lists canonical (checked inside A4); item 4 covers t >= 5 with the same lists",
  AllTrue[Select[jobs, #["mode"] === "fixed" &], stringEventsOf[#] === {} && #["startBends"] === canon && #["endBends"] === canon &]];
chk["A7 the assembly's boundary record bendsAt equals the transported lists at every boundary in (0, 5/4] and the canonical lists after",
  Length[as["bendsAt"]] == 30 && AllTrue[as["bendsAt"], Function[b, Which[b[[1]] === 1/1000, b[[2]] === st["endBends"],
       b[[1]] <= 5/4, b[[2]] === SelectFirst[tr["bnd"], #[[1]] === b[[1]] &, {0, None}][[2]], True, b[[2]] === canon]]]];

(* the canonical thimbles of R (classes agent, e6classes.wl / data/e6classes-data.m, the basis of items 1-5) use the same lists *)
cdat = Global`pkgGet[F <> "stage1/e6classes-data.m"]; If[! AssociationQ[cdat], cdat = Association[cdat]];
parseBend[{s_String, side_}] := {ToExpression /@ StringSplit[s, ":"], side};
chk["A8 the classes agent's canonical lists (e6classes-data.m, bends125 and the single piece [5/4, 20]) are exactly VTDefStrings canon",
  AllTrue[Range[nLab], Module[{c = cdat["canon"][labels[[#]]]}, (parseBend /@ c["bends125"]) === canon[[#]] && Length[c["pieces"]] == 1 &&
       c["pieces"][[1, 1 ;; 2]] === {5/4, 20} && (parseBend /@ c["pieces"][[1, 3]]) === canon[[#]]] &]];
AppendTo[pairs, {F <> "stage1/e6classes-data.m", SCR <> "route2/s2/classes/data/e6classes-data.m"}];
chk["A8 e6classes-data.m is a byte-identical copy of the classes agent's file", sha[pairs[[-1, 1]]] === sha[pairs[[-1, 2]]]];

(* ======================================================================================================== *)
sec["B. ORBIFOLD-POINT DATA (stage 1, op) re-derived exactly; labels transported by W from the certified wall labels"];
gd = Global`pkgGet[F <> "def/data/e6-group-data.m"];
cart = "Cart" /. gd; marks = "marks" /. gd; pos = "posRoots" /. gd; fw = Inverse[cart];
vR = {0, -1, 0, -1, 0, -1}; xv = cart . vR;
op = Global`pkgGet[F <> "stage1/route2-op.m"]; If[! AssociationQ[op], op = Association[op]];
ray[k_] := Module[{r = op["rays"][[k + 1]]}, If[AssociationQ[r], r, Association[r]]];
chk["B0 v = -(alpha_2 + alpha_4 + alpha_6) (root coordinates, = op's v), x-coordinates <alpha_j, v> = (1, -2, 3, -2, 1, -2)",
  xv === {1, -2, 3, -2, 1, -2} && op["v"] === vR && AllTrue[Range[0, 6], ray[#]["k"] === # &]];
qk[k_] := (-marks + (2 k + 1) xv)/24;      (* X'_k = xi + s_k v, e^{s_k} = e^{i pi (2k+1)/12}, x-coordinates / (2 pi i) *)
chk["B0 the ray torus points: op's xPrime = 24 q_k, q_k = (-marks + (2k + 1) x(v))/24, k = 0..6", AllTrue[Range[0, 6], ray[#]["xPrime"] === 24 qk[#] &]];
phiStar[k_] := Select[pos, IntegerQ[# . qk[k]] &];
chk["B1 Phi_*(k)^+ = {beta > 0 : <beta, X'_k> in 2 pi i Z} equals op's PhiStarPos, 4 roots (4A1) at even k and 3 (3A1) at odd k",
  AllTrue[Range[0, 6], Sort[phiStar[#]] === Sort[ray[#]["PhiStarPos"]] && Length[phiStar[#]] == If[EvenQ[#], 4, 3] &]];
chk["B1 the roots of each Phi_*(k) are mutually orthogonal", AllTrue[Range[0, 6], AllTrue[Subsets[phiStar[#], {2}], #[[1]] . cart . #[[2]] == 0 &] &]];
(* W action: s_j on x-coordinates q -> q - q_j Cart_j; on roots (root coordinates) beta -> beta - (Cart beta)_j e_j *)
reflQ[q_, j_] := q - q[[j]] cart[[j]];
reflR[b_, j_] := b - (cart . b)[[j]] UnitVector[6, j];
canonT[q_] := ToString[Mod[fw . q, 1], InputForm];   (* a point of T = h / 2 pi i Q^vee *)
With[{qs = Array[zz, 6]},
  chk["B2 the pairing is W-invariant: <s_j beta, s_j X> = <beta, X> (X symbolic, every positive root, j = 1..6)",
   AllTrue[Flatten[Table[Expand[reflR[b, j] . reflQ[qs, j] - b . qs], {b, pos}, {j, 6}]], # === 0 &]]];
orbitWords[q0_] := Module[{seen = <|canonT[q0] -> {q0, {}}|>, frontier = {{q0, {}}}, new},
   While[frontier =!= {}, new = {};
    Do[Do[Module[{q2 = reflQ[fr[[1]], j], c}, c = canonT[q2];
       If[! KeyExistsQ[seen, c], seen[c] = {q2, Append[fr[[2]], j]}; AppendTo[new, seen[c]]]], {j, 6}], {fr, frontier}];
    frontier = new];
   seen];
orbP = orbitWords[qk[0]]; orbM = orbitWords[qk[-1]];
chk["B2 |W.X'_0| = 3240 and |W.X'_{-1}| = 6480 (stabilisers (Z/2)^4 and (Z/2)^3, as start-theory A3)", Length[orbP] == 3240 && Length[orbM] == 6480,
  ToString[{Length[orbP], Length[orbM]}]];
wallOf0 = AssociationThread[labels, VTDefWalls[[All, 1]]];   (* the walls of the labels at the reference points (start-theory A2, B) *)
clusterLabels[k_] := If[EvenQ[k], {"1", "1'", "1''", "3"}, {"2", "2''", "2'"}];
refQ[k_] := If[EvenQ[k], qk[0], qk[-1]];
labelByW[k_, beta_, orb_, wallOf_] := Module[{rec = Lookup[orb, canonT[qk[k]], None], b0, hits},
   If[rec === None || canonT[Fold[reflQ, refQ[k], rec[[2]]]] =!= canonT[qk[k]], $Failed,
    b0 = Fold[reflR, beta, Reverse[rec[[2]]]];             (* w^-1 beta, w q_ref = q_k mod the coroot lattice *)
    hits = Select[clusterLabels[k], MemberQ[{wallOf[#], -wallOf[#]}, b0] &];
    If[Length[hits] == 1 && IntegerQ[b0 . refQ[k]], hits[[1]], $Failed]]];
(* from here on everything is indexed by MY Phi_*(k) (order of the positive-root list); op's file is used only for comparisons *)
myLabels[k_, wallOf_] := Table[labelByW[k, b, If[EvenQ[k], orbP, orbM], wallOf], {b, phiStar[k]}];
myLab = Table[myLabels[k, wallOf0], {k, 0, 6}];
chk["B3 the label of every root of Phi_*(k), transported by W to the reference walls (VTDefWalls; labels certified by start-theory B), " <>
   "is unique, each cluster label occurs once, and the (root, label) pairs equal op's (k = 0..6, comparison)",
  AllTrue[Range[0, 6], ! MemberQ[myLab[[# + 1]], $Failed] && Sort[myLab[[# + 1]]] === Sort[clusterLabels[#]] &&
     Sort[Transpose[{phiStar[#], myLab[[# + 1]]}]] === Sort[Transpose[{ray[#]["PhiStarPos"], ray[#]["labels"]}]] &]];
(* weights: the 27 orbits *)
weightOrbit[mu0_] := Module[{seen = <|ToString[mu0, InputForm] -> mu0|>, frontier = {mu0}, new},
   While[frontier =!= {}, new = {};
    Do[Do[Module[{m2 = reflR[mu, j]}, If[! KeyExistsQ[seen, ToString[m2, InputForm]], seen[ToString[m2, InputForm]] = m2; AppendTo[new, m2]]], {j, 6}], {mu, frontier}];
    frontier = new];
   Values[seen]];
w27a = weightOrbit[fw[[1]]]; w27b = weightOrbit[fw[[5]]];
chk["B4 the weights omega_1, omega_5 have orbits of size 27", Length[w27a] == 27 && Length[w27b] == 27];
pairW[om_, b_] := om . cart . b;
(* the 27 weights of the mu-curve: op identified them EXACTLY with the curve P (prod over the 27 of (e^<omega, X'> - mu) = P(mu, Lambda), sigma = -1;
   the other 27 fails); here: op's sheet list is exactly the W-orbit of omega_1 *)
chk["B4 op's 27 sheets of the mu-curve (exact identity with P, sigma = -1, op S1) are exactly the W-orbit of omega_1", Sort[op["sheets"][[All, 1]]] === Sort[w27a]];
omPM[k_, orb_] := {Select[orb, # . xv == 1 && IntegerQ[# . qk[k] - k/12] &], Select[orb, # . xv == -1 && IntegerQ[# . qk[k] - k/12] &]};
myMfrom[k_, orb_] := Module[{om = omPM[k, orb]}, If[Length[om[[1]]] == 1 && Length[om[[2]]] == 1, Table[-pairW[om[[2, 1]], b], {b, phiStar[k]}], $Failed]];
myM = Table[myMfrom[k, w27a], {k, 0, 6}];
Do[Module[{om = omPM[k, w27a], ms = myM[[k + 1]], ps = phiStar[k], omP, omM},
   chk["B4 ray " <> ToString[k] <> ": exactly one weight omega_+ (omega_-) of W.omega_1 has <omega, v> = 1 (-1) and e^<omega, X'_k> = e^{i pi k/6} " <>
     "(the sheets of the mu-ray after/before the ray point); both equal op's", Length[om[[1]]] == 1 && Length[om[[2]]] == 1 &&
     om[[1, 1]] === ray[k]["omegaPlus"] && om[[2, 1]] === ray[k]["omegaMinus"]];
   {omP, omM} = {om[[1, 1]], om[[2, 1]]};
   chk["B4 ray " <> ToString[k] <> ": m_beta := -<omega_-, beta>; sum m_beta beta = omega_+ - omega_-; t = 0 sum rule sum m_beta <beta, v> = 2; " <>
     "(root, label, m) triples equal op's (comparison)", ms . ps === omP - omM && ms . (ps . xv) === 2 &&
     Sort[Transpose[{ps, myLab[[k + 1]], ms}]] === Sort[Transpose[{ray[k]["PhiStarPos"], ray[k]["labels"], ray[k]["m"]}]], "m = " <> ToString[ms]];
   chk["B4 ray " <> ToString[k] <> ": omega_+ - omega_- is a root exactly for odd k; exactly " <> If[OddQ[k], "one", "two"] <> " roots carry m != 0",
    If[OddQ[k], MemberQ[Join[pos, -pos], omP - omM] && Count[ms, 0] == 2, ! MemberQ[Join[pos, -pos], omP - omM] && Count[ms, 0] == 2]];
   Print["  ray ", k, ": Phi_*^+ = ", ps, "  labels (by W) ", myLab[[k + 1]], "  m ", ms, "  <beta, v> ", ps . xv]], {k, 0, 6}];
(* B6 the t = 0 family along the ray lines: X'_k + u v lies on the family over Lambda = (-1)^k 2 cosh 6u (exact, Q(zeta_72)[z, 1/z], z = e^u);
   hence on the far lift (u >= 0, ell = i pi k + log(2 cosh 6u)) the tail coefficient of root beta is d<beta, X'>/d ell -> <beta, v>/6 *)
orbW = Table[weightOrbit[fw[[i]]], {i, 6}];
chk["B6 W-orbits of the fundamental weights have sizes 27, 216, 720, 216, 27, 72", Length /@ orbW == {27, 216, 720, 216, 27, 72}];
NC = 72; phi72 = Cyclotomic[NC, zeta];
redZ[p_] := PolynomialRemainder[Expand[p], phi72, zeta];
qxi = -marks/24;
expo[mu_, q_] := Module[{e = NC mu . q}, If[IntegerQ[e], Mod[e, NC], Abort[]]];
Yline[i_, k_] := Total[Table[zeta^expo[mu, qk[k]] z^(mu . xv), {mu, orbW[[i]]}]];
Yxi[i_] := Total[Table[zeta^expo[mu, qxi], {mu, orbW[[i]]}]];
lineOK[k_, sgn_] := AllTrue[Range[6], If[# == 3, redZ[Yxi[3] - Yline[3, k] - sgn (-1)^k (z^6 + z^-6)] === 0, redZ[Yline[#, k] - Yxi[#]] === 0] &];
chk["B6 exact: Y_i(X'_k + u v) = Y_i(xi) (i != 3) and Lambda = Y_3(xi) - Y_3(X'_k + u v) = (-1)^k (e^{6u} + e^{-6u}) identically in u, k = 0..6",
  AllTrue[Range[0, 6], lineOK[#, 1] &]];
ctl["B6-c the same identity with Lambda = -(-1)^k 2 cosh 6u is refused", ! lineOK[0, -1] && ! lineOK[1, -1]];
(* the coefficients c_k(b) = m_beta sign<beta, v> *)
mkCoef[labs_, mlist_, xvv_, mmod_] := Association[Flatten[Table[Module[{ps = phiStar[k]},
      Table[{k, labs[[k + 1, i]]} -> mmod[k, labs[[k + 1, i]], mlist[[k + 1, i]]] Sign[ps[[i]] . xvv], {i, Length[ps]}]], {k, 0, 6}], 1]];
idM[k_, lab_, m_] := m;
coefTab = mkCoef[myLab, myM, xv, idM];
coefFun[tab_] := Function[{k, lab}, Lookup[tab, Key[{k, lab}], 0]];
coef = coefFun[coefTab];
chk["B5 parity: every nonzero coefficient sits at k - kStart(b) even (the ray-k thimble is the level-kStart one shifted by (k - kStart)/2 lifts)",
  AllTrue[Keys[coefTab], Lookup[coefTab, Key[#]] == 0 || EvenQ[#[[1]] - kStart[[First[FirstPosition[labels, #[[2]]]]]]] &]];

(* ======================================================================================================== *)
sec["R. THE RECOMPUTED R(Q) AND THE EXACT COMPARISON"];
colOrder = {"1", "1'", "1''", "3", "2", "2'", "2''"};
sIdx[lab_] := First[FirstPosition[labels, lab]];
computeR[cf_, kSt_, at54_] := Module[{PiK, sym, Rm, resid},
   sym[s_] := If[ListQ[at54] && at54[[s]] === canon[[s]], Tc[labels[[s]]], Tx[labels[[s]], If[ListQ[at54], at54[[s]], "none"]]];
   PiK = Table[Sum[cf[k, labels[[s]]] Q^(k - kSt[[s]]) sym[s], {s, nLab}], {k, 0, 6}];
   Rm = Table[Coefficient[PiK[[k + 1]], Tc[c]], {k, 0, 6}, {c, colOrder}];
   resid = Expand[PiK - Rm . (Tc /@ colOrder)];
   <|"R" -> Rm, "resid" -> resid, "Pi" -> PiK|>];
Rtarget = {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -Q^2, Q^2, 0, 0, 0}, {0, 0, 0, 0, Q^2, 0, 0}, {Q^4, 0, Q^4, 0, 0, 0, 0},
   {0, 0, 0, 0, 0, 0, Q^4}, {-Q^6, 0, 0, Q^6, 0, 0, 0}};
zero77 = ConstantArray[0, {7, 7}];
matchQ[res_] := Expand[res["R"] - Rtarget] === zero77 && res["resid"] === Table[0, {7}];
diffEntries[res_] := Module[{d = Expand[res["R"] - Rtarget]},
   Join[Flatten[Table[If[d[[k + 1, c]] =!= 0, {"ray " <> ToString[k] <> ", col " <> colOrder[[c]] <> ": " <> ToString[res["R"][[k + 1, c]], InputForm] <>
        " (target " <> ToString[Rtarget[[k + 1, c]], InputForm] <> ")"}, {}], {k, 0, 6}, {c, 7}]],
    Select[Table[If[res["resid"][[k + 1]] =!= 0, "ray " <> ToString[k] <> ": a term on a NON-canonical class " <> ToString[res["resid"][[k + 1]], InputForm], Nothing], {k, 0, 6}], StringQ]]];
res0 = computeR[coef, kStart, tr["at54"]];
Print["  recomputed R (rows rays 0..6, columns ", colOrder, "):"];
Do[Print["    ray ", k, ": ", res0["R"][[k + 1]], "   Pi_", k, " = ", res0["Pi"][[k + 1]]], {k, 0, 6}];
Do[chk["R entry (ray " <> ToString[k] <> ", " <> colOrder[[c]] <> ") = " <> ToString[Rtarget[[k + 1, c]], InputForm],
   Expand[res0["R"][[k + 1, c]] - Rtarget[[k + 1, c]]] === 0, ToString[res0["R"][[k + 1, c]], InputForm]], {k, 0, 6}, {c, 7}];
chk["R the recomputed R equals the R used in items 1-5 EXACTLY (all 49 entries) and no ray has a term on a non-canonical class", matchQ[res0]];
va = Global`pkgGet[F <> "stage1/v-assemble.m"];
chk["R it also equals the R stored by items 1-5 (route2/lr/verify/data/v-assemble.m, key R, q -> Q) exactly", Expand[res0["R"] - (va["R"] /. q -> Q)] === zero77];
chk["R det R = 2 Q^18 (exact)", Expand[Det[res0["R"]] - 2 Q^18] === 0];
(* stage-1 form: R = R_even . diag(sigma), sigma_b = sign <beta_k0(b), v> *)
betaOf[k_, lab_] := Module[{p = FirstPosition[myLab[[k + 1]], lab]}, If[MissingQ[p], None, phiStar[k][[p[[1]]]]]];
mOf[k_, lab_] := Module[{p = FirstPosition[myLab[[k + 1]], lab]}, If[MissingQ[p], 0, myM[[k + 1, p[[1]]]]]];
sigmaV = Table[Sign[betaOf[kStart[[sIdx[c]]], c] . xv], {c, colOrder}];
Reven = Table[Module[{k0 = kStart[[sIdx[c]]]}, If[mOf[k, c] == 0, 0, mOf[k, c] Sign[(betaOf[k, c] . xv)/(betaOf[k0, c] . xv)] Q^(k - k0)]], {k, 0, 6}, {c, colOrder}];
ev = Global`pkgGet[F <> "stage1/even-analysis.m"]; If[! AssociationQ[ev], ev = Association[ev]];
cc = Global`pkgGet[F <> "stage1/c-check.m"]; If[! AssociationQ[cc], cc = Association[cc]];
chk["R stage 1: R_even (op's sign convention, far-lift basis B_b) recomputed = agent even's Rsym exactly", Expand[Reven - ev["Rsym"]] === zero77];
chk["R R = R_even . diag(sigma) exactly, sigma_b = sign <beta_k0(b), v> = " <> ToString[sigmaV], Expand[res0["R"] - Reven . DiagonalMatrix[sigmaV]] === zero77];
chk["R (comparison with a NUMERICAL determination) sigma equals the classes agent's sigma = T_b(t0)/B_b(t0) (c-check.m), and its R",
  sigmaV === Lookup[cc["sigma"], colOrder] && Expand[cc["R"] - res0["R"]] === zero77, ToString[cc["sigma"]]];
tailA0 = <|"2" -> 1/3, "2''" -> 1/3, "2'" -> 1/3, "1" -> 1/6, "1'" -> 1/6, "1''" -> 1/6, "3" -> 1/2|>;   (* E6CTailA0, e6classes.wl line 324 *)
chk["R (comparison with the classes agent's MEASURED tail coefficients A0) |A(B_b)| = |<beta_k0(b), v>|/6 = A0(b) for every label",
  AllTrue[colOrder, Abs[betaOf[kStart[[sIdx[#]]], #] . xv]/6 === tailA0[#] &]];

(* ======================================================================================================== *)
sec["D. SAME-ARGUMENT EVENTS (certified list; not an input of the string formulation)"];
saEv = SortBy[Flatten[Table[Select[j["events"], #["type"] === "sameArg" &], {j, jobs}], 1], #["tlo"] &];
refEv = SortBy[Global`pkgGet[F <> "def/data/e6-trackevents.m"], First];
chk["D1 19 certified same-argument events with pairwise disjoint enclosures (certified order), all with certified moduli",
  Length[saEv] == 19 && AllTrue[Range[18], saEv[[#, "thi"]] < saEv[[# + 1, "tlo"]] &] && AllTrue[saEv, TrueQ[#["modCert"]] &]];
chk["D1 the ordered (pair, inner, direction) list equals data/e6-trackevents.m (the 19 stage-1 events, 396ed679)",
  Table[{Sort[labels[[e["pair"]]]], labels[[e["inner"]]], e["dir"]}, {e, saEv}] === Table[{Sort[r[[2]]], r[[3]], r[[5]]}, {r, refEv}]];
Do[Print["    [", N[e["tlo"], 13], ", ", N[e["thi"], 13], "] pair ", labels[[e["pair"]]], " inner ", labels[[e["inner"]]], " n ", e["n"], " dir ", e["dir"]], {e, saEv}];
fsEv = Flatten[Table[Select[j["events"], #["type"] === "farSwitch" &], {j, jobs}], 1];
chk["D2 one far-end switch 1 -> 1' (labels 4 -> 5) at t* in [0.50192924798690, 0.50192924798692]; it coincides with the t* group inserts",
  Length[fsEv] == 1 && fsEv[[1, "from"]] == 4 && fsEv[[1, "to"]] == 5 && fsEv[[1, "tlo"]] > 50192924798690/10^14 && fsEv[[1, "thi"]] < 50192924798692/10^14];
(* the string formulation reads only string events: R with the same-argument / far-switch records permuted or removed is the same *)
jobsNoSA = Map[Append[#, "events" -> Select[#["events"], MemberQ[{"insert", "release"}, #["type"]] &]] &, jobs];
trNoSA = transport[st["endBends"], jobsNoSA, True];
chk["D3 (property of the formulation, not evidence) R recomputed with every sameArg and farSwitch record removed is the same R",
  matchQ[computeR[coef, kStart, trNoSA["at54"]]] && trNoSA["ok"]];

(* ======================================================================================================== *)
sec["E. START: the straight string at t -> 0+ is the stage-1 far-lift path (horizontal Lambda-ray), certified at t = 1/1000"];
eb = st["endBalls"]; Vb = st["slopes"];
piB = bPi[]; piLo = Re[piB[[1]]] - piB[[2]]; piHi = Re[piB[[1]]] + piB[[2]];
(* E1: the asymptotic argument needs distinct Im(V_b / L0) inside each cluster (L0 real) *)
chk["E1 inside each cluster the slopes V_b(0) (certified balls) have pairwise disjoint imaginary parts",
  AllTrue[VTDefClusters, Function[cl, AllTrue[Subsets[cl["labels"], {2}], bUpIm[Vb[[#[[1]]]]] < bLowIm[Vb[[#[[2]]]]] || bUpIm[Vb[[#[[2]]]]] < bLowIm[Vb[[#[[1]]]]] &]]],
  ToString[N[Im[Vb[[All, 1]]], 8]]];
Mlo = Max[bLowRe /@ eb]; Mhi = Max[bUpRe /@ eb];
farBall[k0_] := bAdd[bAdd[bRound[{(Mlo + Mhi)/2, (Mhi - Mlo)/2}], bLogR[50]], bScale[piB, I k0]];
liftRng[x_, y_] := {Floor[Min[x/(2 piLo), x/(2 piHi)]] - 1, Ceiling[Max[y/(2 piLo), y/(2 piHi)]] + 1};
spCheck[s_, pSign_] := Module[{jo = jos[[s]], ns = nsReal[[s]], k0 = k0s[[s]], A, Fb, uB, bandLo, bandHi, cands = {}, inBand = 0, byLeft = 0, bySide = 0, bad = {}, levelOK},
   A = bAdd[eb[[jo]], bScale[piB, 2 I ns]]; Fb = farBall[k0]; uB = bExp[eb[[jo]]];
   levelOK = bUpIm[A] < k0 piLo + piLo/2 && bLowIm[A] > k0 piHi - piHi/2 && bLowRe[bSub[Fb, A]] > 0 && bLowRe[Fb] > Mhi;
   bandLo = Min[k0 piLo, bLowIm[A]]; bandHi = Max[k0 piHi, bUpIm[A]];
   Do[Module[{rg = liftRng[bandLo - bUpIm[eb[[c]]], bandHi - bLowIm[eb[[c]]]]},
      Do[If[{c, n} =!= {jo, ns}, AppendTo[cands, {c, n}]], {n, rg[[1]], rg[[2]]}]], {c, nLab}];
   Do[Module[{o = bAdd[eb[[cn[[1]]]], bScale[piB, 2 I cn[[2]]]], sS, sP},
      If[bUpIm[o] < bandLo || bLowIm[o] > bandHi, Continue[]];
      inBand++;
      If[bUpRe[o] < bLowRe[A], byLeft++; Continue[]];
      sS = bSignIm[bMul[bSub[o, A], bConj[bSub[Fb, A]]]];
      sP = pSign (-1)^k0 bSignIm[bSub[bExp[eb[[cn[[1]]]]], uB]];
      If[! (sS != 0 && sS == sP), AppendTo[bad, {labels[[cn[[1]]]], cn[[2]], sS, sP}], bySide++]], {cn, cands}];
   <|"levelOK" -> levelOK, "candidates" -> Length[cands], "inBand" -> inBand, "byLeft" -> byLeft, "bySide" -> bySide, "bad" -> bad|>];
spRes = Table[spCheck[s, 1], {s, nLab}];
Do[Print["    string ", labels[[s]], ": ", spRes[[s]]], {s, nLab}];
chk["E2 at t = 1/1000, for every string: |Im A - pi k0| < pi/2, and every obstacle in the band between the straight string S_b and the " <>
   "far-lift path P_b (horizontal Lambda-ray from u_b to (-1)^k0 infinity) lies on the same certified side of both (or left of the start): S_b ~ P_b",
  AllTrue[spRes, #["levelOK"] && #["bad"] === {} &], "obstacles in the band per string " <> ToString[spRes[[All, "inBand"]]]];
chk["E2 non-vacuous: own-cluster obstacles at the own level lie in the band for strings 1', 1'' and 2' (4 in all); those left of the start " <>
   "are excluded by Re, the others (string 1'': obstacle 3:0) by the certified side test",
  Total[spRes[[All, "inBand"]]] >= 4 && Total[spRes[[All, "bySide"]]] >= 1 && Total[spRes[[All, "byLeft"]]] + Total[spRes[[All, "bySide"]]] == Total[spRes[[All, "inBand"]]],
  "in band " <> ToString[spRes[[All, "inBand"]]] <> ", by Re " <> ToString[spRes[[All, "byLeft"]]] <> ", by side " <> ToString[spRes[[All, "bySide"]]]];

(* ======================================================================================================== *)
sec["F. LINK AT t1 = 5 (item 4): lifts N, asymMatch re-run on the certified balls"];
bd = Global`pkgGet[F <> "def/link/data/asym-bounds-t5.m"];
chk["F1 item 4's bounds: labels = VTDefLabels, t0 = 5, liftN = (3, 2, 2, 0, 3, 3, 3) in the order 2, 2'', 2', 1, 1', 1'', 3",
  bd["labels"] === labels && bd["t0"] === 5 && Lookup[bd["liftN"], labels] === {3, 2, 2, 0, 3, 3, 3}];
ddA = {1, 1, 1, 2, 3, 4};
chk["F1 marks and dd equal the bounds file's Q_k(t) = e^{i pi marks_k/12 - dd_k t}, r(t) = e^{i pi/8 - t/2} (exact)",
  AllTrue[Range[6], Simplify[(Qv[#] /. bd["QalongD"]) - Exp[I Pi marks[[#]]/12 - ddA[[#]] tt]] === 0 &] && Simplify[(rr /. bd["rAlongD"]) - Exp[I Pi/8 - tt/2]] === 0];
Global`pkgGet[F <> "def/link/asym-match.wl"];
pe = SelectFirst[jobs, #["T2"] === 5 &]; ps = SelectFirst[jobs, #["T1"] === 5 &];
mEnd = asymMatch[bd, 5, pe["endBalls"]]; mStart = asymMatch[bd, 5, ps["startBalls"]];
chk["F2 asymMatch (item 4's, unchanged) ACCEPTS the certified end balls at 5 of [19/4, 5] and start balls of [5, 21/4] (own, others, lift; all 7)",
  TrueQ[mEnd["ok"]] && TrueQ[mStart["ok"]]];
bdW = bd; bdW["liftN"] = Append[bd["liftN"], "1" -> bd["liftN"]["1"] + 1];
ctl["F-c1 wrong lift N (label 1: N + 1): asymMatch refuses the link", ! TrueQ[asymMatch[bdW, 5, ps["startBalls"]]["ok"]]];
bdW2 = bd; bdW2["liftN"] = Append[bd["liftN"], "2''" -> bd["liftN"]["2''"] - 1];
ctl["F-c2 wrong lift N (label 2'': N - 1): asymMatch refuses the link", ! TrueQ[asymMatch[bdW2, 5, ps["startBalls"]]["ok"]]];

(* ======================================================================================================== *)
sec["C. CONTROLS: altered data must change the computed R (or be refused)"];
(* helper: alter the string events of label lab in every job by f (a function of the event list and the job) *)
alterStr[jobsIn_, lab_, f_] := Map[Function[j, Module[{evsAll = j["events"], idx, new},
      idx = Flatten[Position[evsAll, e_ /; AssociationQ[e] && Lookup[e, "string", ""] === lab && MemberQ[{"insert", "release"}, e["type"]], {1}, Heads -> False]];
      If[idx === {}, j, new = f[evsAll[[idx]], j]; Append[j, "events" -> ReplacePart[evsAll, Thread[idx -> new]]]]]], jobsIn];
runCtl[name_, jobsC_, kSt_, cf_] := Module[{trc = transport[st["endBends"], jobsC, False], trk = transport[st["endBends"], jobsC, True], rc},
   rc = computeR[cf, kSt, trc["at54"]];
   ctl[name <> ": the computed R changes", ! matchQ[rc], StringRiffle[Take[diffEntries[rc], UpTo[4]], "; "]];
   Print["      (the checked transport also refuses it: ", ! trk["ok"], If[! trk["ok"], " -- " <> First[trk["log"]], ""], ")"];
   rc];
(* C1 swapped order: the two events of string 2'' in [1/1000, 3/20] (insert 4:1 at 0.0254, insert 1:0 at 0.0315) applied in reverse order *)
swapFirstTwo[evs_, j_] := If[j["T1"] === 1/1000 && Length[evs] == 2,
   {Append[evs[[1]], KeyTake[evs[[2]], {"tlo", "thi", "slo", "shi"}]], Append[evs[[2]], KeyTake[evs[[1]], {"tlo", "thi", "slo", "shi"}]]}, evs];
runCtl["C1 swapped event order (string 2'': 4:1 and 1:0 exchanged)", alterStr[jobs, "2''", swapFirstTwo], kStart, coef];
(* C1b swapped order across pieces: string 3's inserts 1:-1 (0.193) and 5:-1 (0.428) exchanged in time *)
swap3[evs_, j_] := Map[Which[#["obstacle"] === {1, -1}, Append[#, {"tlo" -> 2/5 + 1/100, "thi" -> 2/5 + 1/100}],
     #["obstacle"] === {5, -1} && ! KeyExistsQ[#, "simultaneous"], Append[#, {"tlo" -> 1/5, "thi" -> 1/5}], True, #] &, evs];
jobsC1b = alterStr[jobs, "3", swap3];
(* move the two events to the pieces containing their new times *)
moveEv[jobsIn_] := Module[{allEv = Flatten[Table[Select[j["events"], MemberQ[{"insert", "release"}, #["type"]] &], {j, jobsIn}], 1]},
   Map[Function[j, Append[j, "events" -> Join[Select[j["events"], ! MemberQ[{"insert", "release"}, #["type"]] &],
        Select[allEv, j["T1"] <= #["tlo"] < j["T2"] &]]]], jobsIn]];
runCtl["C1b swapped event order across pieces (string 3: 1:-1 and 5:-1 exchanged)", moveEv[jobsC1b], kStart, coef];
(* C2 flipped side: string 1's insert 5:-2 (t = 0.7632) with side -1 *)
runCtl["C2 flipped side (string 1: 5:-2 inserted with side -1)", alterStr[jobs, "1", Function[{evs, j}, Map[If[#["obstacle"] === {5, -2}, Append[#, "side" -> -#["side"]], #] &, evs]]], kStart, coef];
(* C2b flipped side inside the t* group (string 1': sides of 4:2, 5:-1 exchanged) *)
runCtl["C2b flipped sides in the t* group insert (string 1')", alterStr[jobs, "1'", Function[{evs, j}, Map[If[KeyExistsQ[#, "simultaneous"], Append[#, "side" -> -#["side"]], #] &, evs]]], kStart, coef];
(* C3 wrong lift of an inserted obstacle: string 1''s first insert 4:1 -> 4:2 *)
runCtl["C3 wrong lift (string 1': first insert 4:1 recorded as 4:2)", alterStr[jobs, "1'", Function[{evs, j}, Map[If[#["obstacle"] === {4, 1} && #["tlo"] < 1/10, Append[#, "obstacle" -> {4, 2}], #] &, evs]]], kStart, coef];
(* C3b wrong start lift: 2'' with nStart = 0 (level -1 instead of 1) *)
Module[{kS = kStartOf[st["sigma"], ReplacePart[nsReal, 2 -> 0]], rc},
  rc = computeR[coef, kS, tr["at54"]];
  ctl["C3b wrong start lift (2'': nStart 1 -> 0, kStart = -1): the computed R changes", ! matchQ[rc], StringRiffle[diffEntries[rc], "; "]];
  Print["      (and the level condition A2 fails: kStart = ", kS, " vs k0 = ", k0s, ")"]];
(* C3c wrong branch at t -> 0+: sigma of label 2 flipped (-1 instead of +1) *)
Module[{kS = kStartOf[ReplacePart[st["sigma"], 1 -> -1], nsReal], rc},
  rc = computeR[coef, kS, tr["at54"]];
  ctl["C3c wrong branch as t -> 0+ (sigma_2 = -1): the computed R changes", ! matchQ[rc], StringRiffle[diffEntries[rc], "; "]]];
(* C4 missing event: string 2's insert 5:-1 (side +1, t = 1.104, the hairpin insert) dropped *)
runCtl["C4 missing event (string 2: the insert 5:-1 + at 1.104 dropped)", alterStr[jobs, "2", Function[{evs, j}, Map[If[#["obstacle"] === {5, -1} && #["side"] === 1, Append[#, "type" -> "dropped"], #] &, evs]]], kStart, coef];
(* C4b missing group insert at t* (string 1') *)
runCtl["C4b missing event (string 1': the t* group insert dropped)", alterStr[jobs, "1'", Function[{evs, j}, Map[If[KeyExistsQ[#, "simultaneous"], Append[#, "type" -> "dropped"], #] &, evs]]], kStart, coef];
(* C4c missing first event (string 3: insert 4:1 at 0.0938 dropped) *)
runCtl["C4c missing event (string 3: the first insert 4:1 dropped)", alterStr[jobs, "3", Function[{evs, j}, Map[If[#["obstacle"] === {4, 1}, Append[#, "type" -> "dropped"], #] &, evs]]], kStart, coef];
(* C5 group foot order reversed: string 2 at t-star *)
runCtl["C5 t* group inserted in the wrong foot order (string 2)", alterStr[jobs, "2", Function[{evs, j}, Map[If[KeyExistsQ[#, "simultaneous"], Append[#, {"obstacle" -> Reverse[#["obstacle"]], "side" -> Reverse[#["side"]]}], #] &, evs]]], kStart, coef];
(* C6 an extra (fake) release: string 3 releases its first bend 1:-1 at t = 3/5 *)
Module[{jobsC = jobs, i6 = First[FirstPosition[jobs[[All, "T1"]], 11/20]]},
  jobsC[[i6]] = Append[jobsC[[i6]], "events" -> Append[jobsC[[i6, "events"]], <|"type" -> "release", "string" -> "3", "bend" -> 1, "obstacle" -> {1, -1}, "side" -> -1, "tlo" -> 3/5, "thi" -> 3/5|>]];
  runCtl["C6 an extra release (string 3: bend 1:-1 released at 3/5)", jobsC, kStart, coef]];
(* C7 orbifold data: m of label 3 on ray 6 with the wrong sign *)
Module[{rc = computeR[coefFun[mkCoef[myLab, myM, xv, Function[{k, lab, m}, If[k == 6 && lab === "3", -m, m]]]], kStart, tr["at54"]]},
  ctl["C7 wrong m_beta (ray 6, label 3: sign flipped): the computed R changes", ! matchQ[rc], StringRiffle[diffEntries[rc], "; "]]];
(* C8 orbifold data: the opposite sign convention v -> -v *)
Module[{rc = computeR[coefFun[mkCoef[myLab, myM, -xv, idM]], kStart, tr["at54"]]},
  ctl["C8 tail-coefficient sign convention reversed (v -> -v): the computed R changes", ! matchQ[rc], ToString[Length[diffEntries[rc]]] <> " entries differ"]];
(* C9 labels: the reference walls of 1'' and 3 exchanged -> other labels on the rays *)
Module[{wW = Append[wallOf0, {"1''" -> wallOf0["3"], "3" -> wallOf0["1''"]}], labW, rc},
  labW = Table[myLabels[k, wW], {k, 0, 6}];
  rc = computeR[coefFun[mkCoef[labW, myM, xv, idM]], kStart, tr["at54"]];
  ctl["C9 wrong wall labels (1'' and 3 exchanged at the reference point): the computed R changes", ! matchQ[rc], StringRiffle[Take[diffEntries[rc], UpTo[4]], "; "]];
  ctl["C9 ... and the transported (root, label) pairs no longer equal op's", labW =!= myLab && ! AllTrue[Range[0, 6], Sort[Transpose[{phiStar[#], labW[[# + 1]]}]] === Sort[Transpose[{ray[#]["PhiStarPos"], ray[#]["labels"]}]] &]]];
(* C9b the sheets taken from the OTHER 27 (W.omega_5): other m_beta *)
Module[{mB = Table[myMfrom[k, w27b], {k, 0, 6}], rc},
  rc = If[MemberQ[mB, $Failed], $Failed, computeR[coefFun[mkCoef[myLab, mB, xv, idM]], kStart, tr["at54"]]];
  ctl["C9b sheets omega_+- taken from the other 27 (W.omega_5): the computed R changes", rc === $Failed || ! matchQ[rc],
   If[rc === $Failed, "refused", StringRiffle[Take[diffEntries[rc], UpTo[4]], "; "]]]];
(* C10 W transport from the wrong reference point (X'_0 used for the odd rays): refused *)
ctl["C10 labels of an odd ray transported from the +2 reference point X'_0: refused (q_1 is not in W.X'_0)",
  MemberQ[Table[labelByW[1, b, orbP, wallOf0], {b, ray[1]["PhiStarPos"]}], $Failed]];
(* C11 the start test of part E with the far-lift side reversed must fail where the band holds obstacles *)
Module[{sp2 = Table[spCheck[s, -1], {s, nLab}]},
  ctl["C11 part E with the side of P reversed: the homotopy test fails (strings with obstacles in the band)",
   ! AllTrue[sp2, #["levelOK"] && #["bad"] === {} &], "failing strings " <> ToString[Pick[labels, (#["bad"] =!= {}) & /@ sp2]]]];
(* C12 the canonical lists altered (a side flipped in string 1'' at 5/4): the evolved class is no longer the basis class *)
Module[{canonSave = canon, rc},
  canon = ReplacePart[canon, {6, 2, 2} -> -canon[[6, 2, 2]]];
  rc = computeR[coef, kStart, tr["at54"]];
  ctl["C12 a wrong canonical list (1'': side of 4:2 flipped): the computed R changes", ! matchQ[rc], StringRiffle[Take[diffEntries[rc], UpTo[3]], "; "]];
  canon = canonSave];
(* NULL (must NOT change R, by the formulation): the same-argument events permuted / dropped *)
Module[{jobsP = Map[Append[#, "events" -> Join[Reverse[Select[#["events"], #["type"] === "sameArg" &]], Select[#["events"], #["type"] =!= "sameArg" &]]] &, jobs], rc},
  rc = computeR[coef, kStart, transport[st["endBends"], jobsP, True]["at54"]];
  Print["  NULL (expected, not a control): same-argument records reversed in every piece -> R unchanged: ", matchQ[rc]]];

(* ======================================================================================================== *)
sec["SUMMARY"];
Global`pkgPut[<|"R" -> res0["R"], "Rtarget" -> Rtarget, "columns" -> colOrder, "Pi" -> res0["Pi"], "coef" -> coefTab, "kStart" -> AssociationThread[labels, kStart],
   "labelsByW" -> AssociationThread[Range[0, 6], myLab], "sigma" -> AssociationThread[colOrder, sigmaV], "Reven" -> Reven,
   "listsAtBoundaries" -> tr["bnd"], "listsAt54" -> tr["at54"], "sameArg" -> Table[{e["tlo"], e["thi"], labels[[e["pair"]]], labels[[e["inner"]]], e["n"], e["dir"]}, {e, saEv}],
   "startHomotopy" -> spRes, "link" -> <|"liftN" -> bd["liftN"], "end" -> mEnd["ok"], "start" -> mStart["ok"]|>,
   "checks" -> {npass, nfail}, "controls" -> {nctlOK, nctl}, "inputs" -> Table[{p[[2]], sha[p[[1]]]}, {p, pairs}]|>, F <> "data/f6-R-result.m"];
Print["checks passed ", npass, ", failed ", nfail, "; controls detected ", nctlOK, " of ", nctl, ";  ", Round[AbsoluteTime[] - t00], " s"];
Print[If[nfail == 0, "F6: R RECOMPUTED FROM THE CERTIFIED DATA = R OF ITEMS 1-5 (EXACT)", "F6: NOT ESTABLISHED"]];
