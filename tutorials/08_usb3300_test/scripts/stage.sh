#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
cd build
ff=${XILINX_VITIS:-/tools/Xilinx/Vitis/2024.2}/data/embeddedsw/lib/sw_services/xilffs_v5_3/src
mkdir -p stage
cp ../src/* "$ff"/include/*.h "$ff"/ff{,unicode}.c stage/
# Use Classic BSP headers and compile the FatFs engine with our USB diskio.
sed -i '1i#include "xilffs_config.h"' stage/ffconf.h stage/ff.c
sed -i 's/^#if (defined FILE_SYSTEM_INTERFACE_SD) || (defined FILE_SYSTEM_INTERFACE_RAM)/#if defined(FILE_SYSTEM_INTERFACE_USB)/' stage/ff.c
