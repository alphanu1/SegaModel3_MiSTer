project_open p
create_timing_netlist
read_sdc
set fc [open corners.txt w]
foreach {m t} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $m -temperature $t -voltage 1100
  update_timing_netlist
  foreach k {setup hold} { set r [report_timing -$k -npaths 1 -nworst 1 -detail summary -panel_name "$k$m$t"]; puts $fc "$m $t $k [lindex $r 1]" }
}
close $fc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open worst.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 4000 -nworst 1 -less_than_slack 1.2] {
  set ic 0.0; set ce 0.0
  foreach_in_collection pt [get_path_info $p -arrival_points] {
    set t [get_point_info $pt -type]; set dl [get_point_info $pt -incr]
    if {$t eq "ic"} { set ic [expr {$ic + $dl}] } elseif {$t eq "cell"} { set ce [expr {$ce + $dl}] }
  }
  puts $fo "[get_path_info $p -slack] [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
}
close $fo
report_timing -setup -npaths 6 -nworst 1 -detail full_path -file detail.txt
project_close
