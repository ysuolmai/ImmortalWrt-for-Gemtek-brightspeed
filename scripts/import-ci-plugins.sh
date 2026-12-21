#!/usr/bin/env bash
set -euo pipefail

# Import the additional LuCI packages used by OpenWRT-CI. Run after feeds update
# and before feeds install/defconfig. Existing AN7581 target and device profiles
# are intentionally untouched.
mkdir -p package/ci-plugins

clone_package() {
	local name="$1" repo="$2" branch="$3" subdir="${4:-}"
	local dest="package/ci-plugins/$name"
	if [[ -e "$dest/Makefile" ]]; then return; fi
	local tmp="$(mktemp -d)"
	git clone --depth=1 --single-branch --branch "$branch" "$repo" "$tmp/src"
	if [[ -n "$subdir" ]]; then
		[[ -f "$tmp/src/$subdir/Makefile" ]] || { echo "missing $name in $repo/$subdir" >&2; exit 1; }
		cp -a "$tmp/src/$subdir" "$dest"
	else
		[[ -f "$tmp/src/Makefile" ]] || { echo "missing Makefile for $name in $repo" >&2; exit 1; }
		mv "$tmp/src" "$dest"
	fi
	rm -rf "$tmp"
}

clone_package luci-app-poweroff https://github.com/esirplayground/luci-app-poweroff.git main
clone_package luci-app-netbird https://github.com/looong-cat/luci-app-netbird.git main luci-app-netbird
clone_package luci-app-natmapt https://github.com/muink/luci-app-natmapt.git master
clone_package luci-app-gecoosac https://github.com/ysuolmai/openwrt-gecoosac.git main luci-app-gecoosac

# Package sources present in ImmortalWrt luci or the custom feed.
clone_package luci-app-autoreboot https://github.com/immortalwrt/luci.git master applications/luci-app-autoreboot
clone_package luci-app-cifs-mount https://github.com/immortalwrt/luci.git master applications/luci-app-cifs-mount
clone_package luci-app-vlmcsd https://github.com/immortalwrt/luci.git master applications/luci-app-vlmcsd
clone_package luci-app-router-tool https://github.com/ysuolmai/openwrt-packages.git main luci-app-router-tool

for package in luci-app-autoreboot luci-app-cifs-mount luci-app-ddns-go luci-app-frp \
	luci-app-gecoosac luci-app-homeproxy luci-app-natmapt luci-app-netbird \
	luci-app-poweroff luci-app-router-tool luci-app-vlmcsd luci-theme-shadcn; do
	[[ -f "package/ci-plugins/$package/Makefile" ]] || [[ -f "package/$package/Makefile" ]] || \
		echo "Package $package is provided by an installed feed"
done

cat >> .config <<'CONFIG_EOF'
CONFIG_PACKAGE_luci-app-autoreboot=y
CONFIG_PACKAGE_luci-app-cifs-mount=y
CONFIG_PACKAGE_luci-app-ddns-go=y
CONFIG_PACKAGE_luci-app-firewall=y
CONFIG_PACKAGE_luci-app-frp=y
CONFIG_PACKAGE_fullconenat-sonic=y
CONFIG_PACKAGE_luci-app-gecoosac=y
CONFIG_PACKAGE_luci-app-homeproxy=y
CONFIG_PACKAGE_luci-app-natmapt=y
CONFIG_PACKAGE_luci-app-netbird=y
CONFIG_PACKAGE_luci-app-package-manager=y
CONFIG_PACKAGE_luci-app-poweroff=y
CONFIG_PACKAGE_luci-app-router-tool=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_luci-app-vlmcsd=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_PACKAGE_luci-theme-shadcn=y
CONFIG_PACKAGE_netbird=y
CONFIG_PACKAGE_kmod-tun=y
CONFIG_PACKAGE_kmod-fs-cifs=y
CONFIG_PACKAGE_cifsmount=y
CONFIG_EASYTIER_ENABLE=y
CONFIG_EASYTIER_LUCI_APP=y
CONFIG_EASYTIER_LUCI_APP_zh_Hans=y
CONFIG_EASYTIER_ZEROTIER_COMPAT=y
CONFIG_EASYTIER_ZEROTIER_LUCI_APP=y
CONFIG_EASYTIER_ZEROTIER_LUCI_APP_zh_Hans=y
CONFIG_EASYTIER_ZEROTIER=y
CONFIG_EASYTIER_ZEROTIER_COMPAT=y
CONFIG_EASYTIER_ZEROTIER_TCP_KEEPALIVE=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_EOF
