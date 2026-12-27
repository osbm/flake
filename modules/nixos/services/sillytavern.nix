{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.osbmModules.services.sillytavern;
  stCfg = config.services.sillytavern;
  # apollo's nginx proxies sillytavern.osbm.dev -> ymir.curl-boga.ts.net:8045
  # (see nginx.nix)
  port = 8045;

  overrides = (pkgs.formats.yaml { }).generate "sillytavern-overrides.yaml" {
    inherit port;
    listen = true;
    browserLaunch.enabled = false;
    # open to every tailnet device: the firewall rule below and the nginx
    # vhost already keep everyone else out. without a whitelist or password
    # sillytavern refuses to start unless securityOverride is set
    whitelistMode = false;
    securityOverride = true;
    # only the domain (plus localhost/ips), against dns rebinding
    hostWhitelist = {
      enabled = true;
      hosts = [ "sillytavern.osbm.dev" ];
    };
    # logs straight in until a password is set in the UI, then asks for it
    enableUserAccounts = true;
  };

  # config.yaml is a read-only store symlink and sillytavern tries to write
  # missing keys back into it, so hand it a complete file: upstream defaults
  # with the overrides on top
  configFile = pkgs.runCommand "sillytavern-config.yaml" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
    yq eval-all 'select(fileIndex == 0) * select(fileIndex == 1)' \
      ${stCfg.package}/lib/node_modules/sillytavern/default/config.yaml \
      ${overrides} > $out
  '';
in
{
  config = lib.mkIf cfg.enable {
    services.sillytavern = {
      enable = true;
      # the module puts this in a tmpfiles rule, which only accepts a string
      configFile = "${configFile}";
    };

    # the unit only sees the /var/lib symlink path, so it would not restart
    # by itself when the config changes
    systemd.services.sillytavern.restartTriggers = [ configFile ];

    # reachable from the tailnet only (apollo's nginx is the client)
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ port ];
  };
}
