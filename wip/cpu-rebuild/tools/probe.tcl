# probe.tcl: the probe's own paths inside the chip: worst setup / hold by corner, and every path under 1.5 ns at slow 100 C
project_open Model3
create_timing_netlist
read_sdc
set fo [open probe.txt w]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  set ps [get_timing_paths -setup -npaths 6000 -nworst 1 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]]
  set w 99; set n 0; set neg 0
  foreach_in_collection p $ps { set s [get_path_info $p -slack]; if {$s < $w} {set w $s}; incr n; if {$s < 0} {incr neg} }
  puts $fo "$mdl $temp setup worst $w endpoints $n negative $neg"
  set w 99
  foreach_in_collection p [get_timing_paths -hold -npaths 10 -nworst 1 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] { set s [get_path_info $p -slack]; if {$s < $w} {set w $s} }
  puts $fo "$mdl $temp hold worst $w"
  if {$mdl == "slow" && $temp == 100} {
    set fw [open probe_worst.txt w]
    foreach_in_collection p [get_timing_paths -setup -npaths 6000 -nworst 1 -less_than_slack 1.5 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] {
      set ic 0.0; set ce 0.0
      foreach_in_collection pt [get_path_info $p -arrival_points] { set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$t eq "ic"} {set ic [expr {$ic + $d}]} elseif {$t eq "cell"} {set ce [expr {$ce + $d}]} }
      puts $fw "[get_path_info $p -slack] [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    }
    close $fw
  }
}
close $fo
project_close
