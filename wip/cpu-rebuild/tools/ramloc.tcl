# ramloc.tcl: every block-RAM atom of the prototype in a kept fit database with its site -> ramloc.txt
project_open Model3
create_timing_netlist -model slow
set f [open ramloc.txt w]
array set seen {}
foreach_in_collection r [get_keepers {*u_cfp|ipipe:u_ip|*ram_block*}] {
  set n [get_node_info -name $r]; regsub {~.*$} $n {} a
  if {![info exists seen($a)]} { set seen($a) 1; puts $f "$a [get_node_info -location $r]" }
}
close $f
delete_timing_netlist
project_close
