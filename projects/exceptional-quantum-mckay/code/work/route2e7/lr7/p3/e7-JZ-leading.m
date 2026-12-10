<|"note" -> "E7 large-radius J-function of the minimal resolution Z of C^2/2O \
(agent p3, workflow e7-large-radius-wf1, 6 Oct 2026; scripts \
e7-jz-a/b/c.wls). Conventions: nu = 1, hh = hbar = h = 2/z (so z = 2/hh), q = \
e^{i pi hh}; X in the Cartan subalgebra of E7 (project labelling, Cart of \
scripts/data/e7/e7-group-data.m), x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = \
e^{-<b, X>}; weights in root coordinates, <lambda, X> = lambda . x. \
DEFINITION: J^Z(X, z) = z e^{tau'_X/z}(1_Z + sum_{beta != 0} e^{-<beta,X>} \
sum_i <phi_i/(z(z - psi))>_{0,1,beta}^{Z,Gm} phi^i) = sum_e J^Z_e e, tau'_X = \
-sum_k x_k phi_k (main_E_backup eq:E6IJZdef with the E7 data), components in \
the localised basis (P_1..P_6, 1_C, omega_C) of H(Z) = the column order of \
A^{-1}_pred in work/eki/data/e7lg-k2.m (P_1..P_6 = E2&E1, p1, E4&E5, E5&E6, \
p6, p7 as in e7lg-fix.m). Pi_k = sum_e (A^{-1})_{ke} J^Z_e defines A^{-1}; \
the conjecture is A^{-1} = A^{-1}_pred. LEADING TERMS: J_e = z kappa_e^h (six \
points and 1_C), J_omega = -x_3 kappa_C^h, kappa_e^h = e^{(h/2)<lambda_e, X>} \
with lambda_e = lamP, lamC of e7lg-fix.m; along X(t) = xi + t d (<alpha_j, \
xi> = -2 pi i marks_j/48, <alpha_j, d> = dd_j = (1,1,1,2,3,4,5)): \
<lambda_e/2, X(t)> = level_e t + i pi phaseOverPi_e, x_3 = t - i pi/6; \
leadingTermPath = the exact J_e(X(t)) as a function of hh and tt (z = 2/hh). \
INSTANTON CORRECTIONS (proved in REPORT.txt, lemma P3.2): J^Z_e = J_e (1 + \
delta_e) (points, 1_C), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C; \
along the path delta_e(X(t)) = sum_{n >= n_e} c_{e,n}(hh) e^{-n t}, \
convergent for all t > 0 when hh is not in {0} U P_J, P_J = (Z/2 U Z/3) \\ \
{0}; n_e = instantonRate; leadingInstantonPath = c_{e,n_e} (for omega_C: \
{delta_C, delta'_C}); leadingInstantonCoefficients = [Q^b] delta_e for the \
multi-indices b with <b, d> = n_e. Bookkeeping: if T_b ~ sum_e M_{be}(hh) \
J_e, the GO test is R(q) M(hh) = A^{-1}_pred(hh) with the columns in this \
order and these J_e. NUMERICAL CONFIRMATION (e7-jz-d.wls, not a proof): at hh \
= -1/50 - i the eight cluster ray periods of \
work/route2e7/thim7/data/thim7-cluster.m satisfy Pi_k(t) = sum_e \
(A^{-1}_pred)_{ke} J^Z_e(X(t)) to <= 1e-35 relative for t = 1/4, ..., 3 \
(leading terms alone: O(1) off).", "columnOrder" -> 
  {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "1_C", "omega_C"}, 
 "columns" -> {<|"index" -> 1, "name" -> "E2&E1", 
    "basisElement" -> 
     "P_1 (restricts to 1 at the fixed point E2&E1, 0 elsewhere)", 
    "fixedComponent" -> "E2&E1", "curvesThrough" -> {2, 1}, 
    "curvesMeeting" -> {2, 1}, "tangentWeightsOverNu" -> {-2, 4}, 
    "lambda" -> {8, 18, 24, 18, 12, 6, 12}, 
    "varpi" -> {4, 9, 12, 9, 6, 3, 6}, "varpiMinusOmega3" -> 
     {0, 1, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "alpha_2", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_2", "level" -> 103, 
    "phaseOverPi" -> -137/24, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 18*xv[2] + 24*xv[3] + 18*xv[4] + 12*xv[5] + 
           6*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-137*I)/24)*Pi + 103*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], "instantonRate" -> 1, 
    "leadingInstantonCoefficients" -> {{0, 1, 0, 0, 0, 0, 0} -> 
       (-2*hh^2)/(-1 + hh), {1, 0, 0, 0, 0, 0, 0} -> -(hh^2/(1 + 2*hh))}, 
    "leadingInstantonPath" -> {(-2*E^((I/8)*Pi)*hh^2)/(-1 + hh) - 
       (E^((I/12)*Pi)*hh^2)/(1 + 2*hh)}, "polesOfCoefficients" -> 
     {-7/2, -5/2, -3/2, -1/2, 1, 2, 3, 4, 5, 6, 7}|>, 
   <|"index" -> 2, "name" -> "p1", "basisElement" -> 
     "P_2 (restricts to 1 at the fixed point p1, 0 elsewhere)", 
    "fixedComponent" -> "p1", "curvesThrough" -> {1}, "curvesMeeting" -> {1}, 
    "tangentWeightsOverNu" -> {-4, 6}, "lambda" -> {12, 18, 24, 18, 12, 6, 
      12}, "varpi" -> {6, 9, 12, 9, 6, 3, 6}, "varpiMinusOmega3" -> 
     {2, 1, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "2 alpha_1 + alpha_2", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 2 alpha_1 + alpha_2", "level" -> 105, 
    "phaseOverPi" -> -47/8, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(12*xv[1] + 18*xv[2] + 24*xv[3] + 18*xv[4] + 12*xv[5] + 
           6*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-47*I)/8)*Pi + 105*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-3*hh]*Gamma[2*hh])/Gamma[-hh], "instantonRate" -> 1, 
    "leadingInstantonCoefficients" -> {{1, 0, 0, 0, 0, 0, 0} -> 
       (-3*hh^2)/(-1 + 2*hh)}, "leadingInstantonPath" -> 
     {(-3*E^((I/12)*Pi)*hh^2)/(-1 + 2*hh)}, "polesOfCoefficients" -> 
     {1/2, 1, 3/2, 2, 5/2, 7/2}|>, <|"index" -> 3, "name" -> "E4&E5", 
    "basisElement" -> 
     "P_3 (restricts to 1 at the fixed point E4&E5, 0 elsewhere)", 
    "fixedComponent" -> "E4&E5", "curvesThrough" -> {4, 5}, 
    "curvesMeeting" -> {4, 5}, "tangentWeightsOverNu" -> {-2, 4}, 
    "lambda" -> {8, 16, 24, 20, 12, 6, 12}, 
    "varpi" -> {4, 8, 12, 10, 6, 3, 6}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 0, 0, 0}, "varpiMinusOmega3Roots" -> "alpha_4", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_4", "level" -> 104, 
    "phaseOverPi" -> -137/24, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 20*xv[4] + 12*xv[5] + 
           6*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-137*I)/24)*Pi + 104*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], "instantonRate" -> 2, 
    "leadingInstantonCoefficients" -> {{0, 0, 0, 1, 0, 0, 0} -> 
       (-2*hh^2)/(-1 + hh)}, "leadingInstantonPath" -> 
     {(-2*E^((I/8)*Pi)*hh^2)/(-1 + hh)}, "polesOfCoefficients" -> 
     {-1/2, 1, 2, 3}|>, <|"index" -> 4, "name" -> "E5&E6", 
    "basisElement" -> 
     "P_4 (restricts to 1 at the fixed point E5&E6, 0 elsewhere)", 
    "fixedComponent" -> "E5&E6", "curvesThrough" -> {5, 6}, 
    "curvesMeeting" -> {5, 6}, "tangentWeightsOverNu" -> {-4, 6}, 
    "lambda" -> {8, 16, 24, 20, 16, 6, 12}, 
    "varpi" -> {4, 8, 12, 10, 8, 3, 6}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 2, 0, 0}, "varpiMinusOmega3Roots" -> "alpha_4 + 2 alpha_5", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_4 + 2 alpha_5", "level" -> 110, 
    "phaseOverPi" -> -47/8, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 20*xv[4] + 16*xv[5] + 
           6*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-47*I)/8)*Pi + 110*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-3*hh]*Gamma[2*hh])/Gamma[-hh], "instantonRate" -> 3, 
    "leadingInstantonCoefficients" -> {{0, 0, 0, 0, 1, 0, 0} -> 
       (-3*hh^2)/(-1 + 2*hh)}, "leadingInstantonPath" -> 
     {(-3*E^((I/12)*Pi)*hh^2)/(-1 + 2*hh)}, "polesOfCoefficients" -> 
     {-1/3, 1/2}|>, <|"index" -> 5, "name" -> "p6", 
    "basisElement" -> 
     "P_5 (restricts to 1 at the fixed point p6, 0 elsewhere)", 
    "fixedComponent" -> "p6", "curvesThrough" -> {6}, "curvesMeeting" -> {6}, 
    "tangentWeightsOverNu" -> {-6, 8}, "lambda" -> {8, 16, 24, 20, 16, 12, 
      12}, "varpi" -> {4, 8, 12, 10, 8, 6, 6}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 2, 3, 0}, "varpiMinusOmega3Roots" -> 
     "alpha_4 + 2 alpha_5 + 3 alpha_6", "kappaOverKappaC" -> "e^{h <varpi_e - \
omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = alpha_4 + 2 \
alpha_5 + 3 alpha_6", "level" -> 122, "phaseOverPi" -> -6, 
    "leadingTermFormula" -> "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, \
X>} = e^{(h/2) <lambda_e, X>}", "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 20*xv[4] + 16*xv[5] + 
           12*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*((-6*I)*Pi + 122*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-4*hh]*Gamma[3*hh])/Gamma[-hh], "instantonRate" -> 4, 
    "leadingInstantonCoefficients" -> {{0, 0, 0, 0, 0, 1, 0} -> 
       (-4*hh^2)/(-1 + 3*hh)}, "leadingInstantonPath" -> 
     {(-4*E^((I/24)*Pi)*hh^2)/(-1 + 3*hh)}, "polesOfCoefficients" -> {1/3}|>, 
   <|"index" -> 6, "name" -> "p7", "basisElement" -> 
     "P_6 (restricts to 1 at the fixed point p7, 0 elsewhere)", 
    "fixedComponent" -> "p7", "curvesThrough" -> {7}, "curvesMeeting" -> {7}, 
    "tangentWeightsOverNu" -> {-2, 4}, "lambda" -> {8, 16, 24, 18, 12, 6, 
      14}, "varpi" -> {4, 8, 12, 9, 6, 3, 7}, "varpiMinusOmega3" -> 
     {0, 0, 0, 0, 0, 0, 1}, "varpiMinusOmega3Roots" -> "alpha_7", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_7", "level" -> 107, 
    "phaseOverPi" -> -17/3, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 18*xv[4] + 12*xv[5] + 
           6*xv[6] + 14*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-17*I)/3)*Pi + 107*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", "GammaFactor" -> 
     (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], "instantonRate" -> 5, 
    "leadingInstantonCoefficients" -> {{0, 0, 0, 0, 0, 0, 1} -> 
       (-2*hh^2)/(-1 + hh)}, "leadingInstantonPath" -> 
     {(-2*E^((I/12)*Pi)*hh^2)/(-1 + hh)}, "polesOfCoefficients" -> {1}|>, 
   <|"index" -> 7, "name" -> "1_C", "basisElement" -> 
     "1_C (restricts to 1 on C = E_3)", "fixedComponent" -> "C = E_3", 
    "curvesThrough" -> "C = E_3 itself", "curvesMeeting" -> {2, 3, 4, 7}, 
    "tangentWeightsOverNu" -> 
     "C pointwise fixed, normal weight 2 (N_C = O(-2))", 
    "lambda" -> {8, 16, 24, 18, 12, 6, 12}, 
    "varpi" -> {4, 8, 12, 9, 6, 3, 6}, "varpiMinusOmega3" -> 
     {0, 0, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "0", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 0", "level" -> 102, 
    "phaseOverPi" -> -67/12, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 18*xv[4] + 12*xv[5] + 
           6*xv[6] + 12*xv[7]))/2))/hh, "leadingTermPath" -> 
     (2*E^(hh*(((-67*I)/12)*Pi + 102*tt)))/hh, "AinvPredColumn" -> 
     "A^{-1}_{k,1C} = (2 LW[[k]] H_{-1-h} + pi LR[[k]])/z", 
    "GammaFactor" -> "2 H_{-1-h} (with LW) and pi (with LR), over z", 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 1, 0, 0, 0, 0} -> hh^2}, "leadingInstantonPath" -> 
     {E^((I/6)*Pi)*hh^2}, "polesOfCoefficients" -> {}|>, 
   <|"index" -> 8, "name" -> "omega_C", "basisElement" -> 
     "omega_C (restricts to c_1(O_C(1)) on C = E_3)", 
    "fixedComponent" -> "C = E_3", "curvesThrough" -> "C = E_3 itself", 
    "curvesMeeting" -> {2, 3, 4, 7}, "tangentWeightsOverNu" -> 
     "C pointwise fixed, normal weight 2 (N_C = O(-2))", 
    "lambda" -> {8, 16, 24, 18, 12, 6, 12}, 
    "varpi" -> {4, 8, 12, 9, 6, 3, 6}, "varpiMinusOmega3" -> 
     {0, 0, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "0", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 0", "level" -> 102, 
    "phaseOverPi" -> -67/12, "leadingTermFormula" -> 
     "J_omega = -x_3 kappa_C^h, x_3 = <alpha_3, X>", 
    "leadingTermX" -> 
     -(E^((hh*(8*xv[1] + 16*xv[2] + 24*xv[3] + 18*xv[4] + 12*xv[5] + 
           6*xv[6] + 12*xv[7]))/2)*xv[3]), "leadingTermPath" -> 
     E^(hh*(((-67*I)/12)*Pi + 102*tt))*((I/6)*Pi - tt), 
    "AinvPredColumn" -> "A^{-1}_{k,omega} = LW[[k]]", "GammaFactor" -> "1", 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 1, 0, 0, 0, 0} -> {hh^2, -(hh^2*(1 + hh))}, 
      {0, 1, 0, 0, 0, 0, 0} -> {0, hh^2/(2*(1 + hh))}}, 
    "leadingInstantonPath" -> {E^((I/6)*Pi)*hh^2, 
      (E^((I/8)*Pi)*hh^2)/(2*(1 + hh)) - E^((I/6)*Pi)*hh^2*(1 + hh)}, 
    "polesOfCoefficients" -> {-7, -6, -5, -4, -3, -2, -1}|>}, 
 "path" -> <|"marks" -> {2, 3, 4, 3, 2, 1, 2}, "dd" -> {1, 1, 1, 2, 3, 4, 5}, 
   "xiRoots" -> "<alpha_j, xi> = -2 pi i marks_j/48", 
   "x3OnPath" -> (-1/6*I)*Pi + tt, "Qk_on_path" -> 
    {E^((I/12)*Pi - tt), E^((I/8)*Pi - tt), E^((I/6)*Pi - tt), 
     E^((I/8)*Pi - 2*tt), E^((I/12)*Pi - 3*tt), E^((I/24)*Pi - 4*tt), 
     E^((I/12)*Pi - 5*tt)}|>, "levels" -> {103, 105, 104, 110, 122, 107, 102, 
   102}, "phasesOverPi" -> {-137/24, -47/8, -137/24, -47/8, -6, -17/3, 
   -67/12, -67/12}, "kappaC" -> "kappa_C^h = e^{h <omega_3, X>}, omega_3 = \
(4,8,12,9,6,3,6), level 102, phase -67 pi/12", 
 "resonanceSet" -> 
  "P_J = (Z/2 U Z/3) \\ {0}; Omega = {Re h < 0} \\ P_J; min |h| on P_J = 1/3"\
, "AinvPredSource" -> 
  "G:/My Drive/Projects/TypeECRC/work/eki/data/e7lg-k2.m", 
 "labelToCornerNumerical" -> "track7-events.log V4 (numerical, NOT \
established here): labels 4, 1 -> C (level 102); 3 -> E2&E1 (103); 3' -> \
E4&E5 (104); 2 -> p1 (105); 2'' -> p7 (107); 2' -> E5&E6 (110); 1' -> p6 \
(122)", "symbols" -> "hh = hbar, tt = t, xv[k] = x_k = <alpha_k, X>"|>
