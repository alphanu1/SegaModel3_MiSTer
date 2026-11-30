project_open p
create_timing_netlist
read_sdc
set_operating_conditions -model slow -temperature 100 -voltage 1100
update_timing_netlist
report_timing -setup -npaths 1 -from [get_registers $::env(PFROM)] -to [get_registers $::env(PTO)] -detail full_path -file one.txt
project_close
