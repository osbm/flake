{
  imports = [
    ./atticd.nix
    ./backup-client.nix
    ./backup-server.nix
    ./ollama.nix
    ./sillytavern.nix
    ./openssh.nix
    ./forgejo.nix
    ./glance.nix
    ./hermes.nix
    ./activitywatch.nix
    ./hledger.nix
    ./wger.nix
    ./hydra.nix
    ./immich.nix
    ./jellyfin.nix
    ./mailserver.nix
    ./nginx.nix
    ./paperless.nix
    ./ntfy.nix
    ./node-exporter.nix
    ./prometheus.nix
    ./loki.nix
    ./grafana
    ./alloy.nix
    ./vault-backup.nix
    ./healthcheck.nix
    ./radicale.nix
    ./syncthing.nix
    ./anki-sync-server.nix
    ./jp.nix
    ./tailscale.nix
    ./ttyd.nix
    ./vaultwarden.nix

    # custom services
    ./system-logger
    ./wanikani-fetch-data
    ./wanikani-stats

  ];
}
