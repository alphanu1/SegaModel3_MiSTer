# pzcone.tcl: the registers in st_q.S_EI's fan-in at slow 100 C (worst path from each), into pzcone.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzcone.txt w]
foreach to {*u_cfp|*u_ip|st_q.S_EI* *u_cfp|*u_ip|st_q.S_EA*} {
  set seen [dict create]
  foreach_in_collection p [get_timing_paths -setup -npaths 400 -pairs_only -to [get_keepers -nowarn $to]] {
    set f [get_node_info -name [get_path_info $p -from]]
    regsub {.*\|} $f {} f; regsub {\[.*} $f {} f; regsub {~DUPLICATE} $f {} f
    set s [get_path_info $p -slack]
    if {![dict exists $seen $f] || [dict get $seen $f] > $s} { dict set seen $f $s }
  }
  puts $fo "== $to"
  dict for {k v} $seen { puts $fo [format "  %-28s %.3f" $k $v] }
}
close $fo
project_close
