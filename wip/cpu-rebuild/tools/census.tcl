# census.tcl: every failing setup endpoint at slow 100 C (worst path each): slack, levels, IC, cell, from, to, and the
# names of the nodes the path passes through (for a census by mechanism)
project_open sub_spike
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open census.txt w]
foreach_in_collection p [get_timing_paths -setup -npaths 30000 -nworst 1 -less_than_slack 0.0] {
  set s [get_path_info $p -slack]
  set lv [get_path_info $p -num_logic_levels]
  set ic 0.0; set ce 0.0; set thru {}
  foreach_in_collection pt [get_path_info $p -arrival_points] {
    set t [get_point_info $pt -type]
    set dl [get_point_info $pt -incr]
    if {$t eq "ic"} { set ic [expr {$ic + $dl}] } elseif {$t eq "cell"} { set ce [expr {$ce + $dl}]
      set nd [get_point_info $pt -node]
      if {$nd ne ""} { lappend thru [get_node_info -name $nd] } }
  }
  puts $fo "$s $lv $ic $ce [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]] | [join $thru { }]"
}
close $fo
project_close
