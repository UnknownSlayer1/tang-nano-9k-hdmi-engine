# Gowin implementation evidence

These reports were regenerated from the repository's application source on December 3, 2026 using Gowin EDA Education V1.9.11.03. Local absolute checkout paths were replaced with `[PROJECT_ROOT]`; numerical results, warning messages, and source line references are preserved.

| File | Evidence |
| --- | --- |
| `place_route.txt` | Device, resource utilization, implementation details, and pin assignments |
| `timing.html` | Full timing report, clock summary, setup/hold endpoint counts, and path details |
| `synthesis.log` | Completed synthesis and the 26 remaining reference-code warnings |
| `place_route.log` | Completed placement, routing, timing analysis, and bitstream generation; no PnR warnings |
| `synthesis_resources.xml` | Hierarchical synthesis resource counts; these can differ slightly from final mapped PnR counts |
| `summary.json` | Key values extracted and checked against the reports |

Minimum reported path slacks are **+4.468 ns setup**, **+0.552 ns hold**, **+0.241 ns recovery**, and **+1.463 ns removal**. These minima cover the report's listed paths across the constrained design; they should not be described as a measured HDMI electrical margin.

The whole-design final PnR counts are 746 LUTs, 197 ALUs, 378 flip-flops, and 16 SSRAM units. Gowin reports total logic usage as 1,039 / 8,640 (13%, rounded). These values include reference HDMI logic and the custom application.

The pixel clock is constrained at 25.2 MHz and the serializer clock at 126 MHz. Gowin's estimated Fmax values are implementation estimates, not experimentally measured maximum operating frequencies. Unused PLL output clocks have no timing paths in the report.

See [`../../docs/validation.md`](../../docs/validation.md) for hardware confirmation and verification limits.
