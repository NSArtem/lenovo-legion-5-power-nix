{
  description = "NixOS module and patched thermald for Lenovo Legion 5 (83F0) power management";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      thermald = import ./nix/thermald.nix { inherit pkgs; };
    in
    {
      nixosModules.default = import ./nixos/thermald.nix;
      nixosModules.thermald = self.nixosModules.default;

      overlays.default = final: prev: {
        thermald = import ./nix/thermald.nix { pkgs = prev; };
      };

      packages.${system} = {
        inherit thermald;
        default = thermald;
      };
    };
}
