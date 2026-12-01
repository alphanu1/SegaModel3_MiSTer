# keepchk.tcl: the worst setup slack through each kept net, and from / to each dont_merge copy, at slow 100 and
# slow -40 C, into keepchk.txt (for v64's take-back of keeps and copies that the relaxed fits show unneeded)
project_open Model3
create_timing_netlist
read_sdc
set fo [open keepchk.txt w]
set nets {ft_inc fr_inc pc_inc cw_gok bt_g bt_g0 bt_g1 bt_g2 pc_ok hl0 hl1 hl2 hl3 issue_dk wb_rdk x_pre x_ovg ca_alt ca_fw
          k_xl k_yl k_xh k_yh crv_o crl_we m2_oth dq4_sl dq4_rd dq4_fw dq4_sf wb_sl ra_k rb_k rs_k}
set regs {hr_a hr_b hr_s run_a run_b run_c run_d run_e run_ah run_q4 run_m4 run_wr op_xb op_yb op_xa op_ya ex_kq ex_clzq flq_d m2_wm tgw_q}
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach n $nets {
    set c [get_nets -nowarn "*u_ip|${n}" ]
    if {[get_collection_size $c] == 0} { set c [get_nets -nowarn "*u_ip|${n}\[*" ] }
    if {[get_collection_size $c] == 0} { set c [get_nets -nowarn "*u_rf|${n}*" ] }
    if {[get_collection_size $c] == 0} { puts $fo "$temp net $n none"; continue }
    set w 99
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -through $c] { set w [get_path_info $p -slack] }
    puts $fo [format "%s net %s %.3f" $temp $n $w]
  }
  foreach n $regs {
    set k [get_keepers -nowarn "*u_ip|${n}"]
    if {[get_collection_size $k] == 0} { set k [get_keepers -nowarn "*u_ip|${n}\[*"] }
    if {[get_collection_size $k] == 0} { set k [get_keepers -nowarn "*u_ip|${n}*"] }
    if {[get_collection_size $k] == 0} { puts $fo "$temp reg $n none"; continue }
    set wf 99; set wt 99
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $k] { set wf [get_path_info $p -slack] }
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -to $k] { set wt [get_path_info $p -slack] }
    puts $fo [format "%s reg %s from %.3f to %.3f" $temp $n $wf $wt]
  }
}
close $fo
project_close
