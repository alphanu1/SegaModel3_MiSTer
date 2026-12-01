# probe2.tcl: the gate's reading (section 143), from a kept database. Run in the fit's folder:
#   quartus_sta -t probe2.tcl [SDC [TAG]]
# SDC: the constraints to read (default: the project's own); TAG names the outputs (default "g3"): TAG.txt has, per
# corner, the prototype's worst setup and hold, the endpoints negative and under +0.25 ns, and the worst path's
# launch-to-latch relationship (7.142 ns when the sign-off is at the clock). TAG_s100.txt / TAG_sn40.txt list every
# prototype path under +1.5 ns at the two slow corners (slack, levels, routing, cells, from, to).
project_open Model3
create_timing_netlist
set sdc [lindex $argv 0]; set tag [lindex $argv 1]
if {$tag eq ""} {set tag g3}
if {$sdc eq "" || $sdc eq "-"} {read_sdc} else {read_sdc $sdc}
set fo [open $tag.txt w]
puts $fo "executable $::quartus(nameofexecutable) sdc [expr {$sdc eq "" ? "(project)" : $sdc}]"
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  set ps [get_timing_paths -setup -npaths 8000 -nworst 1 -less_than_slack 1.5 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]]
  set w 99; set neg 0; set u25 0; set rel ""; set sh 0.0
  set slow [expr {$mdl eq "slow"}]
  if {$slow} { set fw [open ${tag}_[expr {$temp == 100 ? "s100" : "sn40"}].txt w] }
  foreach_in_collection p $ps {
    set s [get_path_info $p -slack]
    if {$s < $w} {set w $s; set rel [format %.3f [expr {[get_path_info $p -latch_time] - [get_path_info $p -launch_time]}]]}
    if {$s < 0} {incr neg}; if {$s < 0.25} {incr u25; set sh [expr {$sh + $s - 0.25}]}
    if {$slow} {
      set ic 0.0; set ce 0.0
      foreach_in_collection pt [get_path_info $p -arrival_points] { set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$t eq "ic"} {set ic [expr {$ic + $d}]} elseif {$t eq "cell"} {set ce [expr {$ce + $d}]} }
      puts $fw "$s [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    }
  }
  if {$slow} { close $fw }
  if {$w == 99} { set w ">1.5" }
  set hw 99
  foreach_in_collection p [get_timing_paths -hold -npaths 10 -nworst 1 -from [get_keepers *u_cfp|*] -to [get_keepers *u_cfp|*]] { set s [get_path_info $p -slack]; if {$s < $hw} {set hw $s} }
  puts $fo "$mdl $temp setup worst $w relationship $rel negative $neg under0.25 $u25 short [format %.2f $sh] hold worst $hw"
}
close $fo
project_close
