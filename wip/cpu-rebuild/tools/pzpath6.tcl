# pzpath6.tcl: the worst path of the four loops with no cheap form (section 118) at slow 100 C, point by point, into pzpath6.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath6.txt w]
foreach {fr to} {
  *u_ip|op_xb* *u_ip|m1_res*  *u_ip|m2_h4* *u_ip|run_?  *u_ip|m1.sprn* *u_ip|m2_res*  *u_ip|last_i_q* *u_ip|m2_res*  *u_ip|lk_uh* *u_ip|m2_h4*  *u_ip|lk_uh* *u_ip|rl_h4*
} {
  set fk [get_keepers -nowarn *u_cfp|$fr]; set tk [get_keepers -nowarn *u_cfp|$to]
  if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "== $fr -> $to: no keepers"; continue }
  foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] {
    puts $fo [format "== %s -> %s slack %.3f" $fr $to [get_path_info $p -slack]]
    foreach_in_collection pt [get_path_info $p -arrival_points] {
      set nm "?"; catch { set nm [get_node_info -name [get_point_info $pt -node]] }
      puts $fo "  [get_point_info $pt -type] [get_point_info $pt -incr] [get_point_info $pt -total] $nm"
    }
  }
}
close $fo
project_close
