set root [file normalize [file dirname [info script]]]
cd $root
set ws $root/hs_classic
exec bash stage.sh
setws $ws
platform create -name h4 -hw $root/xsa/hsio_ps.xsa -proc ps7_cortexa9_0 -os standalone
platform write
platform generate
app create -name msc -platform h4 -domain standalone_domain -template {Empty Application}
importsources -name msc -path $root/stage
app build -name msc
