# Source attribution and licenses

## Custom application and integration

`rtl/hdmi/svo_tcard.v` replaces the reference test card with the project's rectangle renderer and `graphics_game_state` module. It supplies movement, collision response, collision counting, and score-bar rendering.

The integrated application also modifies `rtl/top.v`, `rtl/svo_hdmi.v`, `rtl/hdmi/svo_utils.v`, the Gowin project paths, and timing constraints. See [integration notes](docs/validation.md).

## Sipeed reference design

The local baseline was the Tang Nano 9K HDMI example from:

https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi

Its preserved local source snapshot is under `reference/sipeed_hdmi`. The source was supplied as local project files; an exact upstream commit was not recorded. `reports/source_sha256.csv` identifies the published source files by SHA-256.

Board pin assignments, top-level clocking structure, and the original reference project are derived from that example. The original reference is not presented as custom application work.

## Simple Video Out (SVO)

The SVO modules carry the following notice, retained in the source files:

> Copyright (C) 2014 Clifford Wolf <clifford@clifford.at>
>
> Permission to use, copy, modify, and/or distribute this software for any purpose with or without fee is hereby granted, provided that the above copyright notice and this permission notice appear in all copies.
>
> THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.

## Gowin-generated files and primitives

Files under `rtl/gowin_rpll`, `rtl/gowin_clkdiv`, and corresponding reference directories are Gowin-generated IP wrappers and metadata, carrying Gowin's original notices. The implementation uses Gowin device primitives such as `rPLL`, `CLKDIV`, `OSER10`, and `ELVDS_OBUF` supplied by the installed FPGA toolchain.

Gowin executables, device libraries, installers, and manuals are not distributed here. The SVO permission notice does not replace the notices or terms attached to Gowin-generated files. No blanket license is asserted over third-party files.
