# dotfiles

nix-darwin + home-manager config for `wabi`.

**Setting up a new Mac: see [SETUP.md](SETUP.md).**

- `flake.nix`: entry point
- `nix/darwin.nix`: system: macOS defaults, keyboard remaps, security, Homebrew casks, Nix settings
- `nix/home.nix`: user: CLI packages, fish, git, SSH, neovim, ghostty, wallpaper rotation
- `nix/nvim.lua`: neovim config
- `wallpapers/`: desktop pictures, rotated hourly

Apply changes:

    sudo darwin-rebuild switch --flake ~/dotfiles#wabi
