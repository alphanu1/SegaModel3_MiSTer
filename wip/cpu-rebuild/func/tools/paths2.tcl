# paths2.tcl: paths.tcl with a pair that does not match reported (NOPATH) instead of stopping the run
# path of each pair at slow 100, node by node (incr, type, name), into paths.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open paths.txt w]
foreach {f t} $quartus(args) {
  if {[catch {set pc [get_timing_paths -setup -npaths 1 -from [get_keepers $f] -to [get_keepers $t]]} e]} { puts $fo "NOPATH $f -> $t: $e"; continue }
  foreach_in_collection p $pc {
    puts $fo "PATH [get_path_info $p -slack] [get_node_info -name [get_path_info $p -from]] -> [get_node_info -name [get_path_info $p -to]]"
    foreach_in_collection pt [get_path_info $p -arrival_points] {
      set nd [get_point_info $pt -node]; set nn ""; catch { set nn [get_node_info -name $nd] }
      puts $fo "   [format %.3f [get_point_info $pt -incr]] [get_point_info $pt -type] $nn"
    }
  }
}
close $fo
