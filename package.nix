# callPackage-style, so `.override { buildGoModule = …; }` swaps the Go.
{ lib, buildGoModule }:
buildGoModule (finalAttrs: {
  pname = "z2m-homekit";
  version = "0-unstable-2026-11-28";
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./go.mod
      ./go.sum
      ./assets
      (lib.fileset.fileFilter (f: f.hasExt "go") ./.)
    ];
  };
  vendorHash = "sha256-DbIHM9G1fPW0RE6dUZ65NfvLIygLCiNHDAfdhvGc6BI=";
  ldflags = [
    "-s"
    "-w"
    "-X github.com/kradalby/z2m-homekit.version=${finalAttrs.version}"
  ];
  meta = {
    description = "HomeKit bridge for Zigbee2MQTT devices";
    homepage = "https://github.com/kradalby/z2m-homekit";
    license = lib.licenses.mit;
    mainProgram = "z2m-homekit";
  };
})
