{
  lib,
  stdenv,
  bun,
  writeShellApplication,
  immich-cli,
  util-linux,
  mosquitto,
}:
let
  src = ./upload;
  packageJson = lib.importJSON "${src}/package.json";

  immich-upload = stdenv.mkDerivation {
    pname = packageJson.name;
    version = packageJson.version;
    inherit src;

    buildInputs = [ bun ];

    buildPhase = ''
      bun build --minify --sourcemap --target=bun --format=esm --outdir=./dist ./index.ts
    '';

    installPhase = ''
      mkdir -p $out
      cp ./dist/* $out/
    '';
  };
in
writeShellApplication {
  name = "immich-upload";
  runtimeInputs = [
    immich-cli
    util-linux
    mosquitto
  ];
  text = "${bun}/bin/bun ${immich-upload}/index.js \"$@\"";
}
