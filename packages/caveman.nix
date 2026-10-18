{
  lib,
  stdenvNoCC,
  buildGoModule,
  fetchFromGitHub,
  fetchurl,
  makeWrapper,
  nodejs,
}:
let
  version = "4.0.1";
  binRelease = "bin-v${version}";

  binaries = buildGoModule {
    pname = "caveman-binaries";
    inherit version;

    src = fetchFromGitHub {
      owner = "JuliusBrussee";
      repo = "caveman";
      tag = binRelease;
      hash = "sha256-FJPBwEXUXkxxGZjT9h2OzGBNdwzXoE+yLoTMv7i8JzQ=";
    };

    vendorHash = "sha256-sVFgTLXj/hQ36uFHwyw6AdyyfMULQaul2uxYw4JkA44=";

    postPatch = ''
      sed -i -E 's/^go [0-9.]+$/go 1.26.0/' go.mod
    '';

    subPackages = [
      "proxy/cmd/caveman-proxy"
      "engine/cmd/caveman-engine"
      "mcp/cmd/caveman-mcp"
      "mem/cmd/cavemem"
      "shrink/cmd/caveman-shrink"
      "browse/cmd/caveman-browse"
    ];

    tags = [
      "netgo"
      "osusergo"
    ];

    ldflags = [
      "-s"
      "-w"
      "-X main.version=${binRelease}"
    ];

    doCheck = false;
  };
in
stdenvNoCC.mkDerivation {
  pname = "caveman";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@caveman-ai/cli/-/cli-${version}.tgz";
    hash = "sha256-eM2gHSCOtndHvMfAY4aSUqLTFsd4b+UE4/aVlA5ZNm8=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/caveman $out/bin
    cp -r . $out/lib/caveman

    makeWrapper ${lib.getExe nodejs} $out/bin/caveman \
      --add-flags $out/lib/caveman/dist/index.js \
      --prefix PATH : ${binaries}/bin
    ln -s caveman $out/bin/cave
    ln -s ${binaries}/bin/* $out/bin/

    runHook postInstall
  '';

  passthru = { inherit binaries; };

  meta = {
    description = "Caveman CLI with its companion Go binaries";
    homepage = "https://github.com/JuliusBrussee/caveman";
    license = lib.licenses.asl20;
    mainProgram = "caveman";
  };
}
