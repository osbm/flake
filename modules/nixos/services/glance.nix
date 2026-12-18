{
  lib,
  config,
  ...
}:
{
  config = lib.mkMerge [
    (lib.mkIf config.osbmModules.services.glance.enable {
      services.glance = {
        enable = true;
        openFirewall = true;
        settings = {
          server = {
            port = 3838;
            host = "0.0.0.0";
          };
          branding = {
            # stolen from notohh/snowflake but i love it so much
            custom-footer = "<b><p>ᓚᘏᗢ</p></b>";
          };
          pages = [
            {
              columns = [
                {
                  size = "small";
                  widgets = [
                    { type = "calendar"; }
                    {
                      type = "bookmarks";
                      groups = [
                        {
                          title = "My Profiles";
                          same-tab = true;
                          color = "200 50 50";
                          links = [
                            {
                              title = "GitHub";
                              url = "https://github.com/osbm";
                            }
                            {
                              title = "Gitlab";
                              url = "https://gitlab.com/osbm";
                            }
                            {
                              title = "Crates.io";
                              url = "https://crates.io/users/osbm";
                            }
                            {
                              title = "HuggingFace";
                              url = "https://huggingface.co/osbm";
                            }
                            {
                              title = "Bluesky";
                              url = "https://bsky.app/profile/osbm.dev";
                            }
                            {
                              title = "Docker Hub";
                              url = "https://hub.docker.com/u/osbm";
                            }
                            {
                              title = "Kaggle";
                              url = "https://www.kaggle.com/osmanf";
                            }
                          ];
                        }
                        {
                          title = "Documents";
                          links = [
                            {
                              title = "Nixos Search";
                              url = "https://search.nixos.org";
                            }
                          ];
                        }
                      ];
                    }
                  ];
                }

                {
                  size = "full";
                  widgets = [
                    {
                      type = "search";
                      search-engine = "google";
                      bangs = [
                        {
                          title = "youtube";
                          shortcut = "!yt";
                          url = "https://www.youtube.com/results?search_query={QUERY}";
                        }
                        {
                          title = "nixpkgs";
                          shortcut = "!np";
                          url = "https://search.nixos.org/packages?channel=unstable&query={QUERY}";
                        }
                        {
                          title = "nixos";
                          shortcut = "!no";
                          url = "https://search.nixos.org/options?channel=unstable&query={QUERY}";
                        }
                      ];
                    }
                    {
                      cache = "1m";
                      sites = [
                        {
                          icon = "sh:forgejo";
                          title = "Forgejo";
                          url = "https://git.osbm.dev";
                        }
                        {
                          icon = "sh:bitwarden";
                          title = "Bitwarden Vault";
                          url = "https://bitwarden.osbm.dev";
                        }
                        {
                          icon = "sh:immich";
                          title = "Immich";
                          url = "https://immich.osbm.dev";
                        }
                        {
                          # no hledger logo in any icon set glance can load
                          icon = "mdi:scale-balance";
                          title = "hledger";
                          url = "https://hledger.osbm.dev";
                        }
                        {
                          icon = "sh:open-webui";
                          title = "Open WebUI";
                          url = "https://openwebui.osbm.dev";
                        }
                        {
                          # no ActivityWatch logo in any icon set either
                          icon = "mdi:monitor-eye";
                          title = "ActivityWatch";
                          url = "https://aw.osbm.dev";
                        }
                        {
                          icon = "sh:wger";
                          title = "wger";
                          url = "https://wger.osbm.dev";
                        }
                        {
                          icon = "sh:ntfy";
                          title = "Ntfy";
                          url = "https://ntfy.osbm.dev";
                        }
                        {
                          icon = "sh:ntfy";
                          title = "Ntfy (Pochita)";
                          url = "http://pochita.curl-boga.ts.net:2586";
                        }
                        {
                          icon = "sh:radicale";
                          title = "Radicale";
                          url = "https://cal.osbm.dev";
                        }
                        {
                          icon = "sh:paperless-ngx";
                          title = "Paperless";
                          url = "https://paperless.osbm.dev";
                        }
                        {
                          icon = "si:json";
                          title = "Wanikani Stats";
                          url = "https://wanikani-stats.osbm.dev";
                        }
                        {
                          icon = "si:duolingo";
                          title = "JP";
                          url = "https://jp.osbm.dev";
                        }
                        {
                          icon = "si:anthropic";
                          title = "Hermes";
                          url = "https://hermes.osbm.dev";
                        }
                        {
                          icon = "si:anthropic";
                          title = "Hermes Chat";
                          url = "https://chat.osbm.dev";
                          # websocket-first UI; bare GET answers 501 when alive
                          alt-status-codes = [ 501 ];
                        }
                        {
                          icon = "si:anki";
                          title = "Anki Sync";
                          url = "https://anki.osbm.dev";
                          # the sync server has no web UI; a bare GET on /
                          # returns 404 when it's up, so count that as healthy
                          alt-status-codes = [ 404 ];
                        }
                        {
                          icon = "sh:dovecot";
                          title = "Mail";
                          url = "https://mail.osbm.dev";
                          # no webmail; the vhost only exists for the ACME
                          # cert, so 404 means nginx + cert are alive
                          alt-status-codes = [ 404 ];
                        }
                        {
                          icon = "sh:grafana";
                          title = "Grafana";
                          url = "http://pochita.curl-boga.ts.net:3000";
                        }
                        {
                          icon = "sh:grafana";
                          title = "Grafana (Public)";
                          url = "https://grafana.osbm.dev";
                        }
                      ];
                      title = "Services";
                      type = "monitor";
                    }
                    {
                      cache = "1m";
                      title = "Syncthing";
                      type = "monitor";
                      sites = [
                        {
                          title = "pochita";
                          url = "https://pochita.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "ymir";
                          url = "https://ymir.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "artemis";
                          url = "https://artemis.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "tartarus";
                          url = "https://tartarus.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "ares";
                          url = "https://ares.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "wallfacer";
                          url = "https://wallfacer.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "apollo";
                          url = "https://apollo.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "puck";
                          url = "https://puck.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                        {
                          title = "luoji";
                          url = "https://luoji.sync.osbm.dev";
                          icon = "si:syncthing";
                        }
                      ];
                    }
                    {
                      # browser terminals (ttyd): one per host with
                      # osbmModules.services.ttyd.enable, fronted by the
                      # *.term.osbm.dev vhost in nginx.nix. tailnet-only, but
                      # glance probes from apollo's own tailnet address
                      cache = "1m";
                      title = "Terminals";
                      type = "monitor";
                      sites = [
                        {
                          title = "apollo";
                          url = "https://apollo.term.osbm.dev";
                          icon = "mdi:console";
                        }
                        {
                          title = "ymir";
                          url = "https://ymir.term.osbm.dev";
                          icon = "mdi:console";
                        }
                        {
                          title = "pochita";
                          url = "https://pochita.term.osbm.dev";
                          icon = "mdi:console";
                        }
                        {
                          title = "tartarus";
                          url = "https://tartarus.term.osbm.dev";
                          icon = "mdi:console";
                        }
                        {
                          title = "ares";
                          url = "https://ares.term.osbm.dev";
                          icon = "mdi:console";
                        }
                        {
                          title = "artemis";
                          url = "https://artemis.term.osbm.dev";
                          icon = "mdi:console";
                        }
                      ];
                    }
                  ];
                }
              ];
              name = "Home";
              content = "Welcome to osbm's home page!";
            }
            {
              name = "Bookmarks";
              columns = [
                {
                  size = "full";
                  widgets = [
                    {
                      type = "bookmarks";
                      groups = [
                        {
                          title = "Japanese Study";
                          links = [
                            {
                              title = "jp (N3 drills)";
                              url = "https://jp.osbm.dev";
                            }
                            {
                              title = "WaniKani";
                              url = "https://www.wanikani.com";
                            }
                            {
                              title = "Jisho";
                              url = "https://jisho.org";
                            }
                            {
                              title = "AnkiWeb";
                              url = "https://ankiweb.net";
                            }
                            {
                              title = "Todaii";
                              url = "https://japanese.todaiinews.com/";
                            }
                            {
                              title = "Sumiuchi";
                              url = "https://sumiuchi.com/";
                            }
                            {
                              title = "Japanese Conjugation Practice";
                              url = "https://baileysnyder.com/jconj/";
                            }
                            {
                              title = "Tae Kim's Guide to Japanese";
                              url = "https://guidetojapanese.org/learn/";
                            }
                          ];
                        }
                        {
                          title = "Japanese YouTube";
                          links = [
                            # learner-oriented
                            {
                              title = "Comprehensible Japanese";
                              url = "https://cijapanese.com";
                            }
                            {
                              title = "Japanese with Shun";
                              url = "https://www.youtube.com/@JapanesewithShun";
                            }
                            {
                              title = "Miku Real Japanese";
                              url = "https://www.youtube.com/@mikurealjapanese";
                            }
                            {
                              title = "Onomappu";
                              url = "https://www.youtube.com/@Onomappu";
                            }
                            # native
                            {
                              title = "Kurzgesagt 日本語";
                              url = "https://www.youtube.com/@kurzgesagt_jp";
                            }
                            {
                              title = "GENKI LABO";
                              url = "https://www.youtube.com/@GENKILABO";
                            }
                            {
                              title = "QuizKnock";
                              url = "https://www.youtube.com/@QuizKnock";
                            }
                            {
                              title = "Kevin's English Room";
                              url = "https://www.youtube.com/@KevinsEnglishRoom";
                            }
                            {
                              # handle not confirmed; search link instead
                              title = "Sumo Food";
                              url = "https://www.youtube.com/results?search_query=二子山部屋+sumo+food";
                            }
                            {
                              title = "HikakinTV";
                              url = "https://www.youtube.com/@HikakinTV";
                            }
                            {
                              title = "Watercolor by Shibasaki";
                              url = "https://www.youtube.com/@WatercolorbyShibasaki";
                            }
                          ];
                        }
                      ];
                    }
                  ];
                }
              ];
            }
          ];
        };
      };
      networking.firewall.allowedTCPPorts = [ config.services.glance.settings.server.port ];
    })
    # if nginx and glance are both enabled, set up a reverse proxy
    (lib.mkIf (config.osbmModules.services.nginx.enable && config.osbmModules.services.glance.enable) {
      services.nginx.virtualHosts."home.osbm.dev" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          proxyPass = "http://localhost:${toString config.services.glance.settings.server.port}";
          proxyWebsockets = true;
        };
      };
    })
  ];
}
