{
  config,
  inputs,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    (import "${inputs.mobile-nixos}/lib/configuration.nix" { device = "oneplus-enchilada"; })
    ../../../modules/nixos
  ];

  # mobile-nixos still uses the stdenv.isLinux alias that nixpkgs removed
  # (2026-08 unstable); shim the alias back until fixed upstream — eval-only,
  # same outPath, so nothing rebuilds
  nixpkgs.overlays = [
    (_final: prev: {
      stdenv = prev.stdenv // {
        isLinux = prev.stdenv.hostPlatform.isLinux;
        isDarwin = prev.stdenv.hostPlatform.isDarwin;
        isAarch64 = prev.stdenv.hostPlatform.isAarch64;
        isx86_64 = prev.stdenv.hostPlatform.isx86_64;
      };
    })
    # the enchilada kernel is monolithic (no lib/modules). nixpkgs' buildEnv
    # now creates the pathsToLink dirs even when empty, so aggregateModules'
    # "no modules" check passes and depmod dies on an empty kernel version.
    # Bail out early on an empty lib/modules until fixed upstream.
    (_final: prev: {
      aggregateModules =
        modules:
        (prev.aggregateModules modules).overrideAttrs (old: {
          postBuild = ''
            if [ -z "$(ls -A "$out/lib/modules" 2>/dev/null)" ]; then
              echo "No modules found."
              exit 0
            fi
          ''
          + old.postBuild;
        });
    })
  ];

  osbmModules = {
    desktopEnvironment.gnome.enable = true;
    hardware = {
      systemd-boot.enable = false; # Mobile devices use different bootloader
      sound.enable = false; # Using PulseAudio instead, see below
      hibernation.enable = false;
    };
    programs.graphical.enable = false;

    nixSettings.allowedUnfreePackages = [
      "oneplus-sdm845-firmware-zstd"
      "oneplus-sdm845-firmware"
    ];

    services = {
      ttyd.enable = true;
      # Backup client - pulls vaultwarden backup from apollo
      syncthing.enable = true;
      backup-client = {
        enable = true;
        backups = {
          apollo-vaultwarden = {
            remoteHost = "apollo";
            localPath = "/var/backups/apollo-vaultwarden";
            services = [ "vaultwarden" ];
          };
        };
      };
    };
  };

  # Schema defaults, so they also reach the GDM login screen (which showed the
  # power-off dialog on a power-key press: the old dconf "user" profile never
  # applied there, and its value "lock-screen" is not a valid action).
  # Power key = suspend, which locks the screen. Idle suspend only on battery,
  # so the phone stays reachable while charging.
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.settings-daemon.plugins.power]
    power-button-action='suspend'
    sleep-inactive-ac-type='nothing'
  '';

  # newer kernel than the one mobile-nixos ships for the sdm845 family
  mobile.boot.stage-1.kernel.package = lib.mkForce (pkgs.callPackage ./kernel { });

  # ...and the firmware layout that kernel expects
  mobile.device.firmware = lib.mkForce (pkgs.callPackage ./firmware.nix { });

  # Replaces the sdm845 family's stage-1 firmware, which drops modem.mbn with
  # a glob that only matches the old directory layout.
  mobile.boot.stage-1.firmware = lib.mkForce [
    (pkgs.runCommand "initrd-firmware" { } ''
      cp -vrf ${config.mobile.device.firmware} $out
      chmod -R +w $out
      # big file, fills and breaks stage-1; the modem starts in stage-2
      find $out -name modem.mbn -delete

      # extra a630 firmware from linux-firmware
      cp -vf ${pkgs.linux-firmware}/lib/firmware/qcom/{a630_sqe.fw,a630_gmu.bin} $out/lib/firmware/qcom
    '')
  ];

  # Reboot or power-off with the DSPs (modem, audio, compute, sensors) still
  # running ends in Qualcomm crash-dump mode; with them stopped by hand first,
  # the phone restarted cleanly (tested 2026-12-19). Stop them early in
  # shutdown, in the order of that test. Ordered after the modem's helper
  # services, so this ExecStop runs while those are still up.
  systemd.services.stop-dsps = {
    description = "Stop the DSPs before reboot or power-off";
    wantedBy = [ "multi-user.target" ];
    after = [
      "rmtfs.service"
      "qrtr-ns.service"
      "pd-mapper.service"
      "tqftpserv.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      ExecStop = pkgs.writeShellScript "stop-dsps" ''
        for r in /sys/class/remoteproc/remoteproc*; do
          if [ "$(cat "$r/state")" = running ]; then
            echo "stopping $(cat "$r/name")"
            echo stop > "$r/state" || true
          fi
        done
      '';
      TimeoutStopSec = 30;
    };
  };

  networking.hostName = "artemis";

  nixpkgs.system = "aarch64-linux";

  # Minimal essential packages
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    lazygit
    asciiquarium
    neovim
    kitty

    # Camera diagnostic + capture stack. Camera does not work yet on
    # mobile-nixos enchilada (kernel 6.4 has no IMX519/IMX376/IMX371
    # sensor drivers — those landed in pmOS's 6.14-based fork). These
    # tools are here so we can probe media topology once the kernel
    # is bumped.
    libcamera
    v4l-utils
    megapixels
  ];

  # Audio: PipeWire is too quiet on this device, use PulseAudio instead
  # Make sure to select "Speakers Output" in settings
  services.pipewire.enable = lib.mkForce false;
  services.pulseaudio.enable = true;

  system.stateVersion = "25.11";
}
