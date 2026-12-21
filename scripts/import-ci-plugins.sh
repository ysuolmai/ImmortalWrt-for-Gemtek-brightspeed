#!/usr/bin/env bash
set -euo pipefail

# Keep the package origins aligned with OpenWRT-CI's Packages.sh and diy.sh.
# Match diy.sh by removing feed copies for packages replaced by the maintained tree.
for package_name in frp luci-app-frp luci-app-frpc luci-app-frps ddns-go luci-app-ddns-go \
	luci-theme-shadcn luci-app-homeproxy; do
	find feeds/luci feeds/packages package -maxdepth 5 \
		\( -type d -o -type l \) -name "$package_name" -prune -exec rm -rf {} + 2>/dev/null || true
done
mkdir -p package/ci-plugins

clone_repo() {
	local directory="$1" repository="$2" branch="$3"
	local destination="package/ci-plugins/$directory"
	if [[ -d "$destination/.git" ]]; then
		return
	fi
	rm -rf "$destination"
	git clone --depth=1 --single-branch --branch "$branch" \
		"https://github.com/$repository.git" "$destination"
}

# diy.sh installs this collection for the maintained frp, HomeProxy and theme.
clone_repo ysuolmai-packages ysuolmai/openwrt-packages main
# Packages.sh extracts these named packages from VIKINGYFY/packages.
clone_repo viking-packages VIKINGYFY/packages main
# Exact UPDATE_PACKAGE sources from Packages.sh and diy.sh.
clone_repo luci-app-ddns-go sirpdboy/luci-app-ddns-go main
clone_repo luci-app-natmapt muink/luci-app-natmapt master
clone_repo luci-app-poweroff esirplayground/luci-app-poweroff main
clone_repo luci-app-netbird looong-cat/luci-app-netbird main
clone_repo luci-theme-shadcn eamonxg/luci-theme-shadcn main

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
CONFIG_PACKAGE_luci-app-package-manager=y
CONFIG_PACKAGE_luci-app-poweroff=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_luci-app-vlmcsd=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_PACKAGE_luci-theme-shadcn=y
CONFIG_PACKAGE_kmod-fs-cifs=y
CONFIG_PACKAGE_cifsmount=y
CONFIG_EOF

# NetBird's LuCI app selects nl80211 support, which is forbidden on XG2010G.
if grep -Fqx 'CONFIG_TARGET_airoha_an7581_DEVICE_gemtek_xr1710g=y' .config; then
	cat >> .config <<'NETBIRD_EOF'
CONFIG_PACKAGE_luci-app-netbird=y
CONFIG_PACKAGE_netbird=y
CONFIG_PACKAGE_kmod-tun=y
NETBIRD_EOF
fi
