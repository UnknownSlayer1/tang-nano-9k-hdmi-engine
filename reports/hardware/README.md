# Hardware bring-up evidence

On December 3, 2026 the saved application bitstream was reloaded into a Tang Nano 9K using Gowin Programmer's **SRAM Program** operation (index 2), `USB Debugger A`, and 2.5 MHz JTAG.

- `sram_program_2026-12-03.log`: programming completed at 100% and the process returned exit code 0.
- `status_2026-12-03.log`: a subsequent read returned status `0x0003F020`.
- Detected device ID: `0x1100481B` (`GW1NR-9C`).
- Programmer-reported user code: `0x0000EAC5`.
- The project owner then confirmed visible graphics on the connected HDMI monitor in the project conversation. This is a user-reported visual check; a photo, video, or instrument capture is not included.

SHA-256 of the actual bitstream loaded for that display check:

```text
20927e6483f07d921eb5d1322f03adbb52a7d6c2baffb5f690d9af6cdcac2686
```

The bitstream was produced from the same application source during the November 30 bring-up. The source was rebuilt from the repository folder on December 3 to check project portability. Generated bitstream bytes can differ because of build metadata; the hardware hash above identifies the saved file that was actually programmed.

Persistent flash was not programmed. The SRAM load clears after loss of power. Readback verification is not claimed: the initial SRAM Program and Verify attempt failed, and the build uses an enabled security bit that prevents SRAM readback verification. The retained log records the subsequent successful SRAM Program operation.
