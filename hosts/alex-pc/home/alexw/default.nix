{ pkgs, lib, ... }:

{
  imports = [
    ./spicetify.nix
  ];

  home = {
    username = "alexw";
    homeDirectory = "/home/alexw";

    #packages = with pkgs; [];

    file = {
      ".local/share/lutris/runners/proton/GE-Proton" = {
        source = pkgs.proton-ge-bin.steamcompattool;
      };
      ".config/heroic/tools/proton/GE-Proton" = {
        source = pkgs.proton-ge-bin.steamcompattool;
      };
    };

    sessionVariables = {
      MANGOHUD = "1";
    };

    stateVersion = "23.11";
  };

  programs = {
    # Development
    bash.enable = true;
    vscode.enable = true;
    zed-editor = {
      enable = true;

      extensions = [
        "nix"
        "toml"
        "rust"
      ];

      userSettings = {
        load_direnv = "shell_hook";
        theme = {
          mode = "system";
          dark = "One Dark";
          light = "One Light";
        };
        lsp = {
          nix = {
            binary = {
              path_lookup = true;
            };
          };
          nil.binary.path = true;
          nixd.binary.path_lookup = true;
        };
        hour_format = "hour24";
      };
    };

    direnv = {
      enable = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
    };

    home-manager.enable = true;
  };
}
