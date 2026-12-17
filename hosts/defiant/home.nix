{ lib, pkgs, pkgs-unstable, ... }:

{
  home.username = "craig";
  home.homeDirectory = "/home/craig";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    google-chrome
    firefox
    calibre
    sirikali
    proton-vpn
    libreoffice-qt

    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.caskaydia-cove # Cascadia Code
    nerd-fonts.iosevka

    corefonts
    vista-fonts
  ];

  # Git
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Craig Walsh";
        email = "319043+cmwalsh@users.noreply.github.com";
      };
      init.defaultBranch = "main";
    };
  };

  # Zed editor
  programs.zed-editor = {
    enable = true;
    package = pkgs-unstable.zed-editor;

    userSettings = {
      telemetry = {
        metrics = false;
        diagnostics = false;
      };
    };
  };

  # Fish shell
  programs.fish = {
    enable = true;
    functions.fish_greeting = "";
  };

  # Starship prompt
  programs.starship = let
    icon = code: builtins.fromJSON ''"\u${code}"'';
  in
  {
    enable = true;
    enableFishIntegration = true;

    settings = {
      format = lib.concatStrings [
        "$username"
        "@"
        "$hostname"
        " "
        "$directory"
        "$git_branch"
        "$git_status"
        "$nix_shell"
        "\${custom.svelte}"
        "$nodejs"
        "$python"
        "$golang"
        "$character"
      ];

      directory = {
        # Show the full path rather than abbreviating parent directories.
        truncation_length = 0;
        truncate_to_repo = false;
      };

      username = {
        show_always = true;
        format = "[$user]($style)";
      };

      hostname = {
        ssh_only = false;
        format = "[$hostname]($style)";
      };

      nix_shell = {
        symbol = "${icon "f313"} ";   # nf-linux-nixos
        format = "[$symbol]($style)";
        style = "bold blue";
      };

      nodejs = {
        symbol = "${icon "e718"} ";   # nf-dev-nodejs_small
        format = "[$symbol($version )]($style)";
        style = "bold green";
      };

      python = {
        symbol = "${icon "e73c"} ";   # nf-dev-python
        format = "[$symbol($version )]($style)";
        style = "bold yellow";
      };

      golang = {
        symbol = "${icon "e627"} ";   # nf-seti-go
        format = "[$symbol($version )]($style)";
        style = "bold cyan";
      };

      custom.svelte = {
        detect_files = [ "svelte.config.js" "svelte.config.ts" ];
        symbol = "${icon "e697"} ";   # nf-seti-svelte
        format = "[$symbol]($style)";
        style = "bold #ff3e00";
      };
    };
  };

  # Ghostty
  programs.ghostty = {
    enable = true;

    settings = {
      theme = "Japanesque";
      font-family = "JetBrainsMono Nerd Font";
      term = "xterm-256color";
      window-width = 120;
      window-height = 40;
    };
  };

  # Setup connection to libvirt
  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };

  # Enable fontconfig discovery so fonts installed via `home.packages` (e.g.
  # the Nerd Font below) are picked up by Ghostty and other apps.
  fonts.fontconfig.enable = true;

  # Let Home Manager manage and version these files
  programs.home-manager.enable = true;
}
