# alone.tcl: in an afit.sh project: the worst setup and hold a corner over every path, with the failing endpoints
# (of the 8,000 worst), and the 30 worst paths at slow 100 C (slack, levels, from, to) -> alone.txt
project_open cpu
create_timing_netlist
read_sdc
update_timing_netlist
set fo [open alone.txt w]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  set w 99; set neg 0
  foreach_in_collection p [get_timing_paths -setup -npaths 8000 -nworst 1] { set s [get_path_info $p -slack]; if {$s < $w} {set w $s}; if {$s < 0} {incr neg} }
  set h 99
  foreach_in_collection p [get_timing_paths -hold -npaths 10 -nworst 1] { set s [get_path_info $p -slack]; if {$s < $h} {set h $s} }
  puts $fo "$mdl $temp setup worst $w negative $neg hold worst $h"
  if {$mdl == "slow" && $temp == 100} {
    foreach_in_collection p [get_timing_paths -setup -npaths 30 -nworst 1] {
      puts $fo "  [get_path_info $p -slack] [get_path_info $p -num_logic_levels] [get_node_info -name [get_path_info $p -from]] -> [get_node_info -name [get_path_info $p -to]]"
    }
  }
}
close $fo
project_close
