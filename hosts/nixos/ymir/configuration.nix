{
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../../modules/nixos
  ];

  osbmModules = {
    desktopEnvironment = {
      plasma.enable = true;
      niri.enable = true;
      # hyprland.enable = true; # im insane so i enable every DE
    };
    familyUser.enable = true;
    programs = {
      steam.enable = true;
    };
    emulation.aarch64.enable = true;
    virtualisation.docker.enable = true;
    hardware = {
      hibernation.enable = false;
      wakeOnLan = {
        enable = true;
        macAddress = "04:7c:16:e6:d9:13";
      };
      sound.enable = true;
      nvidia.enable = true;
    };
    services = {
      ollama.enable = true;
      sillytavern.enable = true;
      syncthing.enable = true;
      ttyd.enable = true;

      # Backup client - pulls vaultwarden backup from apollo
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
    i18n.enable = true;
  };

  networking = {
    hostName = "ymir";

    firewall.allowedTCPPorts = [
      8889
      8000
    ];

    networkmanager.enable = true;
  };

  # Plasma and niri both ship mkDefault defaultSession values ("plasma" and
  # "niri"), which collide when both DEs are enabled. Pin Plasma as the login
  # default; niri is still selectable from the session picker.
  services.displayManager.defaultSession = "plasma";

  # services.displayManager.autoLogin = {
  #   enable = true;
  #   user = "osbm";
  # };

  # virtualisation.waydroid.enable = true;

  system.stateVersion = "25.05"; # changing this is a great taboo of the nixos world
}
