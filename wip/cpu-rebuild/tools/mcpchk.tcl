# mcpchk.tcl: with probeZ61r's added exception read after the SDC, the setup relationship (latch - launch) of the CPU's
# paths (u_cfp inside, u_cpu <-> u_bus) and of the rest (u_geo, u_rast), into mcpchk.txt
project_open Model3
create_timing_netlist
read_sdc
set m3_cpuk [get_keepers -nowarn {*u_cfp|* *u_cpu|*}]
set m3_rest [remove_from_collection [get_keepers *] $m3_cpuk]
set_multicycle_path -setup 2 -from $m3_rest -to $m3_rest
set_multicycle_path -hold 1 -from $m3_rest -to $m3_rest
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open mcpchk.txt w]
puts $fo "CPU keepers [get_collection_size $m3_cpuk], the rest [get_collection_size $m3_rest]"
foreach {nm fr to} { "u_cfp inside" {*u_cfp|*} {*u_cfp|*}  "u_cpu -> u_bus" {*u_cpu|*} {*u_bus|*}  "u_bus -> u_cpu" {*u_bus|*} {*u_cpu|*}  "u_geo inside" {*u_geo|*} {*u_geo|*}  "u_rast -> anything" {*u_rast*} {*} } {
  set fk [get_keepers -nowarn $fr]; set tk [get_keepers -nowarn $to]
  if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "$nm: no keepers"; continue }
  foreach_in_collection p [get_timing_paths -setup -npaths 3 -from $fk -to $tk] {
    puts $fo [format "%s: slack %.3f relationship %.3f  %s -> %s" $nm [get_path_info $p -slack] [expr {[get_path_info $p -latch_time] - [get_path_info $p -launch_time]}] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]]
  }
}
close $fo
project_close
