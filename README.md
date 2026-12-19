# lenovo-legion-5-power-nix

NixOS module, overlay, and patched `thermald` package fixing CPU/GPU power management on the
Lenovo Legion 5 (83F0, Intel Core Ultra 7 255HX + NVIDIA GeForce RTX 5070 Laptop GPU).

## What this fixes

- Enables NVIDIA Dynamic Boost (`hardware.nvidia.dynamicBoost.enable`) so the GPU can boost above its
  50 W base TGP.
- Enables `services.thermald` in adaptive mode with a patched `thermald` (based on upstream
  `intel/thermal_daemon` commit `39f4bdb`) that:
  - applies a target's cooling-device power limits before evaluating PSVT;
  - evaluates Intel DTT software-OEM conditions from the platform profile and power source
    (`odvp1`/`odvp4`, battery-aware) and reacts to uevents in polling mode;
  - releases and resumes control on `custom` mode and adopts external PL1 writes;
  - includes optional `--sw-oem-config` mapping support.

All module options (`hardware.nvidia.dynamicBoost.enable`, `services.thermald.enable`, and
`services.thermald.package`) are set with `lib.mkDefault`, so you can override any of them in your
configuration.

> **Note:** The patches in `patches/thermald/` have not yet been merged upstream into
> `intel/thermal_daemon`.

## Usage

### NixOS with Flakes

```nix
# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    lenovo-legion-5-power = {
      url = "github:NSArtem/lenovo-legion-5-power-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, lenovo-legion-5-power, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        lenovo-legion-5-power.nixosModules.default
      ];
    };
  };
}
```

### NixOS without Flakes

```nix
# configuration.nix
{ pkgs, ... }:
let
  lenovo-power = pkgs.fetchFromGitHub {
    owner = "NSArtem";
    repo = "lenovo-legion-5-power-nix";
    rev = "<commit-sha>";
    hash = "<sri-hash>";
  };
in
{
  imports = [ "${lenovo-power}/nixos/thermald.nix" ];
}
```

### Overlay and package

The flake also exports:

- `overlays.default` — overrides `pkgs.thermald` with the patched build (`import ./nix/thermald.nix { pkgs = prev; }`).
- `packages.x86_64-linux.thermald` (and `default`) — builds the patched `thermald` directly:

```sh
nix build github:NSArtem/lenovo-legion-5-power-nix#thermald
```

## License

Nix expressions and documentation in this repository are licensed under the MIT License.
The patches in `patches/thermald/` modify `intel/thermal_daemon` and are distributed under
the upstream project's license (`GPL-2.0-or-later`). See [LICENSE](LICENSE).
