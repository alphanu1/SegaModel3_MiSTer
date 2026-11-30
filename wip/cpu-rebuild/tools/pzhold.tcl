# pzhold.tcl: the probe's worst hold paths at each corner (from and to inside u_cfp), into pzhold.txt
project_open Model3
create_timing_netlist
read_sdc
set fo [open pzhold.txt w]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach_in_collection p [get_timing_paths -hold -npaths 12 -nworst 1 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] {
    puts $fo [format "%s %s hold %.3f | %s -> %s" $mdl $temp [get_path_info $p -slack] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]]
  }
}
close $fo
project_close
