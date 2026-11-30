# pzpath9.tcl: v59's forms in the chip: the worst path of each loop they were for and of each neighbour they lengthened, into pzpath9.txt
project_open Model3
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
set fo [open pzpath9.txt w]
foreach {fr to} {
  *u_ip|op_xb* *u_ip|m1_rr*  *u_ip|op_xb* *u_ip|m1_rf*  *u_ip|m1_rr* *u_ip|*  *u_ip|m2_hw* *u_ip|run_?  *u_ip|lk_paq* *u_ip|m2_hw*  *u_ip|*ram_block1a* *u_ip|m2_hw*  *u_ip|*ram_block1a* *u_ip|m2_okq*
  *u_ip|op_xb* *u_ip|lk_paq*  *u_ip|m1_kg* *u_ip|m2_res*  *u_ip|m1_spc* *u_ip|m2_res*  *u_ip|byp*_q *u_ip|m2_res*  *u_ip|ex.sprn* *u_ip|m1_spc*  *u_ip|* *u_ip|hn?
  *u_ip|*btb_rtl_0*ram_block1a0* *u_ip|pc_q*  *u_ip|f2_w* *u_ip|d.we  *u_ip|f2_w* *u_ip|d.imm*  *u_ip|* *u_ip|sh_q*  *u_ip|sh_q* *u_ip|*  *u_ip|fb_sel* *u_ip|wb_res*  *u_ip|*_w* *u_ip|*dm*ram_block1a0*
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
