# cf_fpu_units (cpu-func): the double unit's multi-clock paths, for the full-chip SDC. cf_fpu_fma with MC = 1:
#   operand registers -> R1 2 clocks, R1 -> R3 2, R3 -> R4 2, R4 -> R6a 3, R6a -> R8 (the output register) 3.
# From cpu-rebuild/wt/pZ89c/Model3.sdc (its mc12.sdc lines, "ppc_fpu_fma MC"), with dfmc_top's operand registers r* named
# as cf_fpu_units' dr_* and the unit as cf_fpu_fma:u_fma. Any instance of cf_fpu_units matches (one in the CPU).
# A set_max_delay on these paths (the fitter-only bar) ranks above a multicycle: keep the unit out of it, as the
# closure track's m3_fpk does.
set cf_fpu_dop [get_keepers -nowarn {*cf_fpu_units:*|dr_a[*] *cf_fpu_units:*|dr_b[*] *cf_fpu_units:*|dr_c[*] *cf_fpu_units:*|dr_op[*] *cf_fpu_units:*|dr_single *cf_fpu_units:*|dr_ctl[*] *cf_fpu_units:*|dr_tag[*] *cf_fpu_units:*|dr_ka[*] *cf_fpu_units:*|dr_kb[*] *cf_fpu_units:*|dr_kc[*] *cf_fpu_units:*|dr_dec[*] *cf_fpu_units:*|dr_bn}]
set cf_fpu_r1  [get_keepers -nowarn {*cf_fpu_fma:u_fma|*r1_alo* *cf_fpu_fma:u_fma|*r1_ahi* *cf_fpu_fma:u_fma|*r1_pon* *cf_fpu_fma:u_fma|*r1_clo* *cf_fpu_fma:u_fma|*r1_chi* *cf_fpu_fma:u_fma|*r1_b[* *cf_fpu_fma:u_fma|*r1_sh* *cf_fpu_fma:u_fma|*r1_e0* *cf_fpu_fma:u_fma|*r1_sp* *cf_fpu_fma:u_fma|*r1_sb* *cf_fpu_fma:u_fma|*r1_effsub* *cf_fpu_fma:u_fma|*r1_sd* *cf_fpu_fma:u_fma|*Mult*}]
set cf_fpu_r3  [get_keepers -nowarn {*cf_fpu_fma:u_fma|*r3_q*}]
set cf_fpu_r4  [get_keepers -nowarn {*cf_fpu_fma:u_fma|r4.*}]
set cf_fpu_r6a [get_keepers -nowarn {*cf_fpu_fma:u_fma|q6* *cf_fpu_fma:u_fma|m6q* *cf_fpu_fma:u_fma|n2q* *cf_fpu_fma:u_fma|shl6*}]
set cf_fpu_r8  [get_keepers -nowarn {*cf_fpu_fma:u_fma|out_res* *cf_fpu_fma:u_fma|out_flags* *cf_fpu_fma:u_fma|out_tag* *cf_fpu_fma:u_fma|out_div*}]
set_multicycle_path -setup 2 -from $cf_fpu_dop -to $cf_fpu_r1
set_multicycle_path -hold 1  -from $cf_fpu_dop -to $cf_fpu_r1
set_multicycle_path -setup 2 -from $cf_fpu_r1  -to $cf_fpu_r3
set_multicycle_path -hold 1  -from $cf_fpu_r1  -to $cf_fpu_r3
set_multicycle_path -setup 2 -from $cf_fpu_r3  -to $cf_fpu_r4
set_multicycle_path -hold 1  -from $cf_fpu_r3  -to $cf_fpu_r4
set_multicycle_path -setup 3 -from $cf_fpu_r4  -to $cf_fpu_r6a
set_multicycle_path -hold 2  -from $cf_fpu_r4  -to $cf_fpu_r6a
set_multicycle_path -setup 3 -from $cf_fpu_r6a -to $cf_fpu_r8
set_multicycle_path -hold 2  -from $cf_fpu_r6a -to $cf_fpu_r8
