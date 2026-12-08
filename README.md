# dotfiles

nix-darwin + home-manager config for `wabi`.

- `flake.nix`: entry point
- `nix/darwin.nix`: system: macOS defaults, keyboard remaps, Homebrew casks, Nix settings
- `nix/home.nix`: user: CLI packages, fish, git, neovim, ghostty
- `nix/nvim.lua`: neovim config (inlined into init.lua)
- `wallpapers/`: desktop pictures, rotated hourly by a launchd agent in `nix/home.nix`.
  To add one: drop it in, `git add` it (flakes only see tracked files), and switch.

## Fresh Mac

Before wiping the old Mac: import `~/.ssh/id_rsa` into 1Password (New Item → SSH Key → import).

During Setup Assistant:

- FileVault: **on**
- Siri: **off**
- Share Mac analytics / crash data with Apple and developers: **off**
- Location Services: your call

Then:

1. Install Xcode CLI tools: `xcode-select --install`
2. Install Lix: `curl -sSf -L https://install.lix.systems/lix | sh -s -- install`
3. Install Homebrew (for casks): see https://brew.sh
4. `git clone https://github.com/jstankevicius/dotfiles ~/dotfiles`
5. First run: `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#wabi`
6. Log out and back in (login shell, keyboard remaps, menu bar).
7. Reinstall the Comic Code font into `~/Library/Fonts` by hand (commercial font, not in this repo).
8. 1Password → Settings → Developer: turn on **Use the SSH agent**. SSH and git commit
   signing both go through it; signed commits fail until this is on.
   Add the key on GitHub as a *signing* key too, so commits show as Verified.
9. System Settings → Lock Screen → Require password after screen saver begins or display
   is turned off: **Immediately**. (Can't be set from Nix on current macOS.)
10. System Settings → Privacy & Security → Advertising: Personalised Ads **off**.
11. Check `csrutil status` says **enabled**. If not: boot into Recovery, run `csrutil enable`,
    then `sudo nvram -d boot-args`.

Set by Nix: firewall + stealth mode, Touch ID for sudo, Homebrew analytics off.

## Afterwards

    sudo darwin-rebuild switch --flake ~/dotfiles#wabi
    nix flake update --flake ~/dotfiles   # bump nixpkgs / nix-darwin / home-manager
