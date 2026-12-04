# Validation and integration notes

## What was executed

- Gowin EDA Education V1.9.11.03 synthesis and placement/routing for `GW1NR-LV9QN88PC6/I5`.
- Static timing analysis with an explicit 27 MHz oscillator clock, a 126 MHz generated PLL clock, and a divide-by-five 25.2 MHz pixel clock.
- SRAM programming through the board's USB Debugger A; the successful reload on December 3, 2026 returned exit code 0.
- FPGA status-register read after programming: `0x0003F020`; user code reported by the programmer: `0x0000EAC5`.
- The project owner confirmed visible graphics on a physical HDMI display on December 3, 2026.

Raw implementation and programming evidence is under [`../reports`](../reports). Reported resource counts describe the entire integrated design, including reference HDMI logic, rather than only the custom renderer.

## Integration fixes

1. **Undriven terminal input:** `EX2565` warnings pointed to the unused terminal's character input, not the custom pixel data bus. Character valid and data are now explicitly tied to zero.
2. **Clock constraints:** explicit PLL and CLKDIV generated clocks remove the missing-generated-clock `TA1132` warning and enable timing analysis of the pixel and serializer domains.
3. **Reset sequencing:** the renderer and video encoder share the pixel-domain reset. A local two-stage synchronous reset-release path supplies the serializer domain, fixing a recovery violation found after clocks were constrained.
4. **Signal widths:** clock/reset nets and terminal ready are explicitly declared; reset shift-register slices are explicit; the overlay's one-bit frame marker selects bit zero rather than truncating a two-bit marker.

The working design retains the reference SVO video timing generator, stream buffers, optional terminal path, TMDS encoding, Gowin serializer primitives, and pin assignments.

## Scope of the evidence

| Check | Evidence and limit |
| --- | --- |
| Build | Synthesis and place-and-route completed successfully. |
| Timing | Zero setup/hold violated endpoints in Gowin. Recorded setup, hold, recovery and removal path slacks are positive. External HDMI electrical margins were not measured. |
| Display | A physical monitor showed the graphics after SRAM programming. No captured photo/video is included. |
| Refresh | 25.2 MHz / (800 x 525) = 60 Hz nominal. The actual oscillator/display refresh was not measured with an instrument. |
| Motion and collision | The RTL implements horizontal movement, overlap detection, bouncing, and a collision counter. No automated regression or exhaustive collision-accuracy result is claimed. |
| Reset/backpressure | Inspected and built; reset recovery/removal paths were checked by STA. No local RTL simulation was executed. |
| Programming | SRAM Program succeeded. SRAM Program and Verify was attempted during initial bring-up and failed; the enabled bitstream security setting prevents readback verification. Persistent flash was left unchanged. |

The current build retains 26 synthesis warnings from the reference SVO code: 21 expression-width truncations and five simulation-only invalid-mode comparisons against X/Z. There are no synthesis errors, no undriven-input `EX2565` warnings, and no PnR warnings in the recorded final implementation. This is not a zero-warning or formal-verification claim.

## Source preservation

The imported local project contained two HDMI copies. Their source trees matched except for `svo_tcard.v`: one held the original test card and the other the custom renderer/game. The saved original test-card backup was byte-identical to the reference copy. Both original local folders and their build results were preserved during consolidation.

`reference/sipeed_hdmi` preserves the reference source and original Gowin project. Its original constraints and warnings are retained for comparison; the supported application build is `gowin/graphics.gprj`. No controlled reference-versus-custom performance improvement is claimed.
