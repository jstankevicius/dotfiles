# User-level config (home-manager).
{ pkgs, ... }:
let
  onePasswordAgent = "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";
  sshKey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDlO42UhHAKoxXN7ek6V1uMPjCW8uIqeghGFM4Xq/bw8X+f80YLcQD86Mf0acKwQvkKmSloKO+jPohtc6A39s9ErSR/DXUuY+PsPlkDeWxKKPG4/SH6wxRy9l79EpN+mic2tInR532boBOJ3CcufzTGQydenlKf8Qcr4101f0HwDv1ZZqMwGF+qYx3F6P9UO1ZoYkvIRz4BluB8D97thJW2Ht0tfpRLXiJfHyoHikClzNUqcawiYwD0KSADJi9KQEWii/9xL+U4t9qcW0onZcUEhftjGOTeBwhiHKrwmrXnROuwB162NMy1S3BK24zcjwKK/A9INogwCTEXNk0ZMOdwhBpVoLN/KJfU9u//4eTChJK3/7XCxeujlTNfxbxFbB8ITOfGQTzrMg1x4Ztun4TpIJB2nItnkm0XfrF8nTwZoohl36bsZDw/6nx6LHNR/jYw945raZYeTVxx0RokEQMc1QU7frjN1RDP75PrDWXDJSK7i1P9KPn73fQy6gX+t10=";
in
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

  # SSH keys live in 1Password; its agent serves them.
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        IdentityAgent = "\"${onePasswordAgent}\"";
        GSSAPIAuthentication = "no";
      };
    };
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    # Commits are signed with the SSH key through 1Password.
    signing = {
      format = "ssh";
      key = sshKey;
      signByDefault = true;
      signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
    };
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
