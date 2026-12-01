# loc.tcl: every register of the prototype in a kept fit database with its location (run in the fit's folder):
# quartus_sta -t tools/loc.tcl  ->  loc.txt  (name location)
project_open Model3
create_timing_netlist -model slow
set f [open loc.txt w]
foreach_in_collection r [get_registers {*u_cfp|ipipe:u_ip|*}] { puts $f "[get_register_info -name $r] [get_node_info -location $r]" }
close $f
delete_timing_netlist
project_close
