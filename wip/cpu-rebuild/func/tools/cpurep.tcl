# cpurep.tcl: the new CPU's own paths inside the full chip (run in a fit's folder, the database kept) -> cpu.txt: per
# corner the worst setup and hold with both ends in the CPU (u_cpu), and of the paths that cross its boundary (into the
# CPU, out of it), each with its count of failing endpoints; cpu_worst.txt: every CPU path under 1.5 ns at slow 100 C
# (slack, levels, routing, cells, from, to), for cpu-rebuild's fam.py.
project_open Model3
create_timing_netlist
read_sdc
set fo [open cpu.txt w]
set ck [get_keepers *u_cpu|*]
set rk [remove_from_collection [get_keepers *] $ck]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {nm f t} [list own $ck $ck in $rk $ck out $ck $rk] {
    set w 99; set n 0; set neg 0
    foreach_in_collection p [get_timing_paths -setup -npaths 8000 -nworst 1 -from $f -to $t] { set s [get_path_info $p -slack]; if {$s < $w} {set w $s}; incr n; if {$s < 0} {incr neg} }
    set h 99
    foreach_in_collection p [get_timing_paths -hold -npaths 10 -nworst 1 -from $f -to $t] { set s [get_path_info $p -slack]; if {$s < $h} {set h $s} }
    puts $fo "$mdl $temp $nm setup worst $w negative $neg hold worst $h"
  }
  if {$mdl == "slow" && $temp == 100} {
    set fw [open cpu_worst.txt w]
    foreach_in_collection p [get_timing_paths -setup -npaths 8000 -nworst 1 -less_than_slack 1.5 -from $ck -to $ck] {
      set ic 0.0; set ce 0.0
      foreach_in_collection pt [get_path_info $p -arrival_points] { set ty [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$ty eq "ic"} {set ic [expr {$ic + $d}]} elseif {$ty eq "cell"} {set ce [expr {$ce + $d}]} }
      puts $fw "[get_path_info $p -slack] [get_path_info $p -num_logic_levels] [format %.2f $ic] [format %.2f $ce] [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    }
    close $fw
  }
}
close $fo
project_close
