# ImmortalWrt for Gemtek XG2010G

ImmortalWrt firmware for the Gemtek XG2010G Airoha AN7581 XG(S)-PON/XE-PON gateway.

This repository currently maintains only the XG2010G `gemtek_xg2010g-ubi` image.

## Device profile

- Airoha AN7581 / EN7581
- 1 GiB memory, with support for compatible 2 GiB hardware modifications
- 512 MiB SPI-NAND
- EN7572 xPON front end
- PON, ONU, ToD, voice and Asterisk support
- No Wi-Fi configuration
- Linux 6.18.66
- Default LuCI address `http://192.168.1.1`

The image uses the XG2010G OpenWrt U-Boot UBI layout. Verify the boot layout and back up NAND boot and calibration partitions before flashing. Never flash an image from another Gemtek device.

## Included packages

- Device gateway rules, ARP binding, policy routing, UPnP, WatchCat and Wake-on-LAN
- NetBird with WireGuard and TUN support
- HomeProxy and sing-box
- frp, ddns-go and ZeroTier
- PON, ONU, Airoha EN7572, xPON, ToD and voice components
- CIFS mount, ttyd, cpufreq, poweroff and vlmcsd
- LuCI shadcn theme

The image excludes Wi-Fi, MediaTek wireless drivers, `bridger` and the BPF scheduling toolchain.

`luci-app-device-gateway` adds a LuCI page for assigning a fixed IPv4 address, DHCP default gateway and DNS per client MAC address. It is useful for sending selected clients through a side-router. It relies on dnsmasq DHCPv4 and does not provide the side-router forwarding or IPv6 routing itself.

## Build

```sh
./scripts/feeds update -a
./scripts/feeds install -a
bash scripts/fix-stale-golang-host.sh
cp 2010.config .config
make defconfig
make -j$(nproc) V=s
```

Validate the image and profile isolation with the scripts under `scripts/`, then calculate the SHA256 checksum of the `.itb` file.

## License

[GPL-2.0-only](https://spdx.org/licenses/GPL-2.0-only.html)
