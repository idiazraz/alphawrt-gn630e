# Changelog

Every AlphaWRT release for the Skyworth GN630E, newest first, in plain words. The web UI, Pi-hole, VPN and other shared packages come from [AlphaWRT](https://github.com/idiazraz/gn630v-alphawrt/blob/main/CHANGELOG.md); shared changes this build carries are listed here too.

How this file is kept:
- Every change a user or tester would notice gets a line under **Unreleased**, in the same commit as the change.
- The groups are **Added**, **Changed**, **Fixed** and **Known issues**, in user terms. A line ends with the GitHub issue it closes, if any.
- At a release, **Unreleased** becomes `## <version> (<date>)`, and the release notes' "What's new" is copied from it.

## Unreleased

### Added
- **GN630E support**: the 2.5 Gbps port, GPON, both flash banks, install from the stock web UI and going back to stock.
- **Crash log**: a kernel panic or watchdog reset leaves its log for the next boot.
- From AlphaWRT: Quick Setup is offered on every login until it is done; Wi-Fi is hidden on boards without a radio; Pi-hole is offered, not on by default, on boxes under 300 MB.

### Fixed
- **Bad-checksum (CRC) errors on Huawei OLTs, and the provider's management messages going unanswered.** Some Huawei OLTs (seen on TIME) encrypt their management channel (OMCI) after the first key exchange, and the box never decrypted it. Each message then counted as a damaged frame, got no answer, and the OLT resent it every second, so the Fibre page showed a steady stream of CRC errors on a clean line. The box now decrypts it when the OLT asks for it.
- From AlphaWRT: half-bridge mode on one-port boxes: saving no longer fails with "Invalid argument", the management address stays reachable from the router, and the router keeps its route after an address change.

### Known issues
- No Wi-Fi and no phone port support.
- An image built from this repo has not been flashed yet (see the status note in the README).
