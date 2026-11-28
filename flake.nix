{
  description = "Zigbee2MQTT HomeKit Bridge - Control Zigbee devices via HomeKit";

  # Placeholders so plain flakes can `follows` them (manic-systems/tack#260);
  # the real inputs are tack pins (.tack/pins.toml).
  inputs = {
    empty = {
      url = "file+https://raw.githubusercontent.com/NixOS/nixpkgs/619c39f6eac5d1ed6b8f073a9414baf7034b2356/nixos/tests/empty-file";
      flake = false;
    };
    nixpkgs.follows = "empty";
    go.follows = "empty";
    flake-utils.follows = "empty";
  };

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) {
        overrides = args.tackOverrides or { };
        flakeInputs = args;
      };
      inherit (inputs) nixpkgs flake-utils;
      kn = inputs.kranix.lib;
      callApp = pkgs: kn.callGoApp pkgs inputs.go ./package.nix { };
    in
    # eachDefaultSystem still lists x86_64-darwin, which nixpkgs 26.11 dropped:
    # evaluating any output for it throws.
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        z2m-homekit = callApp pkgs;
        common = {
          inherit pkgs;
          root = ./.;
          pname = "z2m-homekit";
          inherit (z2m-homekit) vendorHash;
          goSource = inputs.go;
          embedDirs = [ ./assets ];
          package = z2m-homekit;
        };
        tools = kn.goDevTools common;
      in
      {
        packages.default = z2m-homekit;

        formatter = kn.formatter common;

        checks = {
          # Runs the unit tests too (package.nix keeps doCheck on).
          build = z2m-homekit;
          gotest-race = kn.goTest (
            common
            // {
              goRace = true;
              name = "z2m-homekit-gotest-race";
            }
          );
          golangci-lint = kn.goLint common;
          formatting = kn.goFormat common;
        }
        // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          module-test = import ./nix/test.nix { inherit pkgs self; };
        };

        devShells.default = pkgs.mkShell {
          buildInputs = with tools; [
            go
            golangci-lint
            gofumpt
            gopls
            gotools
            go-tools
            delve

            # Nix tooling
            pkgs.nixfmt

            # Pre-commit hooks
            pkgs.prek
            pkgs.prettier

            # Useful utilities
            pkgs.git
          ];

          # Everything in this shell is the pinned Go; never let the
          # toolchain switcher reach for the network.
          GOTOOLCHAIN = "local";
        };

        apps.default =
          flake-utils.lib.mkApp {
            drv = z2m-homekit;
          }
          // {
            meta.description = z2m-homekit.meta.description;
          };
      }
    )
    // {
      nixosModules.default = import ./nix/module.nix { inherit callApp; };
      overlays.default = final: _prev: { z2m-homekit = callApp final; };
    };
}
