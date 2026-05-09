{
  lib,
  stdenvNoCC,
  bun,
  writeShellApplication,
  immich-cli,
  util-linux,
  mosquitto,
  writableTmpDirAsHomeHook,
}:
let
  src = ./upload;
  packageJson = lib.importJSON "${src}/package.json";

  node_modules = stdenvNoCC.mkDerivation {
    pname = packageJson.name + "-node-modules";
    version = packageJson.version;
    inherit src;

    impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
      "GIT_PROXY_COMMAND"
      "SOCKS_SERVER"
    ];

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

       export BUN_INSTALL_CACHE_DIR=$(mktemp -d)

       bun install \
         --force \
         --frozen-lockfile \
         --no-progress

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/node_modules
      cp -R ./node_modules $out

      runHook postInstall
    '';

    # Required else we get errors that our fixed-output derivation references store paths
    dontFixup = true;

    outputHash = "sha256-ChePRmdKUm7hwd6sjUG9vuReddul35cWV1yTSEHqLk4=";
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };

  immich-upload = stdenvNoCC.mkDerivation {
    pname = packageJson.name;
    version = packageJson.version;

    inherit src;

    nativeBuildInputs = [
      bun
    ];

    configurePhase = ''
      runHook preConfigure

      cp -R ${node_modules}/node_modules .

      runHook postConfigure
    '';

    buildPhase = ''
      runHook preBuild

      export HOME=$TMPDIR

      bun build \
        --minify \
        --sourcemap \
        --target=bun \
        --format=esm \
        --outdir=./dist \
        ./src/index.ts

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r dist/* $out/

      runHook postInstall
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

  text = ''
    exec ${bun}/bin/bun ${immich-upload}/index.js "$@"
  '';
}
