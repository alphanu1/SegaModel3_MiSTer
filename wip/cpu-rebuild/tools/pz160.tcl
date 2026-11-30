# pz160.tcl: a kept relaxed-rest probe database re-constrained in TimeQuest only: every path touching the CPU (u_cfp,
# u_cpu, the bus interfaces included) at 6.250 ns (160 MHz) setup; hold at the real clock. Per corner: the worst setup
# and hold of the probe (u_cfp inside) and of u_cpu's paths; every u_cfp path under +1.5 ns at slow 100 / -40 C into
# probe_worst160.txt / probe_worst160_40.txt (probe.tcl's columns); the summary into probe160.txt
project_open Model3
create_timing_netlist
read_sdc
set m3_cpu [get_keepers -nowarn {*u_cfp|* *u_cpu|*}]
set m3_all [get_keepers *]
set_max_delay -from $m3_cpu -to $m3_all 6.250
set_max_delay -from $m3_all -to $m3_cpu 6.250
set fo [open probe160.txt w]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {nm fr to} { probe {*u_cfp|*} {*u_cfp|*}  u_cpu_from {*u_cpu|*} {*}  u_cpu_to {*} {*u_cpu|*} } {
    set fk [get_keepers -nowarn $fr]; set tk [get_keepers -nowarn $to]
    set ps [get_timing_paths -setup -npaths 20000 -nworst 1 -less_than_slack 0 -from $fk -to $tk]
    set w 99; set n 0; set tns 0.0
    foreach_in_collection p $ps { set s [get_path_info $p -slack]; if {$s < $w} {set w $s}; incr n; set tns [expr {$tns + $s}] }
    set wa 99
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] { set wa [get_path_info $p -slack] }
    set h 99
    foreach_in_collection p [get_timing_paths -hold -npaths 1 -from $fk -to $tk] { set h [get_path_info $p -slack] }
    puts $fo [format "%s %s %-11s setup worst %.3f failing %d summed %.2f hold worst %.3f" $mdl $temp $nm $wa $n $tns $h]
  }
  if {$mdl == "slow"} {
    set fw [open [expr {$temp == 100 ? "probe_worst160.txt" : "probe_worst160_40.txt"}] w]
    foreach_in_collection p [get_timing_paths -setup -npaths 8000 -nworst 1 -less_than_slack 1.5 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] {
      set ic 0.0; set ce 0.0
      foreach_in_collection pt [get_path_info $p -arrival_points] { set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$t eq "ic"} {set ic [expr {$ic + $d}]} elseif {$t eq "cell"} {set ce [expr {$ce + $d}]} }
      puts $fw "[get_path_info $p -slack] [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    }
    close $fw
  }
}
close $fo
project_close
