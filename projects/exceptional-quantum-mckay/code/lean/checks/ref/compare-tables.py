"""Textual comparison: the literal tables of the Lean files equal those typed in the Mathematica
reference scripts (so the Mathematica PASS lines refer to the Lean data). Exit 1 on mismatch."""
import re, sys, os
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def rd(p): return open(os.path.join(root, p), encoding="utf-8").read()
fails = 0
def check(name, cond):
    global fails
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails += 1
def block(text, start, endtok):
    i = text.index(start); j = text.index(endtok, i)
    return text[i:j]
nums = lambda s: re.findall(r"-?\d+(?:/\d+)?", s)
lean = rd("TypeECRC/BI/HgDXBern.lean")
wl = rd("ref/bern-ref-2I.wls")
check("logTable (Lean) = leanLog (wls)",
      nums(block(lean, "def logTable", "/-- `D_X|_c")).__getitem__(slice(1, None)) == nums(block(wl, "leanLog =", "leanD =")))
check("DTable (Lean) = leanD (wls)",
      nums(block(lean, "def DTable", "theorem sectorLog_linesBI_coeffs")).__getitem__(slice(1, None)) == nums(block(wl, "leanD =", "refLog =")))
ct = rd("TypeECRC/BI/CharTable.lean")
xe = block(ct, "def XE", "/-- the literal table is the packed")
xe = xe[xe.index("!![") :]
ent = [e.strip() for e in xe.replace("!![", "").replace("]", "").replace(";", ",").split(",")]
tr = {"phiInvZ": "pI", "-phiInvZ": "-pI", "phiZ": "phi", "-phiZ": "-phi"}
ent = [tr.get(e, e) for e in ent]
tw = rd("ref/table-ref-2I.wls")
lx = block(tw, "leanX = {{", "leanCsz")
went = [e.strip() for e in lx[len("leanX = {{"):].replace("{", "").replace("}", "").replace(";", "").split(",")]
went = [e for e in went if e]
check("XE (Lean) = leanX (wls), 81 entries", ent == went and len(ent) == 81)
cl = rd("TypeECRC/BI/Classes.lean")
for nm, key in [("csz", "leanCsz"), ("cent", "leanCent"), ("ord", "leanOrd")]:
    m = re.search(r"def %s \(c : Fin 9\) : ℕ := !\[([^\]]*)\]" % nm, cl).group(1)
    w = re.search(r"%s = \{([^}]*)\}" % key, tw).group(1)
    check(nm + " (Lean) = " + key + " (wls)", nums(m) == nums(w))
ag = rd("TypeECRC/BI/Ages.lean")
m = re.search(r"def fQ : Fin 9 → ℚ := !\[([^\]]*)\]", ag).group(1)
w = re.search(r"leanF = \{([^}]*)\}", tw).group(1)
check("fQ (Lean) = leanF (wls)", nums(m) == nums(w))
print("ALL CHECKS PASSED" if fails == 0 else "SOME CHECKS FAILED (%d)" % fails)
sys.exit(1 if fails else 0)
