{ inputs, lib, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../../modules/nixos
    inputs.jovian-nixos.nixosModules.default
  ];

  # TEMP: Jovian's pipewire 1.6.12 fork already contains the libcamera 0.8 fix,
  # but inherits nixpkgs' libcamera-0.8-compat.patch, which then fails to apply.
  # Throws as soon as Jovian (or nixpkgs) changes things, so this gets removed.
  nixpkgs.overlays = lib.mkAfter [
    (_final: prev: {
      jovianPackages = prev.jovianPackages.overrideScope (
        _jfinal: jprev: {
          pipewire =
            let
              isCompatPatch = p: lib.hasSuffix "libcamera-0.8-compat.patch" (toString p);
              stillBroken =
                jprev.pipewire.version == "1.6.12-jupiter0-jovian1"
                && builtins.any isCompatPatch (jprev.pipewire.patches or [ ]);
            in
            if !stillBroken then
              throw ''
                ares: the jovian pipewire libcamera-0.8-compat workaround is obsolete
                (jovian pipewire is now ${jprev.pipewire.version}, or the patch is gone).
                Remove the overlay in hosts/nixos/ares/configuration.nix.
              ''
            else
              jprev.pipewire.overrideAttrs (old: {
                patches = builtins.filter (p: !isCompatPatch p) old.patches;
              });
        }
      );
    })
  ];

  osbmModules = {
    desktopEnvironment = {
      plasma.enable = true;
    };
    familyUser.enable = true;
    programs = {
      steam.enable = true;
    };
    services.syncthing.enable = true;
    services.ttyd.enable = true;
    fonts.enable = true;
    hardware = {
      # hibernation.enable = false;
      sound.enable = true;
    };
    i18n.enable = true;
  };

  jovian = {
    devices.steamdeck = {
      enable = true;
      autoUpdate = true;
    };
    steam = {
      enable = true;
      autoStart = true;
      user = "osbm";
      desktopSession = "plasma";
    };
    decky-loader.enable = true;
  };

  # Steam Deck UI (CEF) ignores fontconfig and only reads real font files from
  # ~/.local/share/fonts and /usr/share/fonts, so system fonts render as tofu
  # boxes. Populate the X11 font dir and symlink it into the user's home.
  # See: https://github.com/Jovian-Experiments/Jovian-NixOS/issues/355
  fonts.fontDir.enable = true;

  system.userActivationScripts.linkSteamFonts.text = ''
    if [[ ! -h "$HOME/.local/share/fonts" ]]; then
      mkdir -p "$HOME/.local/share"
      ln -s /run/current-system/sw/share/X11/fonts "$HOME/.local/share/fonts"
    fi
  '';

  networking = {
    hostName = "ares";

    firewall.allowedTCPPorts = [
      8889
      8000
    ];

    networkmanager.enable = true;
  };

  system.stateVersion = "26.05"; # changing this is a great taboo of the nixos world
}
