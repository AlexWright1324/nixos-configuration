{
  lib,
  stdenv,
  fetchurl,
  unzip,
  mono,
}:

stdenv.mkDerivation {
  pname = "terraria-server-arm64";
  version = "1.4.5.8";

  src = fetchurl {
    url = "https://terraria.org/api/download/pc-dedicated-server/terraria-server-1458.zip";
    hash = "sha256-9ROkrJeJ00r3Zika4hfJzX2UcuE3gqDisXUS9w16gzQ=";
  };

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    mkdir -p $out/share/terraria
    cp -r * $out/share/terraria

    cd $out/share/terraria/Linux

    # Remove bundled Mono/.NET assemblies so host Mono is used
    rm -f System*
    rm -f Mono*
    rm -f monoconfig
    rm -f mscorlib.dll

    mkdir -p $out/bin

    cat > $out/bin/TerrariaServer <<EOF
    #!${stdenv.shell}
    exec ${mono}/bin/mono \
      --server \
      --gc=sgen \
      -O=all \
      $out/share/terraria/Linux/TerrariaServer.exe "\$@"
    EOF

    chmod +x $out/bin/TerrariaServer
  '';

  meta = {
    mainProgram = "TerrariaServer";
    platforms = lib.platforms.linux;
  };
}
