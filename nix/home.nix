# User-level config (home-manager).
{ pkgs, ... }:
{
  home.username = "justas";
  home.homeDirectory = "/Users/justas";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ffmpeg
    fzf
    python3
    ripgrep
    silver-searcher-ng
    yt-dlp
  ];

  programs.fish = {
    enable = true;
    loginShellInit = ''
      # macOS path_helper pushes /usr/bin ahead of Nix; put Nix first again.
      fish_add_path --move --prepend --path $HOME/.nix-profile/bin /etc/profiles/per-user/$USER/bin /run/current-system/sw/bin /nix/var/nix/profiles/default/bin
    '';
    interactiveShellInit = ''
      set -g fish_greeting
      fish_add_path ~/bin ~/.local/bin
      fish_add_path --append /opt/homebrew/bin /opt/homebrew/sbin
    '';
  };

  # Rotate the desktop picture through ../wallpapers every hour and at login.
  launchd.agents.wallpaper = {
    enable = true;
    config = {
      ProgramArguments = [
        "${pkgs.writeShellScript "rotate-wallpaper" ''
          current=$(${pkgs.desktoppr}/bin/desktoppr 0 2>/dev/null)
          next=$(find ${../wallpapers} -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.heic' \) \
            | grep -vxF "$current" | sort -R | head -n 1)
          [ -n "$next" ] && exec ${pkgs.desktoppr}/bin/desktoppr "$next"
        ''}"
      ];
      RunAtLoad = true;
      StartInterval = 3600;
    };
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings.user = {
      name = "Justas Stankevicius";
      email = "juuuuuustas@gmail.com";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = [ pkgs.vimPlugins.fzf-lua ];
    initLua = builtins.readFile ./nvim.lua;
  };

  programs.ghostty = {
    enable = true;
    package = null; # installed as a Homebrew cask
    settings = {
      shell-integration = "fish";
      font-family = "Comic Code Ligatures";
      font-thicken = true;
      font-size = 20;
      cursor-style = "block";
      cursor-style-blink = true;

      # Solarized Light
      background = "#fdf6e3";
      foreground = "#657b83";
      cursor-color = "#657b83";
      cursor-text = "#fdf6e3";
      selection-background = "#eee8d5";
      selection-foreground = "#586e75";
      palette = [
        "0=#073642" "1=#dc322f" "2=#859900" "3=#b58900"
        "4=#268bd2" "5=#d33682" "6=#2aa198" "7=#eee8d5"
        "8=#002b36" "9=#cb4b16" "10=#586e75" "11=#657b83"
        "12=#839496" "13=#6c71c4" "14=#93a1a1" "15=#fdf6e3"
      ];
    };
  };
}
