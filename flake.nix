{
  description = "Ghostnix — a dendritic NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    import-tree.url = "github:denful/import-tree";

    # Zsh config files, pinned to a reviewed commit.
    radley-zsh = {
      url = "github:radleylewis/zsh/b73aff7d8d85bc0db6b64fa8590d764a6cfe794d";
      flake = false;
    };

    # File manager. Keeps its own nixpkgs (unstable), which it is developed against.
    luciole.url = "github:noctalia-dev/luciole/d664822f8de220b2b9262e0adf960dabed0460b1";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neosimple = {
      url = "github:ElectricGhostNinja/NeoSimple";
      flake = false;
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openbnet.url = "github:GloriousEggroll/openbnet/v0.1.1";

    padctl.url = "github:BANANASJIM/padctl";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
