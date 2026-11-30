# pzpath12.tcl: probeZ61r's families for v62, worst path each at slow 100 and slow -40 C, cell by cell, into pzpath12.txt
project_open Model3
create_timing_netlist
read_sdc
set fo [open pzpath12.txt w]
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {fr to} { *u_ip|ht_a* *u_ip|op_xb*  *u_ip|hr_a* *u_ip|op_x*  *u_ip|wb_res* *u_ip|op_yb*  *u_ip|m2_word* *u_ip|op_y*  *u_ip|op_xb* *u_ip|m1_rr*
                    *u_ip|m2_hw* *u_ip|run_?  *u_ip|wb_v* *u_ip|ib_brpn*  *u_ip|*ram_block1a* *u_ip|rl_hw*  *u_ip|*ram_block1a* *u_ip|m2_hw*  *u_ip|f2_w* *u_ip|d.imm*
                    *u_ip|*btb_rtl_0*ram_block1a0* *u_ip|pc_q*  *u_ip|*rdaddr_reg* *u_ip|f2_w*  *u_ip|op_ya* *u_ip|lk_pw*  *u_ip|*ram_block1a* *u_ip|f1_bt*  *u_ip|f2_w* *u_ip|d.g_add* } {
    set fk [get_keepers -nowarn *u_cfp|$fr]; set tk [get_keepers -nowarn *u_cfp|$to]
    if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "== $temp $fr -> $to: no keepers"; continue }
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] {
      set cl ""
      foreach_in_collection pt [get_path_info $p -arrival_points] { if {[get_point_info $pt -type] eq "cell"} { set nm "?"; catch { set nm [get_node_info -name [get_point_info $pt -node]] }; regsub {.*u_ip\|} $nm {} nm; regsub {\|combout$|\|q$} $nm {} nm; append cl " $nm" } }
      puts $fo [format "== %s %s -> %s slack %.3f:%s" $temp $fr $to [get_path_info $p -slack] $cl]
    }
  }
}
close $fo
project_close
