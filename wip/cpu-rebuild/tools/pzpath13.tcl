# pzpath13.tcl: probeZ62n's families for v64, worst path each at slow 100 and slow -40 C, cell by cell, into pzpath13.txt
project_open Model3
create_timing_netlist
read_sdc
set fo [open pzpath13.txt w]
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {fr to} { *u_rf|sh[* *u_ip|op_x[*  *u_rf|sh[* *u_ip|op_xb*  *u_rf|sh[* *u_ip|op_ya*  *u_ip|ht_a* *u_ip|op_xb*  *u_ip|hr_a* *u_ip|op_x[*
                    *u_ip|hr_a* *u_ip|op_xb*  *u_ip|ht_b* *u_ip|op_yb*  *u_ip|m2_word* *u_ip|op_y[*  *u_ip|m2_word* *u_ip|op_yb*  *u_ip|m2_wm* *u_ip|op_y[*
                    *u_ip|m2_pv* *u_ip|run_e  *u_ip|m2_chk* *u_ip|run_ah  *u_ip|m2_hw* *u_ip|run_*  *u_ip|fs_y* *u_ip|op_yb*  *u_ip|wb_res* *u_ip|op_xb*} {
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
