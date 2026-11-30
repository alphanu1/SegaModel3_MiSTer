# pz51.tcl: v51's multiply and divide paths in a probe fit (run in fits/NAME_sSEED with its database): worst setup
# at slow 100 / -40 C for each family, the worst path's levels and cell / routing split
project_open Model3
create_timing_netlist
read_sdc
set fo [open pz51.txt w]
set fams {
  "issue -> DSP inputs (mp_*)"       "*u_cfp|*"                          "*u_cfp|*mp_*"
  "DSP outputs -> anywhere"           "*u_cfp|*m1_p*"                     "*u_cfp|*"
  "anything -> DSP outputs"           "*u_cfp|*"                          "*u_cfp|*m1_p*"
  "DSP outputs -> m2_res"             "*u_cfp|*m1_p*"                     "*u_cfp|*m2_res*"
  "DSP outputs -> m2_y"               "*u_cfp|*m1_p*"                     "*u_cfp|*m2_y*"
  "divider -> anywhere"               "*u_cfp|*u_dv|*"                    "*u_cfp|*"
  "divider -> wb_res"                 "*u_cfp|*u_dv|*"                    "*u_cfp|*wb_res*"
  "anything -> divider"               "*u_cfp|*"                          "*u_cfp|*u_dv|*"
}
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {nm fr to} $fams {
    set fk [get_keepers $fr]; set tk [get_keepers $to]
    if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "$mdl $temp | $nm | no keepers"; continue }
    set ps [get_timing_paths -setup -npaths 1 -from $fk -to $tk]
    foreach_in_collection p $ps {
      set ic 0.0; set ce 0.0; set lv 0
      foreach_in_collection pt [get_path_info $p -arrival_points] { set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]; if {$t eq "ic"} {set ic [expr {$ic + $d}]} elseif {$t eq "cell"} {set ce [expr {$ce + $d}]; incr lv} }
      puts $fo [format "%s %s | %s | slack %.3f | cells %d (%.2f ns) routing %.2f ns | %s -> %s" $mdl $temp $nm [get_path_info $p -slack] $lv $ce $ic [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]]
    }
  }
}
close $fo
project_close
