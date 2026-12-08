# System-level config (nix-darwin).
{ pkgs, lib, self, ... }:
let
  user = "justas";

  # Per-keyboard modifier remaps (System Settings > Keyboard > Modifier Keys).
  # Keys are "vendorID-productID-0"; values are HID usages (0x7000000xx).
  hid = {
    capsLock = 30064771129; # 0x39
    leftCtrl = 30064771296; # 0xE0
    leftAlt = 30064771298; # 0xE2
    leftCmd = 30064771299; # 0xE3
    rightCtrl = 30064771300; # 0xE4
    rightAlt = 30064771302; # 0xE6
    rightCmd = 30064771303; # 0xE7
    noAction = 30064771072; # 0x00
    fnTopCase = 280379760050179;
    fnKeyboard = 1095216660483;
  };
  keyboardRemaps = with hid; {
    # Built-in MacBook keyboard: Caps Lock -> Control, Globe/fn -> nothing.
    "1452-833-0" = [
      { src = capsLock; dst = rightCtrl; }
      { src = fnTopCase; dst = noAction; }
      { src = fnKeyboard; dst = noAction; }
    ];
    # Topre (HHKB/Realforce): PC layout -> Mac, Caps Lock -> Control.
    "2131-326-0" = [
      { src = leftAlt; dst = leftCmd; }
      { src = leftCmd; dst = leftAlt; }
      { src = rightAlt; dst = rightCmd; }
      { src = rightCmd; dst = rightAlt; }
      { src = capsLock; dst = rightCtrl; }
    ];
    # Holtek-based keyboard (vendor 0x04D9).
    "1241-17733-0" = [
      { src = capsLock; dst = leftAlt; }
      { src = rightCtrl; dst = leftCmd; }
      { src = leftCtrl; dst = rightCmd; }
      { src = rightAlt; dst = capsLock; }
      { src = leftAlt; dst = capsLock; }
      { src = rightCmd; dst = rightCtrl; }
      { src = leftCmd; dst = leftCtrl; }
    ];
  };
  remapEntry = { src, dst }:
    "'<dict><key>HIDKeyboardModifierMappingSrc</key><integer>${toString src}</integer><key>HIDKeyboardModifierMappingDst</key><integer>${toString dst}</integer></dict>'";
  writeRemaps = lib.concatStringsSep "\n" (lib.mapAttrsToList (dev: maps:
    "sudo -u ${user} defaults -currentHost write -g com.apple.keyboard.modifiermapping.${dev} -array ${lib.concatMapStringsSep " " remapEntry maps}"
  ) keyboardRemaps);
in
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Keep Lix, which is what this machine was installed with.
  nix.package = pkgs.lix;
  nix.settings.experimental-features = "nix-command flakes";
  nix.settings.trusted-users = [ "root" user ];
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };

  networking.hostName = "wabi";
  networking.computerName = "wabi";
  networking.localHostName = "wabi";

  system.primaryUser = user;
  users.knownUsers = [ user ];
  users.users.${user} = {
    uid = 501;
    home = "/Users/${user}";
    shell = pkgs.fish;
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true; # don't answer pings/probes
  };

  environment.variables.HOMEBREW_NO_ANALYTICS = "1";

  # Puts fish in /etc/shells and sets up the Nix environment for it.
  programs.fish.enable = true;

  # GUI apps stay on Homebrew casks; nix-darwin drives `brew bundle`.
  homebrew = {
    enable = true;
    casks = [
      "1password"
      "citrix-workspace"
      "claude"
      "claude-code"
      "docker-desktop"
      "doxie"
      "firefox"
      "ghostty"
      "google-chrome"
      "logi-options+"
      "parallels"
      "parallels-client"
      "private-internet-access"
      "qbittorrent"
      "signal"
      "steam"
      "tailscale-app"
      "visual-studio-code"
      "vlc"
      "whatsapp"
      "windows-app"
      "zoom"
    ];
    # Remove any formula or cask not listed here, including casks' app data
    # and preferences (brew zap).
    onActivation.cleanup = "zap";
  };

  system.defaults = {
    dock = {
      autohide = true;
      orientation = "left";
      tilesize = 52;
      mineffect = "scale";
      wvous-br-corner = 14; # Quick Note
      persistent-apps = [
        "/System/Applications/System Settings.app"
        "/Applications/1Password.app"
      ];
    };

    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv"; # list view
      NewWindowTarget = "Recents";
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = true;
      ShowRemovableMediaOnDesktop = true;
      FXRemoveOldTrashItems = true;
    };

    NSGlobalDomain = {
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      "com.apple.swipescrolldirection" = false; # natural scrolling off
      _HIHideMenuBar = true;
      AppleScrollerPagingBehavior = true; # click in scroll bar jumps to spot
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticWindowAnimationsEnabled = false;
    };

    menuExtraClock = {
      ShowSeconds = true;
      ShowDayOfWeek = true;
      ShowAMPM = true;
      Show24Hour = false;
    };

    WindowManager = {
      HideDesktop = true;
      EnableTiledWindowMargins = false;
    };

    hitoolbox.AppleFnUsageType = "Do Nothing";

    screencapture.location = "~/Desktop/screenshots";

    # Settings nix-darwin has no typed option for.
    CustomUserPreferences = {
      NSGlobalDomain = {
        AppleEnableSwipeNavigateWithScrolls = false;
        AppleMenuBarVisibleInFullscreen = false;
        NSAutomaticTextCompletionEnabled = false;
      };
      "com.apple.dock"."mcx-expose-disabled" = true; # Mission Control off
    };
  };

  system.activationScripts.postActivation.text = ''
    echo "applying keyboard modifier remaps (take effect after re-login)..."
    sudo -u ${user} mkdir -p /Users/${user}/Desktop/screenshots
    if [ -x /opt/homebrew/bin/brew ]; then sudo -u ${user} /opt/homebrew/bin/brew analytics off; fi
    ${writeRemaps}
  '';

  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;
}
