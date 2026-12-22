{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.osbmModules;
in
{
  config = lib.mkMerge [
    # Plasma Desktop Environment
    (lib.mkIf cfg.desktopEnvironment.plasma.enable {

      services = {
        xserver.enable = true;
        displayManager.sddm.enable = true;
        displayManager.sddm.wayland.enable = true;
        desktopManager.plasma6.enable = true;
        printing.enable = true;
        printing.drivers = [
          # L3250 is ESC/P-R v1; escpr2 ships no PPD for it
          pkgs.epson-escpr
          pkgs.epson-escpr2
        ];
        # plasma enables this by default; its udev hook re-runs on every
        # switch, finds the queue already configured and exits 1
        system-config-printer.enable = false;
      };

      # Scanner support (Epson L3250)
      hardware.sane = {
        enable = true;
        extraBackends = [ pkgs.epsonscan2 ];
      };
      users.users.${config.osbmModules.defaultUser}.extraGroups = [
        "scanner"
        "lp"
      ];

      environment = {
        plasma6.excludePackages = with pkgs.kdePackages; [
          kate
          konsole
          yakuake
          krunner # fuckass program keeps opening
        ];
        systemPackages = with pkgs; [
          alacritty
          ghostty
          mpv
          kitty
          qbittorrent
          anki
          kdePackages.skanpage # scanner app
          # element-desktop # TODO: add another matrix client
          teams-for-linux
        ];
        sessionVariables.NIXOS_OZONE_WL = "1";
      };
    })

    # GNOME Desktop Environment
    (lib.mkIf cfg.desktopEnvironment.gnome.enable {

      # Enable GNOME Desktop Environment
      services = {
        xserver.enable = true;
        desktopManager.gnome.enable = true;
        displayManager.gdm.enable = true;
        gnome.gnome-keyring.enable = true;
      };

      # Enable dconf for GNOME settings
      programs.dconf.enable = true;

      # Remove unwanted GNOME applications
      environment.gnome.excludePackages = with pkgs; [
        baobab # disk usage analyzer
        cheese # photo booth
        eog # image viewer
        epiphany # web browser
        simple-scan # document scanner
        totem # video player
        yelp # help viewer
        evince # document viewer
        file-roller # archive manager
        geary # email client
        seahorse # password manager
        gnome-calculator
        gnome-calendar
        gnome-characters
        gnome-clocks
        gnome-contacts
        gnome-font-viewer
        gnome-logs
        gnome-maps
        gnome-music
        gnome-screenshot
        gnome-system-monitor
        gnome-weather
        gnome-disk-utility
        pkgs.gnome-connections
      ];

    })

    # Plasma Mobile: phone shell (artemis). SDDM logs straight in; the
    # shell's own lock screen (PIN pad) guards the session.
    (lib.mkIf cfg.desktopEnvironment.plasmaMobile.enable {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager = {
          sddm.enable = true;
          sddm.wayland.enable = true;
          sessionPackages = [ pkgs.kdePackages.plasma-mobile ];
          defaultSession = "plasma-mobile";
          autoLogin = {
            enable = true;
            user = cfg.defaultUser;
          };
        };
      };

      # auto-rotation and the ambient light sensor
      hardware.sensor.iio.enable = true;

      environment = {
        plasma6.excludePackages = with pkgs.kdePackages; [
          kate
          konsole
          krunner
        ];
        systemPackages = with pkgs.kdePackages; [
          plasma-mobile
          plasma-settings # mobile settings app
          plasma-keyboard # on-screen keyboard
          plasma-dialer
          spacebar # SMS
          qmlkonsole # terminal
          angelfish # browser
          kclock
          kweather
        ];
      };
    })

    # Phosh: phone shell (artemis). No display manager: the phosh service
    # owns the seat and shows its own lock screen.
    (lib.mkIf cfg.desktopEnvironment.phosh.enable {
      services.desktopManager.phosh = {
        enable = true;
        user = cfg.defaultUser;
        group = "users";
      };
      services.gnome.gnome-keyring.enable = true;
      programs.dconf.enable = true;
      # the phosh module picks ibus (its on-screen keyboard needs it) but
      # leaves the input method switched off
      i18n.inputMethod.enable = true;

      # dialer. No SMS app yet: chatty pulls in olm, which nixpkgs marks
      # insecure and refuses to evaluate.
      programs.calls.enable = true;
      environment.systemPackages = [ pkgs.gnome-console ];

      # calls is not in the binary cache for aarch64, and its test suite runs
      # bwrap, which cannot create a user namespace inside the nix sandbox
      nixpkgs.overlays = [
        (_final: prev: {
          calls = prev.calls.overrideAttrs { doCheck = false; };
        })
      ];
    })

    # niri desktop environment
    (lib.mkIf cfg.desktopEnvironment.niri.enable {
      # is this it?
      programs.niri.enable = true;
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
      };
      environment.systemPackages = with pkgs; [
        awww
        fuzzel
        xhost # needed for running X11 GUI apps with sudo via xwayland-satellite
      ];

      # XWayland satellite service for X11 app support
      systemd.user.services.xwayland-satellite = {
        description = "Xwayland outside Wayland";
        bindsTo = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        environment.DISPLAY = ":0";
        serviceConfig = {
          Type = "notify";
          NotifyAccess = "all";
          ExecStart = "${pkgs.xwayland-satellite}/bin/xwayland-satellite";
          StandardOutput = "journal";
          Restart = "on-failure";
        };
      };
    })

    # Hyprland desktop environment
    (lib.mkIf cfg.desktopEnvironment.hyprland.enable {
      programs.hyprland.enable = true;
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
      };
      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    })

    # Common settings for any desktop environment
    (lib.mkIf (!cfg.desktopEnvironment.none) {
      # Enable X11 keymap
      services.xserver.xkb = {
        layout = lib.mkDefault "us";
        variant = lib.mkDefault "";
      };
    })
  ];
}
