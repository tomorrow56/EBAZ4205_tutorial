# ULPI 1.1 sec 2.3.1 Fig 1: the ownership-change cycle is ignored.
# Constrain the combinational T path only. Require the pad to turn around
# within one period after PHY launch. Reserve 2 ns for board/skew.
# Vivado counts 5 ns input and 5 ns output delays in set_max_delay:
# 16.666 - 2 + 5 = 19.666 total => <=9.666 ns IBUF to tristate pad.
set_max_delay 19.666 -from [get_ports ulpi_dir] -to [get_ports {ulpi_data[*]}]
