# XSCT 2024.2. Run before opening the new workspace in Vitis Classic.
if {$argc != 1} {error "Usage: xsct import_classic.tcl NEW_WORKSPACE"}
set ws [file normalize [lindex $argv 0]]
if {[file exists $ws]} {error "Choose a new workspace path: $ws"}
if {[regexp {[[:space:]&<>"{}]} $ws]} {error "Use a simple workspace path without spaces or XML special characters"}
set archive [file join [file dirname [file normalize [info script]]] vitis_usb3300.ide.zip]
set src "${ws}_import"
if {[file exists $src]} {error "Import directory already exists: $src"}
exec unzip -q $archive -d $src
# Register the bundled hardware with Classic before creating the system and app.
# This keeps the platform path local to the destination workspace.
setws $ws
platform create -name h4 -hw $src/h4/hw/hsio_ps.xsa -proc ps7_cortexa9_0 -os standalone
platform write
platform generate
app create -name msc -platform h4 -domain standalone_domain -template {Empty Application}
file mkdir $src/stage
foreach f [glob -directory $src/msc/src *.c *.h] {
    file copy $f $src/stage
}
importsources -name msc -path $src/stage
app build -name msc
if {![file exists $ws/msc/Debug/msc.elf]} {error "Missing msc.elf"}
puts "Open Vitis Classic workspace $ws"
