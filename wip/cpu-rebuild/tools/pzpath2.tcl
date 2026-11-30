# pzpath.tcl: the worst path of each named family (from -> to, keeper patterns inside u_cfp|u_ip) at slow 100 C,
# point by point, into pzpath2.txt (run in a fit folder with its database)
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath2.txt w]
set P "*u_cfp|*u_ip|"
foreach {fr to} {
  op_xb* m1_res*  exc_q qn*  op_x* m1_res*  hr_a* op_x*  hr_b* op_y*
} {
  set fk [get_keepers $P$fr]; set tk [get_keepers $P$to]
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
