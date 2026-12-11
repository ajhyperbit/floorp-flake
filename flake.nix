{
  description = "floorp-bin, vendored from nixpkgs after its removal (NixOS/nixpkgs@8dd7211)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-systems.url = "github:nix-systems/default";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-systems,
      treefmt-nix,
      ...
    }:
    let
      eachSystem =
        f: nixpkgs.lib.genAttrs (import nix-systems) (system: f nixpkgs.legacyPackages.${system});
      treefmtEval = eachSystem (pkgs: treefmt-nix.lib.evalModule pkgs ./format/treefmt.nix);
    in
    {
      overlays.default = final: _prev: {
        floorp-bin-unwrapped = final.callPackage ./package.nix { };
        floorp-bin = final.wrapFirefox final.floorp-bin-unwrapped {
          pname = "floorp-bin";
        };
      };

      packages = eachSystem (
        pkgs:
        let
          p = pkgs.extend self.overlays.default;
        in
        {
          inherit (p) floorp-bin floorp-bin-unwrapped;
          default = p.floorp-bin;
        }
      );

      formatter = eachSystem (pkgs: treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.wrapper);
    };
}
