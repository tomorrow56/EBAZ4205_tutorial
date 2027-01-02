set usb3300_probes [file normalize [file join [file dirname [info script]] .. prebuilt]]
proc attach_ila {{variant ""}} {
 if {$variant eq ""} {set variant $::usb3300_probes}
 global tgt dev ila probe
 current_hw_target $tgt
 open_hw_target
 set dev [get_hw_devices xc7z010_1]
 current_hw_device $dev
 set_property PROBES.FILE [file normalize $variant/ulpi.ltx] $dev
 refresh_hw_device $dev
 set ila [get_hw_ilas -of_objects $dev]
 if {[llength $ila]!=1} {error "Unexpected ILA count"}
 set probe [get_hw_probes -of_objects $ila]
 puts "PROBES $probe"
}
proc arm {msb bits pre} {
 global probe ila
 set vector [string repeat X 52]
 set vector [string replace $vector [expr {51-$msb}] [expr {50-$msb+[string length $bits]}] $bits]
 set_property CONTROL.TRIGGER_POSITION $pre $ila
 set_property TRIGGER_COMPARE_VALUE "eq52'b$vector" $probe
 run_hw_ila $ila
 puts "ARMED $vector"
}
proc take {name} {
 global ila
 wait_on_hw_ila -timeout 1 $ila
 set d [upload_hw_ila_data $ila]
 if {$d eq ""} {error "No data"}
 write_hw_ila_data -force -csv_file "$name.csv" $d
 write_hw_ila_data -force -vcd_file "$name.vcd" $d
 puts "SAVED $name"
}
