# fo.tcl: read-only, in a kept fit (quartus_sta -t fo.tcl LIST from the fit's folder). For every CPU register named in
# LIST (full names, one a line), its site and the site of every cell it drives, into fo.txt:
#   R name site fanout / L site (one a load)
project_open Model3
create_timing_netlist
set want [dict create]
set fi [open [lindex $quartus(args) 0] r]
while {[gets $fi l] >= 0} { set l [string trim $l]; if {$l ne ""} { dict set want $l 1 } }
close $fi
set fo [open fo.txt w]
foreach_in_collection k [get_registers -nowarn *u_cpu|*] {
  set n [get_node_info -name $k]
  if {![dict exists $want $n]} continue
  # the register's own cell holds its output pin: follow edges until they leave that cell
  set c0 [get_node_info -cell $k]; set front [list $k]; set loads [list]
  for {set i 0} {$i < 4 && [llength $front] > 0} {incr i} {
    set nx [list]
    foreach nd $front { foreach e [get_node_info -fanout_edges $nd] {
      set d [get_edge_info -dst $e]; set c [get_node_info -cell $d]
      if {$c == $c0} { lappend nx $d } else { lappend loads [get_cell_info -location $c] } } }
    set front $nx
  }
  puts $fo "R $n [get_cell_info -location $c0] [llength $loads]"
  foreach l $loads { puts $fo "L $l" }
}
close $fo
