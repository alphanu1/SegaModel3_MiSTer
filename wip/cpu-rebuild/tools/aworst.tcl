# aworst.tcl: an alone fit's paths under -0.3 ns at 6.25 ns (+0.6 at 140), slow 100 C -> aworst.txt (slack levels routing cells from to)
project_open p
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fw [open aworst.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 6000 -nworst 1 -less_than_slack -0.3] {
  set ic 0.0; set ce 0.0
  foreach_in_collection pt [get_path_info $p -arrival_points] { set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$t eq "ic"} {set ic [expr {$ic + $d}]} elseif {$t eq "cell"} {set ce [expr {$ce + $d}]} }
  puts $fw "[expr {[get_path_info $p -slack] + 0.893}] [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] u_ip|[get_node_info -name [get_path_info $p -from]] u_ip|[get_node_info -name [get_path_info $p -to]]"
}
close $fw
project_close
