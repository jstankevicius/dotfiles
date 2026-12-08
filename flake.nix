{
  description = "wabi: nix-darwin + home-manager config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager }: {
    # Apply with: sudo darwin-rebuild switch --flake ~/dotfiles#wabi
    darwinConfigurations."wabi" = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit self; };
      modules = [
        ./nix/darwin.nix
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Existing files (e.g. the old install.sh symlinks) get renamed instead of blocking activation.
          home-manager.backupFileExtension = "before-nix";
          home-manager.users.justas = import ./nix/home.nix;
        }
      ];
    };
  };
}
