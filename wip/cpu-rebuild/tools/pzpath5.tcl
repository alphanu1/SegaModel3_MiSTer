# pzpath5.tcl: the worst path of the open rows (section 117) at slow 100 C, point by point, into pzpath5.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath5.txt w]
foreach {fr to} {
  *u_ip|m2_v* *u_ip|st_q.S_EI*  *u_ip|*btb_rtl_0*ram_block1a0* *u_ip|pc_q*  *u_ip|fm_m* *u_ip|wb_res*  *u_ip|f2_w* *u_ip|d.we  *u_ip|wb_v* *u_ip|*dm*ram_block1a0*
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
