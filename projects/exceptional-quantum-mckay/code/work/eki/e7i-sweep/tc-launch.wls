#!/usr/bin/env wolframscript
(* tc-launch.wls LIMIT TARGET [ARGS...]
   Evaluate the script TARGET under a HARD wall-clock limit (and a memory limit) INSIDE the kernel,
   so that a runaway computation aborts itself, the kernel exits, and the single licence seat is
   released.  No external process kill is involved.
   * TARGET sees its own command line: $ScriptCommandLine is rebound to {TARGET, ARGS...}.
   * A leading "#!" line in TARGET is stripped before evaluation (Get does not accept it everywhere).
   * If TARGET calls Exit[code] itself, that code is the exit code.  Otherwise:
       0 = completed, 124 = time limit hit, 125 = memory limit hit, 126 = launcher misuse.
     3 = the evaluation ended abnormally (e.g. TerminatedEvaluation).  If the environment variable TC_MARKER is set, the
     file it names is written as soon as the launcher runs (the start-up guard of run-guarded.sh).
   Always call it through run-wl-tc.sh, which takes the machine-wide Wolfram lock first.          *)

args = $ScriptCommandLine;
If[Length[args] < 3,
  Print["[tc-launch] usage: tc-launch.wls LIMIT TARGET [ARGS...]"]; Exit[126]];
limit = ToExpression[args[[2]]];
target = args[[3]];
rest = Drop[args, 3];
If[! (NumericQ[limit] && limit > 0), Print["[tc-launch] LIMIT must be a positive number"]; Exit[126]];
If[! FileExistsQ[target], Print["[tc-launch] no such file: ", target]; Exit[126]];

(* strip a shebang line into a temporary copy, so Get sees plain Wolfram Language input *)
src = Import[target, "Text"];
If[StringStartsQ[src, "#!"], src = StringDrop[src, First[First[StringPosition[src, "\n", 1]]]]];
tmp = FileNameJoin[{$TemporaryDirectory, "tc-" <> ToString[$ProcessID] <> "-" <> FileBaseName[target] <> ".m"}];
Export[tmp, src, "Text"];

Print["[tc-launch] running ", FileNameTake[target], " with args ", rest, " under a hard limit of ", limit, " s"];
(* the start-up marker for run-guarded.sh (cluster jobs): written as soon as the kernel is running the launcher *)
marker = Environment["TC_MARKER"];
If[StringQ[marker] && marker =!= "", Quiet[Export[marker, "started " <> DateString[] <> " on " <> $MachineName <> ", Wolfram " <> $Version, "Text"]]];
res = Block[{$ScriptCommandLine = Join[{target}, rest]},
   TimeConstrained[
    MemoryConstrained[Get[tmp]; "COMPLETED", 12*10^9, "MEMORY"],
    limit, "TIMEOUT"]];
Quiet[DeleteFile[tmp]];
Which[
  res === "TIMEOUT", Print["\n[tc-launch] HARD TIME LIMIT of ", limit, " s reached: evaluation aborted"]; Exit[124],
  res === "MEMORY",  Print["\n[tc-launch] MEMORY LIMIT reached: evaluation aborted"]; Exit[125],
  res === "COMPLETED", Exit[0],
  True, Print["\n[tc-launch] ABNORMAL END of the evaluation: ", res]; Exit[3]];
