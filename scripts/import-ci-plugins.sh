#!/usr/bin/env bash
set -euo pipefail

# Keep the package origins aligned with OpenWRT-CI's Packages.sh and diy.sh.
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
clone_repo natmapt muink/openwrt-natmapt master
clone_repo stuntman muink/openwrt-stuntman master
clone_repo luci-app-natmapt muink/luci-app-natmapt master
clone_repo luci-app-poweroff esirplayground/luci-app-poweroff main
clone_repo luci-app-netbird looong-cat/luci-app-netbird main

# diy.sh pins the SSO patch and its source together.
netbird_dir="package/ci-plugins/luci-app-netbird"
netbird_revision=de70650ff79abd24b114c045473cf16f118a3957
netbird_patch="$(pwd)/patches/ci-plugins/luci-app-netbird-sso.patch"
if [[ "$(git -C "$netbird_dir" rev-parse HEAD)" != "$netbird_revision" ]]; then
	git -C "$netbird_dir" fetch --depth=1 origin "$netbird_revision"
	git -C "$netbird_dir" checkout --detach "$netbird_revision"
fi
if git -C "$netbird_dir" apply --check "$netbird_patch"; then
	git -C "$netbird_dir" apply "$netbird_patch"
else
	git -C "$netbird_dir" apply --reverse --check "$netbird_patch"
fi

# Keep the providers selected by diy.sh, including HomeProxy's matching core.
# Prune the preferred collection before looking for duplicate package names.
for package_name in frp luci-app-frp luci-app-frpc luci-app-frps \
	ddns-go luci-app-ddns-go luci-app-adguardhome luci-theme-shadcn \
	sing-box luci-app-homeproxy luci-app-nginx tailscale \
	luci-app-tailscale luci-app-tailscale-community dockerd luci-app-dockerman; do
	find feeds package -maxdepth 5 \
		-path package/ci-plugins/ysuolmai-packages -prune -o \
		\( -type d -o -type l \) -name "$package_name" -prune -exec rm -rf {} +
done
# OpenWRT-CI enables the compatibility switch required by its sing-box source.
for package_name in sing-box tailscale; do
	makefile="package/ci-plugins/ysuolmai-packages/$package_name/Makefile"
	if ! grep -q 'GOEXPERIMENT=nojsonv2' "$makefile"; then
		sed -i '/golang-package\.mk/a GO_PKG_BUILD_VARS += GOEXPERIMENT=nojsonv2' "$makefile"
	fi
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
CONFIG_PACKAGE_luci-app-package-manager=y
CONFIG_PACKAGE_luci-app-poweroff=y
CONFIG_PACKAGE_luci-app-netbird=y
CONFIG_PACKAGE_netbird=y
CONFIG_PACKAGE_rpcd=y
CONFIG_PACKAGE_rpcd-mod-ucode=y
CONFIG_PACKAGE_ucode=y
CONFIG_PACKAGE_ucode-mod-fs=y
CONFIG_PACKAGE_ucode-mod-uci=y
CONFIG_PACKAGE_luci-base=y
CONFIG_PACKAGE_conntrack=y
CONFIG_PACKAGE_luci-i18n-netbird-zh-cn=y
CONFIG_PACKAGE_kmod-tun=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_luci-app-vlmcsd=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_PACKAGE_luci-theme-shadcn=y
CONFIG_PACKAGE_kmod-fs-cifs=y
CONFIG_PACKAGE_cifsmount=y
CONFIG_EOF
