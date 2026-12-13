{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ../pochita/raspberry-pi-5.nix
    inputs.nixos-raspberrypi.nixosModules.sd-image
  ];

  # The installer profile enables ZFS, whose kernel module would come from
  # the borrowed vendor kernel package set and its tools from our nixpkgs
  # (asserted unsupported). Not needed on a rescue card.
  boot.supportedFilesystems.zfs = lib.mkForce false;

  time.timeZone = "America/Chicago";
  users.users.root = {
    initialPassword = "root";
  };
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.osbm = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
    initialPassword = "changeme";
  };

  networking = {
    hostName = "pochita";
  };
  environment.systemPackages = with pkgs; [
    neovim
    git-lfs
    git
    wakeonlan
    htop
    unzip
    zip
    wget
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.settings.trusted-users = [
    "root"
    "osbm"
  ];

  nixpkgs.hostPlatform = "aarch64-linux";

  services.openssh = {
    enable = true;
  };
  system.stateVersion = "25.05";
}
