# dotfiles

nix-darwin + home-manager config for `wabi`.

- `flake.nix`: entry point
- `nix/darwin.nix`: system: macOS defaults, keyboard remaps, Homebrew casks, Nix settings
- `nix/home.nix`: user: CLI packages, fish, git, neovim, ghostty
- `nix/nvim.lua`: neovim config (inlined into init.lua)
- `wallpapers/`: desktop pictures, rotated hourly by a launchd agent in `nix/home.nix`.
  To add one: drop it in, `git add` it (flakes only see tracked files), and switch.

## Fresh Mac

1. Install Xcode CLI tools: `xcode-select --install`
2. Install Lix: `curl -sSf -L https://install.lix.systems/lix | sh -s -- install`
3. Install Homebrew (for casks): see https://brew.sh
4. `git clone https://github.com/jstankevicius/dotfiles ~/dotfiles`
5. First run: `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#wabi`
6. Log out and back in (login shell, keyboard remaps, menu bar).
7. Reinstall the Comic Code font into `~/Library/Fonts` by hand (commercial font, not in this repo).

## Afterwards

    sudo darwin-rebuild switch --flake ~/dotfiles#wabi
    nix flake update --flake ~/dotfiles   # bump nixpkgs / nix-darwin / home-manager
