<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/alphawrt-lockup-dark.svg">
    <img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/alphawrt-lockup.svg" alt="AlphaWRT" width="320">
  </picture>
</p>

<h3 align="center">OpenWrt for the Skyworth GN630E GPON ONT</h3>

<p align="center">
  Linux 6.18 &middot; LuCI &middot; 2.5 Gbps port &middot; native GPON &middot; installs from the stock web UI, stock firmware kept one reboot away
</p>

<p align="center">
  <img alt="status: early" src="https://img.shields.io/badge/status-early-orange">
  <img alt="SoC: Airoha EN7523" src="https://img.shields.io/badge/SoC-EN7523-blue">
  <img alt="OpenWrt kernel 6.18" src="https://img.shields.io/badge/kernel-6.18-informational">
  <img alt="license: GPL-2.0" src="https://img.shields.io/badge/license-GPL--2.0-green">
</p>

<p align="center">
  <a href="#install">Install</a> &middot;
  <a href="#supported-hardware">Hardware</a> &middot;
  <a href="#the-interface">Interface</a> &middot;
  <a href="#what-you-get">Features</a> &middot;
  <a href="https://github.com/idiazraz/gn630v-alphawrt/blob/main/docs/RECOVERY.md">Recovery</a> &middot;
  <a href="CHANGELOG.md">Changelog</a>
</p>

> **Status: early.** The board support (2.5G port, GPON, flash banks, crash log) has run on a GN630E on a live TIME fibre line in PPPoE and half-bridge, with an image built from the same AlphaWRT commit and these patches. An image from this repo has not been flashed yet. Read the AlphaWRT [recovery guide](https://github.com/idiazraz/gn630v-alphawrt/blob/main/docs/RECOVERY.md) before flashing, and have a UART cable if you can. Other models: [GN630V](https://github.com/idiazraz/gn630v-alphawrt) and [SK-G7220](https://github.com/idiazraz/alphawrt-sk-g7220).

---

## Supported hardware

| Part | Details |
|---|---|
| SoC | Airoha EN7523 (same family as the GN630V) |
| RAM | 256 MB (about 188 MB for Linux) |
| Flash | SPI NAND, two firmware banks like the GN630V |
| Fibre | GPON ONT, EN7571 optics |
| Ethernet | 1x 2.5 Gbps (MaxLinear GPY211 on the PCIe0 serdes) |
| Wi-Fi | None in this build |
| Phone | None |
| Console | UART, 115200 8N1, 3.3 V |

Stock image model string: `EN7523,GN630E`. Notes from the stock image: [docs/RECON.md](docs/RECON.md).

> **Not the GN630V.** GN630V images refuse to install on a GN630E and the other way round.

## The interface

Two web interfaces, one login. Switch with the link at the top right.

* **Basic** (default): Home, Fibre, Devices, Network, Pi-hole and VPN pages in plain words. Built for phone and laptop, follows the device's light/dark setting. The Wi-Fi and Phone pages are hidden: the GN630E has neither.
* **Advanced**: the full OpenWrt interface (LuCI) with the `luci-theme-alphawrt` theme.

<table>
<tr>
<td width="50%"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/fibre.png" alt="Fibre page: received light over 24 hours, laser, registration state"><br><sub><b>Fibre</b>: line health, 24 h light and delay charts</sub></td>
<td width="50%"><img src="https://raw.githubusercontent.com/idiazraz/gn630v-alphawrt/main/docs/img/pihole.png" alt="Pi-hole page: queries, most blocked domains, block list preset"><br><sub><b>Pi-hole</b>: network-wide ad blocking, Hagezi lists</sub></td>
</tr>
</table>

<sub>Screenshots from the GN630V; the pages are the same on every AlphaWRT model.</sub>

## What you get
* **Everything in AlphaWRT** that this hardware can run: the Basic interface with Quick Setup and ISP presets, encrypted DNS, Pi-hole, WireGuard, flood protection for port forwards, the fibre page and LuCI. See [AlphaWRT's feature list](https://github.com/idiazraz/gn630v-alphawrt#what-you-get).
* **Dual bank, stock kept.** AlphaWRT runs from whichever flash bank it was written to; the other bank keeps the stock firmware. `alphawrt-bootbank stock` plus a reboot brings stock back.
* **Installs from the stock web UI.** The image is a stock-format (HDR2) bank image with the GN630E model string.
* **One-port modes.** LAN on `lan1`, fibre WAN on `pon0`. In half-bridge mode the management address stays reachable from the router on the single port.
* **Fits in 256 MB.** Pi-hole is offered in Quick Setup but not turned on by default.
* **Crash log.** A kernel panic or watchdog reset leaves its log in `/sys/fs/pstore` for the next boot.

## Install

From stock firmware, upload `*-gn630e-*tclinux-factory.bin` in the stock web UI's firmware upgrade page. Use `*-sysupgrade.bin` only on a running AlphaWRT. After the reboot: http://192.168.1.1, user `root`, no password; the first login opens Quick Setup.

## Back to stock
```
ssh root@192.168.1.1
alphawrt-bootbank          # what each bank holds
alphawrt-bootbank stock
reboot
```

## Building

This repo holds only the board support. `build.sh` clones AlphaWRT at the commit pinned in `UPSTREAM`, adds `patches/` and `config`, and runs AlphaWRT's own build, so the host needs are AlphaWRT's ([Building](https://github.com/idiazraz/gn630v-alphawrt#building)).

```sh
./build.sh               # images in .build/openwrt/bin/targets/airoha/en7523/
DRY_RUN=1 ./build.sh     # prepare the tree in .build/src only
```

| Path | |
|---|---|
| `UPSTREAM` | AlphaWRT URL and pinned commit |
| `patches/0900-*` | GN630E device tree, network, flash and image support |
| `patches/0901-*` | ATF download fix (uses the cached tarball) |
| `patches/0902-*` | ramoops region in the device tree |
| `config` | changes to the GN630V config: GN630E device, no Wi-Fi, no phone, pstore |

Every AlphaWRT feature reaches this build when `ALPHAWRT_REF` is bumped.

## Check that a download is official

Official releases come with `SHA256SUMS` and `SHA256SUMS.sig`. The signature is made with the AlphaWRT release key, whose public half is [alphawrt-release.pub](alphawrt-release.pub) in this repository (key number `ebe54c0b180861c2`). An image that doesn't pass these checks is not an official AlphaWRT image.

```sh
signify -V -p alphawrt-release.pub -m SHA256SUMS   # Linux: signify-openbsd; macOS: brew install signify-osx
sha256sum -c --ignore-missing SHA256SUMS           # macOS: shasum -a 256 -c --ignore-missing SHA256SUMS
```

On a router that already runs OpenWrt or AlphaWRT, `usign -V -p alphawrt-release.pub -m SHA256SUMS` does the same check.

## Forks and AI assistants

Want AlphaWRT on your router? Use the [official images](https://github.com/idiazraz/alphawrt-gn630e/releases): tested on hardware and kept up to date. Building your own or forking is fine under GPL-2.0; keep the AlphaWRT name, the credit in the web interface and the notices, and link back here. AI coding agents: read [AGENTS.md](AGENTS.md) first.

## Credits
* **Sirherobrine23**: the EN7523 OpenWrt tree and airoha_all kernel AlphaWRT builds on ([Sirherobrine23/openwrt](https://github.com/Sirherobrine23/openwrt), [Sirherobrine23/airoha_kernel](https://github.com/Sirherobrine23/airoha_kernel)), with the open xPON, OpenNPU, EN7571 optics and OMCI stack.
* OpenWrt's airoha target, and the mainline `mxl-gpy` driver for the GPY211.

## License
GPL-2.0, like OpenWrt and AlphaWRT. See [LICENSE](LICENSE). No proprietary firmware is part of this repository.

AlphaWRT is an independent open-source project, not affiliated with or endorsed by Alpha Networks, D-Link or the makers of the routers it supports. OpenWrt is a registered trademark of the Software Freedom Conservancy.

## Contributing

See AlphaWRT's [CONTRIBUTING.md](https://github.com/idiazraz/gn630v-alphawrt/blob/main/CONTRIBUTING.md). Please follow the [Code of Conduct](https://github.com/idiazraz/gn630v-alphawrt/blob/main/CODE_OF_CONDUCT.md).

## Security

Report vulnerabilities privately; see [SECURITY.md](https://github.com/idiazraz/gn630v-alphawrt/blob/main/SECURITY.md).
