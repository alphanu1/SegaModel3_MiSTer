# dchk.tcl: worst setup slack into the head's shadow flags and forward selects (ht_*, fs_*) at both slow corners
project_open Model3
create_timing_netlist
read_sdc
set fo [open dchk.txt w]
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach n {ht_a ht_b ht_s fs_x fs_y fs_s hr_a hr_b hr_s} {
    set k [get_keepers -nowarn "*u_ip|${n}*"]
    set w 99
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -to $k] { set w [get_path_info $p -slack] }
    puts $fo [format "%s to %s %.3f" $temp $n $w]
  }
}
close $fo
project_close
