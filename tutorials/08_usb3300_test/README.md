# 08 USB3300 High Speed USB host

[日本語](README_JP.md)

The EBAZ4205 (XC7Z010-1CLG400) runs a USB 2.0 High Speed host in programmable logic. A standalone Cortex-A9 #0 application controls it over AXI4-Lite, reads USB mass storage into DDR and uses FatFs to list the root directory over UART.

## H4 wiring

We tested this design with the [USB3300 board sold on AliExpress (item 32669811873)](https://ja.aliexpress.com/item/32669811873.html).

Power off before wiring. The table follows the tested adapter silkscreen, with pin 1 at the top right. Board revisions differ. Check continuity against [h4.xdc](h4.xdc) and match the outer columns to the USB3300 signal names.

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

1. Copy [BOOT.BIN](BOOT.BIN) to the root of a FAT32 boot SD card.
2. Plug a FAT16 or FAT32 flash drive directly into the USB3300 HOST port. Open the UART at 115200 baud, 8N1.
3. Select SD boot and power up. Look for the device ID, `HS MSC, bulk MPS 512`, the `DIR` and `FILE` entries and `FatFs result 0`.

The application supports one directly attached High Speed MSC device, Bulk-Only Transport, LUN 0 and 512-byte sectors. Access is read-only. Hubs, exFAT, UAS and hot plugging are unsupported.

SD boot was confirmed on hardware. In a separate [JTAG test](jtag_results.csv), the initial run and four resets all returned 11 directories and five files on the test drive.

## Open the IDE projects (2024.2.2)

Set up Vivado and Vitis Classic on Linux. Run the following one-time setup commands from this directory. If the projects already exist, open them directly.

### Vivado

Extract the [Vivado project](vivado_usb3300.xpr.zip) and open `hsio/hsio.xpr` in Vivado.

```bash
unzip vivado_usb3300.xpr.zip -d local_projects
vivado local_projects/hsio/hsio.xpr
```

The top is `system_wrapper`. Open `system.bd` from Sources to inspect the PS, AXI and USB host. This pre-synthesis archive includes RTL and XDC. Use the rebuild procedure below for ILA insertion after synthesis.

### Vitis Classic

Keep the [Classic project archive](vitis_usb3300.ide.zip) beside [import_classic.tcl](import_classic.tcl). The script uses `unzip`, registers the bundled XSA and builds the local workspace from the archived application sources. Choose a new path without spaces.

```bash
xsct import_classic.tcl local_projects/usb3300_ws
```

Launch `vitis -classic` and select **local_projects/usb3300_ws** as the workspace. Retain the adjacent `usb3300_ws_import` directory for the hardware handoff. Repeat the import on a new computer.

- `h4` is the standalone platform for Cortex-A9 #0.
- `msc_system` is the system project.
- `msc` is the application. Edit `msc/src/main.c` and build to produce `msc/Debug/msc.elf`.

Both IDEs use local copies. To retain edits for the rebuild below, also update the corresponding repository RTL, constraints and application sources.

## Rebuild

Use a fresh working copy of this repository. Set up Vivado and Vitis Classic 2024.2.2 on Linux and run these commands from this directory. The build replaces the bundled artifacts.

```bash
sha256sum -c SHA256SUMS
vivado -mode batch -source build.tcl
xsct classic.tcl
cp hs_classic/h4/zynq_fsbl/fsbl.elf .
cp hs_classic/msc/Debug/msc.elf .
bootgen -arch zynq -image boot.bif -o BOOT.BIN -w on
```

[build.tcl](build.tcl) uses the [PS preset](../../cq_pub/02_z7000_ps/files/ps_setting.tcl) to generate the Vivado project, XSA and ILA-enabled bitstream. Skip the Vivado command for an application-only build using the supplied XSA. [stage.sh](stage.sh) copies xilffs_v5_3 from the Vitis installation. The application uses XPAR_HOST_BASEADDR from the standalone BSP.

For JTAG, program [ulpi.bit](ulpi.bit), run `ps7_init` and `ps7_post_config` from [ps7_init.tcl](ps7_init.tcl), then download and run [msc.elf](msc.elf) on Cortex-A9 #0. Use [ulpi.ltx](ulpi.ltx) from the same build for ILA.

## License

The [repository MIT license](../../LICENSE) covers original documentation and build scripts. Seven UltraEmbedded RTL files and three C source or header files, including their modifications, are GPL-covered. See the [file-by-file license scope](LICENSING.md) and [GPLv3 text](LICENSE) for the integrated host design and application.

This project uses code from two UltraEmbedded repositories. [UPSTREAM](UPSTREAM) lists the exact revisions used.

- [core_usb_host](https://github.com/ultraembedded/core_usb_host) — USB host controller RTL and C driver
- [core_ulpi_wrapper](https://github.com/ultraembedded/core_ulpi_wrapper) — ULPI interface between the host controller and the USB3300 PHY
