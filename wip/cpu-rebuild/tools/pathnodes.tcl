# pathnodes.tcl: in a kept fit, the worst path from F2's word to each of the predecode's registers named in $::env(PN_TO), node by node -> pathnodes.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pathnodes.txt w]
foreach to [split $::env(PN_TO) ","] {
  foreach_in_collection p [get_timing_paths -setup -npaths 1 -from [get_keepers {*u_ip|f2_w[*]}] -to [get_keepers "*u_ip|$to"]] {
    puts $fo "== to $to: slack [get_path_info $p -slack], [get_path_info $p -num_logic_levels] levels"
    foreach_in_collection pt [get_path_info $p -arrival_points] {
      if {[get_point_info $pt -type] eq "cell"} { puts $fo "   [format %6.3f [get_point_info $pt -incr]] [get_node_info -name [get_point_info $pt -node]]" }
    }
  }
}
close $fo
project_close
