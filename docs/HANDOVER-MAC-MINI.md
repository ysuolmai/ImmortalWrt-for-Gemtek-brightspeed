# Gemtek ImmortalWrt handover for Mac mini

Updated 2026-12-22. This note records the current state for the next agent.

## Current branches

- `master` is at `352e55abed` (`kernel: remove stale mediatek WED patch`).
- `codex/sync-upstream-trial-20261221` is at `8f7ff27cf4` and contains the upstream merge trial plus later generic patch removals.
- The trial branch was created from `master`, then merged `upstream/master` with conflict paths resolved to keep the fork side where it existed. The merge commit is `7b6acebf9d`.
- Do not merge the trial branch to `master` until both device profiles build and the Airoha/Gemtek DTS, image and network behavior have been reviewed.

## Build state

No local firmware build completed. The local build was stopped at the user's request. `make dirclean` was run afterward. Feeds and the OpenWrt download cache remain in the checkout, and the trial branch is clean apart from this handover document once committed.

Two GitHub Actions runs were started and then cancelled:

- `master`: run `50944762818`
- `codex/sync-upstream-trial-20261221`: run `50946537657`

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

1. Check this branch and verify both the worktree state and current upstream tip before changing anything.
2. Inspect the latest failed Actions run logs for the first real `ERROR:` line. Ignore the stale build-log reports already documented above unless they recur.
3. Run the two profile builds separately on the Mac mini, beginning with XR1710G, then XG2010G. Use a low parallelism setting initially and keep separate logs.
4. Fix only reproducible failures. For upstream patch failures, compare the fork patch with the exact current kernel source and OpenWRT-CI's equivalent hooks before removing or rebasing anything.
5. Before considering the upstream trial usable, review all changed Airoha paths and verify each profile produces the expected AN7581 firmware artifacts and passes `check-gemtek-profile-isolation.sh`.

## Handy commands

```sh
git checkout codex/sync-upstream-trial-20261221
git status --short --branch
git log --oneline --decorate -8
gh run list --repo ysuolmai/ImmortalWrt-for-Gemtek-brightspeed --limit 10
```
