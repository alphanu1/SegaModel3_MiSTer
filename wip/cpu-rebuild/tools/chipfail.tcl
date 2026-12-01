# chipfail.tcl: the whole chip's failing endpoints by block, from a kept database (run in the fit's folder) -> chipfail.txt.
# Per corner: every endpoint with negative setup slack (one path an endpoint, up to 40,000) and negative hold slack, as
# "corner kind slack clock-from clock-to to-name"; tools/chipsum.py groups them.
project_open Model3
create_timing_netlist
read_sdc
set fo [open chipfail.txt w]
foreach {mdl temp} {slow 100 slow -40 fast 100 fast -40} {
  set_operating_conditions -model $mdl -temperature $temp -voltage 1100
  update_timing_netlist
  foreach kind {setup hold} {
    if {$kind eq "setup" && $mdl eq "fast"} continue
    foreach_in_collection p [get_timing_paths -$kind -npaths 40000 -nworst 1 -less_than_slack 0] {
      set fc "?"; set tc "?"
      catch { set fc [get_clock_info -name [get_path_info $p -from_clock]] }
      catch { set tc [get_clock_info -name [get_path_info $p -to_clock]] }
      puts $fo "$mdl$temp $kind [get_path_info $p -slack] $fc $tc [get_node_info -name [get_path_info $p -from]] [get_node_info -name [get_path_info $p -to]]"
    }
  }
}
close $fo
project_close
