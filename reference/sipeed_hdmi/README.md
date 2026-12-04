# Preserved HDMI reference

This is the original source snapshot supplied with the local Sipeed Tang Nano 9K HDMI example. The original `svo_tcard.v` produces the reference test pattern. These files are preserved for attribution and comparison.

Upstream project: https://github.com/sipeed/TangNano-9K-example/tree/main/hdmi

The exact upstream commit was not recorded with the local files. Source file hashes are in [`../../reports/source_sha256.csv`](../../reports/source_sha256.csv).

Open `hdmi.gprj` to inspect the original project. The application to build and run is [`../../gowin/graphics.gprj`](../../gowin/graphics.gprj). The reference retains its original constraints and source behavior; it has not received the application's integration fixes.

Generated implementation directories, user-session files, and the unrelated prebuilt `picotiny.fs` were omitted. Original source notices are retained. See [`../../THIRD_PARTY_NOTICES.md`](../../THIRD_PARTY_NOTICES.md).
