# AlphaWRT for the Skyworth GN630E

OpenWrt for the Skyworth GN630E GPON ONT: an Airoha EN7523 box with one 2.5 Gbps Ethernet port. It is the [AlphaWRT](https://github.com/idiazraz/gn630v-alphawrt) firmware (Linux 6.18, LuCI, the AlphaWRT web UI with Quick Setup, Pi-hole, VPN) with GN630E board support added. It installs from the stock web UI and keeps the stock firmware in the second flash bank.

> **Status: early.** The board support (2.5G port, GPON, flash banks, crash log) has run on a GN630E on a live TIME fibre line in PPPoE and half-bridge, with an image built from the same AlphaWRT commit and these patches. An image from this repo has not been flashed yet. Read the AlphaWRT [recovery guide](https://github.com/idiazraz/gn630v-alphawrt/blob/main/docs/RECOVERY.md) before flashing, and have a UART cable if you can.

## Hardware

| Part | Details |
|---|---|
| SoC | Airoha EN7523 (same family as the GN630V) |
| RAM | 256 MB (about 188 MB for Linux) |
| Flash | SPI NAND, two firmware banks like the GN630V |
| Ethernet | 1x 2.5 Gbps (MaxLinear GPY211 on the PCIe0 serdes) |
| Fibre | GPON, EN7571 optics |
| Wi-Fi | none in this build |
| Phone port | none |

Stock image model string: `EN7523,GN630E`. Notes from the stock image: [docs/RECON.md](docs/RECON.md).

**Not the GN630V.** GN630V images refuse to install on a GN630E and the other way round.

## What's different from the GN630V build

- One port: LAN on `lan1`, fibre WAN on `pon0`. Half-bridge mode keeps the management address reachable on the single port.
- No Wi-Fi and no phone pages. Pi-hole is offered in Quick Setup but not turned on by default (256 MB RAM).
- ramoops: a kernel panic or watchdog reset leaves its log in `/sys/fs/pstore` for the next boot.

## Install

From stock firmware, upload `*-gn630e-*tclinux-factory.bin` in the stock web UI's firmware upgrade page. Use `*-sysupgrade.bin` only on a running AlphaWRT. After the reboot: http://192.168.1.1, user `root`, no password; the first login opens Quick Setup.

Back to stock:
```
ssh root@192.168.1.1
alphawrt-bootbank stock
reboot
```

## Building

This repo holds only the board support. `build.sh` clones AlphaWRT at the commit pinned in `UPSTREAM`, adds `patches/` and `config`, and runs AlphaWRT's own build, so the host needs are AlphaWRT's ([Building](https://github.com/idiazraz/gn630v-alphawrt#building)).

```sh
./build.sh               # images in .build/openwrt/bin/targets/airoha/en7523/
DRY_RUN=1 ./build.sh     # prepare the tree in .build/src only
```

| Path | What |
|---|---|
| `UPSTREAM` | AlphaWRT URL and pinned commit |
| `patches/0900-*` | GN630E device tree, network, flash and image support |
| `patches/0901-*` | ATF download fix (uses the cached tarball) |
| `patches/0902-*` | ramoops region in the device tree |
| `config` | changes to the GN630V config: GN630E device, no Wi-Fi, no phone, pstore |

Every AlphaWRT feature reaches this build when `ALPHAWRT_REF` is bumped.

## License

GPL-2.0, like OpenWrt and AlphaWRT. See [LICENSE](LICENSE).
