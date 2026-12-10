import TypeECRC
import TypeECRC.Smoke
import Lean

/-! Controls of `checks/AllAxioms.lean` that must FAIL (stage 6b; not part of the library).
The declarations below are planted in this file only; the audit body after them is byte-identical to
the one in `checks/AllAxioms.lean` (between the BEGIN/END lines). Expected: exit 1, with exactly
the errors
  BAD AXIOMS (this file) plantedAxiom: [plantedAxiom]
  BAD AXIOMS (this file) plantedUsesAxiom: [plantedAxiom]
  BAD AXIOMS (this file) plantedSorry: [sorryAx]
  AUDIT RESULT: 3 constant(s) with an axiom outside ...
and NO "BAD AXIOMS (library)" line (the library part is the same walk as in AllAxioms.lean);
`plantedClean` must not be flagged. One warning for the `sorry` is expected. Stage 7 (14 Nov 2026):
anchor `TypeECRC.hgcalOP` added to the shared body, in both files. -/

axiom plantedAxiom : False
theorem plantedUsesAxiom : (1 : Nat) = 2 := plantedAxiom.elim
theorem plantedSorry : (1 : Nat) = 3 := by sorry
theorem plantedClean : (1 : Nat) = 1 := rfl

-- BEGIN SHARED AUDIT BODY (identical in checks/AllAxioms.lean and checks/MustFailAllAxioms.lean)

open Lean Elab Command

/-- the library modules: `TypeECRC` and `TypeECRC.*` -/
def auditIsLibModule (m : Name) : Bool := (`TypeECRC).isPrefixOf m

/-- the module names of the `.lean` files under the folder `TypeECRC/` of the current directory -/
partial def auditLibFiles (dir : System.FilePath) (pre : Name) : IO (Array Name) := do
  let mut out : Array Name := #[]
  for e in ← dir.readDir do
    if ← e.path.isDir then
      out := out ++ (← auditLibFiles e.path (pre.str e.fileName))
    else if e.fileName.endsWith ".lean" then
      out := out.push (pre.str ((System.FilePath.mk e.fileName).fileStem.getD ""))
  return out

/-- Walks EVERY constant whose defining module is `TypeECRC` or `TypeECRC.*` (definitions, theorems,
instances, private and auxiliary constants), and every constant declared in the file being checked,
calls `collectAxioms` on each, and fails (`logError`) if any uses an axiom outside
`propext`, `Classical.choice`, `Quot.sound` (in particular `sorryAx`, `Lean.ofReduceBool`, or any
declared axiom). It also fails if a `.lean` file under `TypeECRC/` is not imported here, if no library
constant is found, or if one of the anchor theorems (one per layer) is not among those walked. -/
elab "#audit_all_axioms" : command => do
  let env ← getEnv
  let mods := env.header.moduleNames
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  -- completeness: every library file is imported
  let root : System.FilePath := "TypeECRC"
  if !(← root.isDir) then
    logError "AUDIT: run from the tree root (no folder TypeECRC/ here)"
  else
    let files ← auditLibFiles root `TypeECRC
    let missing := files.filter (fun f => !(mods.contains f))
    logInfo m!"library files under TypeECRC/: {files.size} (+ the root TypeECRC.lean); not imported: {missing.size}"
    for f in missing do logError m!"AUDIT: library module {f} is not imported, its constants are not checked"
    unless mods.contains `TypeECRC do logError "AUDIT: the root module TypeECRC is not imported"
  let mut count : Std.HashMap Name Nat := {}
  let mut sets : Std.HashMap String Nat := {}
  let mut walked : NameSet := {}
  let mut total : Nat := 0
  let mut nPriv : Nat := 0
  let mut nBad : Nat := 0
  -- the library constants (imported)
  for (n, _) in env.constants.map₁.toList do
    match env.getModuleIdxFor? n with
    | some idx =>
      let m := mods[idx.toNat]!
      if auditIsLibModule m then
        total := total + 1
        walked := walked.insert n
        if isPrivateName n then nPriv := nPriv + 1
        count := count.insert m (count.getD m 0 + 1)
        let axs ← liftCoreM (collectAxioms n)
        let key := toString (axs.qsort Name.lt).toList
        sets := sets.insert key (sets.getD key 0 + 1)
        if axs.any (fun a => !(allowed.contains a)) then
          nBad := nBad + 1
          logError m!"BAD AXIOMS (library) {n}: {axs}"
    | none => pure ()
  -- the constants declared in this file
  let mut nLocal : Nat := 0
  for (n, _) in env.constants.map₂.toList do
    nLocal := nLocal + 1
    let axs ← liftCoreM (collectAxioms n)
    if axs.any (fun a => !(allowed.contains a)) then
      nBad := nBad + 1
      logError m!"BAD AXIOMS (this file) {n}: {axs}"
  logInfo m!"library constants walked: {total} (private: {nPriv}); constants of this file: {nLocal}"
  for (m, k) in (count.toList.toArray.qsort (fun a b => Name.lt a.1 b.1)) do logInfo m!"  {m}: {k}"
  for (s, k) in sets.toList do logInfo m!"  axiom set {s}: {k} constants"
  if total == 0 then logError "AUDIT: no library constant found (vacuous)"
  -- anchors: one theorem per layer must be among the walked constants
  for a in [``TypeECRC.IsClassFn.eq_of_isConj, ``TypeECRC.hgDX_paper, ``TypeECRC.BT.fQ_mem,
      ``TypeECRC.BO.fQ_mem, ``TypeECRC.BI.fQ_mem, ``TypeECRC.hgcalOP] do
    unless walked.contains a do logError m!"AUDIT: anchor {a} not walked"
  if nBad == 0 then logInfo "AUDIT RESULT: every constant uses only propext, Classical.choice, Quot.sound"
  else logError m!"AUDIT RESULT: {nBad} constant(s) with an axiom outside propext, Classical.choice, Quot.sound"

#audit_all_axioms

-- END SHARED AUDIT BODY
