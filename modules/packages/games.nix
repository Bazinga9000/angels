{ inputs, ... }:
{
  flake-file.inputs.bizhawk = {
    url = "github:TASEmulators/BizHawk";
    flake = false;
  };

  flake-file.inputs.hytale-launcher = {
    url = "github:TNAZEP/HytaleLauncherFlake";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake-file.inputs.hyprism = {
    url = "github:hyprismteam/Hyprism?dir=Packaging/linux/flake";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects =
    { aspects, ... }:
    {
      games = {
        description = ''
          Games and other fun things
        '';
        includes = with aspects; [ baz9k ];

        # TODO: declaratively declare a-solitaire-mystery and sm64 and balatro files here

        homeManager =
          { pkgs, ... }:
          {
            home.packages = with pkgs; [
              a-solitaire-mystery # Hempuli's 30 Solitaire Variants
              archipelago # Archipelago multiworld randomizer client
              astroterm # Terminal planetarium
              asciiquarium # Command line ASCII acquarium
              cambridge # Cambridge Stacker
              cbonsai # Command line bonsai trees
              celeste64 # Celeste 64 - Fragments of the Mountain
              cockatrice # MTG Client
              deadlock-mod-manager # Deadlock Mod Manager
              godot # Godot Game Engine
              inputs.hyprism.packages.x86_64-linux.hyprism # Hytale
              jugglinglab # Juggling Lab
              magicseteditor-all # MSE incl. non-Magic Templates
              mvlo-modloader # Mario VS. Luigi Online Mod-Loader
              nsmb-mariovsluigi # NSMB Mario VS. Luigi reimplementation
              # pvzge # PvZ2 Gardendless - upstream repo is inaccessible: https://github.com/Gzh0821/pvzg_site/issues/515
              olympus # Celeste Mod Manager
              sm64coopdx # Mario 64 Port
              xivlauncher # Final Fantasy XIV

              # Bizhawk Emulator
              (import inputs.bizhawk {
                inherit system;
              }).emuhawk-latest-bin

              # Minecraft
              (prismlauncher.override {
                jdks = [
                  temurin-bin-8
                  temurin-bin-17
                  temurin-bin-21
                  temurin-bin-25
                ];
              })
            ];
          };
      };
    };
}
