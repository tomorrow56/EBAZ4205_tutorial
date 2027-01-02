set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root build]
file mkdir $out
cd $out
set project_name hsio
set project_path [file join $out vivado $project_name]
set preset_script [file normalize [file join $root .. .. cq_pub 02_z7000_ps files ps_setting.tcl]]
set evidence_dir [file join $out evidence]
file mkdir $evidence_dir

create_project -force $project_name $project_path -part xc7z010clg400-1
set_property target_language Verilog [current_project]
create_bd_design system

# Apply the EBAZ4205 PS preset from cq_pub, then enable only the PL master/clock needed here.
source -notrace $preset_script
set ps7 [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0]
set_property -dict [apply_preset $ps7] $ps7
set_property -dict [list \
  CONFIG.PCW_USE_M_AXI_GP0 {1} \
  CONFIG.PCW_EN_CLK0_PORT {1} \
  CONFIG.PCW_FPGA0_PERIPHERAL_FREQMHZ {50.000000} \
] $ps7

set_property -dict {CONFIG.PCW_ENET0_PERIPHERAL_ENABLE 0 CONFIG.PCW_SPI0_PERIPHERAL_ENABLE 0 CONFIG.PCW_I2C1_PERIPHERAL_ENABLE 0 CONFIG.PCW_GPIO_EMIO_GPIO_ENABLE 0 CONFIG.PCW_UART1_PERIPHERAL_ENABLE 0} $ps7
add_files [glob $root/rtl/*.v]
set_property include_dirs $root/rtl [current_fileset]
update_compile_order -fileset sources_1
create_bd_cell -type module -reference h4_host host
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 -config {make_external {FIXED_IO, DDR} apply_board_preset {0} Master {Disable} Slave {Disable}} $ps7
make_bd_intf_pins_external [get_bd_intf_pins processing_system7_0/UART_0]
set phy [create_bd_port -dir I -type clk -freq_hz 60000000 ulpi_clk]
connect_bd_net $phy [get_bd_pins host/clk]
foreach name {ulpi_data ulpi_dir ulpi_nxt ulpi_stp} {
 make_bd_pins_external [get_bd_pins host/$name]
 set_property name $name [get_bd_ports ${name}_0]
}
set reset [create_bd_port -dir O phy_reset]
create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 inv
set_property -dict {CONFIG.C_OPERATION not CONFIG.C_SIZE 1} [get_bd_cells inv]
connect_bd_net [get_bd_pins processing_system7_0/FCLK_RESET0_N] [get_bd_pins inv/Op1]
connect_bd_net [get_bd_pins inv/Res] $reset
puts "HOSTPINS [get_bd_intf_pins host/*]"
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Clk_master {/processing_system7_0/FCLK_CLK0 (50 MHz)} Clk_slave {Auto} Clk_xbar {Auto} Master {/processing_system7_0/M_AXI_GP0} Slave {/host/s_axi} ddr_seg {Auto} intc_ip {New AXI Interconnect} master_apm {0}} [get_bd_intf_pins host/s_axi]
connect_bd_net [get_bd_pins processing_system7_0/FCLK_RESET0_N] [get_bd_pins rst_ulpi_clk_60M/ext_reset_in]
set seg [get_bd_addr_segs processing_system7_0/Data/SEG_host_reg0]
set_property range 64K $seg
assign_bd_address
validate_bd_design
save_bd_design

set bd_file [get_files [file join $project_path ${project_name}.srcs sources_1 bd system system.bd]]
set_property synth_checkpoint_mode None $bd_file
generate_target all $bd_file
make_wrapper -files $bd_file -top
add_files -norecurse [file join $project_path ${project_name}.gen sources_1 bd system hdl system_wrapper.v]
set_property top system_wrapper [current_fileset]
add_files -fileset constrs_1 -norecurse [file join $root constraints h4.xdc]
add_files -fileset constrs_1 -norecurse [file join $root constraints turnaround.xdc]
update_compile_order -fileset sources_1

write_bd_tcl -force [file join $out system_bd.tcl]
file mkdir xsa
write_hw_platform -fixed -force -file $out/xsa/hsio_ps.xsa
launch_runs synth_1 -jobs 4
wait_on_run synth_1
open_run synth_1
puts "MARKED [get_nets -hier -filter {MARK_DEBUG == 1}]"
puts "CLOCK [get_nets -hier -filter {NAME =~ *ulpi_clk*BUFG*}]"
source [file join $root scripts insert.tcl]
