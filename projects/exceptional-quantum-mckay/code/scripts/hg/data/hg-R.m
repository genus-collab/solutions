(* hg-R.m -- the decomposition matrices Pi = R(q) T of the ray periods through the thimbles, typed from
   main_E_backup.tex eq:E6IR (prop:E6Idecomp), eq:E7IR (prop:E7Idecomp), eq:E8IR (prop:E8Idecomp), 23 Oct 2026.
   rows = the rays in the ray order of the Part B bases (E6: k = 0..6; E7: (k,m) with the sheet exponent m;
   E8: m = 0, 8, 10, 17, 18, 26, 35, 49, 51), columns = the thimbles in the label order given; q = Exp[I Pi hbar].
   hg-op-e7.wls checks the E7 matrix against scripts/e7-iritani/data/route2e7/rE7/data/e7-R.m (the certified file).  *)
{
 "e6" -> {
   "rows" -> {0, 1, 2, 3, 4, 5, 6},                       (* ray index k; the ray carries q^k *)
   "rowExp" -> {0, 1, 2, 3, 4, 5, 6},
   "cols" -> {"1", "1'", "1''", "3", "2", "2'", "2''"},
   "R" -> {{0, 1, 1, 0, 0, 0, 0},
           {0, 0, 0, 0, 0, 1, 0},
           {0, 0, -q^2, q^2, 0, 0, 0},
           {0, 0, 0, 0, q^2, 0, 0},
           {q^4, 0, q^4, 0, 0, 0, 0},
           {0, 0, 0, 0, 0, 0, q^4},
           {-q^6, 0, 0, q^6, 0, 0, 0}},
   "det" -> 2 q^18},
 "e7" -> {
   "rows" -> {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}},   (* (k, m); the ray carries q^m *)
   "rowExp" -> {0, 3, 0, 6, 9, 4, 1, 2},
   "cols" -> {"1", "1'", "2", "2'", "2''", "3", "3'", "4"},
   "R" -> {{0, 1, 0, 0, 1, 0, 1, 0},
           {0, 0, q^2, 0, 0, 0, 0, q^2},
           {0, -1, 0, 0, 1, 0, 1, 0},
           {-q^6, 0, 0, 0, q^6, q^6, 0, 0},
           {0, 0, q^8, q^8, 0, 0, 0, 0},
           {q^4, 0, 0, 0, q^4, q^4, 0, 0},
           {0, 0, 0, 1, 0, 0, 0, 1},
           {0, 0, 0, 0, 0, q^2, q^2, 0}},
   "det" -> 16 q^22},
 "e8" -> {
   "rows" -> {0, 8, 10, 17, 18, 26, 35, 49, 51},             (* ray index m on C_30; the ray carries q^m *)
   "rowExp" -> {0, 8, 10, 17, 18, 26, 35, 49, 51},
   "cols" -> {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"},
   "R" -> {{2, 0, 0, 0, 0, 0, 0, 0, 0},
           {0, 0, 0, 0, -q^8, 0, 0, q^8, 0},
           {0, 0, 0, q^10, q^10, 0, -q^10, 0, 0},
           {0, 0, q^16, 0, 0, 0, 0, 0, 0},
           {0, 0, 0, q^18, 0, 0, q^18, -q^18, 0},
           {-q^26, 0, 0, 0, q^26, 0, 0, 0, 0},
           {0, 0, 0, 0, 0, -q^34, 0, 0, q^34},
           {0, q^48, 0, 0, 0, 0, 0, 0, 0},
           {0, 0, -q^50, 0, 0, q^50, 0, 0, 0}},
   "det" -> -4 q^210}
}
