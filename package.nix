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
      ./testdata
      (lib.fileset.fileFilter (f: f.hasExt "go") ./.)
    ];
  };
  vendorHash = "sha256-+D22/r87bWiLFT+Q6pbmmX12/sCgeAjeT2WWSoGFKuQ=";
  ldflags = [
    "-s"
    "-w"
    "-X github.com/kradalby/z2m-homekit.version=${finalAttrs.version}"
  ];
  meta = {
    description = "HomeKit bridge for Zigbee2MQTT devices";
    homepage = "https://github.com/kradalby/z2m-homekit";
    license = lib.licenses.eupl12;
    mainProgram = "z2m-homekit";
  };
})
