# ImmortalWrt for Gemtek XG2010G

这是基于 ImmortalWrt 的 Gemtek XG2010G 固件项目，目标设备为 Airoha AN7581 XG(S)-PON/XE-PON 网关。

当前仓库只维护 XG2010G 的 `gemtek_xg2010g-ubi` 固件。XR1710G、Nokia XG-040G 和其他设备配置不属于当前构建目标。

## 固件状态

- 设备：Gemtek XG2010G
- SoC：Airoha AN7581 / EN7581
- 内存：支持 1 GiB，兼容自动识别的 2 GiB 硬件改装
- 闪存：512 MiB SPI-NAND
- 光纤：EN7572 xPON 前端，保留 PON、ONU 和语音功能
- 无 Wi-Fi 配置
- 内核：Linux 6.18.68
- 镜像：`gemtek_xg2010g-ubi`
- 默认管理地址：`http://192.168.1.1`
- 默认用户：`root`
- 默认以太网 WAN：面板边缘的第一万兆口（`lan1`，设备标注 WAN/LAN）
- 默认 LAN：其余三个以太网口（`lan2`、`lan3`、`lan4`）

XG2010G 使用 OpenWrt U-Boot UBI 布局。刷写前请确认设备已经使用对应的 XG2010G UBI 启动布局，并备份 NAND 中的启动和校准分区。不要使用 XR1710G 或其他设备的镜像。

## 已内置插件

网络管理：

- `luci-app-device-gateway`，按设备指定 IPv4 网关和 DNS
- `luci-app-arpbind`
- `luci-app-pbr`、`pbr`
- `luci-app-upnp`
- `luci-app-watchcat`、`watchcat`
- `luci-app-wol`、`etherwake`
- `luci-app-nginx`、`luci-i18n-nginx-zh-cn`
- `luci-app-netspeedtest`、`speedtest-cli`
- `luci-app-gecoosac`、`gecoosac`

代理和网络服务：

- NetBird、`kmod-wireguard`、`kmod-tun`
- ZeroTier、Tailscale Community
- HomeProxy、sing-box
- frp
- ddns-go
- ZeroTier

系统和设备功能：

- PON、ONU、Airoha EN7572、xPON、ToD 和语音驱动
- Asterisk 语音组件
- CIFS 挂载
- ttyd、cpufreq、poweroff、vlmcsd
- LuCI shadcn 主题

XG2010G 固件不包含 Wi-Fi、MediaTek 无线驱动、`bridger` 或 BPF 调度工具链。

## device-gateway 的用途

“指定网关”位于 LuCI 的“网络”菜单中。它可以按客户端 MAC 地址配置固定 IPv4、独立 DHCP 默认网关和独立 DNS，适合让某些设备单独通过旁路由。它依赖主路由上的 dnsmasq DHCPv4，不负责旁路由转发、代理或 IPv6 默认路由。

## 本地构建

```sh
./scripts/feeds update -a
./scripts/feeds install -a
bash scripts/fix-stale-golang-host.sh
cp 2010.config .config
make defconfig
GEMTEK_PON=enabled bash scripts/set-pon-mode.sh .config
make -j$(nproc) V=s
```

单独编译 device-gateway：

```sh
make package/ci-plugins/luci-app-device-gateway/compile V=s
```

构建时默认包含 PON、ONU、ToD 和语音组件。无须这些功能时，可以关闭它们：

```sh
bash scripts/import-ci-plugins.sh
make defconfig
GEMTEK_PON=disabled bash scripts/set-pon-mode.sh .config
```

## 产物校验

```sh
bash scripts/check-firmware-artifacts.sh \
  --config 2010.config \
  --directory bin/targets/airoha/an7581

bash scripts/check-gemtek-profile-isolation.sh \
  --config .config \
  --kernel-config <kernel-config> \
  --manifest <manifest>

sha256sum bin/targets/airoha/an7581/*.itb
```

固件包清单会列出所有内置包，至少应包含 `netbird`、`luci-app-netbird`、`kmod-wireguard`、`kmod-tun` 和 `luci-app-device-gateway`。

## 许可

本项目基于 ImmortalWrt，遵循 [GPL-2.0-only](https://spdx.org/licenses/GPL-2.0-only.html)。
