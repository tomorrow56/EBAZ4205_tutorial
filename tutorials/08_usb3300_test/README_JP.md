# 08 USB3300でUSBメモリのファイル一覧を表示する

[English](README.md)

EBAZ4205（XC7Z010-1CLG400）のPLにUSB 2.0 High Speedホストを実装し、H4経由でUSB3300を接続します。PSのCortex-A9 #0でStandaloneアプリを動かし、AXI4-Lite経由でホストを制御します。USB MSCのデータをDDRに読み込み、FatFsでルートディレクトリを開いてUARTに一覧を出力します。

## 結線

電源を切って作業してください。アダプター基板には複数の版があります。表は使用基板のシルクを基準に、右上を1番、左上を2番としています。両端はUSB3300の信号名です。基板の版と導通を確認し、[端子制約](h4.xdc) と照合してください。

| 左の接続先 | FPGA／電源 | H4 左 | H4 右 | FPGA／電源 | 右の接続先 |
|---|---|---:|---:|---|---|
| GND | GND | 2 | 1 | 3.3V | 未接続 |
| 未使用 | P18 | 4 | 3 | M17 | 未使用 |
| RST | M19 | 6 | 5 | N20 | 未使用 |
| DIR | L17 | 8 | 7 | M20 | NXT |
| DATA1 | L20 | 10 | 9 | M18 | STP |
| DATA0 | L19 | 12 | 11 | L16 | CLK |
| DATA5 | J20 | 14 | 13 | K19 | DATA3 |
| 未使用 | K18 | 16 | 15 | J19 | DATA2 |
| DATA7 | G19 | 18 | 17 | H20 | DATA4 |
| DATA6 | G20 | 20 | 19 | J18 | 未使用 |

- 配線は短くし、60 MHzのCLKとGNDをツイストします。GNDは計2本とし、追加分は導通確認済みのGND端子に接続します。未使用のI/Oは空けます。
- USB3300ボードには別途給電します。HOST端子のVBUSはCPEN制御のハイサイドスイッチから供給します。H4に5 Vを接続しないでください。
- RSTとSTPはFPGA出力、CLK、DIR、NXTは入力、DATAは双方向です。DATAとSTPは12 mA、FASTです。

## SD起動

1. [BOOT.BIN](BOOT.BIN) をFAT32の起動用SDカードのルートにコピーします。
2. USB3300のHOST端子にFAT16またはFAT32のUSBメモリを直接接続します。UART端末を115200 bps、8N1に設定します。
3. SDブート設定で起動します。UARTに機器ID、`HS MSC, bulk MPS 512`、`DIR` と `FILE` の一覧、最後に `FatFs result 0` が表示されます。

対応範囲は読み取り専用、High Speed MSC 1台、Bulk-Only Transport、LUN 0、512バイトセクターです。ハブ、exFAT、UAS、ホットプラグは対象外です。

SD起動は実機で確認済みです。別途、[JTAG試験](jtag_results.csv) では初回とリセット後4回のすべてで11ディレクトリと5ファイルを取得しました。件数は試験用USBメモリの内容です。

## 再生成

Linux上のVivado / Vitis Classic 2024.2.2を使用しました。リポジトリの作業用コピーで両ツールの環境を設定し、このディレクトリから実行します。生成物は同名ファイルを上書きします。初回は空のVivado・Vitis作業領域を使用してください。

```bash
sha256sum -c SHA256SUMS
vivado -mode batch -source build.tcl
xsct classic.tcl
cp hs_classic/h4/zynq_fsbl/fsbl.elf .
cp hs_classic/msc/Debug/msc.elf .
bootgen -arch zynq -image boot.bif -o BOOT.BIN -w on
```

[build.tcl](build.tcl) は[PSプリセット](../../cq_pub/02_z7000_ps/files/ps_setting.tcl) を読み、Vivadoプロジェクト、XSA、ILA付きBitstreamを生成します。アプリのみ再生成する場合は同梱XSAを使用し、Vivadoの行を省略できます。[stage.sh](stage.sh) はVitis 2024.2のxilffs_v5_3を作業領域にコピーします。BSPのホストアドレスはXPAR_HOST_BASEADDRを参照します。

JTAGでは [ulpi.bit](ulpi.bit) を書き込み、[ps7_init.tcl](ps7_init.tcl) の `ps7_init`、`ps7_post_config` を実行し、Cortex-A9 #0に [msc.elf](msc.elf) をロードして実行します。ILAには同一ビルドの [ulpi.ltx](ulpi.ltx) を使用します。

[RTL](rtl/) と [アプリ](src/) にはUltraEmbeddedの改変コードを含みます。[上流リビジョン](UPSTREAM) と [GPLv3](LICENSE) を参照してください。
