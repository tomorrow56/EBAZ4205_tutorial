# 08 USB3300でUSBメモリのファイル一覧を表示する

[English](README.md)

EBAZ4205（XC7Z010-1CLG400）のPLにUSB 2.0 High Speedホストを実装し、H4経由でUSB3300を接続します。PSのCortex-A9 #0でStandaloneアプリを動かし、AXI4-Lite経由でホストを制御します。USB MSCのデータをDDRに読み込み、FatFsでルートディレクトリを開いてUARTに一覧を出力します。

## 結線

実機確認には、AliExpressの[USB3300ボード（商品番号32669811873）](https://ja.aliexpress.com/item/32669811873.html)を使用しました。

電源を切って作業してください。アダプター基板には複数の版があります。表は使用基板のシルクを基準に、右上を1番、左上を2番としています。両端はUSB3300の信号名です。基板の版と導通を確認し、[端子制約](h4.xdc) と照合してください。

| 左の接続先 | FPGA／電源 | H4 左 | H4 右 | FPGA／電源 | 右の接続先 |
|---|---|---:|---:|---|---|
| GND | GND | 2 | 1 | 3.3V | 3.3V |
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
- H4の1番ピン（3.3V）をUSB3300ボードの3.3V端子に接続します。HOST端子のVBUSはUSB3300ボードの5Vから、CPEN制御のハイサイドスイッチを経由して供給します。H4には5Vがないので外部から供給してください。
- RSTとSTPはFPGA出力、CLK、DIR、NXTは入力、DATAは双方向です。DATAとSTPは12 mA、FASTです。

## SD起動

1. [BOOT.BIN](BOOT.BIN) をFAT32の起動用SDカードのルートにコピーします。
2. USB3300のHOST端子にFAT16またはFAT32のUSBメモリを直接接続します。UART端末を115200 bps、8N1に設定します。
3. SDブート設定で起動します。UARTに機器ID、`HS MSC, bulk MPS 512`、`DIR` と `FILE` の一覧、最後に `FatFs result 0` が表示されます。

対応範囲は読み取り専用、High Speed MSC 1台、Bulk-Only Transport、LUN 0、512バイトセクターです。ハブ、exFAT、UAS、ホットプラグは対象外です。

SD起動は実機で確認済みです。別途、[JTAG試験](jtag_results.csv) では初回とリセット後4回のすべてで11ディレクトリと5ファイルを取得しました。件数は試験用USBメモリの内容です。

## IDEで開く（2024.2.2）

LinuxでVivadoとVitis Classicの環境を設定し、このREADMEのあるディレクトリから実行します。以下の展開とインポートは初回のみです。作成済みのプロジェクトはそのまま開けます。

### Vivado

[プロジェクトZIP](vivado_usb3300.xpr.zip) を展開し、Vivadoで `hsio/hsio.xpr` を選びます。

```bash
unzip vivado_usb3300.xpr.zip -d local_projects
vivado local_projects/hsio/hsio.xpr
```

トップは `system_wrapper` です。Sourcesから `system.bd` を開くとPS、AXI、USBホストを確認できます。ZIPは合成前の設計で、RTLとXDCを含みます。ILAは合成後に追加するため、ILA付きの再生成には下記の `build.tcl` を使用します。

### Vitis Classic

[ClassicプロジェクトZIP](vitis_usb3300.ide.zip) と [import_classic.tcl](import_classic.tcl) を同じ場所に置きます。初回は次のコマンドで同梱XSAとソースからこのPC用のワークスペースを作ります。空白を含まない未作成のパスを指定してください。展開には `unzip` が必要です。

```bash
xsct import_classic.tcl local_projects/usb3300_ws
```

`vitis -classic` で起動し、ワークスペースに **local_projects/usb3300_ws** を選びます。隣の `usb3300_ws_import` は展開元なので保持してください。別のPCでは再度インポートします。

- `h4` はCortex-A9 #0用のStandaloneプラットフォームです。
- `msc_system` はシステムプロジェクトです。
- `msc` はアプリです。`msc/src/main.c` を編集してビルドすると `msc/Debug/msc.elf` が生成されます。

両IDEとも展開先のソースを使用します。編集結果を下記の再生成にも使う場合は、変更をリポジトリ側のRTL、制約、アプリソースにも反映してください。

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

## ライセンス

独自の説明文やビルドスクリプトには[リポジトリのMITライセンス](../../LICENSE)が適用されます。UltraEmbedded由来のRTL 7本とC側3本、およびその改変部分はGPL対象です。統合したホスト設計とアプリの配布条件は[ファイル別の一覧](LICENSING.md)と[GPLv3本文](LICENSE)を参照してください。

このプロジェクトでは、UltraEmbeddedの以下の2つのリポジトリからコードを使用しています。使用した各リポジトリのコミットIDは [UPSTREAM](UPSTREAM) に記載しています。

- [core_usb_host](https://github.com/ultraembedded/core_usb_host) — USBホストコントローラのRTLとCドライバ
- [core_ulpi_wrapper](https://github.com/ultraembedded/core_ulpi_wrapper) — USBホストコントローラとUSB3300 PHYを接続するULPIインターフェース
