import TypeECRC

/-! Axiom check for the stage-3 (2T) layer: every main theorem must depend only on
propext, Classical.choice, Quot.sound. Not part of the library. -/

open TypeECRC TypeECRC.BT

-- QOmega
#print axioms TypeECRC.iE_injective
#print axioms TypeECRC.iE_star
#print axioms TypeECRC.embC_omega
#print axioms TypeECRC.embC_star
-- Group
#print axioms TypeECRC.q24_mul
#print axioms TypeECRC.BT.toUnits_injective
#print axioms TypeECRC.BT.mul_def
-- Classes
#print axioms TypeECRC.BT.rep_q
#print axioms TypeECRC.BT.isConj_iff_cls
#print axioms TypeECRC.BT.cls_inv
#print axioms TypeECRC.BT.classSize_eq
#print axioms TypeECRC.BT.card_centralizer_rep
#print axioms TypeECRC.BT.orderOf_rep
#print axioms TypeECRC.BT.rep_bijective
#print axioms TypeECRC.BT.card_conjClasses
#print axioms TypeECRC.BT.card_fin7_eq_card_conjClasses
-- CharTable (certificates over E)
#print axioms TypeECRC.BT.firstOrthE
#print axioms TypeECRC.BT.convE
#print axioms TypeECRC.BT.inv_starE
#print axioms TypeECRC.BT.XYE
#print axioms TypeECRC.BT.conjXYE
#print axioms TypeECRC.BT.conjYXE
#print axioms TypeECRC.BT.dimsE
-- CharTable (over K)
#print axioms TypeECRC.BT.chi_classFn
#print axioms TypeECRC.BT.chi_one
#print axioms TypeECRC.BT.dims_ne
#print axioms TypeECRC.BT.firstOrth
#print axioms TypeECRC.BT.firstOrth_mul
#print axioms TypeECRC.BT.conv_mul
#print axioms TypeECRC.BT.conv
#print axioms TypeECRC.BT.inv_star
#print axioms TypeECRC.BT.X_mul_Y
#print axioms TypeECRC.BT.Y_mul_X
#print axioms TypeECRC.BT.X_inv
#print axioms TypeECRC.BT.Xstar_mul_Ybar
#print axioms TypeECRC.BT.Ybar_mul_Xstar
#print axioms TypeECRC.BT.Xstar_inv
#print axioms TypeECRC.BT.Ybar_eq_div_centralizer
-- Controls
#print axioms TypeECRC.BT.noconj_bad
#print axioms TypeECRC.BT.X_mul_Ybar_ne_one
#print axioms TypeECRC.BT.X_inv_ne_Ybar
#print axioms TypeECRC.BT.swap_firstOrth_still
#print axioms TypeECRC.BT.swap_conv_bad
#print axioms TypeECRC.BT.starTable_eq
#print axioms TypeECRC.BT.starTable_conv_still
#print axioms TypeECRC.BT.conv_wrongWeight_bad
#print axioms TypeECRC.BT.firstOrth_wrongEntry_bad
-- Rep
#print axioms TypeECRC.BT.chiV_eq_two_re
#print axioms TypeECRC.BT.chiV_eq_trace
#print axioms TypeECRC.BT.charpoly_rhoK
-- Ages
#print axioms TypeECRC.BT.two_cos_age
#print axioms TypeECRC.BT.charpoly_rep_eq
#print axioms TypeECRC.BT.fQ_mem

-- the exact statements
#check @TypeECRC.BT.firstOrth
#check @TypeECRC.BT.conv
#check @TypeECRC.BT.conv_mul
#check @TypeECRC.BT.inv_star
#check @TypeECRC.BT.Xstar_inv
#check @TypeECRC.BT.Ybar_eq_div_centralizer
#check @TypeECRC.BT.charpoly_rep_eq
