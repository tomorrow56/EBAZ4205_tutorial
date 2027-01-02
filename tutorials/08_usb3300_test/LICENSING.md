# USB3300 のライセンス範囲 / USB3300 license scope

リポジトリ直下の `LICENSE`（MIT）は、このチュートリアルの独自の説明文、ビルドスクリプト、端子制約などに適用します。下表のコードとその改変部分には GPL が適用されます。このディレクトリの [LICENSE](LICENSE) は GPLv3 の全文です。各ファイルの著作権表示と個別の許諾を維持してください。

The repository root MIT license covers original material such as the tutorial text, build scripts and pin constraints. The files below and their modifications are covered by the GPL. The local [LICENSE](LICENSE) contains GPLv3. Preserve the copyright and license notices in each file.

## UltraEmbedded 由来のファイル / UltraEmbedded sources

[UPSTREAM](UPSTREAM) に記録された版と照合した一覧です。変更の有無は 2027-01-02 時点の比較結果です。
The comparison below uses the revisions recorded in [UPSTREAM](UPSTREAM) as of 2027-01-02.

| ファイル / File | 上流 / Origin | 変更 / Changes | 適用条件 / License |
|---|---|---|---|
| `rtl/usbh_crc16.v` | Host | なし / Unchanged | GPL-2.0-or-later |
| `rtl/usbh_crc5.v` | Host | なし / Unchanged | GPL-2.0-or-later |
| `rtl/usbh_host_defs.v` | Host | なし / Unchanged | GPL-2.0-or-later |
| `rtl/usbh_fifo.v` | Host | 改変 / Modified | GPL-2.0-or-later |
| `rtl/usbh_host.v` | Host | 改変 / Modified | GPL-2.0-or-later |
| `rtl/usbh_sie.v` | Host | 改変 / Modified | GPL-2.0-or-later |
| `rtl/ulpi_wrapper.v` | ULPI | 改変 / Modified | GPL-2.0-or-later |
| `src/usb_hw.c` | Host | 改変 / Modified | GPLv3¹ |
| `src/usb_hw.h` | Host | 改変 / Modified | GPLv3¹ |
| `src/usb_defs.h` | Host | 改変 / Modified | GPLv3¹ |

- Host — [core_usb_host](https://github.com/ultraembedded/core_usb_host/tree/81eb9f131dbb434a9047ae074fea5c31ef46ce5d), `src_v/` and `sw/core/`
- ULPI — [core_ulpi_wrapper](https://github.com/ultraembedded/core_ulpi_wrapper/tree/3c202963ac4b4ae50cadb44ce79c11463d3c6484), `src_v/`

¹ RTL 7本には GPL 第2版以降の許諾が明記されています。C側3本には個別の表示がないため、上流の [LICENSE](https://github.com/ultraembedded/core_usb_host/blob/81eb9f131dbb434a9047ae074fea5c31ef46ce5d/LICENSE) に基づき、この配布では GPLv3 として扱います。

¹ All seven RTL headers permit GPL version 2 or later. The three C source and header files lack individual notices. This distribution treats them as GPLv3 based on the host repository’s license at the pinned revision.

## 再配布 / Redistribution

上表のコードを組み込んだホスト設計とアプリは、統合物として GPLv3 の条件で配布します。これにはプロジェクトZIP内の複製と、`ulpi.bit`、`msc.elf`、`BOOT.BIN` に含まれる該当部分も含みます。再配布時は、該当するライセンスと著作権表示を保持し、対応するソースとビルド手順を GPLv3 第6条に従って提供してください。AMD/Xilinx の IP、BSP、FSBL、FatFs など第三者の素材にはそれぞれの条件が適用されます。

The integrated host design and application incorporating the listed code are distributed under GPLv3. This scope includes copies in the project archives and the covered portions of `ulpi.bit`, `msc.elf` and `BOOT.BIN`. Preserve applicable notices and provide corresponding source and build instructions under GPLv3 section 6 when redistributing binaries. AMD/Xilinx IP, BSP, FSBL, FatFs and other third-party material retain their respective terms.
