{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../../modules/nixos
    ./raspberry-pi-5.nix
  ];

  # "kernelboot" (the Pi 5 default) copies the current generation's kernel
  # AND initrd to /boot/firmware on every switch. Not the generational
  # "kernel" loader: it keeps a full kernel+initrd+dtbs+overlays copy per
  # generation, and pochita's FIRMWARE partition is only 128M.
  boot.loader.raspberry-pi.bootloader = "kernelboot";

  osbmModules = {
    hardware.systemd-boot.enable = false; # Raspberry Pi firmware boots the kernel directly
    familyUser.enable = true;
    services = {
      syncthing.enable = true;
      ttyd.enable = true;

      # Monitoring stack
      ntfy = {
        enable = true;
        baseUrl = "http://pochita.curl-boga.ts.net:2586";
        behindProxy = false;
      };
      healthcheck = {
        enable = true;
        target = "http://apollo.curl-boga.ts.net:9100/metrics";
      };
      loki.enable = true;
      grafana.enable = true;
      # private nix binary cache (ymir + github ci), public url is proxied by apollo
      atticd = {
        enable = true;
        domain = "attic-pochita.osbm.dev";
        environmentFile = config.age.secrets.attic-env.path;
      };
      # Backup client - pulls full backup from apollo
      backup-client = {
        enable = true;
        backups = {
          apollo-full = {
            remoteHost = "apollo"; # Tailscale hostname
            localPath = "/var/backups/apollo";
            fullBackup = true;
          };
        };
      };
    };
    # desktopEnvironment.plasma.enable = true;
    programs.graphical.enable = false;
  };

  # load in initrd, else stage-2 races the /boot/firmware mount and drops to emergency mode
  boot.initrd.kernelModules = [
    "nls_cp437"
    "nls_iso8859-1"
  ];

  age.secrets.attic-env.file = ../../../secrets/attic-env.age;

  zramSwap.enable = true;

  networking.hostName = "pochita";
  networking.networkmanager.enable = true;

  # Tailscale exit node: route tailnet clients out through pochita's home
  # connection. "both" enables IPv4/IPv6 forwarding (server side) while keeping
  # client routing features, since pochita is also a normal tailnet client.
  # The --advertise-exit-node flag already persists in /var/lib/tailscale from
  # `tailscale set`, but declaring it keeps intent explicit and survives re-auth.
  # NOTE: still requires one-time approval in the Tailscale admin console
  # (Machines → pochita → Edit route settings → Use as exit node).
  services.tailscale.useRoutingFeatures = "both";
  services.tailscale.extraUpFlags = [ "--advertise-exit-node" ];

  # log of shame: osbm blamed nix when he wrote "hostname" instead of "hostName"

  environment.systemPackages = [
    # flashrom 1.8.0 fails its cmocka tests on aarch64 (leak check in
    # write_chip tests), hydra has no build of it either. drop the override
    # once cache.nixos.org serves flashrom again.
    (pkgs.raspberrypi-eeprom.override {
      flashrom = pkgs.flashrom.overrideAttrs { doCheck = false; };
    })
  ];

  system.stateVersion = "25.05";
}
