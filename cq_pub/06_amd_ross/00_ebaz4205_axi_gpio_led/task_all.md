# AXI GPIO LED点滅プロジェクトを作成

> EBAZ4205を使い、Zynq PSからAXI GPIO経由でLEDを点滅させるためのVivadoプロジェクトを新規に作成してください。
>
> - EBAZ4205の仕様については、以下のリポジトリを参照してください
>
> [https://github.com/tomorrow56/EBAZ4205_tutorial](https://github.com/tomorrow56/EBAZ4205_tutorial)
>
> - cq_pubフォルダの設計で使用しているアダプタボードのLEDを使ってください
> - 既存XDCで、使用するLEDのピン、I/O規格、点灯極性を確認してください。
> - ３個のLEDをAXI GPIOの下位３ビットに接続し、１秒周期で３ビットをカウントアップしてください。
> - VivadoでXSAを生成し、これを使いVitis ClassicでPlatformとApplicationを作成、ビルドまでを確認してください
> - 実機での動作確認は別工程とします。

<details><summary>17 previous messages</summary>

> `vivado-ip-configurator` と `vitis-embedded` の手順を使い、まず既存の cq_pub/XDC と現在のツール環境を確認します。その後、Vivado プロジェクト作成→XSA生成→Vitis Classic の Platform/Application ビルドまで進め、実機確認だけを切り分けます。
>
> <details><summary>Explored 11 files</summary>
>
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vivado-ip-configurator/SKILL.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/SKILL.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vivado-ip-configurator/SKILL.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/platform.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/app.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vivado-ip-configurator/SKILL.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vivado-ip-configurator/SKILL.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/platform.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/app.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/platform/headless.md`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vitis-embedded/references/app/headless.md`
>
> </details>
>
> 要件のうち、LEDの割当と点灯極性は既存 cq_pub の制約を根拠に固定します。続けて、ローカルのリポジトリ配置、Vivado/Vitis のバージョン、既存成果物との名前衝突を確認しています。
>
> <details><summary>Explored 2 files, 2 searches, ran 3 commands</summary>
>
> - Ran `pwd; rg --files -g 'AGENTS.md' -g '*.xdc' -g '*.tcl' -g '*.xpr' -g '*.xsa' -g 'settings64.sh' -g 'vitis' -g 'vivado' . /home/tomorrow56 2>/dev/null | sed -n '1,240p'; command -v vivado || true; command -v vitis || true; git status --short 2>/dev/null || true`
>
> - Ran `command -v vivado || true; command -v vitis || true; command -v xsct || true; ls -la ebaz4205_axi_gpio_led; sed -n '1,240p' EBAZ4205_tutorial/cq_pub/01_led/pkg/constrs_1.xdc; sed -n '1,240p' ebaz4205_axi_gpio_led/create_project.tcl; sed -n '1,220p' ebaz4205_axi_gpio_led/create_vitis_classic.tcl; sed -n '1,220p' ebaz4205_axi_gpio_led/ebaz4205_led.xdc; rg -n "LED|led|PACKAGE_PIN|IOSTANDARD" EBAZ4205_tutorial/cq_pub/ebaz4205_merged.xdc EBAZ4205_tutorial/cq_pub/01_led/pkg/constrs_1.xdc EBAZ4205_tutorial/cq_pub/02_z7000_ps/files/EBAZ4205.xdc | sed -n '1,180p'`
>
> - Ran `rg -n "Dout_0|LED_RGB|led|LED" EBAZ4205_tutorial/cq_pub/01_led EBAZ4205_tutorial/documents/adapter/PL_TEST/PL/PL_LEDW_BEEP -g '*.{v,sv,vhd,tcl,md,xdc}' | sed -n '1,240p'; sed -n '1,220p' ebaz4205_axi_gpio_led/led_counter_src/*; sed -n '1,200p' ebaz4205_axi_gpio_led/README.md; find ebaz4205_axi_gpio_led/vitis_classic_workspace -maxdepth 5 -type f \( -name '*.elf' -o -name '*.log' -o -name '*.xml' \) -printf '%p %s bytes\n' | sed -n '1,200p'; unzip -l ebaz4205_axi_gpio_led/xsa/ebaz4205_axi_gpio_led.xsa | sed -n '1,100p'`
>
> <details><summary>Explored 2 files, 2 searches</summary>
>
> - Read `./EBAZ4205_tutorial/cq_pub/02_z7000_ps/files/ps_setting.tcl`
> - Read `./EBAZ4205_tutorial/cq_pub/01_led/pkg/bd.tcl`
> - Searched for `PCW_|processing_system7` in `02_z7000_ps`
> - Searched for `(ERROR|CRITICAL WARNING|APPLICATION_BUILD|CLASSIC_|BUILD)` in `IDE.log`
>
> </details>
>
> </details>
>
> 既存の `ebaz4205_axi_gpio_led` は AXI GPIO が1ビット設定のままで、アプリだけが3ビットを書いていました。これは要件を満たさないため流用せず、衝突しない `ebaz4205_axi_gpio_led_3bit` として新規作成し、GPIO幅・外部ポート・XDCをすべて3ビットで揃えます。LEDは cq_pub の `E19/K17/H18`、`LVCMOS33`、既存RTLの点灯動作から active-high と確認できました。
>
> <details><summary>Created 5 files, explored 2 files, a search</summary>
>
> - Wrote `./ebaz4205_axi_gpio_led_3bit/README.md` (+22 -0)
> - Wrote `./ebaz4205_axi_gpio_led_3bit/create_project.tcl` (+78 -0)
> - Wrote `./ebaz4205_axi_gpio_led_3bit/create_vitis_classic.tcl` (+20 -0)
> - Wrote `./ebaz4205_axi_gpio_led_3bit/led_rgb.xdc` (+5 -0)
> - Wrote `./ebaz4205_axi_gpio_led_3bit/src/main.c` (+26 -0)
>
> <details><summary>Explored 2 files, a search</summary>
>
> - Searched for `proc ipcfg::create_cell_cfg|create_cell_cfg` in `ipcfg.tcl`
> - Read `./ebaz4205_axi_gpio_led_3bit/create_project.tcl`
> - Read `~/.codex/plugins/cache/amd-ross-agentic-ai-assistant/amd-ross-agentic-ai-assistant/2026.10.1/skills/vivado-ip-configurator/lib/ipcfg.tcl`
>
> </details>
>
> </details>
>
> Vivado側の生成を開始します。ここではIP設定のreadback、BD validation、論理合成・配置配線・bitstream、XSA内包までを一度に検証します。完了後、同じXSAからVitis ClassicのPlatform/Applicationを作成してELF生成を確認します。
>
> <details><summary>Ran 2 commands</summary>
>
> - Ran `/tools/Xilinx/Vivado/2024.2/bin/vivado -mode batch -source create_project.tcl -log vivado.log -journal vivado.jou`
> - Ran `command -v python3; python3 --version`
>
> </details>
>
> Vivado 2024.2同梱Pythonが3.8で、IP設定スキルの検証ヘルパーが要求する3.10以上を満たさなかったため、設計変更前のpreflightで停止しました。ホストのPython 3.12を明示指定して再実行します（Vivado/IP設定自体にはまだ未検証の変更を加えていません）。
>
> <details><summary>Edited a file, ran 2 commands</summary>
>
> - Wrote `./ebaz4205_axi_gpio_led_3bit/create_project.tcl` (+1 -0)
> - Ran `/tools/Xilinx/Vivado/2024.2/bin/vivado -mode batch -source create_project.tcl -log vivado.log -journal vivado.jou`
> - Wrote `./ebaz4205_axi_gpio_led_3bit/create_project.tcl` (+3 -2)
> - Ran `/tools/Xilinx/Vivado/2024.2/bin/vivado -mode batch -source create_project.tcl -log vivado.log -journal vivado.jou`
>
> </details>
>
> AXI GPIOは `C_GPIO_WIDTH=3`、全ビット出力でreadback済みです。現在は実装中で、アドレスは `0x4120_0000` に割り当てられ、BD validationもエラーなしで通過しています。
>
> Vivado実装とbitstream生成、bitstream入りXSAのエクスポートまで成功しました。タイミングはWNS正、DRCエラー0です。次にVitis Classicワークスペースを新規作成し、standalone Platformと3ビットカウンタApplicationをビルドします。
>
> <details><summary>Ran 4 commands</summary>
>
> - Ran `/tools/Xilinx/Vitis/2024.2/bin/xsct create_vitis_classic.tcl`
> - Ran `env -u DISPLAY /tools/Xilinx/Vitis/2024.2/bin/xsct create_vitis_classic.tcl`
> - Ran `file /tools/Xilinx/Vitis/2024.2/bin/xsct; sed -n '1,180p' /tools/Xilinx/Vitis/2024.2/bin/xsct; find /tools/Xilinx/Vitis/2024.2 -type f -name xsct -o -name xsdb | sed -n '1,80p'`
> - Ran `/tools/Xilinx/Vitis/2024.2/bin/xsct -nodisp create_vitis_classic.tcl`
>
> </details>
>
> Vitis Classicのヘッドレス起動自体は成功しましたが、Platform生成時の内部ローカルソケット作成がサンドボックスで拒否されました。これはツールの必須通信なので、未完成ワークスペースを避けた新しい出力先で、同じXSCT処理を許可付きで再実行します。
>
> <details><summary>Edited a file, ran 3 commands</summary>
>
> - Wrote `./ebaz4205_axi_gpio_led_3bit/create_vitis_classic.tcl` (+1 -1)
> - Ran `/tools/Xilinx/Vitis/2024.2/bin/xsct -nodisp create_vitis_classic.tcl`
> - Ran `ls -lh xsa/ebaz4205_axi_gpio_led_3bit.xsa vitis_classic_workspace_built/led_counter_app/Debug/led_counter_app.elf vivado/ebaz4205_axi_gpio_led_3bit/ebaz4205_axi_gpio_led_3bit.runs/impl_1/system_wrapper.bit; rg -n "WNS\(ns\)|Design Timing Summary|Timing constraints are met|VIOLATED|CRITICAL WARNING|ERROR" timing_summary.rpt methodology.rpt | sed -n '1,120p'; rg -n "XPAR_AXI_GPIO_0_(BASEADDR|DEVICE_ID)|XPAR_AXI_GPIO_0_GPIO_WIDTH" vitis_classic_workspace_built/ebaz4205_3bit_platform/export/ebaz4205_3bit_platform/sw/ebaz4205_3bit_platform/standalone_domain/bspinclude/include/xparameters.h; unzip -p xsa/ebaz4205_axi_gpio_led_3bit.xsa system.hwh | rg -n "C_GPIO_WIDTH|0x41200000|axi_gpio_0" | sed -n '1,60p'; git status --short 2>/dev/null || true`
> - Ran `sed -n '139,153p' timing_summary.rpt; rg -n "^\|.*(CRITICAL WARNING|ERROR)|Violations found|No violations" methodology.rpt | sed -n '1,80p'; sed -n '1,80p' methodology.rpt; file vitis_classic_workspace_built/led_counter_app/Debug/led_counter_app.elf`
>
> </details>
>
> 最終確認で機能・タイミングは合格しましたが、cq_pubの元XDCにあるLED出力遅延0 nsの制約をまだ移植していなかったため、methodologyにTIMING-18が3件残りました。機能不良ではありませんが、既存XDCとの整合を取るため同じ制約を追加し、実装/XSAを更新して警告解消まで確認します。
>
> <details><summary>Created a file, edited 2 files, explored 2 files, ran 2 commands</summary>
>
> - Wrote `./ebaz4205_axi_gpio_led_3bit/led_rgb.xdc` (+4 -0)
> - Wrote `./ebaz4205_axi_gpio_led_3bit/update_implementation.tcl` (+15 -0)
>
> - Ran `/tools/Xilinx/Vivado/2024.2/bin/vivado -mode batch -source update_implementation.tcl -log update_implementation.log -journal update_implementation.jou`
>
> - Ran `rg -n "platform config.*updatehw|updatehw" /tools/Xilinx/Vitis/2024.2/data /tools/Xilinx/Vitis/2024.2/scripts 2>/dev/null | sed -n '1,80p'; sed -n '14,35p' methodology.rpt; sed -n '139,150p' timing_summary.rpt`
>
> <details><summary>Explored 2 files</summary>
>
> - Read `./methodology.rpt`
> - Read `./timing_summary.rpt`
>
> </details>
>
> - Wrote `./ebaz4205_axi_gpio_led_3bit/README.md` (+3 -1)
>
> </details>
</details>

作成とビルド確認が完了しました。実機動作確認のみ未実施です。

- Vivadoプロジェクト: [ebaz4205_axi_gpio_led_3bit.xpr](./ebaz4205_axi_gpio_led_3bit/vivado/ebaz4205_axi_gpio_led_3bit/ebaz4205_axi_gpio_led_3bit.xpr)
- XSA: [ebaz4205_axi_gpio_led_3bit.xsa](./ebaz4205_axi_gpio_led_3bit/xsa/ebaz4205_axi_gpio_led_3bit.xsa)
- Vitis Classic ELF: [led_counter_app.elf](./ebaz4205_axi_gpio_led_3bit/vitis_classic_workspace_built/led_counter_app/Debug/led_counter_app.elf)
- ソース: [main.c](./ebaz4205_axi_gpio_led_3bit/src/main.c)
- 再生成手順: [README.md](./ebaz4205_axi_gpio_led_3bit/README.md)

設計内容:

- EBAZ4205 `XC7Z010CLG400-1`
- Zynq PS → AXI Interconnect → AXI GPIO
- AXI GPIO Channel 1を3ビット出力に設定
- AXIアドレス: `0x4120_0000`
- LED割当:
  - GPIO[0]: E19
  - GPIO[1]: K17
  - GPIO[2]: H18
- I/O規格: `LVCMOS33`
- 点灯極性: active-high
- ソフトウェア動作: `000`～`111`を1秒ごとにカウントアップ

検証結果:

- AXI GPIO設定readback: 幅3、全ビット出力
- Vivado DRC: エラー0
- タイミング: WNS `8.184 ns`、TNS `0`、制約違反なし
- Bitstream生成成功
- XSA生成成功
- Vitis Classic Platform生成成功
- Applicationビルド成功
- ELF: ARM 32-bit、約128 KiB

Methodologyには、cq_pubと同じmin/max 0 nsのLED出力遅延に対する確認警告が3件ありますが、違反はありません。実機への書き込みとLED目視確認は別工程として残しています。
