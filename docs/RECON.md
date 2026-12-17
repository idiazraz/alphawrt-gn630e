# Skyworth GN630E: notes from the stock image

Source: stock image `GN630E_HGU_4EW_NAND_V1.0.0.5_0721-153526_tclinux.bin`
(sha256 `a547db713c86e7a68c897ccf660a34cccb941692b3f54c61f35134683771f7b6`).

## Confirmed from the image

| | GN630E (V1.0.0.5) | GN630V stock (V1.1.0.11) |
|---|---|---|
| HDR2 model @0x5c | `EN7523,GN630E` | `EN7523,GN630` |
| SDK build @0x10 | `7.3.267.700_v013` | `7.3.267.700_v087` |
| Kernel | 4.4.115, built 2026-07-21 | 4.4.115, built 2026-02-26 |
| FIT layout | fdt@1 + kernel@1 (lzma) + filesystem@1, sha1 | same |
| Vendor DTB | sha1 `e853dfd8…` | **identical** |
| Flash | SPI-NAND, BMT | same |
| Partitions (cmdline) | 32m tclinux, 32m tclinux_slave, 8m config, 32m ubifs | same + 5m teapot |
| 2.5G LAN | GPY211 on HSGMII, `2_5G_LAN_HSGMII_PCIE0`, `2_5G_REPLACE_LAN1` | none |
| Wi-Fi | MT7916 driver + firmware shipped, but `TCSUPPORT_NO_WIFI=y`, no 3T3R EEPROM file | MT7916 3T3R |
| Voice | no SLIC/FXS modules (`TCSUPPORT_VOIP` off) | 2x FXS |
| Model check on web upgrade | `TCSUPPORT_MODEL_CHECK` off | off |
| ISP profile | `HGU_TRUE`, `HGU_TRUE_TR069`, `CT_1PORT`, `PON_IP_HOST` | different |

Vendor DTB being identical says little: the EcoNet 4.4 SDK drives ports, PHYs and
serdes from closed modules + `profile.cfg`, not from the DTB.

### 2.5G PHY details (from `usr/script/gpy211_fix25G.sh`, non-Iskratel path)
- MaxLinear GPY211, MDIO address 1 (`tce emiiw 1 ...`), clause-45 MMD 0x1E.
- Reset: GPIO 27, low 5 ms, high, wait 20 ms.
- Before PHY access: `sys memwl 1fa20218 2001` ("7529 MDIO enable").
- Fixup writes MMD 0x1E reg 0x0008 = 0xA4FA; LED: MMD0 reg 0x1B = 0x0F00, MMD 0x1E reg 0x01 = 0xF3F0.
- Link to the SoC: HSGMII on the serdes lane shared with PCIe0 (`hsgmii_lan.ko`).

## What this means for the port

1. Same SoC, NAND, bank scheme and HDR2/FIT format: the GN630V image path,
   bank-aware sysupgrade and stock web upgrade should carry over (model string
   to change to `EN7523,GN630E`; stock does not enforce it).
2. Hard part: **PCIe0 serdes is used as HSGMII**. The GN630V DTS uses both PCIe
   controllers for the MT7916 (main + hif2). On the GN630E, PCIe0 must stay off.
   Checked in the OpenWrt airoha tree (
   90d1095d8b, kernel 6.18):
   - `CONFIG_PCS_AIROHA_EN7523=y`; `en7523.dtsi` has `pcie_pcs` (`airoha,en7523-pcs-pcie`,
     two lanes) and `gdm3_pcie0` (`pcs-handle = <&pcie_pcs 0>`), disabled by default.
   - Only lane 1 is used by a board so far (MikroTik E60iUGS, `gdm3_pcie1`, SGMII).
     Lane 0 at `2500base-x` is untested: first bring-up risk.
   - 2500base-x on a PCS lane works on EN7523 (MikroTik SFP on `gdm2`; Genexis E650
     RTL8221B on `usb_pcs`).
   - GPY211: `kmod-phy-maxlinear` (`mxl-gpy.ko`). It switches the host side
     between SGMII (<=1G) and 2500base-x (2.5G), so the PCS must follow both.
   - Stock's vendor write MMD 0x1E reg 0x0008 = 0xA4FA may be needed too (unknown meaning).
3. Wi-Fi: unknown. Either the unit has no radio, or the MT7916 runs on PCIe1
   only (single-lane). Board photo / UART boot log will settle it.
4. No teapot partition: drop it from the partition table; check calibration
   (EN7571 BOB, MT7916) offsets in `reservearea` against a real dump.
5. The GN630E has a **single Ethernet port, the 2.5G GPY211** (confirmed on
   the unit). No 1G switch ports, so 2.5G is mandatory in the first build.
   See `PLAN.md`.

