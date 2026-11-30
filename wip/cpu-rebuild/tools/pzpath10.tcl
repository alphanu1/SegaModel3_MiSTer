# pzpath10.tcl: op_xb -> crl_q / ca_q / lk_wok / lk_paq at slow 100 C, point by point, into pzpath10.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath10.txt w]
foreach {fr to} { *u_ip|op_xb* *u_ip|crl_q*  *u_ip|op_yb* *u_ip|crl_q*  *u_ip|op_xb* *u_ip|ca_q*  *u_ip|op_xb* *u_ip|lk_wok  *u_ip|op_xb* *u_ip|lk_paq* } {
  set fk [get_keepers -nowarn *u_cfp|$fr]; set tk [get_keepers -nowarn *u_cfp|$to]
  if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "== $fr -> $to: no keepers"; continue }
  foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] {
    puts $fo [format "== %s -> %s slack %.3f" $fr $to [get_path_info $p -slack]]
    foreach_in_collection pt [get_path_info $p -arrival_points] {
      set nm "?"; catch { set nm [get_node_info -name [get_point_info $pt -node]] }; regsub {.*u_ip\|} $nm {} nm
      puts $fo "  [get_point_info $pt -type] [format %.3f [get_point_info $pt -incr]] $nm"
    }
  }
}
close $fo
project_close
