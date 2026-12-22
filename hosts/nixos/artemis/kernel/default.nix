{
  mobile-nixos,
  fetchFromGitLab,
  python3,
  ...
}:

# mobile-nixos still pins sdm845-6.4-r1 (2023) for this device family; this is
# the same builder pointed at a current tag of the same kernel fork.
mobile-nixos.kernel-builder {
  version = "7.3.7";
  configfile = ./config.aarch64;

  patches = [
    # dual-role Type-C connector, VBUS from the PMI8998 OTG boost, so the
    # port can power OTG devices (card readers, keyboards)
    ./typec-otg.patch
  ];

  src = fetchFromGitLab {
    owner = "sdm845-mainline";
    repo = "linux";
    # tag sdm845-7.3.7-r0, pinned by commit: upstream re-created the tag
    # (2026-12-22) and the old hash stopped matching
    rev = "3271fa7b44a698ccd86f47505afcefac183dac63";
    hash = "sha256-5ZRipbEl/v+gtp4NL0WsKDN9AidepLj668pbL04joZg=";
  };

  # the msm display driver generates its register headers with python
  # (since 6.10); the mobile-nixos builder predates that
  nativeBuildInputs = [ python3 ];

  # no modules: stage-1 needs none, and the config has every driver built in
  isModular = false;
  isCompressed = "gz";
}
