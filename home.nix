{
  pkgs,
  lib,
  config,
  nixgl,
  helix-fork,
  ...
}:
{
  targets.genericLinux.nixGL = {
    packages = nixgl.packages;
    defaultWrapper = "mesa";
    installScripts = [ "mesa" ];
  };

  home = {
    packages = with pkgs; [
      home-manager
      nixfmt
      tig
      ripgrep
      ncdu
      nono
    ];

    username = "user";
    homeDirectory = "/home/user";

    stateVersion = "26.05";

    sessionVariables = {
      LESS = "-SFXR --mouse";
    };
  };

  home.file.".tigrc".source = ./resources/tigrc;

  home.activation = {
    piPostSwitch = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${config.home.profileDirectory}/bin/pi update --extensions
    '';
  };

  programs = {
    fzf = {
      enable = true;
    };

    git = {
      enable = true;
    };

    helix = {
      enable = true;
      package = helix-fork.packages.${pkgs.stdenv.hostPlatform.system}.helix;
      defaultEditor = true;
      settings.theme = "github_dark_high_contrast";
      settings.editor.auto-pairs = false;
      settings.editor.cursor-shape = {
        normal = "terminal-block";
        insert = "terminal-block";
        select = "terminal-block";
      };
    };

    difftastic = {
      enable = true;
      git = {
        enable = true;
      };
    };

    bash = {
      enable = true;
      shellAliases = {
        "ls" = "ls --color=auto";
      };
      bashrcExtra = ''
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      '';
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    starship = {
      enable = true;
    };

    pi-coding-agent = {
      enable = true;

      # Pi needs to be able to write to `settings.json`, so we keep it mutable.
      # `home-manager switch` re-applies the default settings.
      mutableSettings = true;

      # Pi needs git and Node.js to install extensions.
      extraPackages = with pkgs; [
        nodejs
        git
      ];

      models = {
        providers.radiance = {
          baseUrl = "http://localhost:8000/v1";
          api = "openai-completions";
          apiKey = "unused";

          models = [
            {
              id = "qwen4-35b-a3b";
              name = "qwen4-35b-a3b (radiance)";
              reasoning = true;
              thinkingLevelMap = {
                "off" = "off";
                "minimal" = null;
                "low" = "low";
                "medium" = null;
                "high" = "high";
                "xhigh" = "xhigh";
              };
              input = [
                "text"
                "image"
              ];
              contextWindow = 200000;
              maxTokens = 32768;
            }
            {
              id = "qwen3.8-27b";
              name = "qwen3.8-27b (radiance)";
              reasoning = true;
              thinkingLevelMap = {
                "none" = "none";
                "minimal" = null;
                "low" = "low";
                "medium" = "medium";
                "high" = null;
                "xhigh" = "xhigh";
              };
              input = [
                "text"
                "image"
              ];
              contextWindow = 200000;
              maxTokens = 32768;
            }
          ];
        };
      };

      settings = {
        defaultProvider = "radiance";
        defaultModel = "qwen4-35b-a3b";
        packages = [ "npm:@demigodmode/pi-web-agent@1.18.1" ];
      };
    };

    ghostty = {
      enable = true;
      package = config.lib.nixGL.wrap pkgs.ghostty;
      settings = {
        theme = "GitHub Dark High Contrast";

        custom-shader = "${./resources/cursor_blaze.glsl}";
        custom-shader-animation = "always";

        cursor-text = "cell-background";
        cursor-color = "cell-foreground";
        cursor-style = "block";
        shell-integration-features = "no-cursor";

        async-backend = "epoll";
      };
    };
  };

  xdg = {
    enable = true;
    dataFile."applications/com.mitchellh.ghostty.desktop".source =
      "${pkgs.ghostty}/share/applications/com.mitchellh.ghostty.desktop";
  };
}
