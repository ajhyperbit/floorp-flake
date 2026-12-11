{
  description = "floorp-bin, vendored from nixpkgs after its removal (NixOS/nixpkgs@8dd7211)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      overlays.default = final: prev: {
        floorp-bin-unwrapped = final.callPackage ./package.nix { };
        floorp-bin = final.wrapFirefox final.floorp-bin-unwrapped {
          pname = "floorp-bin";
        };
      };

      packages = forAllSystems (pkgs:
        let p = pkgs.extend self.overlays.default;
        in {
          inherit (p) floorp-bin floorp-bin-unwrapped;
          default = p.floorp-bin;
        });
    };
}