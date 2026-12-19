#!/usr/bin/env bash
# Regenerate config.aarch64 for a new kernel tag. Run on a machine that is
# allowed to build (ymir), inside the cross kernel environment:
#
#   nix develop nixpkgs#pkgsCross.aarch64-multiplatform.linux -c \
#     ./update-config.sh <unpacked kernel source> <work dir>
#
# The current config.aarch64 is carried over with olddefconfig, the tree's own
# sdm845 fragment (its modules as built-ins) and ./extra.config are merged on
# top, any module left over is switched off, and dt2cfg.py lists hardware of
# the device tree that is still left without a driver. Kept lean on purpose:
# a 67 MB (unpacked) kernel with every module built in did not boot, the
# suspected cause being a 64 MiB limit in the bootloader.
#
# The result (<work dir>/o/.config) is not yet in the form the mobile-nixos
# builder accepts: copy it over config.aarch64, build
#   .#nixosConfigurations.artemis.config.mobile.boot.stage-1.kernel.package.normalizedConfig
# and copy that output over config.aarch64 once more.
set -euo pipefail

src=$(realpath "$1")
work=$(realpath "$2")
here=$(dirname "$(realpath "$0")")
dtb=arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dtb

mkdir -p "$work/o"
mk() {
  make -s -C "$src" O="$work/o" ARCH=arm64 \
    CROSS_COMPILE=aarch64-unknown-linux-gnu- HOSTCC=gcc -j"$(nproc)" "$@"
}

cp "$here/config.aarch64" "$work/o/.config"
chmod u+w "$work/o/.config"
mk olddefconfig

sed 's/=m$/=y/' "$src/arch/arm64/configs/sdm845.config" >"$work/sdm845.frag"
bash "$src/scripts/kconfig/merge_config.sh" -m -O "$work/o" "$work/o/.config" \
  "$work/sdm845.frag" "$here/extra.config" >"$work/merge.log" 2>&1
mk olddefconfig
sed -i 's/=m$/=n/' "$work/o/.config"
mk olddefconfig

mk "qcom/$(basename "$dtb")"
python3 "$here/dt2cfg.py" "$src" "$work/o/$dtb" "$work/o/.config" "$work/o/scripts/dtc/dtc"
echo "modules left: $(grep -c '=m$' "$work/o/.config" || true)"
echo "config: $work/o/.config"
