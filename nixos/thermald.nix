# NixOS module: patched thermald in adaptive mode that applies Lenovo's per-mode CPU limits
# (DTT software-OEM conditions derived from the firmware mode and power source).
{ lib, pkgs, ... }:

let
  thermald = import ../nix/thermald.nix { inherit pkgs; };
in
{
  # Without Dynamic Boost the GPU stays at its 50 W base TGP.
  hardware.nvidia.dynamicBoost.enable = lib.mkDefault true;

  # Adaptive mode is the module's default command line; no --sw-oem-config, so thermald derives the
  # software-OEM conditions from odvp1/odvp4 (battery-aware; a config file would override that).
  services.thermald = {
    enable = lib.mkDefault true;
    package = lib.mkDefault thermald;
  };
}
