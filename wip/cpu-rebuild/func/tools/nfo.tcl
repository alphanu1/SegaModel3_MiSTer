# nfo.tcl: read-only, in a kept fit (quartus_sta -t nfo.tcl PATTERN ...): every CPU node whose name matches a pattern
# (combinational outputs and register outputs), with its fan-out, into nfo.txt: to check that kept / dont_merge copies
# survived synthesis and what each one drives
project_open Model3
create_timing_netlist
set fo [open nfo.txt w]
foreach pat $quartus(args) {
  foreach_in_collection n [get_nodes -nowarn "*u_cpu*$pat*"] {
    set nm [get_node_info -name $n]
    if {![string match "*|combout" $nm] && ![string match "*|q" $nm]} continue
    puts $fo "[llength [get_node_info -fanout_edges $n]] $nm"
  }
}
close $fo
