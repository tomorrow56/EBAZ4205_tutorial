set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root build]
file mkdir $out
cd $out
set ws $out/hs_classic
exec bash $root/scripts/stage.sh
set xsa $out/xsa/hsio_ps.xsa
if {![file exists $xsa]} {set xsa $root/prebuilt/hsio_ps.xsa}
puts "Hardware platform: $xsa"
setws $ws
platform create -name h4 -hw $xsa -proc ps7_cortexa9_0 -os standalone
platform write
platform generate
app create -name msc -platform h4 -domain standalone_domain -template {Empty Application}
importsources -name msc -path $out/stage
app build -name msc
