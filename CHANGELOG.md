# Changelog

Every AlphaWRT release for the Skyworth GN630E, newest first, in plain words. The web UI, Pi-hole, VPN and other shared packages come from [AlphaWRT](https://github.com/idiazraz/gn630v-alphawrt/blob/main/CHANGELOG.md); shared changes this build carries are listed here too.

How this file is kept:
- Every change a user or tester would notice gets a line under **Unreleased**, in the same commit as the change.
- The groups are **Added**, **Changed**, **Fixed** and **Known issues**, in user terms. A line ends with the GitHub issue it closes, if any.
- At a release, **Unreleased** becomes `## <version> (<date>)`, and the release notes' "What's new" is copied from it.

## Unreleased

### Added
- **Signed releases.** Each release now has a `SHA256SUMS.sig` signed with the AlphaWRT release key, so you can check that a download is an official image (see "Check that a download is official" in the README).
- **Half-bridge: pick your router.** Quick Setup lists the devices that asked for an address on the router port; pick yours and only it gets the public address, even with a laptop plugged in too. A laptop on that port then gets a 192.168.100.x address with no internet, so the box stays reachable at 192.168.100.1 without the router (handy on one-port boxes like the GN630E). Until you pick one, the first device to ask gets it, now for 2 minutes at a time (was 10), so a laptop that was plugged in first frees it quickly.
- **TR-069, read-only, on by default: your ISP's app can show the fibre again.** The box reports the fibre signal, optics temperature and connected devices to the ISP's management server and refuses anything the ISP tries to change (settings, firmware updates, reboots, factory resets). The TR-069 VLAN and server come from the Quick Setup preset (Unifi: VLAN 209), the stock firmware's settings, the ISP's OLT or DHCP; Advanced > Services > TR-069 shows where each came from, lets you set them, and turns it off. Contributed by marfillaster (#19). Tested on a build host and, with stock settings, on one GN630V; not yet on this model. See docs/TR-069.md in the main AlphaWRT repo.
- **ISP management card on the Fibre page.** Shows whether TR-069 is talking to your ISP, its VLAN and server address and where each came from, and the last 20 changes the ISP tried to make, all refused (only what it tried to change is kept, never the values). Turn it off, or set the VLAN, server address and logins, from the same card.
- **GN630E support**: the 2.5 Gbps port, GPON, both flash banks, install from the stock web UI and going back to stock.
- **Crash log**: a kernel panic or watchdog reset leaves its log for the next boot.
- From AlphaWRT: Quick Setup is offered on every login until it is done; Wi-Fi is hidden on boards without a radio; Pi-hole is offered, not on by default, on boxes under 300 MB.

### Fixed
- **Bad-checksum (CRC) errors on Huawei OLTs, and the provider's management messages going unanswered.** Some Huawei OLTs (seen on TIME) encrypt their management channel (OMCI) after the first key exchange, and the box never decrypted it. Each message then counted as a damaged frame, got no answer, and the OLT resent it every second, so the Fibre page showed a steady stream of CRC errors on a clean line. The box now decrypts it when the OLT asks for it.
- From AlphaWRT: half-bridge mode on one-port boxes: saving no longer fails with "Invalid argument", the management address stays reachable from the router, and the router keeps its route after an address change.

### Known issues
- No Wi-Fi and no phone port support.
- An image built from this repo has not been flashed yet (see the status note in the README).

### Changed
- **On TIME, the box now tells the fibre network it is TIME's Huawei HG8145X6, not this router's own model.** Choosing TIME in Quick Setup fills in the Huawei model details (equipment ID, hardware and software versions) that a TIME-supplied unit sends. You can still pick another model on the Fibre identity step. TR-069 also stops sending this router's own make and model while it stands in for another brand's box; it stays off there until that model's TR-069 identity is known.
