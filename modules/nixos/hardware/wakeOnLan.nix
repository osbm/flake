{
  lib,
  config,
  ...
}:
let
  cfg = config.osbmModules.hardware.wakeOnLan;
in
{
  config = lib.mkIf cfg.enable {
    # Match by MAC: interface names change when PCI devices are added or removed.
    systemd.network.links."40-wol" = {
      matchConfig.PermanentMACAddress = cfg.macAddress;
      linkConfig = {
        # Only the first matching .link applies, so repeat systemd's default policies.
        NamePolicy = "keep kernel database onboard slot path";
        MACAddressPolicy = "persistent";
        WakeOnLan = "magic";
      };
    };
  };
}
