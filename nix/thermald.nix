{ pkgs }:
pkgs.thermald.overrideAttrs (_: {
  version = "2.5.13-lenovo-sw-oem";
  src = pkgs.fetchFromGitHub {
    owner = "intel";
    repo = "thermal_daemon";
    rev = "39f4bdb51047fe967ba5a7f537992e102357bdf3";
    hash = "sha256-Kjy0HzpRGx9TwPe3+3edPWoq6P8ZcfCAWYfIYMaeHdg=";
  };
  # The upstream revision already includes nixpkgs' release patches.
  patches = map (name: ../patches/thermald + "/${name}")
    (builtins.filter (name: pkgs.lib.hasSuffix ".patch" name)
      (builtins.attrNames (builtins.readDir ../patches/thermald)));
  outputs = [ "out" ];
})
