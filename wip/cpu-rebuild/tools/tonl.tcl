# tonl.tcl: in a kept fit, the worst paths into each keeper pattern in $::env(TN_TO) (comma-separated, under u_ip|) at the
# corner $::env(TN_C) ("slow 100" default), node by node with location and fan-out -> tonl.txt (NOTES 199)
project_open Model3
create_timing_netlist
read_sdc
set c [expr {[info exists ::env(TN_C)] ? $::env(TN_C) : "slow 100"}]
set_operating_conditions -model [lindex $c 0] -temperature [lindex $c 1] -voltage 1100
update_timing_netlist
set fo [open tonl.txt w]
foreach to [split $::env(TN_TO) ","] {
  foreach_in_collection p [get_timing_paths -setup -npaths 6 -pairs_only -to [get_keepers "*u_ip|$to"]] {
    puts $fo "P [format %.3f [get_path_info $p -slack]] [get_path_info $p -num_logic_levels] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    foreach_in_collection pt [get_path_info $p -arrival_points] {
      set ty ""; catch {set ty [get_point_info $pt -type]}
      set nm ""; set lc ""; set n ""
      catch {set n [get_point_info $pt -node]}
      if {$n ne ""} { catch {set nm [get_node_info -name $n]}; catch {set lc [get_node_info -location $n]} }
      set fo_n ""; catch {set fo_n [get_point_info $pt -number_of_fanout]}
      puts $fo "  $ty [format %.3f [get_point_info $pt -incr]] fo=$fo_n $lc $nm"
    }
  }
}
close $fo
project_close
