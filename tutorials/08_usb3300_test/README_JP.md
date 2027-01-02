# 08 USB3300でUSBメモリのファイル一覧を表示する

[English](README.md)

EBAZ4205（XC7Z010-1CLG400）のPLにUSB 2.0 High Speedホストを実装し、H4経由でUSB3300を接続します。PSのCortex-A9 #0でStandaloneアプリを動かし、AXI4-Lite経由でホストを制御します。USB MSCのデータをDDRに読み込み、FatFsでルートディレクトリを開いてUARTに一覧を出力します。

[SD起動](#sd起動) · [IDEプロジェクト](projects/) · [再生成](#再生成) · [ファイル一覧](#ファイル一覧)

## 結線

実機確認には、AliExpressの[USB3300ボード（商品番号32669811873）](https://ja.aliexpress.com/item/32669811873.html)を使用しました。

電源を切って作業してください。アダプター基板には複数の版があります。表は使用基板のシルクを基準に、右上を1番、左上を2番としています。両端はUSB3300の信号名です。基板の版と導通を確認し、[端子制約](constraints/h4.xdc) と照合してください。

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

1. [BOOT.BIN](prebuilt/BOOT.BIN) をFAT32の起動用SDカードのルートにコピーします。
2. USB3300のHOST端子にFAT16またはFAT32のUSBメモリを直接接続します。UART端末を115200 bps、8N1に設定します。
3. SDブート設定で起動します。UARTに機器ID、`HS MSC, bulk MPS 512`、`DIR` と `FILE` の一覧、最後に `FatFs result 0` が表示されます。

対応範囲は読み取り専用、High Speed MSC 1台、Bulk-Only Transport、LUN 0、512バイトセクターです。ハブ、exFAT、UAS、ホットプラグは対象外です。

SD起動は実機で確認済みです。別途、[JTAG試験](reports/jtag_results.csv) では初回とリセット後4回のすべてで11ディレクトリと5ファイルを取得しました。件数は試験用USBメモリの内容です。

## IDEで開く（2024.2.2）

LinuxでVivadoとVitis Classicの環境を設定し、このREADMEのあるディレクトリから実行します。以下の展開とインポートは初回のみです。作成済みのプロジェクトはそのまま開けます。

### Vivado

[プロジェクトZIP](projects/vivado_usb3300.xpr.zip) を展開し、Vivadoで `hsio/hsio.xpr` を選びます。

```bash
unzip projects/vivado_usb3300.xpr.zip -d local_projects
vivado local_projects/hsio/hsio.xpr
```

トップは `system_wrapper` です。Sourcesから `system.bd` を開くとPS、AXI、USBホストを確認できます。ZIPは合成前の設計で、RTLとXDCを含みます。ILAは合成後に追加するため、ILA付きの再生成には下記の `scripts/build.tcl` を使用します。

### Vitis Classic

[ClassicプロジェクトZIP](projects/vitis_usb3300.ide.zip) と [import_classic.tcl](projects/import_classic.tcl) を同じ場所に置きます。初回は次のコマンドで同梱XSAとソースからこのPC用のワークスペースを作ります。空白を含まない未作成のパスを指定してください。展開には `unzip` が必要です。

```bash
xsct projects/import_classic.tcl local_projects/usb3300_ws
```

`vitis -classic` で起動し、ワークスペースに **local_projects/usb3300_ws** を選びます。隣の `usb3300_ws_import` は展開元なので保持してください。別のPCでは再度インポートします。

- `h4` はCortex-A9 #0用のStandaloneプラットフォームです。
- `msc_system` はシステムプロジェクトです。
- `msc` はアプリです。`msc/src/main.c` を編集してビルドすると `msc/Debug/msc.elf` が生成されます。

両IDEとも展開先のソースを使用します。編集結果を下記の再生成にも使う場合は、変更をリポジトリ側のRTL、制約、アプリソースにも反映してください。

## 再生成

Linux上のVivado / Vitis Classic 2024.2.2を使用しました。リポジトリの作業用コピーで両ツールの環境を設定し、このディレクトリから実行します。生成先は `build/` です。実機確認済みの `prebuilt/` は上書きしません。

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

[build.tcl](scripts/build.tcl) は[PSプリセット](../../cq_pub/02_z7000_ps/files/ps_setting.tcl) を読み、Vivadoプロジェクト、XSA、ILA付きBitstreamを生成します。アプリのみの再生成には `xsct scripts/classic.tcl` を実行します。`build/xsa/hsio_ps.xsa` があれば優先し、なければ `prebuilt/hsio_ps.xsa` を使用します。[stage.sh](scripts/stage.sh) はVitis 2024.2のxilffs_v5_3を作業領域にコピーします。BSPのホストアドレスはXPAR_HOST_BASEADDRを参照します。

JTAGでは [ulpi.bit](prebuilt/ulpi.bit) を書き込み、[ps7_init.tcl](prebuilt/ps7_init.tcl) の `ps7_init`、`ps7_post_config` を実行し、Cortex-A9 #0に [msc.elf](prebuilt/msc.elf) をロードして実行します。ILAには同一ビルドの [ulpi.ltx](prebuilt/ulpi.ltx) を使用します。

## ファイル一覧

`local_projects/` はIDEで開く作業用コピー、`build/` は再生成したファイルの保存先です。どちらもGit管理対象外です。

### 直下

| ファイル | 役割 |
|---|---|
| [README.md](README.md) | 英語版の配線、起動、開発手順 |
| [README_JP.md](README_JP.md) | 日本語版の配線、起動、開発手順 |
| [LICENSE](LICENSE) | GPLv3のライセンス全文 |
| [LICENSING.md](LICENSING.md) | MITとGPLの適用範囲、改変箇所、再配布条件 |
| [UPSTREAM](UPSTREAM) | UltraEmbeddedの参照元URLとコミットID |
| [.gitignore](.gitignore) | ローカルのIDE作業領域とビルド出力をGit管理から除外 |

### `prebuilt/` — 実機確認版

| ファイル | 役割 |
|---|---|
| [BOOT.BIN](prebuilt/BOOT.BIN) | SD起動用イメージ。FSBL、PL構成、MSCアプリを収録 |
| [fsbl.elf](prebuilt/fsbl.elf) | Zynqの初期化と後続イメージのロードを行う第1段ブートローダー |
| [msc.elf](prebuilt/msc.elf) | Cortex-A9で実行するUSBメモリ一覧表示アプリ |
| [ulpi.bit](prebuilt/ulpi.bit) | ILAを含むPLのUSBホスト構成データ |
| [ulpi.ltx](prebuilt/ulpi.ltx) | 同梱Bitstreamに対応するILAプローブ定義 |
| [hsio_ps.xsa](prebuilt/hsio_ps.xsa) | Standaloneプラットフォーム作成用のハードウェア定義 |
| [ps7_init.tcl](prebuilt/ps7_init.tcl) | JTAG実行時のPS初期化とPL構成後の設定 |
| [SHA256SUMS](prebuilt/SHA256SUMS) | 起動イメージ、ELF 2点、BIT、LTXの照合値 |

### `projects/` — IDEプロジェクト

| ファイル | 役割 |
|---|---|
| [vivado_usb3300.xpr.zip](projects/vivado_usb3300.xpr.zip) | VivadoのXPR、ブロックデザイン、RTL、制約を収録 |
| [vitis_usb3300.ide.zip](projects/vitis_usb3300.ide.zip) | Vitis Classicのプラットフォーム、システム、アプリを収録 |
| [import_classic.tcl](projects/import_classic.tcl) | 同梱ZIPからXSAとソースを展開し、新規ワークスペースを構築 |

### `constraints/` — 端子とタイミング制約

| ファイル | 役割 |
|---|---|
| [h4.xdc](constraints/h4.xdc) | H4とUARTの端子割り当て、ULPIクロック、入出力遅延、駆動設定 |
| [turnaround.xdc](constraints/turnaround.xdc) | DIRから双方向DATAの出力イネーブルまでの最大遅延制約 |

### `rtl/` — PLの回路記述

| ファイル | 役割 |
|---|---|
| [h4_host.v](rtl/h4_host.v) | AXI4-Lite、ホスト、PHY、ILA観測信号を接続するトップモジュール |
| [hs_chirp.v](rtl/hs_chirp.v) | High Speed接続時のChirp K/J送信と状態監視 |
| [ulpi_wrapper.v](rtl/ulpi_wrapper.v) | UTMIとULPIの変換、PHYレジスタアクセス、VBUS制御 |
| [usbh_host.v](rtl/usbh_host.v) | ホストのレジスタ制御とUSB転送の開始処理 |
| [usbh_host_defs.v](rtl/usbh_host_defs.v) | ホストレジスタのアドレスとビット定義 |
| [usbh_sie.v](rtl/usbh_sie.v) | USBトークン、データ、ハンドシェイクの送受信制御 |
| [usbh_fifo.v](rtl/usbh_fifo.v) | 送受信データのFIFOバッファ |
| [usbh_crc5.v](rtl/usbh_crc5.v) | USBトークン用のCRC5計算 |
| [usbh_crc16.v](rtl/usbh_crc16.v) | USBデータ用のCRC16計算 |

### `src/` — Standaloneアプリ

| ファイル | 役割 |
|---|---|
| [main.c](src/main.c) | USB列挙、MSC、SCSI読み出し、FatFs連携、UARTへの一覧出力 |
| [host_addr.h](src/host_addr.h) | BSPの定義からホストのベースアドレスを取得 |
| [timer.h](src/timer.h) | 経過時間の取得と待機処理 |
| [usb_defs.h](src/usb_defs.h) | USBのPIDと転送結果の定数 |
| [usb_hw.h](src/usb_hw.h) | ホスト制御とパケット転送の関数宣言 |
| [usb_hw.c](src/usb_hw.c) | ホストレジスタ操作、バスリセット、転送、診断 |
| [xilffs_config.h](src/xilffs_config.h) | USB用FatFsの読み取り専用、長いファイル名などの設定 |

### `scripts/` — 再ビルド

| ファイル | 役割 |
|---|---|
| [build.tcl](scripts/build.tcl) | PS設定を読み込み、Vivadoプロジェクト作成、XSA出力、合成を実行 |
| [insert.tcl](scripts/insert.tcl) | 合成後のILA挿入、配置配線、タイミング確認、BITとLTXの生成 |
| [classic.tcl](scripts/classic.tcl) | XSCTでStandaloneプラットフォームとアプリをビルド |
| [stage.sh](scripts/stage.sh) | アプリとVitisのxilffsを作業領域にコピーしUSB用に設定 |
| [boot.bif](scripts/boot.bif) | Bootgenに渡すFSBL、Bitstream、アプリの順序を定義 |

### `debug/` — ILAデバッグ

| ファイル | 役割 |
|---|---|
| [capture.tcl](debug/capture.tcl) | VivadoでILA接続、トリガー設定、CSV・VCD保存を行う関数 |
| [decode.py](debug/decode.py) | ILAの52ビット信号を展開し、CSVとイベント一覧を出力 |

### `reports/` — 検証記録

| ファイル | 役割 |
|---|---|
| [final_io.rpt](reports/final_io.rpt) | 配置配線後の端子とI/O規格の一覧 |
| [final_timing.rpt](reports/final_timing.rpt) | 配置配線後のセットアップとホールドの解析結果 |
| [jtag_results.csv](reports/jtag_results.csv) | 実機でのJTAG起動5回の認識結果、件数、FatFs戻り値 |

## ライセンス

独自の説明文やビルドスクリプトには[リポジトリのMITライセンス](../../LICENSE)が適用されます。UltraEmbedded由来のRTL 7本とC側3本、およびその改変部分はGPL対象です。統合したホスト設計とアプリの配布条件は[ファイル別の一覧](LICENSING.md)と[GPLv3本文](LICENSE)を参照してください。

このプロジェクトでは、UltraEmbeddedの以下の2つのリポジトリからコードを使用しています。使用した各リポジトリのコミットIDは [UPSTREAM](UPSTREAM) に記載しています。

- [core_usb_host](https://github.com/ultraembedded/core_usb_host) — USBホストコントローラのRTLとCドライバ
- [core_ulpi_wrapper](https://github.com/ultraembedded/core_ulpi_wrapper) — USBホストコントローラとUSB3300 PHYを接続するULPIインターフェース
