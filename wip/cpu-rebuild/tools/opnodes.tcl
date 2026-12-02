# opnodes.tcl: in a kept fit, the worst paths into the operand registers (op_*) at slow 100, node by node, with each
# hop's increment and fan-out -> opnodes.txt (NOTES 193)
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open opnodes.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 40 -pairs_only -from [get_keepers {*u_ip|*}] -to [get_keepers {*u_ip|op_*}]] {
  puts $fo "== [get_node_info -name [get_path_info $p -from]] -> [get_node_info -name [get_path_info $p -to]]: slack [format %.3f [get_path_info $p -slack]], [get_path_info $p -num_logic_levels] levels"
  foreach_in_collection pt [get_path_info $p -arrival_points] {
    set ty ""; catch {set ty [get_point_info $pt -type]}
    set nm ""; catch {set nm [get_node_info -name [get_point_info $pt -node]]}
    set fo_n ""; catch {set fo_n [get_point_info $pt -number_of_fanout]}
    puts $fo "   [format %6.3f [get_point_info $pt -incr]] $ty fo=$fo_n $nm"
  }
}
close $fo
project_close
