<|"note" -> "E8 large-radius J-function of the minimal resolution Z of C^2/2I \
(agent p3, workflow lr8, 15 Oct 2026; scripts e8-jz-a/b/c.wls; E8 port of the \
E7 file work/route2e7/lr7/p3/e7-JZ-leading.m, same keys). Conventions: nu = \
1, hh = hbar = h = 2/z (so z = 2/hh), q = e^{i pi hh}; X in the Cartan \
subalgebra of E8 (project labelling, Cart of scripts/data/e8/e8-group-data.m: \
chain 1-..-7, node 8 on 3), x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, \
X>}; weights in root coordinates, <lambda, X> = lambda . x. DEFINITION: \
J^Z(X, z) = z e^{tau'_X/z}(1_Z + sum_{beta != 0} e^{-<beta,X>} sum_i \
<phi_i/(z(z - psi))>_{0,1,beta}^{Z,Gm} phi^i) = sum_e J^Z_e e, tau'_X = \
-sum_k x_k phi_k (main_E_backup eq:E6IJZdef with the E8 data), components in \
the localised basis (P_1..P_7, 1_C, omega_C) of H(Z) = the column order of \
A^{-1}_pred in work/eki/data/e8lg-k2.m (P_1..P_7 = E2&E1, p1, E4&E5, E5&E6, \
E6&E7, p7, p8 as in e8lg-fix.m). Pi_k = sum_e (A^{-1})_{ke} J^Z_e defines \
A^{-1}; the conjecture is A^{-1} = A^{-1}_pred. LEADING TERMS: J_e = z \
kappa_e^h (seven points and 1_C), J_omega = -x_3 kappa_C^h, kappa_e^h = \
e^{(h/2)<lambda_e, X>} with lambda_e = lamP, lamC of e8lg-fix.m (lambda/2 = \
varpi = the stage-0 corner vectors; kappa_e^h = (the stage-0 kappa_p)^h); \
along X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/120, marks = \
(2,4,6,5,4,3,2,3), <alpha_j, d> = dd_j = (2,1,1,2,1,1,1,3)): <lambda_e/2, \
X(t)> = level_e t + i pi phaseOverPi_e, x_3 = t - i pi/10; leadingTermPath = \
the exact J_e(X(t)) as a function of hh and tt (z = 2/hh). Levels: C 199 \
(1_C, omega_C), E2&E1 200, E4&E5 201, p8 202, E5&E6 203, p1 204, E6&E7 206, \
p7 210 (spread 11, all point levels distinct and > 199). INSTANTON \
CORRECTIONS (proved in REPORT.txt, Lemma P3.2): J^Z_e = J_e (1 + delta_e) \
(points, 1_C), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C; along the \
path delta_e(X(t)) = sum_{n >= n_e} c_{e,n}(hh) e^{-n t}, convergent for all \
t > 0 when hh is not in {0} U P_J, P_J = (Z/3 U Z/4) \\ {0}; n_e = \
instantonRate = (1,2,1,1,1,1,3,1,1); leadingInstantonPath = c_{e,n_e} (for \
omega_C: {delta_C, delta'_C}); leadingInstantonCoefficients = [Q^b] delta_e \
for the multi-indices b with <b, d> = n_e. Explicit path bound (Proposition \
P3.5): for h in K = {|h| <= R, dist(h, E_R) >= eps}, |delta_e(X(t))| <= 8 \
(e^{-t}/r)^{n_e} exp(kappa_K r/(1 - r)) for e^{-t} <= r < 1 (key \
pathMajorant). Bookkeeping: if T_b ~ sum_e M_{be}(hh) J_e, the GO test is \
R(q) M(hh) = A^{-1}_pred(hh) with the columns in this order and these J_e; \
leading large-radius form of Pi_k: sum_p LP[[p,k]] G_p kappa_p^h + kappa_C^h \
((2 LW_k H_{-1-h} + pi LR_k) - LW_k x_3) (z-free). NOT INCLUDED: no numerical \
comparison with E8 thimble periods (V-d, deferred by D-6); the corner labels \
of the track are not established here (stage A / C2).", 
 "columnOrder" -> {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8", 
   "1_C", "omega_C"}, "columns" -> {<|"index" -> 1, "name" -> "E2&E1", 
    "basisElement" -> 
     "P_1 (restricts to 1 at the fixed point E2&E1, 0 elsewhere)", 
    "fixedComponent" -> "E2&E1", "curvesThrough" -> {2, 1}, 
    "curvesMeeting" -> {2, 1}, "tangentWeightsOverNu" -> {-2, 4}, 
    "lambda" -> {20, 42, 60, 48, 36, 24, 12, 30}, 
    "varpi" -> {10, 21, 30, 24, 18, 12, 6, 15}, "varpiMinusOmega3" -> 
     {0, 1, 0, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "alpha_2", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_2", "level" -> 200, 
    "phaseOverPi" -> -569/60, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 42*xv[2] + 60*xv[3] + 48*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-569*I)/60)*Pi + 200*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 1, 0, 0, 0, 0, 0, 0} -> (-2*hh^2)/(-1 + hh)}, 
    "leadingInstantonPath" -> {(-2*E^((I/15)*Pi)*hh^2)/(-1 + hh)}, 
    "polesOfCoefficients" -> {-1/2, 1, 2, 3, 4}|>, 
   <|"index" -> 2, "name" -> "p1", "basisElement" -> 
     "P_2 (restricts to 1 at the fixed point p1, 0 elsewhere)", 
    "fixedComponent" -> "p1", "curvesThrough" -> {1}, "curvesMeeting" -> {1}, 
    "tangentWeightsOverNu" -> {-4, 6}, "lambda" -> {24, 42, 60, 48, 36, 24, 
      12, 30}, "varpi" -> {12, 21, 30, 24, 18, 12, 6, 15}, 
    "varpiMinusOmega3" -> {2, 1, 0, 0, 0, 0, 0, 0}, 
    "varpiMinusOmega3Roots" -> "2 alpha_1 + alpha_2", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 2 alpha_1 + alpha_2", "level" -> 204, 
    "phaseOverPi" -> -191/20, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(24*xv[1] + 42*xv[2] + 60*xv[3] + 48*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-191*I)/20)*Pi + 204*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-3*hh]*Gamma[2*hh])/Gamma[-hh], 
    "instantonRate" -> 2, "leadingInstantonCoefficients" -> 
     {{1, 0, 0, 0, 0, 0, 0, 0} -> (-3*hh^2)/(-1 + 2*hh)}, 
    "leadingInstantonPath" -> {(-3*E^((I/30)*Pi)*hh^2)/(-1 + 2*hh)}, 
    "polesOfCoefficients" -> {1/2}|>, <|"index" -> 3, "name" -> "E4&E5", 
    "basisElement" -> 
     "P_3 (restricts to 1 at the fixed point E4&E5, 0 elsewhere)", 
    "fixedComponent" -> "E4&E5", "curvesThrough" -> {4, 5}, 
    "curvesMeeting" -> {4, 5}, "tangentWeightsOverNu" -> {-2, 4}, 
    "lambda" -> {20, 40, 60, 50, 36, 24, 12, 30}, 
    "varpi" -> {10, 20, 30, 25, 18, 12, 6, 15}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "alpha_4", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_4", "level" -> 201, 
    "phaseOverPi" -> -19/2, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 50*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-19*I)/2)*Pi + 201*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 0, 0, 1, 0, 0, 0} -> -(hh^2/(1 + 2*hh))}, 
    "leadingInstantonPath" -> {-((E^((I/15)*Pi)*hh^2)/(1 + 2*hh))}, 
    "polesOfCoefficients" -> {-3/2, -1/2, 1, 2}|>, 
   <|"index" -> 4, "name" -> "E5&E6", "basisElement" -> 
     "P_4 (restricts to 1 at the fixed point E5&E6, 0 elsewhere)", 
    "fixedComponent" -> "E5&E6", "curvesThrough" -> {5, 6}, 
    "curvesMeeting" -> {5, 6}, "tangentWeightsOverNu" -> {-4, 6}, 
    "lambda" -> {20, 40, 60, 50, 40, 24, 12, 30}, 
    "varpi" -> {10, 20, 30, 25, 20, 12, 6, 15}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 2, 0, 0, 0}, "varpiMinusOmega3Roots" -> 
     "alpha_4 + 2 alpha_5", "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, \
X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = alpha_4 + 2 alpha_5", 
    "level" -> 203, "phaseOverPi" -> -289/30, "leadingTermFormula" -> "J_e = \
z kappa_e^h, kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 50*xv[4] + 40*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-289*I)/30)*Pi + 203*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-3*hh]*Gamma[2*hh])/Gamma[-hh], 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 0, 0, 0, 1, 0, 0} -> (-2*hh^2)/(1 + 3*hh), 
      {0, 0, 0, 0, 1, 0, 0, 0} -> (-3*hh^2)/(-1 + 2*hh)}, 
    "leadingInstantonPath" -> {(-3*E^((I/15)*Pi)*hh^2)/(-1 + 2*hh) - 
       (2*E^((I/20)*Pi)*hh^2)/(1 + 3*hh)}, "polesOfCoefficients" -> 
     {-4/3, -2/3, -1/3, 1/2, 1, 3/2}|>, <|"index" -> 5, "name" -> "E6&E7", 
    "basisElement" -> 
     "P_5 (restricts to 1 at the fixed point E6&E7, 0 elsewhere)", 
    "fixedComponent" -> "E6&E7", "curvesThrough" -> {6, 7}, 
    "curvesMeeting" -> {6, 7}, "tangentWeightsOverNu" -> {-6, 8}, 
    "lambda" -> {20, 40, 60, 50, 40, 30, 12, 30}, 
    "varpi" -> {10, 20, 30, 25, 20, 15, 6, 15}, "varpiMinusOmega3" -> 
     {0, 0, 0, 1, 2, 3, 0, 0}, "varpiMinusOmega3Roots" -> 
     "alpha_4 + 2 alpha_5 + 3 alpha_6", "kappaOverKappaC" -> "e^{h <varpi_e - \
omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = alpha_4 + 2 \
alpha_5 + 3 alpha_6", "level" -> 206, "phaseOverPi" -> -587/60, 
    "leadingTermFormula" -> "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, \
X>} = e^{(h/2) <lambda_e, X>}", "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 50*xv[4] + 40*xv[5] + 
           30*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-587*I)/60)*Pi + 206*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-4*hh]*Gamma[3*hh])/Gamma[-hh], 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 0, 0, 0, 0, 1, 0} -> (-3*hh^2)/(1 + 4*hh), 
      {0, 0, 0, 0, 0, 1, 0, 0} -> (-4*hh^2)/(-1 + 3*hh)}, 
    "leadingInstantonPath" -> {(-4*E^((I/20)*Pi)*hh^2)/(-1 + 3*hh) - 
       (3*E^((I/30)*Pi)*hh^2)/(1 + 4*hh)}, "polesOfCoefficients" -> 
     {-3/4, -1/2, -1/4, 1/3, 2/3, 4/3}|>, <|"index" -> 6, "name" -> "p7", 
    "basisElement" -> 
     "P_6 (restricts to 1 at the fixed point p7, 0 elsewhere)", 
    "fixedComponent" -> "p7", "curvesThrough" -> {7}, "curvesMeeting" -> {7}, 
    "tangentWeightsOverNu" -> {-8, 10}, "lambda" -> 
     {20, 40, 60, 50, 40, 30, 20, 30}, "varpi" -> {10, 20, 30, 25, 20, 15, 
      10, 15}, "varpiMinusOmega3" -> {0, 0, 0, 1, 2, 3, 4, 0}, 
    "varpiMinusOmega3Roots" -> "alpha_4 + 2 alpha_5 + 3 alpha_6 + 4 alpha_7", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = alpha_4 + 2 alpha_5 + 3 alpha_6 + 4 \
alpha_7", "level" -> 210, "phaseOverPi" -> -119/12, 
    "leadingTermFormula" -> "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, \
X>} = e^{(h/2) <lambda_e, X>}", "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 50*xv[4] + 40*xv[5] + 
           30*xv[6] + 20*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-119*I)/12)*Pi + 210*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-5*hh]*Gamma[4*hh])/Gamma[-hh], 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 0, 0, 0, 0, 1, 0} -> (-5*hh^2)/(-1 + 4*hh)}, 
    "leadingInstantonPath" -> {(-5*E^((I/30)*Pi)*hh^2)/(-1 + 4*hh)}, 
    "polesOfCoefficients" -> {1/4, 1/2, 3/4}|>, 
   <|"index" -> 7, "name" -> "p8", "basisElement" -> 
     "P_7 (restricts to 1 at the fixed point p8, 0 elsewhere)", 
    "fixedComponent" -> "p8", "curvesThrough" -> {8}, "curvesMeeting" -> {8}, 
    "tangentWeightsOverNu" -> {-2, 4}, "lambda" -> {20, 40, 60, 48, 36, 24, 
      12, 32}, "varpi" -> {10, 20, 30, 24, 18, 12, 6, 16}, 
    "varpiMinusOmega3" -> {0, 0, 0, 0, 0, 0, 0, 1}, 
    "varpiMinusOmega3Roots" -> "alpha_8", "kappaOverKappaC" -> "e^{h <varpi_e \
- omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = alpha_8", 
    "level" -> 202, "phaseOverPi" -> -142/15, "leadingTermFormula" -> "J_e = \
z kappa_e^h, kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 48*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 32*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-142*I)/15)*Pi + 202*tt)))/hh, 
    "AinvPredColumn" -> "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", 
    "GammaFactor" -> (Gamma[-2*hh]*Gamma[hh])/Gamma[-hh], 
    "instantonRate" -> 3, "leadingInstantonCoefficients" -> 
     {{0, 0, 0, 0, 0, 0, 0, 1} -> (-2*hh^2)/(-1 + hh)}, 
    "leadingInstantonPath" -> {(-2*E^((I/20)*Pi)*hh^2)/(-1 + hh)}, 
    "polesOfCoefficients" -> {1}|>, <|"index" -> 8, "name" -> "1_C", 
    "basisElement" -> "1_C (restricts to 1 on C = E_3)", 
    "fixedComponent" -> "C = E_3", "curvesThrough" -> "C = E_3 itself", 
    "curvesMeeting" -> {2, 3, 4, 8}, "tangentWeightsOverNu" -> 
     "C pointwise fixed, normal weight 2 (N_C = O(-2))", 
    "lambda" -> {20, 40, 60, 48, 36, 24, 12, 30}, 
    "varpi" -> {10, 20, 30, 24, 18, 12, 6, 15}, "varpiMinusOmega3" -> 
     {0, 0, 0, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "0", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 0", "level" -> 199, 
    "phaseOverPi" -> -113/12, "leadingTermFormula" -> "J_e = z kappa_e^h, \
kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", 
    "leadingTermX" -> 
     (2*E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 48*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2))/hh, 
    "leadingTermPath" -> (2*E^(hh*(((-113*I)/12)*Pi + 199*tt)))/hh, 
    "AinvPredColumn" -> 
     "A^{-1}_{k,1C} = (2 LW[[k]] H_{-1-h} + pi LR[[k]])/z", 
    "GammaFactor" -> "2 H_{-1-h} (with LW) and pi (with LR), over z", 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 1, 0, 0, 0, 0, 0} -> hh^2}, "leadingInstantonPath" -> 
     {E^((I/10)*Pi)*hh^2}, "polesOfCoefficients" -> {}|>, 
   <|"index" -> 9, "name" -> "omega_C", "basisElement" -> 
     "omega_C (restricts to c_1(O_C(1)) on C = E_3)", 
    "fixedComponent" -> "C = E_3", "curvesThrough" -> "C = E_3 itself", 
    "curvesMeeting" -> {2, 3, 4, 8}, "tangentWeightsOverNu" -> 
     "C pointwise fixed, normal weight 2 (N_C = O(-2))", 
    "lambda" -> {20, 40, 60, 48, 36, 24, 12, 30}, 
    "varpi" -> {10, 20, 30, 24, 18, 12, 6, 15}, "varpiMinusOmega3" -> 
     {0, 0, 0, 0, 0, 0, 0, 0}, "varpiMinusOmega3Roots" -> "0", 
    "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - \
omega_3})^{-h}, varpi_e - omega_3 = 0", "level" -> 199, 
    "phaseOverPi" -> -113/12, "leadingTermFormula" -> 
     "J_omega = -x_3 kappa_C^h, x_3 = <alpha_3, X>", 
    "leadingTermX" -> 
     -(E^((hh*(20*xv[1] + 40*xv[2] + 60*xv[3] + 48*xv[4] + 36*xv[5] + 
           24*xv[6] + 12*xv[7] + 30*xv[8]))/2)*xv[3]), 
    "leadingTermPath" -> E^(hh*(((-113*I)/12)*Pi + 199*tt))*((I/10)*Pi - tt), 
    "AinvPredColumn" -> "A^{-1}_{k,omega} = LW[[k]]", "GammaFactor" -> "1", 
    "instantonRate" -> 1, "leadingInstantonCoefficients" -> 
     {{0, 0, 1, 0, 0, 0, 0, 0} -> {hh^2, -(hh^2*(1 + hh))}, 
      {0, 1, 0, 0, 0, 0, 0, 0} -> {0, hh^2/(2*(1 + hh))}}, 
    "leadingInstantonPath" -> {E^((I/10)*Pi)*hh^2, 
      (E^((I/15)*Pi)*hh^2)/(2*(1 + hh)) - E^((I/10)*Pi)*hh^2*(1 + hh)}, 
    "polesOfCoefficients" -> {-4, -3, -2, -1}|>}, 
 "path" -> <|"marks" -> {2, 4, 6, 5, 4, 3, 2, 3}, 
   "dd" -> {2, 1, 1, 2, 1, 1, 1, 3}, "xiRoots" -> 
    "<alpha_j, xi> = -2 pi i marks_j/120", "x3OnPath" -> (-1/10*I)*Pi + tt, 
   "Qk_on_path" -> {E^((I/30)*Pi - 2*tt), E^((I/15)*Pi - tt), 
     E^((I/10)*Pi - tt), E^((I/12)*Pi - 2*tt), E^((I/15)*Pi - tt), 
     E^((I/20)*Pi - tt), E^((I/30)*Pi - tt), E^((I/20)*Pi - 3*tt)}|>, 
 "levels" -> {200, 204, 201, 203, 206, 210, 202, 199, 199}, 
 "phasesOverPi" -> {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, 
   -142/15, -113/12, -113/12}, "kappaC" -> "kappa_C^h = e^{h <omega_3, X>}, \
omega_3 = (10,20,30,24,18,12,6,15), level 199, phase -113 pi/12", 
 "resonanceSet" -> 
  "P_J = (Z/3 U Z/4) \\ {0}; Omega = {Re h < 0} \\ P_J; min |h| on P_J = 1/4"\
, "PiLeadingForm" -> "Pi_k ~ sum_{p=1..7} LP[[p,k]](q) G_p(h) kappa_p^h + \
kappa_C^h ((2 LW[[k]] H_{-1-h} + pi LR[[k]]) - LW[[k]] x_3), times (1 + \
O(e^{-t})) column by column", "pathMajorant" -> 
  <|"formula" -> "|delta_e(X(t))| <= 8 sum_{n >= n_e} B_n e^{-n t} <= 8 \
(e^{-t}/r)^{n_e} exp(kappa r/(1-r)), sum B_n y^n = exp(kappa y/(1-y))", 
   "tau" -> 2387873/129, "kappaTable" -> 
    {{{1/2, 1/20, 370120315/258}, {1/2, 1/100, 12954211025/86}}, 
     {{1, 1/20, 10052945330/129}, {1, 1/100, 401998419550/43}}, 
     {{11/10, 1/20, 17467290995/129}, {11/10, 1/100, 1603707446165/129}}}, 
   "ER" -> "E_R = {-n/DL : n >= 1, DL a nonzero level difference, n <= R \
|DL|} (finite, real)"|>, "polydiscMajorant" -> 
  <|"S" -> 118335/2, "cKrhoK" -> {{{1/2, 1/20, 1/1024, 1/7956868120321}, 
      {1/2, 1/100, 1/1024, 1/7956868120321}}, 
     {{1, 1/20, 1/2048, 1/508493242629121}, {1, 1/100, 1/2048, 
       1/508493242629121}}}|>, "AinvPredSource" -> "G:/My \
Drive/Projects/TypeECRC/work/eki/data/e8lg-k2.m (sha256 75efd75d...)", 
 "labelToCornerNumerical" -> "not established here (stage-0 skeleton \
labelPatternMcKay = PREDICTION; the track's corner labels are NUM at t = 20 \
and certified only by C2)", "symbols" -> 
  "hh = hbar, tt = t, xv[k] = x_k = <alpha_k, X>"|>
