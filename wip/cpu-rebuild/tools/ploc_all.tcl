# ploc.tcl: the probe's registers' locations (X / Y of each keeper inside u_ip), into ploc_all.txt, one line each
project_open Model3
create_timing_netlist
set fo [open ploc_all.txt w]
foreach_in_collection x [get_keepers -nowarn *] {
  puts $fo "[get_node_info -location $x] [get_node_info -name $x]"
}
close $fo
project_close
