#!/usr/bin/env bash
# Regenerate config.aarch64 for a new kernel tag. Run on a machine that is
# allowed to build (ymir), inside the cross kernel environment:
#
#   nix develop nixpkgs#pkgsCross.aarch64-multiplatform.linux -c \
#     ./update-config.sh <unpacked kernel source> <work dir>
#
# The current config.aarch64 is carried over with olddefconfig, the tree's own
# sdm845 and pmos fragments and ./extra.config are merged on top, every module
# is turned into a built-in, and dt2cfg.py lists hardware of the device tree
# that is still left without a driver.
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

for f in sdm845 pmos; do
  sed 's/=m$/=y/' "$src/arch/arm64/configs/$f.config" >"$work/$f.frag"
done
bash "$src/scripts/kconfig/merge_config.sh" -m -O "$work/o" "$work/o/.config" \
  "$work/sdm845.frag" "$work/pmos.frag" "$here/extra.config" >"$work/merge.log" 2>&1
mk olddefconfig
mk mod2yesconfig

mk "qcom/$(basename "$dtb")"
python3 "$here/dt2cfg.py" "$src" "$work/o/$dtb" "$work/o/.config" "$work/o/scripts/dtc/dtc"
echo "modules left: $(grep -c '=m$' "$work/o/.config" || true)"
echo "config: $work/o/.config"
