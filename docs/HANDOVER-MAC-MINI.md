# Gemtek ImmortalWrt handover for Mac mini

Updated 2026-12-22. This note records the current state for the next agent.

## Current branches

- `master` is at `352e55abed` (`kernel: remove stale mediatek WED patch`).
- Start from the current remote tip of `codex/sync-upstream-trial-20261221`. Actions tested `58b6fce3b8`, whose last firmware code change was `8f7ff27cf4`. The trial merged upstream `78eb1c4aeb`.
- The trial branch was created from `master`, then merged `upstream/master` with conflict paths resolved to keep the fork side where it existed. The merge commit is `7b6acebf9d`.
- Do not merge the trial branch to `master` until both device profiles build and the Airoha/Gemtek DTS, image and network behavior have been reviewed.

## Build state

No full firmware build has passed. The previous local attempt was stopped and its build container and temporary toolchain were cleaned up. GNU tar's root check in that attempt was resolved by running the Ubuntu 24.04 build as a regular user.

- **Trial, both profiles.** Run [50961336871](https://github.com/ysuolmai/ImmortalWrt-for-Gemtek-brightspeed/actions/runs/50961336871) failed during `toolchain/kernel-headers` on Linux 6.18.66. Hunks 1 and 2 of `target/linux/generic/pending-6.18/799-01-net-ethernet-mtk_wed-clear-the-rx-buffer-pointers-af.patch` failed in `drivers/net/ethernet/mediatek/mtk_wed.c` at lines 886 and 902. The upstream merge parent contains `799-02` and `799-03` but has no `799-01` at that path. Compare the entire WED patch sequence and verify it against the exact kernel source before removing or rebasing a patch.
- **Master, XR1710G.** Run [50961332385](https://github.com/ysuolmai/ImmortalWrt-for-Gemtek-brightspeed/actions/runs/50961332385) reached `package/install` and failed. The saved log and artifact do not show the underlying install error. Reproduce with `make -j1 package/install V=s` once packages are compiled. The XG2010G job was still compiling when checked. Read its final status before drawing a conclusion.
- **XG2010G voice source.** The trial also logged an `airoha-voice` download failure before continuing into the build. Check the pinned source and mirror hash with a verbose targeted download if this recurs. Preserve the voice package.


Earlier runs failed in kernel patch application. The 6.18 generic bridge patch `150-bridge_allow_receiption_on_disabled_port.patch` and the MediaTek WED patch `798-net-ethernet-mtk_wed-free-the-hw_rro-buffers-once-in.patch` were removed from both branches because their hunks no longer applied. The Argon defaults patch was rebased against the current Argon feed. Those fixes passed the feed patch stage in later runs, but no full firmware build has yet passed.

## Device and config constraints

- Build matrix should contain `1710.config` and `2010.config` only. `1710-ap.config` is not the user's hardware.
- XR1710G uses `1710.config` and includes Wi-Fi.
- XG2010G uses `2010.config` and is a no-Wi-Fi device. Keep its isolation checks. The seed had `CONFIG_PACKAGE_ucode-mod-nl80211=y`; it was changed to unset because the repository's isolation script rejects it. NetBird remains selected in both profiles. The NetBird LuCI package's declared dependencies do not include nl80211.
- Keep Airoha device DTS, image recipes, board network setup, voice package and profile isolation changes intact while reviewing upstream updates.

## Plugin sources verified against OpenWRT-CI

The source mapping was checked against `OpenWRT-CI/Scripts/Packages.sh` and `Scripts/diy.sh`.

- `luci-app-ddns-go`: `sirpdboy/luci-app-ddns-go`, branch `main`.
- `luci-app-natmapt`: `muink/luci-app-natmapt`, branch `master`.
- `luci-app-poweroff`: `esirplayground/luci-app-poweroff`, branch `main`.
- `luci-app-netbird`: `looong-cat/luci-app-netbird`, branch `main`. CI pins revision `de70650ff79abd24b114c045473cf16f118a3957` and applies its SSO patch. Gemtek's import currently tracks branch `main` and does not yet apply that pin/patch.
- `luci-app-frp`, `luci-app-homeproxy`, and the CI-maintained theme/package set are supplied from `ysuolmai/openwrt-packages`, branch `main`.
- `luci-app-gecoosac` is included through `VIKINGYFY/packages`, branch `main`.
- `luci-theme-shadcn` is included by the maintained package collection in the current Gemtek import. OpenWRT-CI's standalone source is `eamonxg/luci-theme-shadcn`, branch `main`.
- `luci-app-autoreboot`, `luci-app-cifs-mount`, `luci-app-vlmcsd`, `luci-app-firewall`, `luci-app-package-manager`, `luci-app-ttyd`, and `luci-app-zerotier` are selected from the upstream/ImmortalWrt feeds.
- OpenWRT-CI selects `fullconenat-sonic`, not a package named `luci-app-fullconenat-sonic`. Its `GENERAL.txt` shows the config symbol, but the checked source scripts did not identify a separate import URL.
- OpenWRT-CI references `luci-app-router-tool` in `Settings.sh`, but the checked package collections did not provide a matching package directory. The guessed source path was removed. Do not invent a replacement source.

## Suggested next steps

1. Fetch the trial branch. Build on the Mac mini in a Linux environment with a case-sensitive filesystem and a regular build user. Record the build commit and feed revisions.
2. Follow the feed, plugin import and config sequence in `.github/workflows/build-firmware.yml`. Reproduce kernel preparation first with `make -j1 toolchain/kernel-headers/compile V=s`. Verify the full generic patch series before another full build.
3. Use [OpenWRT-CI's diy.sh](https://github.com/ysuolmai/OpenWRT-CI/blob/163d9eb938915147f76542db70769ef86c3eff74/Scripts/diy.sh) and [Packages.sh](https://github.com/ysuolmai/OpenWRT-CI/blob/163d9eb938915147f76542db70769ef86c3eff74/Scripts/Packages.sh) for verified package sources and applicable generic fixes. For NATMapT, the reference also imports `muink/openwrt-natmapt` and `muink/openwrt-stuntman`. Check selected plugins after `defconfig` and in the final package manifests.
4. Build XR1710G first, then XG2010G. Save separate logs and firmware outputs. Diagnose and retry the smallest failing target with verbose output. Check both `.itb` images and manifests with the repository's artifact and profile isolation scripts. Verify NetBird and its runtime dependencies in both manifests.
5. Push verified fixes to the trial branch and report the commit, build results, artifact locations and any requested packages still missing.

## Handy commands

```sh
git checkout codex/sync-upstream-trial-20261221
git status --short --branch
git log --oneline --decorate -8
gh run list --repo ysuolmai/ImmortalWrt-for-Gemtek-brightspeed --limit 10
```
