{ inputs, ... }:
{
  flake-file.inputs = {
    niri-flake = {
      # url = "github:sodiboo/niri-flake";
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    luciole.url = "github:noctalia-dev/luciole";
  };

  # Add binary cache for niri
  flake.aspects.caches = {
    nixos.nix.settings = {
      substituters = [
        # "https://niri.cachix.org"
        "https://niri-epireyn.cachix.org"
        "https://noctalia.cachix.org"
      ];
      trusted-public-keys = [
        # "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
        "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };
  };

  flake.aspects.niri = {
    description = ''
      Enable the Niri window manager with Noctalia shell.
    '';

    nixos =
      { pkgs, lib, ... }:
      {
        imports = [
          inputs.niri-flake.nixosModules.niri
          inputs.noctalia-greeter.nixosModules.default
          inputs.luciole.nixosModules.default
        ];

        networking.networkmanager.enable = true;
        hardware.bluetooth.enable = true;
        services.power-profiles-daemon.enable = true;
        services.upower.enable = true;
        services.gvfs.enable = true;

        programs.noctalia-greeter.enable = true;
        programs.niri.enable = true;
        programs.luciole.enable = true;

        # Wayland Environment Fixes
        environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron

        # Services for noctalia calendar / gnome calendar with external calendars
        programs.dconf.enable = true;
        services.gnome.evolution-data-server.enable = true;
        services.gnome.gnome-online-accounts.enable = true;
        services.gnome.gnome-keyring.enable = true;

        environment.systemPackages = with pkgs; [
          # Enable XWayland support
          xwayland-satellite

          # Enable gnome-calendar
          gnome-calendar

          # Commandline dialogs
          zenity
        ];

        # Use GNOME polkit instead of kde
        systemd.user.services.niri-flake-polkit.enable = false;
        systemd.user.services.polkit-gnome-authentication-agent-1 = {
          description = "polkit-gnome-authentication-agent-1";
          wantedBy = [ "graphical-session.target" ];
          wants = [ "graphical-session.target" ];
          after = [ "graphical-session.target" ];
          serviceConfig = {
            Type = "simple";
            ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 10;
          };
        };

        # Enable luciole as file picker
        xdg.portal = {
          enable = true;
          extraPortals = [
              inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
              pkgs.xdg-desktop-portal-gtk
          ];
          config = {
            common = {
              default = [ "gtk" ];
              "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };

            # Override niri's niri-portals.conf with its defaults + luciole
            niri = {
              default = [ "gnome" "gtk" ];
              "org.freedesktop.impl.portal.Access" = [ "gtk" ];
              "org.freedesktop.impl.portal.Notification" = [ "gtk" ];
              "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
              "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
            };
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        imports = [
          inputs.noctalia.homeModules.default
        ];

        disabledModules = [ "programs/noctalia" ];

        # Enable zathura for PDFs
        programs.zathura.enable = true;

        # Enable Yazi for file management
        programs.yazi = {
          enable = true;
          enableNushellIntegration = true;
          shellWrapperName = "y";
        };

        # Enable Noctalia shell and the systemd service
        programs.noctalia = {
          enable = true;
        };

        # Configure Niri settings
        programs.niri.settings = {
          # Disable hot corners
          gestures.hot-corners = {
            top-left = false;
            top-right = false;
            bottom-left = false;
            bottom-right = false;
          };

          # Enable compose key on capslock
          input.keyboard.xkb.options = "compose:caps";

          # Force eDP-1 to 0,0 if it exists (this is the laptop monitor)
          outputs."eDP-1".position = {
            x = 0;
            y = 0;
          };

          spawn-at-startup = [
            {
              command = [
                "noctalia" # Spawn Noctalia on startup
              ];
            }
          ];

          window-rules = [
            {
              matches = [ { app-id = ".*"; } ];
              geometry-corner-radius = {
                top-left = 20.0;
                top-right = 20.0;
                bottom-left = 20.0;
                bottom-right = 20.0;
              };
              clip-to-geometry = true;
            }
            {
              matches = [
                {
                  app-id = "steam";
                  title = "^notificationtoasts_\\d+_desktop$";
                }
              ];
              default-floating-position = {
                x = 10;
                y = 10;
                relative-to = "bottom-right";
              };
            }
          ];
        };
      };
  };
}
