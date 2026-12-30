{
  description = "Five Nights at Freddy's: Sister Location (2016), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        five-nights-at-freddys-sister-location = pkgs.callPackage ./package.nix { };
        default = five-nights-at-freddys-sister-location;
      });

      overlays.default = final: _prev: {
        five-nights-at-freddys-sister-location = final.callPackage ./package.nix { };
      };

      # programs.five-nights-at-freddys-sister-location.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./five-nights-at-freddys-sister-location} ${./make-zip}
          touch $out
        '';
      });
    };
}
