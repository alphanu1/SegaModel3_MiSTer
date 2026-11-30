# pzpath7.tcl: the paths the area forms lengthen or add next to (slow 100 C), worst of each, into pzpath7.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath7.txt w]
foreach {fr to} {
  *u_ip|*ram_block1a* *u_ip|m2_h4*  *u_ip|tq_w* *u_ip|m2_h4*  *u_ip|du_pa* *u_ip|m2_h4*  *u_ip|lk_pw* *u_ip|m2_ph*  *u_ip|*ram_block1a* *u_ip|m2_ph*
  *u_ip|m1_res* *u_ip|cr_q*  *u_ip|m1_res* *u_ip|crl2_q*  *u_ip|m1_res* *u_ip|m2_crv*  *u_ip|m1_res* *u_ip|op_*  *u_ip|m1_res* *u_ip|m2_res*  *u_ip|m1_res* *u_ip|m1_sd*  *u_ip|m1_res* *u_ip|*
  *u_ip|ex.sprn* *u_ip|*  *u_ip|op_xb* *u_ip|lk_uh*  *u_ip|op_xb* *u_ip|lk_*
} {
  set fk [get_keepers -nowarn *u_cfp|$fr]; set tk [get_keepers -nowarn *u_cfp|$to]
  if {[get_collection_size $fk] == 0 || [get_collection_size $tk] == 0} { puts $fo "== $fr -> $to: no keepers"; continue }
  foreach_in_collection p [get_timing_paths -setup -npaths 1 -from $fk -to $tk] {
    set lv 0; set cl ""
    foreach_in_collection pt [get_path_info $p -arrival_points] { if {[get_point_info $pt -type] eq "cell"} { incr lv; set nm "?"; catch { set nm [get_node_info -name [get_point_info $pt -node]] }; regsub {.*u_ip\|} $nm {} nm; append cl " $nm" } }
    puts $fo [format "== %s -> %s slack %.3f cells %d:%s" $fr $to [get_path_info $p -slack] $lv $cl]
  }
}
close $fo
project_close
