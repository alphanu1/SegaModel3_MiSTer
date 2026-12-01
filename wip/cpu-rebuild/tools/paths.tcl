# paths.tcl: the worst path of each family named in pairs.txt (lines "from-pattern to-pattern" under *u_cfp|), at both slow
# corners, cell by cell with each cell's site and the routing into it -> paths.txt. Run in a kept fit's folder.
project_open Model3
create_timing_netlist
read_sdc
set pr {}; set fi [open pairs.txt r]; while {[gets $fi l] >= 0} { if {[llength $l] == 2} { lappend pr [lindex $l 0] [lindex $l 1] } }; close $fi
set fo [open paths.txt w]
foreach {mdl temp} {slow 100 slow -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach {fr to} $pr {
    set fk [get_keepers -nowarn *u_cfp|$fr]; set tk [get_keepers -nowarn *u_cfp|$to]
    if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "== $temp $fr -> $to: no keepers"; continue }
    foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] {
      puts $fo [format "== %s %s -> %s slack %.3f levels %d" $temp $fr $to [get_path_info $p -slack] [get_path_info $p -num_logic_levels]]
      set ic 0.0
      foreach_in_collection pt [get_path_info $p -arrival_points] {
        set t [get_point_info $pt -type]; set d [get_point_info $pt -incr]
        if {$t eq "ic"} { set ic $d } elseif {$t eq "cell"} {
          set nm "?"; set lc "?"; catch { set nd [get_point_info $pt -node]; set nm [get_node_info -name $nd]; set lc [get_node_info -location $nd] }
          regsub {.*u_ip\|} $nm {} nm
          puts $fo [format "     ic %.2f cell %.2f  %-22s %s" $ic $d $lc $nm]; set ic 0.0
        }
      }
    }
  }
}
close $fo
project_close
