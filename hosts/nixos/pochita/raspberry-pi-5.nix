# Raspberry Pi 5 board support via nixos-raspberrypi, shared by pochita and
# pochita-sd. Replaces the archived nix-community/raspberry-pi-nix, whose
# firmware service only refreshed /boot/firmware/initrd when the kernel store
# path changed: pochita kept booting a May-2026 scripted initrd under newer
# generations until nixpkgs' Nov-5 systemd-initrd stage 2 broke module
# loading (no tun → no tailscale, no firewall, no fan/HDMI drivers).
{ inputs, ... }:
{
  imports = [
    inputs.nixos-raspberrypi.lib.inject-overlays
    inputs.nixos-raspberrypi.nixosModules.trusted-nix-caches
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.base
  ];

  # Take the kernel from nixos-raspberrypi's own package set rather than
  # rebuilding it against our nixpkgs: that one is in their cachix, ours
  # would be a multi-hour emulated kernel build on ymir.
  #
  # Their package set is nixpkgs 26.05, whose kernels lack the `target` and
  # `buildDTBs` attributes that our unstable NixOS modules (and their own
  # bootloader module, which keys off *our* release) read. Graft them on,
  # also through `.override`, which nixos/modules/system/boot/kernel.nix
  # calls on the kernel. Passthru-only: the derivation is unchanged.
  boot.kernelPackages =
    let
      withAttrs =
        k:
        k
        // {
          target = "Image";
          buildDTBs = true;
          override = args: withAttrs (k.override args);
        };
    in
    inputs.nixos-raspberrypi.legacyPackages.aarch64-linux.linuxPackages_rpi5.extend (
      _: super: { kernel = withAttrs super.kernel; }
    );

  # The vendor kernel has no tpm-crb module
  boot.initrd.systemd.tpm2.enable = false;
}
