# hops.tcl: the worst N setup paths of the prototype at slow 100 C, point by point -> hops.txt
# each path: "P slack levels from to", then one line a point: type incr location name
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set f [open hops.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 400 -nworst 1 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] {
  puts $f "P [get_path_info $p -slack] [get_path_info $p -num_logic_levels] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
  foreach_in_collection pt [get_path_info $p -arrival_points] {
    set n [get_point_info $pt -node]; set nm ""; set lc ""
    if {$n ne ""} { catch {set nm [get_node_info -name $n]}; catch {set lc [get_node_info -location $n]} }
    puts $f "[get_point_info $pt -type] [get_point_info $pt -incr] $lc $nm"
  }
}
close $f
project_close
