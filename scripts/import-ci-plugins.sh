#!/usr/bin/env bash
set -euo pipefail

# Keep the package origins aligned with the plugins selected by
# OpenWRT-CI's Scripts/diy.sh. Run after feeds update/install and before
# make defconfig.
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

# diy.sh takes HomeProxy, sing-box, frp, ddns-go and the LuCI theme from this
# maintained collection, and poweroff/NetBird from these standalone sources.
clone_repo ysuolmai-packages ysuolmai/openwrt-packages main
clone_repo luci-app-poweroff esirplayground/luci-app-poweroff main
clone_repo luci-app-netbird looong-cat/luci-app-netbird main
clone_repo sbwml-openwrt-pkgs sbwml/openwrt_pkgs main
clone_repo openwrt-gecoosac ysuolmai/openwrt-gecoosac main

maintained_packages="package/ci-plugins/ysuolmai-packages"
for patch_name in ysuolmai-homeproxy-ddns-go-fixes ysuolmai-ddns-go-provider-schema; do
	maintained_patch="$(pwd)/patches/ci-plugins/$patch_name.patch"
	if git -C "$maintained_packages" apply --check "$maintained_patch"; then
		git -C "$maintained_packages" apply "$maintained_patch"
	elif ! git -C "$maintained_packages" apply --reverse --check "$maintained_patch"; then
		echo "Maintained package patch no longer matches its source: $patch_name" >&2
		exit 1
	fi
done

# diy.sh pins the NetBird SSO source revision and patch together.
netbird_dir="package/ci-plugins/luci-app-netbird"
netbird_revision=de70650ff79abd24b114c045473cf16f118a3957
netbird_patch="$(pwd)/patches/ci-plugins/luci-app-netbird-sso.patch"
git -C "$netbird_dir" fetch --depth=1 origin "$netbird_revision"
git -C "$netbird_dir" checkout --detach "$netbird_revision"
git -C "$netbird_dir" reset --hard "$netbird_revision"
if git -C "$netbird_dir" apply --check "$netbird_patch"; then
	git -C "$netbird_dir" apply "$netbird_patch"
else
	git -C "$netbird_dir" apply --reverse --check "$netbird_patch"
fi

# Remove feed copies so the maintained HomeProxy, sing-box, frp, ddns-go and
# theme packages are the only providers used by the build.
for package_name in frp luci-app-frp luci-app-frpc luci-app-frps \
	ddns-go luci-app-ddns-go luci-theme-shadcn sing-box luci-app-homeproxy \
	tailscale luci-app-tailscale luci-app-tailscale-community; do
	find feeds package -maxdepth 5 \
		-path package/ci-plugins/ysuolmai-packages -prune -o \
		\( -type d -o -type l \) -name "$package_name" -prune -exec rm -rf {} +
done

# Keep the three additional OpenWRT-CI packages on their diy.sh sources.
for package_name in luci-app-nginx luci-app-netspeedtest speedtest-cli \
	luci-app-gecoosac gecoosac; do
	find feeds package -maxdepth 5 \
		-path package/ci-plugins/ysuolmai-packages -prune -o \
		-path package/ci-plugins/sbwml-openwrt-pkgs -prune -o \
		-path package/ci-plugins/openwrt-gecoosac -prune -o \
		\( -type d -o -type l \) -name "$package_name" -prune -exec rm -rf {} +
done

# Go 1.27 made encoding/json/v2 the default. The pinned sing-box snapshot
# still uses the pre-release JSON APIs, so keep the diy.sh compatibility flag.
makefile="package/ci-plugins/ysuolmai-packages/sing-box/Makefile"
if ! grep -q 'GOEXPERIMENT=nojsonv2' "$makefile"; then
	sed -i '/golang-package\.mk/a GO_PKG_BUILD_VARS += GOEXPERIMENT=nojsonv2' "$makefile"
fi

cat >> .config <<'CONFIG_EOF'
# OpenWRT-CI Scripts/diy.sh selections for the non-eMMC, no-Wi-Fi XG2010G.
# Hardware-specific PON and voice selections remain in 2010.config.
CONFIG_USE_APK=n
CONFIG_OPKG_USE_CURL=y
CONFIG_PACKAGE_luci-app-netbird=y
CONFIG_PACKAGE_luci-i18n-netbird-zh-cn=y
CONFIG_PACKAGE_netbird=y
CONFIG_PACKAGE_rpcd=y
CONFIG_PACKAGE_rpcd-mod-ucode=y
CONFIG_PACKAGE_ucode=y
CONFIG_PACKAGE_ucode-mod-fs=y
CONFIG_PACKAGE_ucode-mod-uci=y
CONFIG_PACKAGE_luci-base=y
CONFIG_PACKAGE_conntrack=y
CONFIG_PACKAGE_kmod-tun=y
CONFIG_PACKAGE_luci-app-zerotier=y
CONFIG_PACKAGE_luci-i18n-zerotier-zh-cn=y
CONFIG_PACKAGE_tailscale=y
CONFIG_PACKAGE_luci-app-tailscale-community=y
CONFIG_PACKAGE_luci-i18n-tailscale-community-zh-cn=y
CONFIG_PACKAGE_luci-app-poweroff=y
CONFIG_PACKAGE_luci-i18n-poweroff-zh-cn=y
CONFIG_PACKAGE_cpufreq=y
CONFIG_PACKAGE_luci-app-cpufreq=y
CONFIG_PACKAGE_luci-i18n-cpufreq-zh-cn=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_luci-i18n-ttyd-zh-cn=y
CONFIG_PACKAGE_ttyd=y
CONFIG_PACKAGE_luci-app-homeproxy=y
CONFIG_PACKAGE_luci-i18n-homeproxy-zh-cn=y
CONFIG_PACKAGE_sing-box=y
CONFIG_PACKAGE_ddns-go=y
CONFIG_PACKAGE_luci-app-ddns-go=y
CONFIG_PACKAGE_luci-i18n-ddns-go-zh-cn=y
CONFIG_PACKAGE_nano=y
CONFIG_PACKAGE_luci-app-vlmcsd=y
CONFIG_PACKAGE_luci-app-filetransfer=y
CONFIG_PACKAGE_openssh-sftp-server=y
CONFIG_PACKAGE_luci-app-frp=y
CONFIG_PACKAGE_luci-app-cifs-mount=y
CONFIG_PACKAGE_luci-app-upnp=y
CONFIG_PACKAGE_luci-app-nginx=y
CONFIG_PACKAGE_luci-i18n-nginx-zh-cn=y
CONFIG_PACKAGE_luci-app-netspeedtest=y
CONFIG_PACKAGE_speedtest-cli=y
CONFIG_PACKAGE_gecoosac=y
CONFIG_PACKAGE_luci-app-gecoosac=y
CONFIG_PACKAGE_luci-app-pbr=y
CONFIG_PACKAGE_luci-i18n-pbr-zh-cn=y
CONFIG_PACKAGE_pbr=y
CONFIG_PACKAGE_luci-app-watchcat=y
CONFIG_PACKAGE_luci-i18n-watchcat-zh-cn=y
CONFIG_PACKAGE_watchcat=y
CONFIG_PACKAGE_luci-app-wol=y
CONFIG_PACKAGE_luci-i18n-wol-zh-cn=y
CONFIG_PACKAGE_etherwake=y
CONFIG_PACKAGE_luci-app-arpbind=y
CONFIG_PACKAGE_luci-i18n-arpbind-zh-cn=y
CONFIG_PACKAGE_luci-i18n-upnp-zh-cn=y
CONFIG_PACKAGE_kmod-fs-cifs=y
CONFIG_PACKAGE_cifsmount=y
CONFIG_PACKAGE_luci-theme-shadcn=y
CONFIG_EOF
