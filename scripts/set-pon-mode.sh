#!/usr/bin/env bash

set -euo pipefail

config_file="${1:-.config}"
mode="${2:-${GEMTEK_PON:-enabled}}"

case "$mode" in
	enabled|enable|1|yes|true)
		echo "PON mode enabled"
		exit 0
		;;
	disabled|disable|0|no|false)
		;;
	*)
		echo "unsupported PON mode: $mode" >&2
		exit 2
		;;
esac

[[ -f "$config_file" ]] || {
	echo "config file not found: $config_file" >&2
	exit 1
}

packages=(
	airoha-pon-debug
	airoha-ponctl
	airoha-pond
	airoha-voice-ctl
	asterisk
	asterisk-app-playtones
	asterisk-app-record
	asterisk-app-stack
	asterisk-bridge-softmix
	asterisk-chan-en75xx
	asterisk-codec-a-mu
	asterisk-codec-alaw
	asterisk-codec-g722
	asterisk-codec-gsm
	asterisk-codec-ulaw
	asterisk-format-gsm
	asterisk-format-pcm
	asterisk-format-sln
	asterisk-format-wav
	asterisk-pbx-spool
	asterisk-pjsip
	asterisk-res-agi
	asterisk-res-http-websocket
	asterisk-res-musiconhold
	asterisk-res-pjproject
	asterisk-res-rtp-asterisk
	asterisk-res-sorcery
	asterisk-res-speech
	asterisk-sounds
	kmod-airoha-en7572
	kmod-airoha-pon-frontend
	kmod-airoha-tod
	kmod-airoha-xpon
	luci-app-onu
	luci-app-pon-status
	luci-i18n-onu-zh-cn
	luci-i18n-pon-status-zh-cn
)

for package in "${packages[@]}"; do
	awk -v package="$package" '
		$0 == "CONFIG_PACKAGE_" package "=y" ||
		$0 == "CONFIG_PACKAGE_" package "=m" ||
		$0 == "# CONFIG_PACKAGE_" package " is not set" ||
		$0 == "CONFIG_DEFAULT_" package "=y" ||
		$0 == "CONFIG_DEFAULT_" package "=m" ||
		$0 == "# CONFIG_DEFAULT_" package " is not set" { next }
		{ print }
	' "$config_file" > "$config_file.tmp"
	mv "$config_file.tmp" "$config_file"
	printf '# CONFIG_PACKAGE_%s is not set\n' "$package" >> "$config_file"
	printf '# CONFIG_DEFAULT_%s is not set\n' "$package" >> "$config_file"
done

echo "PON mode disabled, removed PON, ONU and voice packages"
