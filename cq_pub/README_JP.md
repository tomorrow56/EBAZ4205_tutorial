# CQ出版向け資材

[English](README.md) | 日本語

このフォルダには、CQ出版向けのEBAZ4205関連記事で使用したプロジェクトファイルやアーカイブを格納しています。

## 概要

このディレクトリには、各記事連載に対応するVivado / Vitisプロジェクト
アーカイブ、ソースファイル、エクスポートされたハードウェアファイルを
格納しています。番号付きのサブフォルダは、記事シリーズの各プロジェクト
や段階に対応しています。

## ディレクトリ構成

```
cq_pub/
├── 01_led/                         # LED点滅プロジェクト
│   ├── led_project_01.xpr.zip      # Vivadoプロジェクトアーカイブ
│   ├── pkg/                        # パッケージング用スクリプトと制約
│   │   ├── bd.tcl
│   │   ├── constrs_1.xdc
│   │   └── setup.tcl
│   └── sim/                        # シミュレーション用ファイル
│       ├── tb_led_blink.sv
│       └── tb_led_blink_behav.wcfg
├── 02_z7000_ps/                    # Zynq7000 PSプロジェクト
│   ├── project_zynq7000_all.xpr.zip # Vivadoプロジェクトアーカイブ
│   └── files/                      # エクスポートされたハードウェアファイル
│       ├── EBAZ4205.xdc
│       ├── Zynq7000_all_wrapper.xsa
│       └── ps_setting.tcl
├── 03_vitis_classic_z7000_ps/      # Vitis Classic PSアプリケーション
│   ├── vitis_EBAZ4205_ps_test_export_archive.ide.zip
│   └── files/
│       ├── Zynq7000_all_wrapper.xsa
│       ├── lcd_ext_ps/
│       │   └── main.c
│       └── led_ext/
│           └── main.c
├── 04_hdmi/                        # HDMI出力プロジェクト
│   ├── PL_HDMI/                    # PLのみのHDMIカラーバー
│   │   ├── vivado_PL_HDMI.xpr.zip
│   │   └── files/
│   │       ├── PL_HDMI.xdc
│   │       ├── PL_HDMI_wrapper.v
│   │       ├── color_bar.v
│   │       └── rgb2dvi/
│   └── hdmi_axi/                   # AXI4-Lite制御のHDMIパターンジェネレータ
│       ├── vivado_hdmi_axi.xpr.zip
│       ├── vivado_hdmi_axi/
│       │   └── files/
│       │       ├── hdmi_axi_720p.xdc
│       │       ├── hdmi_axi_ps.tcl
│       │       ├── hdmi_axi_src_720p/
│       │       └── system_wrapper.xsa
│       └── vitis_hdmi_axi/
│           ├── vitis_hdmi_axi_archive.ide.zip
│           └── files/
│               ├── hdmi_axi.c
│               ├── hdmi_axi.h
│               └── main.c
├── 05_petalinux/                   # EBAZ4205用PetaLinuxプロジェクト
│   ├── project_zynq7000_plnx.xpr.zip # Vivadoプロジェクトアーカイブ
│   ├── bsp/                        # BSPパッケージファイル
│   │   ├── README_BSP.md
│   │   ├── device-tree.bbappend
│   │   ├── ebaz4205_plnx_2024.2_tools.bsp
│   │   └── petalinux-package
│   ├── commands.md                 # PetaLinuxコマンド一覧
│   ├── link.md                     # 参考リンク
│   └── files/                      # エクスポート済みHWとサンプル
│       ├── bootgen.bif
│       ├── system-user.dtsi
│       ├── zynq7000_plnx.xsa
│       └── example/
│           ├── axi_gpio/
│           ├── button.sh
│           ├── fpga_load.sh
│           ├── hello/
│           ├── hello.sh
│           └── led.sh
├── 06_amd_ross/                    # AMD Rossで生成したプロジェクト
│   ├── 00_ebaz4205_axi_gpio_led/   # AXI GPIO 3ビットLED点滅
│   │   ├── ebaz4205_axi_gpio_led_3bit.xpr.zip
│   │   ├── ebaz4205_axi_gpio_led_3bit.xsa
│   │   ├── vitis_export_archive_ebaz4205_axi_gpio_led_3bit.ide.zip
│   │   └── task_all.md
│   └── 01_ebaz4205_photo_frame/    # ベアメタル写真表示システム
│       ├── vivado_photo_frame.xpr.zip
│       ├── photo_frame.xsa
│       ├── vitis_export_archive_baremetal_photo_frame.ide.zip
│       └── task_all.md
├── ebaz4205_merged.xdc             # 統合制約ファイル
└── ebaz4205_pin_assign.csv         # ピンアサインCSV
```

## 内容

### 01_led — LED点滅プロジェクト

最初の記事用の、PLのみのシンプルなLED点滅プロジェクトです。

- `led_project_01.xpr.zip` — Vivadoプロジェクトアーカイブ
- `pkg/` — パッケージング用スクリプトと制約
  - `bd.tcl` — ブロックデザインTclスクリプト
  - `constrs_1.xdc` — 制約ファイル
  - `setup.tcl` — プロジェクトセットアップスクリプト
- `sim/` — シミュレーションテストベンチ
  - `tb_led_blink.sv` — Verilogテストベンチ
  - `tb_led_blink_behav.wcfg` — 動作シミュレーション用波形設定

### 02_z7000_ps — Zynq7000 PSプロジェクト

EBAZ4205向けのZynq PSハードウェアプロジェクトです。

- `project_zynq7000_all.xpr.zip` — Vivadoプロジェクトアーカイブ
- `files/`
  - `EBAZ4205.xdc` — ボード用ピン制約
  - `Zynq7000_all_wrapper.xsa` — エクスポートされたハードウェアハンドオフファイル
  - `ps_setting.tcl` — Zynq PS設定Tclスクリプト

### 03_vitis_classic_z7000_ps — Vitis Classic PSアプリケーション

Zynq PSアプリケーション向けのVitis Classicワークスペースアーカイブとサンプルソースファイルです。

- `vitis_EBAZ4205_ps_test_export_archive.ide.zip` — Vitisワークスペースアーカイブ
- `files/`
  - `Zynq7000_all_wrapper.xsa` — ハードウェアエクスポート
  - `lcd_ext_ps/main.c` — LCD外部制御サンプル
  - `led_ext/main.c` — LED外部制御サンプル

### 04_hdmi — HDMI出力プロジェクト

EBAZ4205向けのHDMI出力プロジェクトです。

#### PL_HDMI

PLのみのHDMIカラーバー出力プロジェクトです。

- `vivado_PL_HDMI.xpr.zip` — Vivadoプロジェクトアーカイブ
- `files/`
  - `PL_HDMI.xdc` — ピン/クロック制約
  - `PL_HDMI_wrapper.v` — トップレベルラッパー
  - `color_bar.v` — カラーバー生成器
  - `rgb2dvi/` — Digilent rgb2dvi IPソース

#### hdmi_axi

PS連携によるAXI4-Lite制御のHDMIパターンジェネレータです。

- `vivado_hdmi_axi.xpr.zip` — Vivadoプロジェクトアーカイブ
- `vivado_hdmi_axi/files/`
  - `hdmi_axi_720p.xdc` — 720p制約
  - `hdmi_axi_ps.tcl` — PS設定スクリプト
  - `hdmi_axi_src_720p/` — RTLソース
  - `system_wrapper.xsa` — ハードウェアエクスポート
- `vitis_hdmi_axi/`
  - `vitis_hdmi_axi_archive.ide.zip` — Vitisワークスペースアーカイブ
  - `files/`
    - `hdmi_axi.c` / `hdmi_axi.h` — AXIドライバ
    - `main.c` — アプリケーションエントリ

### 05_petalinux — EBAZ4205用PetaLinuxプロジェクト

EBAZ4205向けのPetaLinux 2024.2プロジェクトです。
Vivadoハードウェア設計、カスタムBSP、ビルド・パッケージング用コマンド
メモ、参考リンク、およびサンプルシェルスクリプト/アプリケーションが
含まれています。

- `project_zynq7000_plnx.xpr.zip` — Vivadoプロジェクトアーカイブ
- `bsp/`
  - `README_BSP.md` — PetaLinuxプロジェクトからBSPを生成する方法
  - `device-tree.bbappend` — デバイスツリーレシピのパッチ
  - `ebaz4205_plnx_2024.2_tools.bsp` — プリビルドBSP
  - `petalinux-package` — パッチ済みPetaLinux packageスクリプト
- `commands.md` — PetaLinux環境構築、ビルド、SDカード書き込み、
  GPIO/FPGAテスト用のコマンド一覧
- `link.md` — Vivado/Vitis/PetaLinuxおよび関連記事への参考リンク
- `files/`
  - `zynq7000_plnx.xsa` — エクスポートされたハードウェアハンドオフ
  - `bootgen.bif` — ブートイメージ生成用BIFファイル
  - `system-user.dtsi` — カスタムデバイスツリーオーバーレイ
  - `example/`
    - `axi_gpio/` — AXI GPIOサンプルアプリケーション
    - `hello/` — Hello Worldサンプルアプリケーション
    - `fpga_load.sh` — FPGAビットストリーム書き込みスクリプト
    - `led.sh` / `button.sh` / `hello.sh` — GPIOおよびUARTテスト
      スクリプト

### 06_amd_ross — AMD Rossプロジェクト

AMD Ross（AMD製エージェントAIアシスタント）で生成したプロジェクト
です。各サブフォルダには、Vivadoプロジェクトアーカイブ（`.xpr.zip`）、
エクスポートされたハードウェア（`.xsa`）、Vitis Classicワークス
ペースアーカイブ（`.ide.zip`）、およびタスクログ（`task_all.md`）
が含まれています。

#### 00_ebaz4205_axi_gpio_led

AXI GPIOによるLED点滅プロジェクトです。Zynq PSがアダプターボード上の
3個のLEDに接続されたAXI GPIOポートの下位3ビットを、1秒周期で
カウントアップします。

- `ebaz4205_axi_gpio_led_3bit.xpr.zip` — Vivadoプロジェクトアーカイブ
- `ebaz4205_axi_gpio_led_3bit.xsa` — エクスポートされたハードウェア
  ハンドオフ
- `vitis_export_archive_ebaz4205_axi_gpio_led_3bit.ide.zip` — Vitis
  Classicワークスペースアーカイブ（Platform + Application）
- `task_all.md` — 生成タスクのログ

#### 01_ebaz4205_photo_frame

PetaLinux/RTOSを使用しないベアメタルの写真表示システムです。
PSがSDカードのFAT領域からJPEG写真を読み込んでデコードし、縦横比を
維持して1280×720に収め（余白は黒）、RGB565画像をDDRへ配置します。
PLはDDRから画像を読み出して720pのHDMIへ連続表示し、同時に画像を
240×135へ縮小して上下の黒帯を加えた240×240画像をSPI LCDへ送ります。

- `vivado_photo_frame.xpr.zip` — Vivadoプロジェクトアーカイブ
- `photo_frame.xsa` — エクスポートされたハードウェアハンドオフ
- `vitis_export_archive_baremetal_photo_frame.ide.zip` — Vitis
  Classicワークスペースアーカイブ（Platform + Standalone
  アプリケーション）
- `task_all.md` — 生成タスクのログ

## 共通ファイル

- `ebaz4205_merged.xdc` — EBAZ4205用統合制約ファイル
- `ebaz4205_pin_assign.csv` — ピンアサインCSV

## 注意

`.xpr.zip` および `.ide.zip` は、Vivado / Vitis で
エクスポートされたプロジェクトです。インポートには対応する
Xilinxツールを使用してください。
