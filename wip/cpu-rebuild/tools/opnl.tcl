# opnl.tcl: in a kept fit, the worst paths into the operand registers (op_*) at slow 100, node by node, with each
# point's increment, fan-out and location -> opnl.txt (NOTES 195; opnodes.tcl with locations)
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open opnl.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 120 -pairs_only -from [get_keepers {*u_ip|*}] -to [get_keepers {*u_ip|op_*}]] {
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
close $fo
project_close
