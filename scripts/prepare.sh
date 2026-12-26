#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root/openonu"
# Keep upstream board, kernel, PON, NPU, USB and crypto implementation.
# Replace the feeds sing-box package with the exact official stable ARM64 binary.
find package/feeds -type l -name sing-box -print -delete
pkg=package/custom/sing-box
mkdir -p "$pkg/files"
cp "$root/package/sing-box/Makefile" "$pkg/"
cp "$root/scripts/sing-box-update" "$pkg/files/"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Fetching latest official sing-box release metadata"
if ! gh api repos/SagerNet/sing-box/releases/latest > "$tmp/release.json"; then
  echo "::warning::GitHub API unavailable; using last verified stable release v1.14.11"
  cat > "$tmp/release.json" <<'VERIFIED_RELEASE'
{"tag_name":"v1.14.11","assets":[{"name":"sing-box-1.14.11-linux-arm64-musl.tar.gz","digest":"sha256:e3baa266d0cdc3e893802c49464455fc043cf0e2712946ea438d01aad2a0624a","browser_download_url":"https://github.com/SagerNet/sing-box/releases/download/v1.14.11/sing-box-1.14.11-linux-arm64-musl.tar.gz"}]}
VERIFIED_RELEASE
fi
tag=$(jq -er '.tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$tmp/release.json")
version=${tag#v}
asset="sing-box-$version-linux-arm64-musl.tar.gz"
url=$(jq -er --arg n "$asset" '.assets[] | select(.name==$n) | .browser_download_url' "$tmp/release.json")
digest=$(jq -er --arg n "$asset" '.assets[] | select(.name==$n) | .digest | select(test("^sha256:[0-9a-f]{64}$"))' "$tmp/release.json")
test "$url" = "https://github.com/SagerNet/sing-box/releases/download/$tag/$asset"
echo "Downloading official asset: $asset"
if ! curl -fsSL --retry 3 --retry-all-errors --retry-max-time 90 "$url" -o "$tmp/$asset"; then
  rm -f "$tmp/$asset"
  gh release download "$tag" --repo SagerNet/sing-box --pattern "$asset" --dir "$tmp"
fi
unset GH_TOKEN
(cd "$tmp"; printf '%s  %s\n' "${digest#sha256:}" "$asset" | sha256sum -c -)
tar -xzf "$tmp/$asset" -C "$tmp"
install -m 755 "$tmp/sing-box-$version-linux-arm64-musl/sing-box" "$pkg/files/sing-box"
cp "$tmp/sing-box-$version-linux-arm64-musl/LICENSE" "$pkg/files/LICENSE"
readelf -h "$pkg/files/sing-box" | grep -q AArch64
# SagerNet uses this same musl build for its official OpenWrt APK/IPK.
# Accept static or the native OpenWrt ARM64 musl interpreter, not glibc.
interp=$(readelf -lW "$pkg/files/sing-box" | sed -n 's/.*Requesting program interpreter: \(.*\)\].*/\1/p')
case "$interp" in
  ''|/lib/ld-musl-aarch64.so.1) ;;
  *) echo "Unsupported ELF interpreter: $interp"; exit 1 ;;
esac
echo "ELF interpreter: ${interp:-static}"
readelf -dW "$pkg/files/sing-box"
echo "$version" > "$pkg/version"
# Official Momo source; keep default disabled and default external dashboard support.
git clone --depth 1 https://github.com/nikkinikki-org/OpenWrt-momo.git package/custom/OpenWrt-momo
git -C package/custom/OpenWrt-momo rev-parse HEAD > "$root/momo-commit.txt"
git rev-parse HEAD > "$root/openonu-commit.txt"
echo "$version" > "$root/sing-box-version.txt"
# Upstream skips Nokia bootloader artifacts; do not alter runtime board drivers.
sed -i '/preloader\.bin\|bl31-uboot\.fip/d' target/linux/airoha/image/an7583.mk
{
  echo CONFIG_TARGET_airoha=y
  echo CONFIG_TARGET_airoha_an7583=y
  echo CONFIG_TARGET_MULTI_PROFILE=y
  echo CONFIG_TARGET_PER_DEVICE_ROOTFS=y
  echo CONFIG_TARGET_ROOTFS_INITRAMFS=y
  echo CONFIG_TARGET_ROOTFS_SQUASHFS=y
  echo CONFIG_TARGET_DEVICE_airoha_an7583_DEVICE_nokia_xg-040g-mf-ubi=y
  cat configs/common.config
  echo CONFIG_PACKAGE_momo=y
  echo CONFIG_PACKAGE_luci-app-momo=y
  echo CONFIG_PACKAGE_sing-box=y
  echo CONFIG_PACKAGE_luci-i18n-momo-zh-cn=y
} > .config
for p in dae dae-geoip dae-geosite honk luci-lib-daeuniverse luci-i18n-daeuniverse-zh-cn luci-app-dae luci-app-honk v2ray-geoip v2ray-geosite tailscale samba4-server luci-app-samba4 luci-i18n-samba4-zh-cn wsdd2 luci-app-hd-idle luci-i18n-hd-idle-zh-cn; do
  sed -i "/^CONFIG_PACKAGE_$p=/d" .config
  echo "# CONFIG_PACKAGE_$p is not set" >> .config
done
make defconfig
sed -i -E 's/^(CONFIG_PACKAGE_u-boot-an7583_(nokia_xg-040g-mf|rfb|vsol))=.*/# \1 is not set/' .config
make defconfig
for option in CONFIG_TARGET_airoha_an7583 CONFIG_TARGET_DEVICE_airoha_an7583_DEVICE_nokia_xg-040g-mf-ubi CONFIG_PACKAGE_luci-app-momo CONFIG_PACKAGE_momo CONFIG_PACKAGE_sing-box CONFIG_PACKAGE_luci-app-airoha-npu CONFIG_PACKAGE_kmod-nft-offload CONFIG_PACKAGE_kmod-nft-tproxy CONFIG_PACKAGE_kmod-nft-socket CONFIG_PACKAGE_kmod-tun CONFIG_PACKAGE_luci-app-ttyd CONFIG_PACKAGE_luci-theme-openonu CONFIG_PACKAGE_kmod-usb3; do
  grep -Fxq "$option=y" .config || { echo "Missing $option"; exit 1; }
done
for p in dae honk tailscale samba4-server; do
  if grep -Fxq "CONFIG_PACKAGE_$p=y" .config; then echo "Unexpected $p"; exit 1; fi
done
grep '^CONFIG_TARGET_DEVICE_.*=y$' .config
