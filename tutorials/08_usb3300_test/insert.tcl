set nets [lsort -dictionary [get_nets -hier -filter {NAME =~ *ulpi_trace* && MARK_DEBUG == 1}]]
if {[llength $nets]!=52} {error "Expected 52 trace bits, got [llength $nets]"}
set i 0
foreach n $nets {
 if {![string match "*ulpi_trace\\\[$i\\\]" $n]} {error "Unexpected order $i $n"}
 incr i
}
set driver [get_cells -of_objects [get_pins -leaf -of_objects [lindex $nets 0] -filter {DIRECTION == OUT}]]
set cp [get_pins -of_objects $driver -filter {REF_PIN_NAME == C}]
set clk [get_nets -of_objects $cp]
puts "ILA_CLK $clk [get_clocks -of_objects $cp]"
if {[llength $clk]!=1 || [get_clocks -of_objects $cp] ne "phy"} {error "Expected PHY clock"}
create_debug_core ulpi_ila ila
set_property C_DATA_DEPTH 8192 [get_debug_cores ulpi_ila]
set_property C_INPUT_PIPE_STAGES 1 [get_debug_cores ulpi_ila]
set_property C_TRIGIN_EN false [get_debug_cores ulpi_ila]
set_property C_TRIGOUT_EN false [get_debug_cores ulpi_ila]
set_property port_width 1 [get_debug_ports ulpi_ila/clk]
connect_debug_port ulpi_ila/clk $clk
set_property port_width 52 [get_debug_ports ulpi_ila/probe0]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports ulpi_ila/probe0]
connect_debug_port ulpi_ila/probe0 $nets
set_property C_CLK_INPUT_FREQ_HZ 60000000 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk $clk
opt_design
write_checkpoint -force ila_opt.dcp
place_design
route_design
write_checkpoint -force ila_routed.dcp
write_debug_probes -force ulpi.ltx
report_utilization -file utilization.rpt
report_drc -file drc.rpt
report_route_status -file route.rpt
# Load the complete routed design, including project and IP constraints.
if {[llength [get_clocks phy]] != 1} {error "missing PHY clock"}
set bus [get_ports {ulpi_data[*] ulpi_stp}]
# Explicit hold check for the combinational DIR to output-enable path.
set_min_delay 0 -from [get_ports ulpi_dir] -to [get_ports {ulpi_data[*]}]
check_timing -verbose -file check_timing.rpt
report_timing -delay_type min -from [get_ports ulpi_dir] -to [get_ports {ulpi_data[*]}] -max_paths 8 -file dir_hold.rpt
report_timing -from [all_registers -clock [get_clocks phy]] -to $bus -max_paths 9 -file data_registered.rpt
report_bus_skew -file evidence/bus_skew.rpt
report_timing -from [get_ports ulpi_dir] -to [get_ports {ulpi_data[*]}] -max_paths 8 -file turnaround.rpt
report_timing -from [get_clocks phy] -to $bus -max_paths 9 -file data_output.rpt
report_timing_summary -file final_timing.rpt
report_io -file final_io.rpt
foreach type {max min} {
 set p [get_timing_paths -delay_type $type -max_paths 1]
 puts "FINAL $type [get_property SLACK $p]"
 if {[get_property SLACK $p] < 0} {error "timing failed"}
}
write_bitstream -force ulpi.bit
