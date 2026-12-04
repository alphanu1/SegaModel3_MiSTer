# hops.tcl: read-only, run in a kept fit (quartus_sta -t hops.tcl N SLACK from the fit's folder): the N worst CPU-to-CPU
# setup paths under SLACK at slow 100, every routed hop (incr, driver pin, driver's fan-out, driver's and sink's
# locations) into hops.txt; and the location of every CPU cell into cpucells.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set n [lindex $quartus(args) 0]; set sl [lindex $quartus(args) 1]
set ck [get_keepers *u_cpu|*]
set fo [open hops.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths $n -nworst 1 -less_than_slack $sl -from $ck -to $ck] {
  puts $fo "P [get_path_info $p -slack] [get_path_info $p -num_logic_levels] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
  set prev ""
  foreach_in_collection pt [get_path_info $p -arrival_points] {
    set nd [get_point_info $pt -node]; set ty [get_point_info $pt -type]; set d [get_point_info $pt -incr]
    if {$ty eq "ic" && $prev ne ""} {
      set fan [llength [get_node_info -fanout_edges $prev]]
      set l0 [get_cell_info -location [get_node_info -cell $prev]]; set l1 [get_cell_info -location [get_node_info -cell $nd]]
      puts $fo "H [format %.3f $d] $fan $l0 $l1 [get_node_info -name $prev]"
    }
    if {$ty eq "cell" || $ty eq "utco"} { set prev $nd }
  }
}
close $fo
set fc [open cpucells.txt w]
foreach_in_collection c [get_cells -nowarn *u_cpu|*] { puts $fc "[get_cell_info -location $c] [get_cell_info -name $c]" }
close $fc
