# FPGA 2D Graphics Engine https://www.youtube.com/shorts/Vwbxa19Ti9A

A Verilog graphics demo running on the **Sipeed Tang Nano 9K**, with 640 x 480 HDMI output, two moving rectangle sprites, collision-driven bouncing, and a collision score bar.

**Status:** synthesis and place-and-route completed in Gowin EDA; temporary SRAM programming succeeded; the project owner confirmed graphics were visible on a physical HDMI display on **December 3, 2026**.

## Features

- Generates 24-bit color pixels in RTL without a CPU or framebuffer.
- Renders a 32 x 32 orange sprite and a 24 x 24 cyan sprite.
- Moves the sprites horizontally at different speeds, updating state once per generated visible frame.
- Detects rectangle overlap, reverses movement on contact, and counts collision events with an 8-bit counter.
- Displays a green score bar, which saturates visually after 15 collisions; the internal counter wraps after 255.
- Holds stream data and the start-of-frame marker while the downstream pipeline applies backpressure.

The sprites share a fixed vertical position. This is an autonomous graphics demonstration with no player controls.

## Architecture

```mermaid
flowchart LR
    OSC[27 MHz oscillator] --> PLL[rPLL: 126 MHz]
    PLL --> DIV[CLKDIV / 5: 25.2 MHz]
    DIV --> PIX[Custom pixel renderer]
    GAME[Frame-based motion, collision and scoring] --> PIX
    PIX --> OVER[SVO stream buffers and overlay]
    OVER --> ENC[SVO video timing and blanking]
    ENC --> TMDS[SVO TMDS encoders]
    TMDS --> SER[Gowin OSER10 serializers]
    PLL --> SER
    SER --> HDMI[HDMI display]
```

The custom renderer and game state are in [`rtl/hdmi/svo_tcard.v`](rtl/hdmi/svo_tcard.v). The HDMI transport is adapted from the [Sipeed HDMI example](https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi), which uses Clifford Wolf's Simple Video Out (SVO) core. Attribution, original source, and integration changes are documented in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and [`reference/sipeed_hdmi`](reference/sipeed_hdmi).

## Implementation results

These are Gowin implementation/static-timing results, not oscilloscope measurements.

| Item | Result |
| --- | --- |
| Target device | GW1NR-9C, GW1NR-LV9QN88PC6/I5 |
| Active video | 640 x 480 pixels |
| Timing geometry | 800 x 525 total pixel periods per frame |
| Configured pixel clock | 25.2 MHz |
| Configured serializer clock | 126 MHz; DDR serialization at 252 Mb/s per data lane |
| Nominal refresh from configured clocks | 60 Hz |
| LUTs | 746 |
| ALUs | 197 |
| Flip-flops | 378 |
| Reported logic utilization | 1,039 / 8,640 (13%, rounded by Gowin) |
| Setup / hold violated endpoints | 0 / 0 |

See [validation notes](docs/validation.md) and the [preserved implementation reports](reports/implementation). The monitor image is confirmed; refresh frequency, signal integrity, and exhaustive collision behavior have not been independently instrumented or regression-tested.

## Build

The project was built with **Gowin EDA Education V1.9.11.03** on Windows. The FPGA part, PLL settings, pin constraints, and serializers target the Tang Nano 9K.

1. Open [`gowin/graphics.gprj`](gowin/graphics.gprj) in Gowin EDA.
2. Confirm top module `top` and device `GW1NR-LV9QN88PC6/I5` / `GW1NR-9C`.
3. Run **Synthesize** and **Place & Route**. Use **Rerun All** if the project already has results.
4. The generated bitstream is `gowin/impl/pnr/graphics.fs`.

Alternatively, from PowerShell in the repository root, adjust the installed Gowin path if needed:

```powershell
& 'C:\Gowin\Gowin_V1.9.11.03_Education_x64\IDE\bin\gw_sh.exe' '.\scripts\build.tcl'
```

No simulator is required to build the Gowin project. No local automated RTL simulation results are claimed in this repository.

## Run on the board

1. Connect the Tang Nano 9K's USB-C port to the PC using a USB data cable.
2. Connect the board's HDMI output directly to a monitor or TV HDMI input and select that input.
3. In Gowin Programmer, scan the board, choose `GW1NR-9C`, select the newly generated `graphics.fs`, and use **SRAM Mode -> SRAM Program** at **2.5 MHz**.
4. Keep USB power connected. SRAM configuration is temporary and must be reloaded after power is removed.

The working command-line equivalent for this board's detected `USB Debugger A` was:

```powershell
& 'C:\Gowin\Gowin_V1.9.11.03_Education_x64\Programmer\bin\programmer_cli.exe' `
  --device GW1NR-9C --operation_index 2 --chain_index 0 --chain_size 1 `
  --cable-index 4 --frequency 2.5MHz --fsFile '.\gowin\impl\pnr\graphics.fs'
```

This operation programs SRAM. Persistent flash was not programmed during this bring-up. The existing bitstream security setting prevents SRAM readback verification; successful programming and a visible monitor image are the recorded hardware evidence. See the [Sipeed programmer troubleshooting notes](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-Doc/questions.html).

## Repository layout

| Path | Contents |
| --- | --- |
| `rtl/` | Custom renderer/game state, integrated SVO pipeline, and Gowin clock IP wrappers |
| `constraints/` | Tang Nano 9K pin assignments and generated-clock timing constraints |
| `gowin/graphics.gprj` | Main project with relative source paths |
| `scripts/build.tcl` | Gowin command-line build entry point |
| `reference/sipeed_hdmi/` | Preserved reference source and original project, without build outputs |
| `reports/implementation/` | Published Gowin reports with local checkout paths replaced |
| `reports/hardware/` | Successful SRAM programming and status logs |
| `docs/validation.md` | Evidence, integration fixes, and verification limits |

Local backup folders, unrelated bitstreams, IDE session state, and generated build directories are excluded from source control. See [third-party notices](THIRD_PARTY_NOTICES.md) for source and licensing provenance.
