# 08 USB3300 High Speed USB host

[日本語](README_JP.md)

The EBAZ4205 (XC7Z010-1CLG400) runs a USB 2.0 High Speed host in programmable logic. A standalone Cortex-A9 #0 application controls it over AXI4-Lite, reads USB mass storage into DDR and uses FatFs to list the root directory over UART.

[Boot from SD](#boot-from-sd) · [IDE projects](projects/) · [Rebuild](#rebuild) · [File guide](#file-guide)

## H4 wiring

We tested this design with the [USB3300 board sold on AliExpress (item 32669811873)](https://ja.aliexpress.com/item/32669811873.html).

Power off before wiring. The table follows the tested adapter silkscreen, with pin 1 at the top right. Board revisions differ. Check continuity against [h4.xdc](constraints/h4.xdc) and match the outer columns to the USB3300 signal names.

| Left signal | FPGA / power | H4 left | H4 right | FPGA / power | Right signal |
|---|---|---:|---:|---|---|
| GND | GND | 2 | 1 | 3.3V | 3.3V |
| Unused | P18 | 4 | 3 | M17 | Unused |
| RST | M19 | 6 | 5 | N20 | Unused |
| DIR | L17 | 8 | 7 | M20 | NXT |
| DATA1 | L20 | 10 | 9 | M18 | STP |
| DATA0 | L19 | 12 | 11 | L16 | CLK |
| DATA5 | J20 | 14 | 13 | K19 | DATA3 |
| Unused | K18 | 16 | 15 | J19 | DATA2 |
| DATA7 | G19 | 18 | 17 | H20 | DATA4 |
| DATA6 | G20 | 20 | 19 | J18 | Unused |

Keep wires short. Twist the 60 MHz CLK wire with ground and use two ground connections in total. Connect the second ground to a verified ground point. Leave unused FPGA pins open. Connect H4 pin 1 (3.3 V) to the 3.3 V pin on the USB3300 board. The USB3300 board supplies VBUS to the HOST port from its 5 V input through a CPEN-controlled high-side switch. H4 does not provide 5 V, so connect an external 5 V supply to the USB3300 board.

The FPGA drives RST and STP, receives CLK, DIR and NXT, and uses bidirectional DATA. DATA and STP use 12 mA with FAST slew.

## Boot from SD

1. Copy [BOOT.BIN](prebuilt/BOOT.BIN) to the root of a FAT32 boot SD card.
2. Plug a FAT16 or FAT32 flash drive directly into the USB3300 HOST port. Open the UART at 115200 baud, 8N1.
3. Select SD boot and power up. Look for the device ID, `HS MSC, bulk MPS 512`, the `DIR` and `FILE` entries and `FatFs result 0`.

The application supports one directly attached High Speed MSC device, Bulk-Only Transport, LUN 0 and 512-byte sectors. Access is read-only. Hubs, exFAT, UAS and hot plugging are unsupported.

SD boot was confirmed on hardware. In a separate [JTAG test](reports/jtag_results.csv), the initial run and four resets all returned 11 directories and five files on the test drive.

## Open the IDE projects (2024.2.2)

Set up Vivado and Vitis Classic on Linux. Run the following one-time setup commands from this directory. If the projects already exist, open them directly.

### Vivado

Extract the [Vivado project](projects/vivado_usb3300.xpr.zip) and open `hsio/hsio.xpr` in Vivado.

```bash
unzip projects/vivado_usb3300.xpr.zip -d local_projects
vivado local_projects/hsio/hsio.xpr
```

The top is `system_wrapper`. Open `system.bd` from Sources to inspect the PS, AXI and USB host. This pre-synthesis archive includes RTL and XDC. Use the rebuild procedure below for ILA insertion after synthesis.

### Vitis Classic

Keep the [Classic project archive](projects/vitis_usb3300.ide.zip) beside [import_classic.tcl](projects/import_classic.tcl). The script uses `unzip`, registers the bundled XSA and builds the local workspace from the archived application sources. Choose a new path without spaces.

```bash
xsct projects/import_classic.tcl local_projects/usb3300_ws
```

Launch `vitis -classic` and select **local_projects/usb3300_ws** as the workspace. Retain the adjacent `usb3300_ws_import` directory for the hardware handoff. Repeat the import on a new computer.

- `h4` is the standalone platform for Cortex-A9 #0.
- `msc_system` is the system project.
- `msc` is the application. Edit `msc/src/main.c` and build to produce `msc/Debug/msc.elf`.

Both IDEs use local copies. To retain edits for the rebuild below, also update the corresponding repository RTL, constraints and application sources.

## Rebuild

Use a fresh working copy of this repository. Set up Vivado and Vitis Classic 2024.2.2 on Linux and run these commands from this directory. Build outputs go to `build/`. The verified files in `prebuilt/` stay unchanged.

```bash
(cd prebuilt && sha256sum -c SHA256SUMS)
mkdir -p build
cd build
vivado -mode batch -source ../scripts/build.tcl
xsct ../scripts/classic.tcl
cp hs_classic/h4/zynq_fsbl/fsbl.elf .
cp hs_classic/msc/Debug/msc.elf .
bootgen -arch zynq -image ../scripts/boot.bif -o BOOT.BIN -w on
cd ..
```

[build.tcl](scripts/build.tcl) uses the [PS preset](../../cq_pub/02_z7000_ps/files/ps_setting.tcl) to generate the Vivado project, XSA and ILA-enabled bitstream. For an application-only build run `xsct scripts/classic.tcl`. It uses `build/xsa/hsio_ps.xsa` when present and falls back to `prebuilt/hsio_ps.xsa`. [stage.sh](scripts/stage.sh) copies xilffs_v5_3 from the Vitis installation. The application uses XPAR_HOST_BASEADDR from the standalone BSP.

For JTAG, program [ulpi.bit](prebuilt/ulpi.bit), run `ps7_init` and `ps7_post_config` from [ps7_init.tcl](prebuilt/ps7_init.tcl), then download and run [msc.elf](prebuilt/msc.elf) on Cortex-A9 #0. Use [ulpi.ltx](prebuilt/ulpi.ltx) from the same build for ILA.

## File guide

`local_projects/` holds IDE working copies and `build/` holds rebuilt artifacts. Both are excluded from Git.

### Top level

| File | Purpose |
|---|---|
| [README.md](README.md) | English wiring, boot and development guide |
| [README_JP.md](README_JP.md) | Japanese wiring, boot and development guide |
| [LICENSE](LICENSE) | Full text of GPLv3 |
| [LICENSING.md](LICENSING.md) | MIT and GPL scope, modifications and redistribution terms |
| [UPSTREAM](UPSTREAM) | UltraEmbedded repository URLs and pinned revisions |
| [.gitignore](.gitignore) | Excludes local IDE workspaces and build outputs from Git |

### `prebuilt/` — Verified artifacts

| File | Purpose |
|---|---|
| [BOOT.BIN](prebuilt/BOOT.BIN) | SD boot image containing the FSBL, FPGA configuration and MSC application |
| [fsbl.elf](prebuilt/fsbl.elf) | First-stage bootloader that initializes the Zynq and loads the remaining partitions |
| [msc.elf](prebuilt/msc.elf) | Cortex-A9 executable for listing USB drive contents |
| [ulpi.bit](prebuilt/ulpi.bit) | FPGA configuration for the USB host with ILA |
| [ulpi.ltx](prebuilt/ulpi.ltx) | ILA probe map matching the bundled bitstream |
| [hsio_ps.xsa](prebuilt/hsio_ps.xsa) | Hardware handoff for creating the standalone platform |
| [ps7_init.tcl](prebuilt/ps7_init.tcl) | PS initialization and post-configuration routines for JTAG |
| [SHA256SUMS](prebuilt/SHA256SUMS) | Checksums for the boot image, both ELF files, bitstream and probe map |

### `projects/` — IDE projects

| File | Purpose |
|---|---|
| [vivado_usb3300.xpr.zip](projects/vivado_usb3300.xpr.zip) | Vivado archive with XPR, block design, RTL and constraints |
| [vitis_usb3300.ide.zip](projects/vitis_usb3300.ide.zip) | Vitis Classic platform, system and application archive |
| [import_classic.tcl](projects/import_classic.tcl) | Extracts the archived XSA and sources and builds a new Classic workspace |

### `constraints/` — Pin and timing constraints

| File | Purpose |
|---|---|
| [h4.xdc](constraints/h4.xdc) | H4 and UART pins, ULPI clock, I/O delays and drive settings |
| [turnaround.xdc](constraints/turnaround.xdc) | Maximum delay from DIR to the DATA tristate controls |

### `rtl/` — Programmable logic

| File | Purpose |
|---|---|
| [h4_host.v](rtl/h4_host.v) | Connects AXI4-Lite, the host, the PHY interface and the ILA trace bus |
| [hs_chirp.v](rtl/hs_chirp.v) | High Speed chirp sequencing and negotiation status |
| [ulpi_wrapper.v](rtl/ulpi_wrapper.v) | UTMI to ULPI conversion, PHY register access and VBUS control |
| [usbh_host.v](rtl/usbh_host.v) | Host register interface and USB transfer control |
| [usbh_host_defs.v](rtl/usbh_host_defs.v) | Host register offsets and bit definitions |
| [usbh_sie.v](rtl/usbh_sie.v) | Serial interface engine for USB tokens, data and handshakes |
| [usbh_fifo.v](rtl/usbh_fifo.v) | FIFO buffer for transmit and receive data |
| [usbh_crc5.v](rtl/usbh_crc5.v) | CRC5 calculation for USB tokens |
| [usbh_crc16.v](rtl/usbh_crc16.v) | CRC16 calculation for USB data |

### `src/` — Standalone application

| File | Purpose |
|---|---|
| [main.c](src/main.c) | Enumeration, MSC, SCSI reads, FatFs integration and UART listing |
| [host_addr.h](src/host_addr.h) | Maps the host base address from BSP definitions |
| [timer.h](src/timer.h) | Elapsed time and delay helpers |
| [usb_defs.h](src/usb_defs.h) | USB packet identifiers and transfer result codes |
| [usb_hw.h](src/usb_hw.h) | Host control and transfer function declarations |
| [usb_hw.c](src/usb_hw.c) | Host register access, bus reset, transfers and diagnostics |
| [xilffs_config.h](src/xilffs_config.h) | USB FatFs settings for read-only access and long filenames |

### `scripts/` — Build scripts

| File | Purpose |
|---|---|
| [build.tcl](scripts/build.tcl) | Applies the PS preset, creates the Vivado project, exports the XSA and runs synthesis |
| [insert.tcl](scripts/insert.tcl) | Inserts the ILA after synthesis, places and routes, checks timing and writes BIT and LTX |
| [classic.tcl](scripts/classic.tcl) | Builds the standalone platform and application with XSCT |
| [stage.sh](scripts/stage.sh) | Stages application and Vitis xilffs sources for USB access |
| [boot.bif](scripts/boot.bif) | Bootgen partition order for FSBL, bitstream and application |

### `debug/` — ILA debugging

| File | Purpose |
|---|---|
| [capture.tcl](debug/capture.tcl) | Vivado procedures to attach the ILA, arm a trigger and export CSV and VCD |
| [decode.py](debug/decode.py) | Decodes the 52-bit ILA trace into CSV and an event list |

### `reports/` — Verification records

| File | Purpose |
|---|---|
| [final_io.rpt](reports/final_io.rpt) | Post-route pin assignments and I/O standards |
| [final_timing.rpt](reports/final_timing.rpt) | Post-route setup and hold timing summary |
| [jtag_results.csv](reports/jtag_results.csv) | Device IDs, entry counts and FatFs results from five hardware runs |

## License

The [repository MIT license](../../LICENSE) covers original documentation and build scripts. Seven UltraEmbedded RTL files and three C source or header files, including their modifications, are GPL-covered. See the [file-by-file license scope](LICENSING.md) and [GPLv3 text](LICENSE) for the integrated host design and application.

This project uses code from two UltraEmbedded repositories. [UPSTREAM](UPSTREAM) lists the exact revisions used.

- [core_usb_host](https://github.com/ultraembedded/core_usb_host) — USB host controller RTL and C driver
- [core_ulpi_wrapper](https://github.com/ultraembedded/core_ulpi_wrapper) — ULPI interface between the host controller and the USB3300 PHY
