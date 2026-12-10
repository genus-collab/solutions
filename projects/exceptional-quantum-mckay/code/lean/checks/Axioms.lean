import TypeECRC

/-! Axiom audit of the merged library (stages 2, 3, link, 4); not part of the library.
Expected for every line: [propext, Classical.choice, Quot.sound] or a subset; never sorryAx. -/

open TypeECRC TypeECRC.BT

-- stage 2 (general layer)
#print axioms TypeECRC.IsClassFn.eq_of_isConj
#print axioms TypeECRC.IsClassFn.of_isConj
#print axioms TypeECRC.IsClassFn.comp
#print axioms TypeECRC.IsClassFn.const
#print axioms TypeECRC.IsClassFn.inv
#print axioms TypeECRC.IsClassFn.mul
#print axioms TypeECRC.IsClassFn.add
#print axioms TypeECRC.IsClassFn.smul
#print axioms TypeECRC.ClassData.mk_rep_classOf
#print axioms TypeECRC.ClassData.isConj_rep_classOf
#print axioms TypeECRC.ClassData.isConj_rep_iff
#print axioms TypeECRC.ClassData.classOf_eq_iff
#print axioms TypeECRC.ClassData.classOf_rep
#print axioms TypeECRC.ClassData.classOf_eq_classOf_iff
#print axioms TypeECRC.ClassData.isClassFn_classOf
#print axioms TypeECRC.IsClassFn.eq_rep
#print axioms TypeECRC.ClassData.classSize_eq_card_classOf
#print axioms TypeECRC.ClassData.classSize_pos
#print axioms TypeECRC.ClassData.classSize_ne_zero
#print axioms TypeECRC.ClassData.sum_classFn
#print axioms TypeECRC.ClassData.classSize_mul_card_centralizer
#print axioms TypeECRC.FirstOrth.inv_left
#print axioms TypeECRC.X_apply
#print axioms TypeECRC.Xbar_apply
#print axioms TypeECRC.X_map_eq_Xbar
#print axioms TypeECRC.IsClassFn.map
#print axioms TypeECRC.FirstOrth.map
#print axioms TypeECRC.FirstOrth.of_map
#print axioms TypeECRC.X_map
#print axioms TypeECRC.Xbar_map
#print axioms TypeECRC.Y_apply
#print axioms TypeECRC.Ybar_apply
#print axioms TypeECRC.sum_classFn_mul
#print axioms TypeECRC.inv_card_mul_sum
#print axioms TypeECRC.classSize_ne_zero_of_card
#print axioms TypeECRC.X_mul_Y
#print axioms TypeECRC.Y_mul_X
#print axioms TypeECRC.second_orth
#print axioms TypeECRC.Xbar_mul_Ybar
#print axioms TypeECRC.Ybar_mul_Xbar
#print axioms TypeECRC.conj_table
#print axioms TypeECRC.conj_table_inv
#print axioms TypeECRC.X_inv
#print axioms TypeECRC.Ybar_eq_div_centralizer
#print axioms TypeECRC.change_of_basis
#print axioms TypeECRC.change_of_basis_conj
#print axioms TypeECRC.coeff_ofFun
#print axioms TypeECRC.ofFun_coeff
#print axioms TypeECRC.ofFun_injective
#print axioms TypeECRC.coeff_ofFun_mul
#print axioms TypeECRC.coeff_mul_ofFun
#print axioms TypeECRC.ofFun_comm
#print axioms TypeECRC.isClassFn_coeff_of_comm
#print axioms TypeECRC.coeff_classSum
#print axioms TypeECRC.isClassFn_ind
#print axioms TypeECRC.classSum_comm
#print axioms TypeECRC.ofFun_eq_sum_classSum
#print axioms TypeECRC.coeff_sum_smul_classSum
#print axioms TypeECRC.classSum_linearIndependent
#print axioms TypeECRC.eq_sum_classSum_of_comm
#print axioms TypeECRC.classSum_classOf_one
#print axioms TypeECRC.coeff_classSum_mul_classSum
#print axioms TypeECRC.classSum_mul
#print axioms TypeECRC.theta_add
#print axioms TypeECRC.theta_smul
#print axioms TypeECRC.isConj_inv_of_isConj
#print axioms TypeECRC.theta_classSum_mul
#print axioms TypeECRC.isClassFn_convSum
#print axioms TypeECRC.convAt_iff_conv
#print axioms TypeECRC.Conv.map
#print axioms TypeECRC.ConvAt.map
#print axioms TypeECRC.Conv.of_map
#print axioms TypeECRC.conv_iff_convDiv
#print axioms TypeECRC.coeff_idem
#print axioms TypeECRC.idem_comm
#print axioms TypeECRC.idem_mul_idem
#print axioms TypeECRC.sum_dim_mul
#print axioms TypeECRC.sum_idem
#print axioms TypeECRC.idem_completeOrthogonalIdempotents
#print axioms TypeECRC.idem_eq_sum_classSum
#print axioms TypeECRC.idem_mem_span_classSum
#print axioms TypeECRC.classSum_eq_sum_idem
#print axioms TypeECRC.classSum_mul_idem
#print axioms TypeECRC.theta_idem
#print axioms TypeECRC.idem_ne_zero
#print axioms TypeECRC.theta_classSum_mul_idem
#print axioms TypeECRC.theta_classSum_mul_idem_eq_Ybar

-- stage 3 (2T layer)
#print axioms TypeECRC.iE_injective
#print axioms TypeECRC.iE_star
#print axioms TypeECRC.embC_omega
#print axioms TypeECRC.embC_star
#print axioms TypeECRC.q24_mul
#print axioms TypeECRC.BT.toUnits_injective
#print axioms TypeECRC.BT.mul_def
#print axioms TypeECRC.BT.rep_q
#print axioms TypeECRC.BT.isConj_iff_cls
#print axioms TypeECRC.BT.cls_inv
#print axioms TypeECRC.BT.classSize_eq
#print axioms TypeECRC.BT.card_centralizer_rep
#print axioms TypeECRC.BT.orderOf_rep
#print axioms TypeECRC.BT.rep_bijective
#print axioms TypeECRC.BT.card_conjClasses
#print axioms TypeECRC.BT.card_fin7_eq_card_conjClasses
#print axioms TypeECRC.BT.firstOrthE
#print axioms TypeECRC.BT.convE
#print axioms TypeECRC.BT.inv_starE
#print axioms TypeECRC.BT.XYE
#print axioms TypeECRC.BT.conjXYE
#print axioms TypeECRC.BT.conjYXE
#print axioms TypeECRC.BT.dimsE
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
#print axioms TypeECRC.BT.noconj_bad
#print axioms TypeECRC.BT.X_mul_Ybar_ne_one
#print axioms TypeECRC.BT.X_inv_ne_Ybar
#print axioms TypeECRC.BT.swap_firstOrth_still
#print axioms TypeECRC.BT.swap_conv_bad
#print axioms TypeECRC.BT.starTable_eq
#print axioms TypeECRC.BT.starTable_conv_still
#print axioms TypeECRC.BT.conv_wrongWeight_bad
#print axioms TypeECRC.BT.firstOrth_wrongEntry_bad
#print axioms TypeECRC.BT.chiV_eq_two_re
#print axioms TypeECRC.BT.chiV_eq_trace
#print axioms TypeECRC.BT.charpoly_rhoK
#print axioms TypeECRC.BT.two_cos_age
#print axioms TypeECRC.BT.charpoly_rep_eq
#print axioms TypeECRC.BT.fQ_mem

-- link (general layer at 2T)
#print axioms TypeECRC.BT.classOf_eq
#print axioms TypeECRC.BT.classOf_one
#print axioms TypeECRC.BT.classData_classSize
#print axioms TypeECRC.BT.chi_isClassFn
#print axioms TypeECRC.BT.card_ne
#print axioms TypeECRC.BT.chi_firstOrth
#print axioms TypeECRC.BT.chi_conv
#print axioms TypeECRC.BT.chi_convAt
#print axioms TypeECRC.BT.chi_convDiv
#print axioms TypeECRC.BT.chi_inv_starRingEnd
#print axioms TypeECRC.BT.X_eq
#print axioms TypeECRC.BT.Ybar_eq
#print axioms TypeECRC.BT.X_inv_general
#print axioms TypeECRC.BT.second_orth_2T
#print axioms TypeECRC.BT.conjTable_inv
#print axioms TypeECRC.BT.conjTable_inv_eq_Xstar_inv
#print axioms TypeECRC.BT.conjTable_inv_apply
#print axioms TypeECRC.BT.idem_complete
#print axioms TypeECRC.BT.idem_eq
#print axioms TypeECRC.BT.classSum_mul_idem_2T
#print axioms TypeECRC.BT.theta_idem_2T
#print axioms TypeECRC.BT.theta_classSum_mul_idem_2T

-- stage 4, general G (HgDX.lean)
#print axioms TypeECRC.ClassData.invClass_eq_iff
#print axioms TypeECRC.ClassData.invClass_eq_one_iff
#print axioms TypeECRC.IsClassFn.apply_inv_rep_invClass
#print axioms TypeECRC.etaBar_eq
#print axioms TypeECRC.etaBar_sum_smul_right
#print axioms TypeECRC.units_pow_mul
#print axioms TypeECRC.etaBar_unitVec
#print axioms TypeECRC.ftil_of_idem
#print axioms TypeECRC.etaBar_ftil
#print axioms TypeECRC.Rop_eq
#print axioms TypeECRC.P_ftil
#print axioms TypeECRC.Psi_eq
#print axioms TypeECRC.Psi_eq_theta
#print axioms TypeECRC.Psi_mul_Rop_apply
#print axioms TypeECRC.hgDX
#print axioms TypeECRC.hgDX_matrix
#print axioms TypeECRC.units_pow_paperAge_sub_one
#print axioms TypeECRC.hgDX_paper
#print axioms TypeECRC.etaBar_unitVec_paper

-- stage 4 at 2T (BT/HgDX.lean)
#print axioms TypeECRC.BT.invClass_eq
#print axioms TypeECRC.BT.paperAge_eq
#print axioms TypeECRC.BT.fQ_invc
#print axioms TypeECRC.BT.hgDX_2T
#print axioms TypeECRC.BT.hgDX_2T_matrix
#print axioms TypeECRC.BT.hgDX_2T_ages
#print axioms TypeECRC.BT.Psi_2T
#print axioms TypeECRC.BT.ftil_orthonormal_2T
#print axioms TypeECRC.BT.P_ftil_2T

-- stage 4 controls (BT/HgControls.lean)
#print axioms TypeECRC.BT.chi_zero
#print axioms TypeECRC.BT.hgDX_unconj_bad
#print axioms TypeECRC.BT.hgDX_vector_form_bad
#print axioms TypeECRC.BT.hgDX_needs_inv_symm
#print axioms TypeECRC.BT.zong_weight_bad

-- the exact statements of the main stage-4 theorems
#check @TypeECRC.hgDX
#check @TypeECRC.hgDX_matrix
#check @TypeECRC.hgDX_paper
#check @TypeECRC.Psi_mul_Rop_apply
#check @TypeECRC.BT.hgDX_2T
#check @TypeECRC.BT.hgDX_2T_matrix
#check @TypeECRC.BT.conjTable_inv

-- review fix (11 Nov 2026): BT.Relations
#print axioms TypeECRC.BT.tensor_rel
#print axioms TypeECRC.BT.oneDim_hom
#print axioms TypeECRC.BT.rowSwap_rel_bad
#print axioms TypeECRC.BT.tensor_rel_K

-- stage 5 (11 Nov 2026): TypeECRC.Bernoulli (D_X as the Bernoulli series, lem:hgages all degrees)
#print axioms TypeECRC.bern
#print axioms TypeECRC.bernGen
#print axioms TypeECRC.bernGen_mul_exp_sub_one
#print axioms TypeECRC.exp_sub_one_ne_zero
#print axioms TypeECRC.bernGen_unique
#print axioms TypeECRC.bern_zero
#print axioms TypeECRC.bern_one
#print axioms TypeECRC.bern_one_sub
#print axioms TypeECRC.bern_one_eq_zero
#print axioms TypeECRC.lineSeries
#print axioms TypeECRC.sectorLog
#print axioms TypeECRC.preExp
#print axioms TypeECRC.closedLog
#print axioms TypeECRC.coeff_closedLog
#print axioms TypeECRC.sectorLog_pair
#print axioms TypeECRC.lineSeries_zero_eq_one
#print axioms TypeECRC.sectorLog_zero_zero
#print axioms TypeECRC.preExp_pair
#print axioms TypeECRC.preExp_zero_zero
#print axioms TypeECRC.expS
#print axioms TypeECRC.constantCoeff_expS
#print axioms TypeECRC.derivative_expS
#print axioms TypeECRC.expS_mul_neg
#print axioms TypeECRC.coeff_expS_succ
#print axioms TypeECRC.coeff_one_expS
#print axioms TypeECRC.constantCoeff_closedLog
#print axioms TypeECRC.Dser
#print axioms TypeECRC.DeltaSer
#print axioms TypeECRC.constantCoeff_Dser
#print axioms TypeECRC.constantCoeff_DeltaSer
#print axioms TypeECRC.Dser_mul_DeltaSer
#print axioms TypeECRC.signLog
#print axioms TypeECRC.signLog_eq
#print axioms TypeECRC.expS_signLog
#print axioms TypeECRC.bernoulli_three'
#print axioms TypeECRC.bernoulli_four'
#print axioms TypeECRC.bernoulli_five'
#print axioms TypeECRC.bernoulli'_five
#print axioms TypeECRC.bernoulli'_six
#print axioms TypeECRC.bernoulli_six'
#print axioms TypeECRC.bern_two
#print axioms TypeECRC.bern_four
#print axioms TypeECRC.bern_six
#print axioms TypeECRC.coeffList
#print axioms TypeECRC.coeffList_six
#print axioms TypeECRC.closedLog_coeffs6
#print axioms TypeECRC.coeffList_getD
#print axioms TypeECRC.coeff_closedLog_one
#print axioms TypeECRC.coeff_closedLog_three
#print axioms TypeECRC.coeff_closedLog_five
#print axioms TypeECRC.coeff_Dser_succ
#print axioms TypeECRC.Dser_coeffs6_l
#print axioms TypeECRC.zSer
#print axioms TypeECRC.coeff_zSer
#print axioms TypeECRC.closedLog_age_shift_bad
#print axioms TypeECRC.Dser_ne_DeltaSer
#print axioms TypeECRC.even_orders_kept_bad
#print axioms TypeECRC.preExp_sign_bad

-- stage 5: TypeECRC.BT.HgDXBern (eq:hgDX at 2T with D_X the Bernoulli series)
#print axioms TypeECRC.BT.linesBT
#print axioms TypeECRC.BT.charpoly_linesBT
#print axioms TypeECRC.BT.linesBT_range
#print axioms TypeECRC.BT.linesBT_length
#print axioms TypeECRC.BT.sectorLog_linesBT
#print axioms TypeECRC.BT.preExp_linesBT
#print axioms TypeECRC.BT.preExp_linesBT_num
#print axioms TypeECRC.BT.preExp_linesBT_eq_num
#print axioms TypeECRC.BT.logTable
#print axioms TypeECRC.BT.DTable
#print axioms TypeECRC.BT.sectorLog_linesBT_coeffs
#print axioms TypeECRC.BT.Dser_linesBT_coeffs
#print axioms TypeECRC.BT.nuA
#print axioms TypeECRC.BT.nuA_coe
#print axioms TypeECRC.BT.nuA_inv_coe
#print axioms TypeECRC.BT.qF
#print axioms TypeECRC.BT.dX
#print axioms TypeECRC.BT.coeff_dX
#print axioms TypeECRC.BT.constantCoeff_dX
#print axioms TypeECRC.BT.hgDX_2T_bern
#print axioms TypeECRC.BT.hgDX_2T_bern_matrix
#print axioms TypeECRC.BT.DeltaFull
#print axioms TypeECRC.BT.prefactor_dX_mul_DeltaFull
#print axioms TypeECRC.BT.prefactor_dX_eq_inverse
#print axioms TypeECRC.BT.hgDX_2T_bern_full
#print axioms TypeECRC.BT.nuX
#print axioms TypeECRC.BT.hgDX_2T_bern_ratFunc
#print axioms TypeECRC.BT.prefactor_omitted_bad

-- the exact statements of the main stage-5 theorems
#check @TypeECRC.bernGen_mul_exp_sub_one
#check @TypeECRC.bernGen_unique
#check @TypeECRC.bern_one
#check @TypeECRC.sectorLog_pair
#check @TypeECRC.sectorLog_zero_zero
#check @TypeECRC.preExp_pair
#check @TypeECRC.preExp_zero_zero
#check @TypeECRC.expS_mul_neg
#check @TypeECRC.Dser_mul_DeltaSer
#check @TypeECRC.signLog_eq
#check @TypeECRC.closedLog_coeffs6
#check @TypeECRC.Dser_coeffs6_l
#check @TypeECRC.closedLog_age_shift_bad
#check @TypeECRC.Dser_ne_DeltaSer
#check @TypeECRC.even_orders_kept_bad
#check @TypeECRC.preExp_sign_bad
#check @TypeECRC.BT.charpoly_linesBT
#check @TypeECRC.BT.sectorLog_linesBT
#check @TypeECRC.BT.preExp_linesBT
#check @TypeECRC.BT.sectorLog_linesBT_coeffs
#check @TypeECRC.BT.Dser_linesBT_coeffs
#check @TypeECRC.BT.coeff_dX
#check @TypeECRC.BT.hgDX_2T_bern
#check @TypeECRC.BT.hgDX_2T_bern_matrix
#check @TypeECRC.BT.prefactor_dX_mul_DeltaFull
#check @TypeECRC.BT.hgDX_2T_bern_full
#check @TypeECRC.BT.hgDX_2T_bern_ratFunc
#check @TypeECRC.BT.prefactor_omitted_bad

-- stage 6, 2O (QSqrt2.lean, BO/*.lean)
#print axioms TypeECRC.r2E_sq
#print axioms TypeECRC.r2K_sq
#print axioms TypeECRC.star_r2E
#print axioms TypeECRC.star_r2K
#print axioms TypeECRC.iO_injective
#print axioms TypeECRC.iO_star
#print axioms TypeECRC.iO_r2E
#print axioms TypeECRC.iO_intCast
#print axioms TypeECRC.iO_ne_zero
#print axioms TypeECRC.embR_apply
#print axioms TypeECRC.embR_r2K
#print axioms TypeECRC.embR_injective
#print axioms TypeECRC.embR_star_r2K
#print axioms TypeECRC.embCO_apply
#print axioms TypeECRC.embCO_injective
#print axioms TypeECRC.embCO_conj
#print axioms TypeECRC.qmap_injective
#print axioms TypeECRC.qmap_star
#print axioms TypeECRC.qmap_normSq
#print axioms TypeECRC.BO.x48_mul
#print axioms TypeECRC.BO.x48_inj
#print axioms TypeECRC.BO.x48_inv
#print axioms TypeECRC.BO.x48_normSq
#print axioms TypeECRC.BO.x48_zero
#print axioms TypeECRC.BO.tab_inv_left
#print axioms TypeECRC.BO.qx_mul
#print axioms TypeECRC.BO.toQ_mul
#print axioms TypeECRC.BO.toQ_one
#print axioms TypeECRC.BO.toQ_inj
#print axioms TypeECRC.BO.toQ_normSq
#print axioms TypeECRC.BO.mul_def
#print axioms TypeECRC.BO.inv_def
#print axioms TypeECRC.BO.one_def
#print axioms TypeECRC.BO.toQ_inv
#print axioms TypeECRC.BO.card_BO
#print axioms TypeECRC.BO.toUnits_injective
#print axioms TypeECRC.BO.gen_x
#print axioms TypeECRC.BO.word_eval
#print axioms TypeECRC.BO.evalWord_mem
#print axioms TypeECRC.BO.closure_gen
#print axioms TypeECRC.BO.rep_x
#print axioms TypeECRC.BO.cls_re
#print axioms TypeECRC.BO.cls_rep
#print axioms TypeECRC.BO.cls_conj
#print axioms TypeECRC.BO.conj_rep
#print axioms TypeECRC.BO.isConj_iff_cls
#print axioms TypeECRC.BO.isConj_rep_iff
#print axioms TypeECRC.BO.cls_inv
#print axioms TypeECRC.BO.rep_inv
#print axioms TypeECRC.BO.classSize_eq
#print axioms TypeECRC.BO.card_centralizer_rep
#print axioms TypeECRC.BO.csz_mul_cent
#print axioms TypeECRC.BO.orderOf_rep
#print axioms TypeECRC.BO.orderOf_gen
#print axioms TypeECRC.BO.rep_bijective
#print axioms TypeECRC.BO.card_conjClasses
#print axioms TypeECRC.BO.card_fin8_eq_card_conjClasses
#print axioms TypeECRC.BO.firstOrthE
#print axioms TypeECRC.BO.convE0
#print axioms TypeECRC.BO.convE1
#print axioms TypeECRC.BO.convE2
#print axioms TypeECRC.BO.convE3
#print axioms TypeECRC.BO.convE4
#print axioms TypeECRC.BO.convE5
#print axioms TypeECRC.BO.convE6
#print axioms TypeECRC.BO.convE7
#print axioms TypeECRC.BO.convE
#print axioms TypeECRC.BO.inv_selfE
#print axioms TypeECRC.BO.XYE
#print axioms TypeECRC.BO.conjYXE
#print axioms TypeECRC.BO.dimsE
#print axioms TypeECRC.BO.dimL_pos
#print axioms TypeECRC.BO.chiE_rep
#print axioms TypeECRC.BO.chiE_rep_inv
#print axioms TypeECRC.BO.chi_rep
#print axioms TypeECRC.BO.chi_rep_inv
#print axioms TypeECRC.BO.chi_classFn
#print axioms TypeECRC.BO.iO_48
#print axioms TypeECRC.BO.card_BO_K
#print axioms TypeECRC.BO.chi_one
#print axioms TypeECRC.BO.dims_ne
#print axioms TypeECRC.BO.firstOrth_mul
#print axioms TypeECRC.BO.firstOrth
#print axioms TypeECRC.BO.conv_mul
#print axioms TypeECRC.BO.conv
#print axioms TypeECRC.BO.inv_self
#print axioms TypeECRC.BO.classSize_eq_csz
#print axioms TypeECRC.BO.Ybar_eq_Y
#print axioms TypeECRC.BO.X_map_sigma
#print axioms TypeECRC.BO.X_mul_Y
#print axioms TypeECRC.BO.Y_mul_X
#print axioms TypeECRC.BO.X_inv
#print axioms TypeECRC.BO.Xsigma_mul_Ybar
#print axioms TypeECRC.BO.Ybar_mul_Xsigma
#print axioms TypeECRC.BO.Xsigma_inv
#print axioms TypeECRC.BO.Ybar_eq_div_centralizer
#print axioms TypeECRC.BO.Ybar_apply
#print axioms TypeECRC.BO.inv_star_bad
#print axioms TypeECRC.BO.starTable_bad
#print axioms TypeECRC.BO.Xstar_mul_Ybar_ne_one
#print axioms TypeECRC.BO.Xstar_inv_ne_Ybar
#print axioms TypeECRC.BO.swap_firstOrth_still
#print axioms TypeECRC.BO.swap_conv_bad
#print axioms TypeECRC.BO.starTable_eq
#print axioms TypeECRC.BO.starTable_firstOrth_still
#print axioms TypeECRC.BO.starTable_conv_still
#print axioms TypeECRC.BO.conv_wrongWeight_bad
#print axioms TypeECRC.BO.firstOrth_wrongEntry_bad
#print axioms TypeECRC.BO.tensor_rel
#print axioms TypeECRC.BO.oneDim_hom
#print axioms TypeECRC.BO.Q8_normal
#print axioms TypeECRC.BO.factor_Q8
#print axioms TypeECRC.BO.galois_rows
#print axioms TypeECRC.BO.galois_pow5
#print axioms TypeECRC.BO.cls_pow5
#print axioms TypeECRC.BO.rowSwap_rel_still
#print axioms TypeECRC.BO.two_re_cert
#print axioms TypeECRC.BO.rowSwap_trace_bad
#print axioms TypeECRC.BO.rowSwap3_rel_bad
#print axioms TypeECRC.BO.tensor_rel_K
#print axioms TypeECRC.BO.chi_galois_K
#print axioms TypeECRC.BO.Msu_mul
#print axioms TypeECRC.BO.trace_Msu
#print axioms TypeECRC.BO.det_Msu
#print axioms TypeECRC.BO.rhoC_mul
#print axioms TypeECRC.BO.rhoC_one
#print axioms TypeECRC.BO.trace_rhoC
#print axioms TypeECRC.BO.det_rhoC
#print axioms TypeECRC.BO.rhoBO_mul
#print axioms TypeECRC.BO.rhoBO_one
#print axioms TypeECRC.BO.det_rhoBO
#print axioms TypeECRC.BO.toQ_re
#print axioms TypeECRC.BO.chiV_eq_two_re
#print axioms TypeECRC.BO.chiV_eq_trace
#print axioms TypeECRC.BO.charpoly_rhoBO
#print axioms TypeECRC.BO.fQ_mem
#print axioms TypeECRC.BO.embR_chiV
#print axioms TypeECRC.BO.two_cos_age
#print axioms TypeECRC.BO.charpoly_rep_eq
#print axioms TypeECRC.BO.age_swap_bad
#print axioms TypeECRC.BO.classOf_eq
#print axioms TypeECRC.BO.classOf_one
#print axioms TypeECRC.BO.classData_classSize
#print axioms TypeECRC.BO.chi_isClassFn
#print axioms TypeECRC.BO.card_ne
#print axioms TypeECRC.BO.chi_firstOrth
#print axioms TypeECRC.BO.chi_conv
#print axioms TypeECRC.BO.chi_convAt
#print axioms TypeECRC.BO.chi_convDiv
#print axioms TypeECRC.BO.chi_inv_sigma
#print axioms TypeECRC.BO.X_eq
#print axioms TypeECRC.BO.Y_eq
#print axioms TypeECRC.BO.Ybar_eq
#print axioms TypeECRC.BO.X_inv_general
#print axioms TypeECRC.BO.second_orth_2O
#print axioms TypeECRC.BO.conjTable_inv
#print axioms TypeECRC.BO.conjTable_inv_eq_Xsigma_inv
#print axioms TypeECRC.BO.conjTable_inv_apply
#print axioms TypeECRC.BO.idem_complete
#print axioms TypeECRC.BO.idem_eq
#print axioms TypeECRC.BO.classSum_mul_idem_2O
#print axioms TypeECRC.BO.theta_idem_2O
#print axioms TypeECRC.BO.theta_classSum_mul_idem_2O
#print axioms TypeECRC.BO.invClass_eq
#print axioms TypeECRC.BO.paperAge_eq
#print axioms TypeECRC.BO.hgDX_2O
#print axioms TypeECRC.BO.hgDX_2O_matrix
#print axioms TypeECRC.BO.hgDX_2O_ages
#print axioms TypeECRC.BO.Psi_2O
#print axioms TypeECRC.BO.ftil_orthonormal_2O
#print axioms TypeECRC.BO.P_ftil_2O
#print axioms TypeECRC.BO.chi_zero
#print axioms TypeECRC.BO.cent_zero
#print axioms TypeECRC.BO.hgDX_galois_bad
#print axioms TypeECRC.BO.hgDX_vector_form_bad
#print axioms TypeECRC.BO.zong_weight_bad
#print axioms TypeECRC.BO.charpoly_linesBO
#print axioms TypeECRC.BO.linesBO_range
#print axioms TypeECRC.BO.linesBO_length
#print axioms TypeECRC.BO.sectorLog_linesBO
#print axioms TypeECRC.BO.preExp_linesBO
#print axioms TypeECRC.BO.preExp_linesBO_num
#print axioms TypeECRC.BO.sectorLog_linesBO_coeffs
#print axioms TypeECRC.BO.Dser_linesBO_coeffs
#print axioms TypeECRC.BO.DTable_age_swap_bad
#print axioms TypeECRC.BO.nuA_coe
#print axioms TypeECRC.BO.nuA_inv_coe
#print axioms TypeECRC.BO.coeff_dX
#print axioms TypeECRC.BO.constantCoeff_dX
#print axioms TypeECRC.BO.hgDX_2O_bern
#print axioms TypeECRC.BO.hgDX_2O_bern_matrix
#print axioms TypeECRC.BO.prefactor_dX_mul_DeltaFull
#print axioms TypeECRC.BO.prefactor_dX_eq_inverse
#print axioms TypeECRC.BO.hgDX_2O_bern_full
#print axioms TypeECRC.BO.hgDX_2O_bern_ratFunc
#print axioms TypeECRC.BO.prefactor_omitted_bad

-- the exact statements of the main stage-6 (2O) theorems
#check @TypeECRC.BO.closure_gen
#check @TypeECRC.BO.isConj_iff_cls
#check @TypeECRC.BO.card_centralizer_rep
#check @TypeECRC.BO.orderOf_rep
#check @TypeECRC.BO.convE
#check @TypeECRC.BO.firstOrth
#check @TypeECRC.BO.inv_self
#check @TypeECRC.BO.Xsigma_inv
#check @TypeECRC.BO.Ybar_eq_div_centralizer
#check @TypeECRC.BO.tensor_rel
#check @TypeECRC.BO.galois_rows
#check @TypeECRC.BO.galois_pow5
#check @TypeECRC.BO.chiV_eq_trace
#check @TypeECRC.BO.two_cos_age
#check @TypeECRC.BO.charpoly_rep_eq
#check @TypeECRC.BO.conjTable_inv
#check @TypeECRC.BO.conjTable_inv_apply
#check @TypeECRC.BO.hgDX_2O
#check @TypeECRC.BO.hgDX_2O_matrix
#check @TypeECRC.BO.hgDX_2O_ages
#check @TypeECRC.BO.charpoly_linesBO
#check @TypeECRC.BO.linesBO_range
#check @TypeECRC.BO.sectorLog_linesBO_coeffs
#check @TypeECRC.BO.Dser_linesBO_coeffs
#check @TypeECRC.BO.hgDX_2O_bern
#check @TypeECRC.BO.hgDX_2O_bern_matrix
#check @TypeECRC.BO.hgDX_2O_bern_full
#check @TypeECRC.BO.hgDX_2O_bern_ratFunc
#check @TypeECRC.BO.inv_star_bad
#check @TypeECRC.BO.Xstar_inv_ne_Ybar
#check @TypeECRC.BO.swap_conv_bad
#check @TypeECRC.BO.starTable_conv_still
#check @TypeECRC.BO.rowSwap_trace_bad
#check @TypeECRC.BO.age_swap_bad
#check @TypeECRC.BO.hgDX_galois_bad
#check @TypeECRC.BO.hgDX_vector_form_bad
#check @TypeECRC.BO.zong_weight_bad
#check @TypeECRC.BO.prefactor_omitted_bad
#check @TypeECRC.BO.DTable_age_swap_bad

-- stage 6: 2I (QSqrt5, BI/*), 12 Nov 2026
#print axioms TypeECRC.not_isSquare_five
#print axioms TypeECRC.phiZ_sq
#print axioms TypeECRC.phiZ_mul_inv
#print axioms TypeECRC.phiK_rel
#print axioms TypeECRC.star_phiZ
#print axioms TypeECRC.star_phiK
#print axioms TypeECRC.star_ne_id
#print axioms TypeECRC.iZ5_injective
#print axioms TypeECRC.iZ5_star
#print axioms TypeECRC.iZ5_phi
#print axioms TypeECRC.iZ5_intCast
#print axioms TypeECRC.iZ5_ne_zero
#print axioms TypeECRC.phiR_sq
#print axioms TypeECRC.phiR_pos
#print axioms TypeECRC.phiR_rel
#print axioms TypeECRC.emb5R_apply
#print axioms TypeECRC.emb5R_phi
#print axioms TypeECRC.emb5R_injective
#print axioms TypeECRC.emb5R_star_phi
#print axioms TypeECRC.emb5C_apply
#print axioms TypeECRC.emb5C_conj
#print axioms TypeECRC.R8.zmul
#print axioms TypeECRC.R8.toH_mul
#print axioms TypeECRC.R8.toH_dbl
#print axioms TypeECRC.R8.toH_conj
#print axioms TypeECRC.R8.toH_injective
#print axioms TypeECRC.R8.normSq_toH
#print axioms TypeECRC.BICert.allN_true
#print axioms TypeECRC.BICert.allF_true
#print axioms TypeECRC.BICert.sumN_eq
#print axioms TypeECRC.BICert.sumF_eq
#print axioms TypeECRC.BICert.toZ5_apply
#print axioms TypeECRC.BICert.toZ5_zmulP
#print axioms TypeECRC.BICert.toZ5_sumF
#print axioms TypeECRC.BICert.toZ5_natPair
#print axioms TypeECRC.BICert.toZ5_zero
#print axioms TypeECRC.BIData.qmap5_mul
#print axioms TypeECRC.BIData.qmap5_add
#print axioms TypeECRC.BIData.qmap5_star
#print axioms TypeECRC.BIData.qmap5_injective
#print axioms TypeECRC.BIData.qmap5_normSq
#print axioms TypeECRC.BIData.cert_gen
#print axioms TypeECRC.BIData.cert_tab
#print axioms TypeECRC.BIData.cert_one
#print axioms TypeECRC.BIData.cert_inj
#print axioms TypeECRC.BIData.cert_inv
#print axioms TypeECRC.BIData.cert_nsq
#print axioms TypeECRC.BIData.gidx_lt
#print axioms TypeECRC.BIData.gidx_red
#print axioms TypeECRC.BIData.raw_gen
#print axioms TypeECRC.BIData.foldF_val
#print axioms TypeECRC.BIData.tab_eq_foldF
#print axioms TypeECRC.BIData.tab_zero
#print axioms TypeECRC.BIData.raw_inj
#print axioms TypeECRC.BIData.raw_inv
#print axioms TypeECRC.BIData.tab_invTab
#print axioms TypeECRC.BIData.q2_normSq
#print axioms TypeECRC.BIData.q2_inj
#print axioms TypeECRC.BIData.q2_inv
#print axioms TypeECRC.BIData.q2_zero
#print axioms TypeECRC.BIData.toQF_of_raw
#print axioms TypeECRC.BIData.toQF_gen
#print axioms TypeECRC.BIData.toQF_foldF
#print axioms TypeECRC.BIData.toQF_zero
#print axioms TypeECRC.BIData.toQF_tab
#print axioms TypeECRC.BIData.toQF_inj
#print axioms TypeECRC.BIData.toQF_normSq
#print axioms TypeECRC.BIData.toQF_inv
#print axioms TypeECRC.BI.toQ_mul
#print axioms TypeECRC.BI.toQ_one
#print axioms TypeECRC.BI.toQ_inj
#print axioms TypeECRC.BI.toQ_normSq
#print axioms TypeECRC.BI.mul_def
#print axioms TypeECRC.BI.inv_def
#print axioms TypeECRC.BI.one_def
#print axioms TypeECRC.BI.toQ_inv
#print axioms TypeECRC.BI.card_BI
#print axioms TypeECRC.BI.toUnits_injective
#print axioms TypeECRC.BI.raw_gens
#print axioms TypeECRC.BI.gen_q2
#print axioms TypeECRC.BI.iZ5_mk
#print axioms TypeECRC.BI.gen_q
#print axioms TypeECRC.BI.toQ_gi
#print axioms TypeECRC.BI.gF_mem
#print axioms TypeECRC.BI.closure_gens'
#print axioms TypeECRC.BI.invc_eq_id
#print axioms TypeECRC.BI.rep_eq
#print axioms TypeECRC.BI.toQ_rep_one
#print axioms TypeECRC.BI.cls_rep
#print axioms TypeECRC.BI.cert_conjGen
#print axioms TypeECRC.BI.cert_wit
#print axioms TypeECRC.BI.cert_clsInv
#print axioms TypeECRC.BI.cert_csz
#print axioms TypeECRC.BI.cert_cent
#print axioms TypeECRC.BI.cls_conj_gen
#print axioms TypeECRC.BI.cls_conj
#print axioms TypeECRC.BI.wit_conj
#print axioms TypeECRC.BI.isConj_iff_cls
#print axioms TypeECRC.BI.isConj_rep_iff
#print axioms TypeECRC.BI.cls_inv
#print axioms TypeECRC.BI.rep_inv
#print axioms TypeECRC.BI.classSize_eq
#print axioms TypeECRC.BI.card_centralizer_rep
#print axioms TypeECRC.BI.csz_mul_cent
#print axioms TypeECRC.BI.orderOf_rep
#print axioms TypeECRC.BI.orderOf_gens
#print axioms TypeECRC.BI.rep_bijective
#print axioms TypeECRC.BI.card_conjClasses
#print axioms TypeECRC.BI.card_fin9_eq_card_conjClasses
#print axioms TypeECRC.BI.cert_XE
#print axioms TypeECRC.BI.XE_eq
#print axioms TypeECRC.BI.chiE_eq
#print axioms TypeECRC.BI.toZ5_120
#print axioms TypeECRC.BI.toZ5_ite
#print axioms TypeECRC.BI.cert_firstOrth
#print axioms TypeECRC.BI.cert_convAt
#print axioms TypeECRC.BI.cert_XY
#print axioms TypeECRC.BI.cert_YX
#print axioms TypeECRC.BI.firstOrthE
#print axioms TypeECRC.BI.convAtE
#print axioms TypeECRC.BI.XYE
#print axioms TypeECRC.BI.YXE
#print axioms TypeECRC.BI.dimsE
#print axioms TypeECRC.BI.dimL_pos
#print axioms TypeECRC.BI.chiE_inv
#print axioms TypeECRC.BI.chiE_rep
#print axioms TypeECRC.BI.chi_rep
#print axioms TypeECRC.BI.chi_inv
#print axioms TypeECRC.BI.chi_rep_inv
#print axioms TypeECRC.BI.chi_classFn
#print axioms TypeECRC.BI.iZ5_120
#print axioms TypeECRC.BI.card_BI_K
#print axioms TypeECRC.BI.chi_one
#print axioms TypeECRC.BI.dims_ne
#print axioms TypeECRC.BI.firstOrth_mul
#print axioms TypeECRC.BI.firstOrth
#print axioms TypeECRC.BI.convAt_mul
#print axioms TypeECRC.BI.emb5C_chi_inv
#print axioms TypeECRC.BI.chi_inv_sigma
#print axioms TypeECRC.BI.classSize_eq_csz
#print axioms TypeECRC.BI.Ybar_eq_Y
#print axioms TypeECRC.BI.X_map_sigma
#print axioms TypeECRC.BI.X_mul_Ybar
#print axioms TypeECRC.BI.X_mul_Y
#print axioms TypeECRC.BI.Y_mul_X
#print axioms TypeECRC.BI.X_inv
#print axioms TypeECRC.BI.Xsigma_mul_Ybar
#print axioms TypeECRC.BI.Ybar_mul_Xsigma
#print axioms TypeECRC.BI.Xsigma_inv
#print axioms TypeECRC.BI.Ybar_eq_div_centralizer
#print axioms TypeECRC.BI.Ybar_apply
#print axioms TypeECRC.BI.cert_rel
#print axioms TypeECRC.BI.rel_col
#print axioms TypeECRC.BI.rel_E
#print axioms TypeECRC.BI.rel_K
#print axioms TypeECRC.BI.swap22_rel_bad
#print axioms TypeECRC.BI.swap44_rel_bad
#print axioms TypeECRC.BI.foCheck_paper
#print axioms TypeECRC.BI.convCheck_paper
#print axioms TypeECRC.BI.inv_star_bad
#print axioms TypeECRC.BI.starTable_bad
#print axioms TypeECRC.BI.Xstar_mul_Ybar_ne_one
#print axioms TypeECRC.BI.Xstar_inv_ne_Ybar
#print axioms TypeECRC.BI.swap_firstOrth_still
#print axioms TypeECRC.BI.swap_conv_bad
#print axioms TypeECRC.BI.galTable_eq
#print axioms TypeECRC.BI.galTable_conv_still
#print axioms TypeECRC.BI.conv_wrongWeight_bad
#print axioms TypeECRC.BI.firstOrth_wrongEntry_bad
#print axioms TypeECRC.BI.allN_of_forall
#print axioms TypeECRC.BI.allF_of_forall
#print axioms TypeECRC.BI.toZ5_inj
#print axioms TypeECRC.BI.foCheck_of_forall
#print axioms TypeECRC.BI.convCheck_of_forall
#print axioms TypeECRC.BI.foCheck_of_firstOrthE
#print axioms TypeECRC.BI.chiE_one_eq
#print axioms TypeECRC.BI.convCheck_of_convAtE
#print axioms TypeECRC.BI.chs_table
#print axioms TypeECRC.BI.chs_eq
#print axioms TypeECRC.BI.chs_one
#print axioms TypeECRC.BI.swap_conv_bad_Z5
#print axioms TypeECRC.BI.toZ5_60
#print axioms TypeECRC.BI.conv_wrongWeight_bad_Z5
#print axioms TypeECRC.BI.XEbad_table
#print axioms TypeECRC.BI.XEbad_ne
#print axioms TypeECRC.BI.firstOrth_wrongEntry_bad_Z5
#print axioms TypeECRC.rho5_mul
#print axioms TypeECRC.trace_rho5
#print axioms TypeECRC.det_rho5
#print axioms TypeECRC.charpoly_rho5
#print axioms TypeECRC.BI.rhoC_mul
#print axioms TypeECRC.BI.cert_twoRe
#print axioms TypeECRC.BI.chiV_eq_two_re
#print axioms TypeECRC.BI.chiV_eq_trace
#print axioms TypeECRC.BI.charpoly_rhoC
#print axioms TypeECRC.BI.fQ_mem
#print axioms TypeECRC.BI.iZ5_phiInv
#print axioms TypeECRC.BI.emb5R_phiR
#print axioms TypeECRC.BI.emb5R_chiV
#print axioms TypeECRC.BI.sqrt5_sq
#print axioms TypeECRC.BI.cos_two_pi_div_five
#print axioms TypeECRC.BI.two_cos_age
#print axioms TypeECRC.BI.two_cos_age_chi
#print axioms TypeECRC.BI.charpoly_rep_eq
#print axioms TypeECRC.BI.fQ_invc
#print axioms TypeECRC.BI.classOf_eq
#print axioms TypeECRC.BI.classOf_one
#print axioms TypeECRC.BI.classData_classSize
#print axioms TypeECRC.BI.chi_isClassFn
#print axioms TypeECRC.BI.card_ne
#print axioms TypeECRC.BI.chi_firstOrth
#print axioms TypeECRC.BI.chi_convAt
#print axioms TypeECRC.BI.chi_conv
#print axioms TypeECRC.BI.chi_convDiv
#print axioms TypeECRC.BI.chi_inv_sigma'
#print axioms TypeECRC.BI.X_eq
#print axioms TypeECRC.BI.Y_eq
#print axioms TypeECRC.BI.Ybar_eq
#print axioms TypeECRC.BI.X_inv_general
#print axioms TypeECRC.BI.second_orth_2I
#print axioms TypeECRC.BI.conjTable_inv
#print axioms TypeECRC.BI.conjTable_inv_eq_Xsigma_inv
#print axioms TypeECRC.BI.conjTable_inv_apply
#print axioms TypeECRC.BI.idem_complete
#print axioms TypeECRC.BI.idem_eq
#print axioms TypeECRC.BI.classSum_mul_idem_2I
#print axioms TypeECRC.BI.theta_idem_2I
#print axioms TypeECRC.BI.theta_classSum_mul_idem_2I
#print axioms TypeECRC.BI.invClass_eq
#print axioms TypeECRC.BI.paperAge_eq
#print axioms TypeECRC.BI.hgDX_2I
#print axioms TypeECRC.BI.hgDX_2I_matrix
#print axioms TypeECRC.BI.hgDX_2I_ages
#print axioms TypeECRC.BI.Psi_2I
#print axioms TypeECRC.BI.ftil_orthonormal_2I
#print axioms TypeECRC.BI.P_ftil_2I
#print axioms TypeECRC.BI.chi_zero
#print axioms TypeECRC.BI.cent_zero
#print axioms TypeECRC.BI.hgDX_galois_bad
#print axioms TypeECRC.BI.hgDX_vector_form_bad
#print axioms TypeECRC.BI.zong_weight_bad
#print axioms TypeECRC.BI.charpoly_linesBI
#print axioms TypeECRC.BI.linesBI_range
#print axioms TypeECRC.BI.linesBI_length
#print axioms TypeECRC.BI.sectorLog_linesBI
#print axioms TypeECRC.BI.preExp_linesBI
#print axioms TypeECRC.BI.preExp_linesBI_num
#print axioms TypeECRC.BI.preExp_linesBI_eq_num
#print axioms TypeECRC.BI.sectorLog_linesBI_coeffs
#print axioms TypeECRC.BI.Dser_linesBI_coeffs
#print axioms TypeECRC.BI.Dser_fQ_coeffs
#print axioms TypeECRC.BI.nuA_coe
#print axioms TypeECRC.BI.nuA_inv_coe
#print axioms TypeECRC.BI.coeff_dX
#print axioms TypeECRC.BI.constantCoeff_dX
#print axioms TypeECRC.BI.hgDX_2I_bern
#print axioms TypeECRC.BI.hgDX_2I_bern_matrix
#print axioms TypeECRC.BI.prefactor_dX_mul_DeltaFull
#print axioms TypeECRC.BI.prefactor_dX_eq_inverse
#print axioms TypeECRC.BI.hgDX_2I_bern_full
#print axioms TypeECRC.BI.hgDX_2I_bern_ratFunc
#print axioms TypeECRC.BI.prefactor_omitted_bad
#print axioms TypeECRC.BI.swapped_age_bad
#print axioms TypeECRC.BI.swapped_age_D_bad
-- stage 6b (13 Nov 2026), 2I: the exact statements of the mathematical controls and of the new corollary
#check @TypeECRC.BI.swap_conv_bad_Z5
#check @TypeECRC.BI.conv_wrongWeight_bad_Z5
#check @TypeECRC.BI.firstOrth_wrongEntry_bad_Z5
#check @TypeECRC.BI.two_cos_age_chi
#check @TypeECRC.BI.Dser_fQ_coeffs

-- stage 7 (14 Nov 2026): lem:hgcalOP with explicit, named hypotheses (every theorem of the three new modules)
-- TypeECRC.HgCalOP (objects, the nine named hypotheses, P-lemmas, hgcalOP, the Q6 lemmas)
#print axioms TypeECRC.nuA_coe
#print axioms TypeECRC.nuA_inv_coe
#print axioms TypeECRC.C_inv_mul_C
#print axioms TypeECRC.C_mul_C_inv
#print axioms TypeECRC.GroupHyps.hf01
#print axioms TypeECRC.tripleCount_one
#print axioms TypeECRC.gramOf_c3Class
#print axioms TypeECRC.etaBar_eq_dot
#print axioms TypeECRC.PsiG_gramBar
#print axioms TypeECRC.tri_one
#print axioms TypeECRC.sum_tripleCount
#print axioms TypeECRC.ftil_isNormIdemFrame
#print axioms TypeECRC.frameInv_mul_frameMat
#print axioms TypeECRC.frameMat_mul_frameInv
#print axioms TypeECRC.frameMat_mul_frameInv_assoc
#print axioms TypeECRC.diag_mul_frameMat
#print axioms TypeECRC.calR_frame
#print axioms TypeECRC.calR_one
#print axioms TypeECRC.calR_diagonal
#print axioms TypeECRC.Rop_injective
#print axioms TypeECRC.DeltaPre_eBG
#print axioms TypeECRC.DeltaPreInv_mul_DeltaPre
#print axioms TypeECRC.DeltaPre_comm
#print axioms TypeECRC.DeltaPre_mul_diagonal_assoc
#print axioms TypeECRC.DeltaPre_mul_EBG
#print axioms TypeECRC.DeltaPre_mul_EBG_assoc
#print axioms TypeECRC.ofDeltaPreEBG
#print axioms TypeECRC.DeltaPre_isometry
#print axioms TypeECRC.DeltaPre_eq_lines
#print axioms TypeECRC.sum_linesOf
#print axioms TypeECRC.sEuInv_eq_log
#print axioms TypeECRC.tsengLine_pair
#print axioms TypeECRC.tsengLine_zero_eq_one
#print axioms TypeECRC.s0Exp_linesOf
#print axioms TypeECRC.isZ0Exp_iff
#print axioms TypeECRC.sum_tsengLine_linesOf
#print axioms TypeECRC.tsengDelta_linesOf
#print axioms TypeECRC.tsengOp_zero
#print axioms TypeECRC.tsengLine_sDraft
#print axioms TypeECRC.sum_tsengLine_sDraft_linesOf
#print axioms TypeECRC.tsengOp_sDraft_zero
#print axioms TypeECRC.rescale_expS
#print axioms TypeECRC.rescale_neg_closedLog
#print axioms TypeECRC.evalNeg_Dser
#print axioms TypeECRC.evalNeg_DeltaSer
#print axioms TypeECRC.evalNeg_zSer
#print axioms TypeECRC.evalNeg_dXg_mul
#print axioms TypeECRC.constantCoeff_zSer
#print axioms TypeECRC.constantCoeff_dXg
#print axioms TypeECRC.isRMat_diagonal
#print axioms TypeECRC.isRMat_diag_dXg
#print axioms TypeECRC.isRMat_one
#print axioms TypeECRC.hgcalOP
#print axioms TypeECRC.hgcalOP_of_hyps
#print axioms TypeECRC.ages_unique
#print axioms TypeECRC.GroupHyps.ages_unique
#print axioms TypeECRC.IsNormIdemFrame.norm_mul_eta
#print axioms TypeECRC.IsNormIdemFrame.norm_unique
#print axioms TypeECRC.normX_unique
#print axioms TypeECRC.normX_unique_c3Class
-- TypeECRC.HgCalOPControls (models, joint satisfiability, drop-one and perturbation controls)
#print axioms TypeECRC.one_ne_Rop_dXg
#print axioms TypeECRC.calR_one_ne
#print axioms TypeECRC.mat_H3
#print axioms TypeECRC.mat_H5
#print axioms TypeECRC.mat_H7
#print axioms TypeECRC.mat_H9
#print axioms TypeECRC.mat_H10
#print axioms TypeECRC.zTw_eq
#print axioms TypeECRC.hyps_satisfiable
#print axioms TypeECRC.loc_needed
#print axioms TypeECRC.tseng_needed
#print axioms TypeECRC.nat_needed
#print axioms TypeECRC.jk_needed
#print axioms TypeECRC.da_needed
#print axioms TypeECRC.gt_needed
#print axioms TypeECRC.uniq_needed
#print axioms TypeECRC.C_ite
#print axioms TypeECRC.tri_c3Bad1
#print axioms TypeECRC.not_frameX_c3Bad1
#print axioms TypeECRC.ob3_needed
#print axioms TypeECRC.eBG_ne_ftil
#print axioms TypeECRC.DeltaPre_eBG_wrong_sign
#print axioms TypeECRC.s0_needed
#print axioms TypeECRC.DeltaSer_ne_dXg
#print axioms TypeECRC.sign_needed
#print axioms TypeECRC.normBG_ne_normX
#print axioms TypeECRC.dil_needed
-- TypeECRC.HgCalOPInst (the instances 2T, 2O, 2I)
#print axioms TypeECRC.fQ_ne_2T
#print axioms TypeECRC.fQ_ne_2O
#print axioms TypeECRC.fQ_ne_2I
#print axioms TypeECRC.ages_2T
#print axioms TypeECRC.ages_2O
#print axioms TypeECRC.ages_2I
#print axioms TypeECRC.groupHyps_2T
#print axioms TypeECRC.groupHyps_2O
#print axioms TypeECRC.groupHyps_2I
#print axioms TypeECRC.not_groupHyps_fBad
#print axioms TypeECRC.hgcalOP_2T
#print axioms TypeECRC.hgcalOP_2O
#print axioms TypeECRC.hgcalOP_2I
#print axioms TypeECRC.hgcalOP_2T_ratFunc
#print axioms TypeECRC.hyps_satisfiable_2T
#print axioms TypeECRC.hyps_satisfiable_2O
#print axioms TypeECRC.hyps_satisfiable_2I
#print axioms TypeECRC.ob3_side_2T
#print axioms TypeECRC.nuX_side
-- the exact statements of the main stage-7 declarations (and the nine fields of Hyps)
#check @TypeECRC.hgcalOP
#check @TypeECRC.hgcalOP_2T
#check @TypeECRC.hgcalOP_2O
#check @TypeECRC.hgcalOP_2I
#check @TypeECRC.Hyps
#print TypeECRC.Hyps

-- stage 7 fix round (14 Nov 2026): the field GroupHyps.chiV_row with its control, and the fidelity controls
-- TypeECRC.HgCalOPControls (one fidelity control for every premise inside a named hypothesis, and helpers)
#print axioms TypeECRC.not_isRMat_zero
#print axioms TypeECRC.diagonal_dXg_ne_one
#print axioms TypeECRC.DeltaPre_ne_one
#print axioms TypeECRC.tsengOp_one_ne_zero
#print axioms TypeECRC.fid_H3_isZ0Exp
#print axioms TypeECRC.fid_H5_isometry
#print axioms TypeECRC.fid_H5_isZ0Exp
#print axioms TypeECRC.fid_H9_frameX
#print axioms TypeECRC.fid_H10_frameX
#print axioms TypeECRC.fid_H10_isRMat1
#print axioms TypeECRC.fid_H10_isRMat2
-- TypeECRC.HgCalOPInst (the chiV_row control at 2T and the uniqueness of the row and the ages at 2T)
#print axioms TypeECRC.chiVSw_not_row
#print axioms TypeECRC.not_groupHyps_cooked
#print axioms TypeECRC.groupHyps_2T_f_unique
-- the exact statements of the new controls, and the fields of GroupHyps (with chiV_row)
#check @TypeECRC.fid_H3_isZ0Exp
#check @TypeECRC.fid_H5_isometry
#check @TypeECRC.fid_H5_isZ0Exp
#check @TypeECRC.fid_H9_frameX
#check @TypeECRC.fid_H10_frameX
#check @TypeECRC.fid_H10_isRMat1
#check @TypeECRC.fid_H10_isRMat2
#check @TypeECRC.not_groupHyps_cooked
#check @TypeECRC.groupHyps_2T_f_unique
#print TypeECRC.GroupHyps
