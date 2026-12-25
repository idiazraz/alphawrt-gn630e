# Changelog

Every AlphaWRT release for the Skyworth GN630E, newest first, in plain words. The web UI, Pi-hole, VPN and other shared packages come from [AlphaWRT](https://github.com/idiazraz/gn630v-alphawrt/blob/main/CHANGELOG.md); shared changes this build carries are listed here too.

How this file is kept:
- Every change a user or tester would notice gets a line under **Unreleased**, in the same commit as the change.
- The groups are **Added**, **Changed**, **Fixed** and **Known issues**, in user terms. A line ends with the GitHub issue it closes, if any.
- At a release, **Unreleased** becomes `## <version> (<date>)`, and the release notes' "What's new" is copied from it.

## Unreleased

## 0.7.2 (2026-12-26)

### Fixed
- **The web page stopped working after about 16 hours.** It refused the right password, and pages stayed empty until the box restarted. Internet kept running. This was new in 0.7.1.

## 0.7.1 (2026-12-24)

### Added
- **Know when a new version is out.** Home and System show a notice with a link when a newer AlphaWRT has been released for the GN630E. Your browser asks GitHub for it, once a day at most; the box itself doesn't.
- **Home warns when the box has no admin password.**
- **Port forwards and VPN tell you when they can't work.** If your provider gave the box an address nobody outside can reach (CGNAT), or another router is in front of it, the Network and VPN pages say so and what to do about it.
- **Port forwards: pick the device from a list.** The same step can keep its address fixed, so the forward doesn't stop working later. Local names offer the list too.

### Changed
- **Newest OpenWrt underneath** (22 December 2026) with Linux 6.18.68: about a thousand upstream changes since 0.7.0.
- The System page says which file to use for an update (`…tclinux-factory.bin`), and why a file is refused.
- The background monitor of the fibre line needs about half the processor time it did.
- Installing from a RAM boot writes the bank that already has AlphaWRT, or an empty one. It used to be always bank A, which could hold the only stock firmware.
- Quick Setup no longer offers "Router only" on a box with one port and no Wi-Fi: it would have left no way in.

### Fixed
- **A power cut during an update no longer leaves a box that starts over and over.** The box boots its other firmware (stock) instead, and never the new one without your settings. An update is also refused beforehand when the flash has a bad block where the kernel goes.
- **Security, please update if you run 0.7.0:** any device on your home network could take full control of the box through the mesh function, even if you never set up a mesh.
- **Security fixes from OpenWrt** since 0.7.0, for DNS and DHCP (dnsmasq, odhcpd), SSH (dropbear), dynamic DNS and the Linux kernel. The worst one: a forged DNS answer could run commands on a box that uses dynamic DNS.
- **Security:** the server address or login your provider sends for ISP management (TR-069) could run commands on the box. Anything that isn't a plain web address or login is refused now, and so is a server that floods the box with requests.
- **Security:** messages from your provider are always shown as plain text in Advanced. Before, they could run as a script in the admin pages.
- **A damaged or incomplete firmware file is refused** before anything is written. 0.7.0 would have installed it.
- **Settings no longer wiped at every start** when the first block of the settings flash is worn or a power cut hit it. A power cut during the very first start could also leave the box unable to keep any settings.
- **Fibre that registers but gets no answer to the internet login** is restarted by the box again. This stopped working in 0.7.0.
- **Fibre:** when the box restarts a stuck fibre line and that fails, it keeps trying every 10 seconds. Before, the fibre could stay off until you restarted the box. A box also no longer tries the line for a moment with a made-up serial number while it loads your settings.
- **The Fibre page's events are complete again** (registered, signal lost, what the provider's equipment said) and survive a power cut. Most were missing in 0.7.0.
- When the box loses power it tells your provider so, instead of reporting an equipment fault.
- **Saved settings are no longer undone** when the box answered slowly, and the page no longer says "undone" when they were kept. If the box stops answering altogether, it says that it can't tell.
- **A change the box has undone stays undone.** It used to come back with the next thing you saved.
- **Two people changing settings at the same moment:** the second one's page could say "saved" when the box had skipped the change, and the first one's change lost its safety net. Now the page says the box is busy and to try again in a minute or two.
- **Quick Setup's "Finish" works however long you take.** After 5 minutes your login had ended and the button did nothing. A login now lasts an hour, as in Advanced, and if you do have to log in again, first-time setup goes on where you were. It also tells you now when ad blocking couldn't be set up.
- **A restart or update that doesn't start no longer looks as if it worked.** The page showed "Restarting" or "Installing the firmware", reloaded, and nothing had happened. Now it says why, or asks you to log in if your login had ended.
- **A backup that went in only partly says so,** and asks you to restore it again before you restart the box.
- **Pages open in two tabs:** after the box restarts and you log in again in one, the other goes on with that login. It used to throw the new login away.
- **One mistyped address can't take the network down any more.** A wrong DNS server, a wrong fixed address, or one address kept for two devices stopped DNS and new connections for every device. The pages refuse them now.
- **"The box isn't answering"** shows when the box restarts or you left its network. Before, pages blamed your provider or your password. They carry on by themselves when it's back.
- **Updates keep your DNS choice and the Firewall page's flow offloading setting.** Every update set both back to the default.
- **A box that was unplugged for months gets back online.** Its clock was too far behind for encrypted DNS, so it couldn't find a time server to correct it.
- When the internet is down on a line without a login (automatic IP), the advice no longer sends you to check a username and password.
- Speed test: without internet, or behind a provider's sign-in page, it says so right away instead of hanging.
- A page left open during an update loads the new version by itself, instead of getting stuck on an error.
- If the box doesn't answer while it checks a firmware file, the page says so. It used to call the file wrong.
- Lists you opened stay open, and the fibre log no longer jumps back to the top every few seconds.
- Messages about a problem stay on screen twice as long, and a new message replaces the old one instead of covering it.
- **Logging in over SSH shows the right address for the web pages.** It said `http://192.168.1.1/24`, and kept the old address after you changed it.
- VPN: a new device gets the first free address, so adding devices keeps working after many were added and removed.
- **Quick Setup no longer changes settings you didn't touch:** IPv6 off and which VLANs go to your router stay as they are.
- Bridge mode: saving Quick Setup again applies the "only tagged VLANs" filter to a box that was already in bridge mode, and clearing your router's address removes it.
- **Half-bridge: your router gets IPv6 for its own network.** It only got an address for itself before, so devices behind it had no IPv6. On lines with a small prefix (/60 or /64) the router gets it and this box's own LAN and Wi-Fi use IPv4. A /64 can't be passed on to the network behind the router.
- **Half-bridge: your router notices when the internet is down,** so its failover works. After 30 seconds without the internet login its port restarts once, and once more when the line is back.
- **Half-bridge: the box stays reachable at 192.168.100.1 while the internet is down.** On a box with one LAN port, a wrong PPPoE password locked you out before.
- **Half-bridge: the router is told the line's real packet size (MTU)** instead of always 1492.
- **Half-bridge: Home shows whether your router has the public address.** It always showed the router as down.
- Half-bridge: leaving the mode brings the internet back without a restart.
- Pi-hole: a block list picked while the lists were still loading is kept, the page updates by itself after a save, and Advanced > Pi-hole saves without a new password.
- Devices page: renaming a device keeps its other addresses in a fixed-address entry.
- VPN page: "Copy public key" works.
- Fibre provisioning map: a few values at the end of an entry showed the wrong number.
- Home: CPU use is right after 124 days without a restart.
- Fibre in Advanced: the equalisation delay (EqD) shows again, and checksum errors your fibre didn't cause are no longer blamed on it.

### Known issues
- The automatic fibre restart, the power-loss message, the clock fix and a power cut during an update haven't been tried on a real box yet.
- **The fibre changes haven't been tried on a live line yet:** registering at the start, restarting a stuck line, and half-bridge.

## 0.7.0 (2026-12-20)

### Added
- **Signed releases.** Each release now has a `SHA256SUMS.sig` signed with the AlphaWRT release key, so you can check that a download is an official image (see "Check that a download is official" in the README).
- **Half-bridge: pick your router.** Quick Setup lists the devices that asked for an address on the router port; pick yours and only it gets the public address, even with a laptop plugged in too. A laptop on that port then gets a 192.168.100.x address with no internet, so the box stays reachable at 192.168.100.1 without the router (handy on one-port boxes like the GN630E). Until you pick one, the first device to ask gets it, now for 2 minutes at a time (was 10), so a laptop that was plugged in first frees it quickly.
- **TR-069, read-only, on by default: your ISP's app can show the fibre again.** The box reports the fibre signal, optics temperature and connected devices to the ISP's management server and refuses anything the ISP tries to change (settings, firmware updates, reboots, factory resets). The TR-069 VLAN and server come from the Quick Setup preset (Unifi: VLAN 209), the stock firmware's settings, the ISP's OLT or DHCP; Advanced > Services > TR-069 shows where each came from, lets you set them, and turns it off. Contributed by marfillaster (#19). Tested on a build host and, with stock settings, on one GN630V; not yet on this model. See docs/TR-069.md in the main AlphaWRT repo.
- **ISP management card on the Fibre page.** Shows whether TR-069 is talking to your ISP, its VLAN and server address and where each came from, and the last 20 changes the ISP tried to make, all refused (only what it tried to change is kept, never the values). Turn it off, or set the VLAN, server address and logins, from the same card.
- **GN630E support**: the 2.5 Gbps port, GPON, both flash banks, install from the stock web UI and going back to stock.
- **Crash log**: a kernel panic or watchdog reset leaves its log for the next boot.
- From AlphaWRT: Quick Setup is offered on every login until it is done; Wi-Fi is hidden on boards without a radio; Pi-hole is offered, not on by default, on boxes under 300 MB.

### Changed
- **On TIME, the box now tells the fibre network it is TIME's Huawei HG8145X6, not this router's own model.** Choosing TIME in Quick Setup fills in the Huawei model details (equipment ID, hardware and software versions) that a TIME-supplied unit sends. You can still pick another model on the Fibre identity step. TR-069 also stops sending this router's own make and model while it stands in for another brand's box; it stays off there until that model's TR-069 identity is known.
- From AlphaWRT: **A new look for the web interface.** Same colours as before, a shorter menu grouped into Connection, Extras and This box, and the box's model, mode and online state at the top of the menu.
- From AlphaWRT: **Home shows the connection at a glance**, like the stock status page: each service on the fibre (Internet, Voice, ACS, IPTV) with its VLAN and address, then the fibre reading (Rx, Tx, optics temperature, line state). Box details moved to the System page.
- From AlphaWRT: Quick Setup sets the box's time zone from the device you set it up on, in any country, with daylight saving where it applies. Before, only Malaysia got a time zone and every other box stayed on UTC.
- From AlphaWRT: The menu on the left shows its icons again.
- From AlphaWRT: **One image file for everything.** The tclinux-factory.bin you flash from the stock firmware also upgrades AlphaWRT from the System page or sysupgrade, with your settings kept, from 0.7.0 on. A box on 0.5.x upgrades to 0.7.0 with the sysupgrade.bin once.
- From AlphaWRT: The box serves the time (NTP) to devices on the LAN, not to the guest network or the internet side.

### Fixed
- From AlphaWRT: Network page: device names in the hotspot sharing list no longer end in ".lan".
- **Bad-checksum (CRC) errors on Huawei OLTs, and the provider's management messages going unanswered.** Some Huawei OLTs (seen on TIME) encrypt their management channel (OMCI) after the first key exchange, and the box never decrypted it. Each message then counted as a damaged frame, got no answer, and the OLT resent it every second, so the Fibre page showed a steady stream of CRC errors on a clean line. The box now decrypts it when the OLT asks for it.
- From AlphaWRT: half-bridge mode on one-port boxes: saving no longer fails with "Invalid argument", the management address stays reachable from the router, and the router keeps its route after an address change.
- From AlphaWRT: Fibre: normal light (for example -18.8 dBm) no longer shows as "Light too strong" on lines whose OLT sends its light limits in a different format (Unifi). Limits that make no sense are ignored and the receiver's own -28 to -8 dBm are used.
- From AlphaWRT: Bridge mode with VLAN trunk (Unifi): the router's PPPoE couldn't find the provider, or connected but received no data. The bridge accelerator now keeps the VLAN tag, so trunked traffic runs at full speed in hardware.
- From AlphaWRT: Bridge mode with "Pass every provider VLAN, tagged" (Unifi): the router could not reach the box at 192.168.100.1. The box now passes only tagged VLANs between the fibre and the router port, like the provider's own ONT, so the provider's untagged traffic no longer reaches the router either. On a box already set up this way, save Quick Setup again once after updating.
- From AlphaWRT: The Fibre page's event log no longer fills with "light is weak: -40 dBm" when no fibre is plugged in, and stops writing those lines to flash every few minutes.
- From AlphaWRT: The TR-069 page opens and shows the stock passwords about 4 seconds faster: the box no longer reads 2 MB of flash on every request.
- From AlphaWRT: **Saving a page with nothing changed** no longer shows an error.

### Known issues
- No Wi-Fi and no phone port support.
- This image has not been booted on a GN630E yet (see the status note in the README). Read the [recovery guide](https://github.com/idiazraz/gn630v-alphawrt/blob/main/docs/RECOVERY.md) before flashing, and have a UART cable if you can.
