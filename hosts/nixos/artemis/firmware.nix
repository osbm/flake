{
  lib,
  fetchFromGitLab,
  runCommand,
}:

# Same recipe as mobile-nixos' devices/oneplus-enchilada/firmware, at a newer
# revision of the firmware repository. Current kernels ask for the device
# firmware under qcom/sdm845/OnePlus/enchilada/ and qca/OnePlus/enchilada/,
# the pinned revision only has the older oneplus6/ directories.
let
  baseFw = fetchFromGitLab {
    owner = "sdm845-mainline";
    repo = "firmware-oneplus-sdm845";
    rev = "3e31a0c3e5a061645c09f805387b49fa9d35acbf";
    hash = "sha256-DeOlhchDGi0Pso3w8ZlM7q3Tdkmt3Ji+GyEmepkISTE=";
  };
in
runCommand "oneplus-sdm845-firmware"
  {
    inherit baseFw;
    # We make no claims that it can be redistributed.
    meta.license = lib.licenses.unfree;
  }
  ''
    mkdir -p $out/lib/firmware
    cp -r $baseFw/lib/firmware/* $out/lib/firmware/
    chmod +w -R $out
    rm -rf $out/lib/firmware/postmarketos
    cp -r $baseFw/lib/firmware/postmarketos/* $out/lib/firmware

    # The 6.4 kernel asks for the same files under the old directory names.
    # Keep those working so that either kernel can boot this system. One link
    # per file, because firmware compression renames the files.
    cd $out/lib/firmware
    link_old() {
      (cd "$1" && find . -type f) | while read -r f; do
        mkdir -p "$2/$(dirname "$f")"
        ln -sr "$1/$f" "$2/$f"
      done
    }
    link_old qcom/sdm845/OnePlus/enchilada qcom/sdm845/oneplus6
    link_old qca/OnePlus/enchilada qca/oneplus6
  ''
