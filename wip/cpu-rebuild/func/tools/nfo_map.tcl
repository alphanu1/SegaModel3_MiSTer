# nfo_map.tcl: nfo.tcl on a post-map netlist (quartus_sta -t nfo_map.tcl PROJECT PATTERN ..., in a mapped project folder such as cpu-ref/alone/NAME, whose CPU is the top: patterns are matched as *PATTERN*)
# (combinational outputs and register outputs), with its fan-out, into nfo.txt: to check that kept / dont_merge copies
# survived synthesis and what each one drives
project_open [lindex $quartus(args) 0]
create_timing_netlist -post_map
set fo [open nfo.txt w]
foreach pat [lrange $quartus(args) 1 end] {
  foreach_in_collection n [get_nodes -nowarn "*$pat*"] {
    set nm [get_node_info -name $n]
    if {![string match "*|combout" $nm] && ![string match "*|q" $nm]} continue
    puts $fo "[llength [get_node_info -fanout_edges $n]] $nm"
  }
}
close $fo
