{
  autoPatchelfHook,
  fetchurl,
  glibc,
  lib,
  ncurses,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation rec {
  pname = "codex";
  version = "0.180.0";

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-package-x86_64-unknown-linux-musl.tar.gz";
    hash = "sha256-LLi8w5KrfVoY52e71zUPvYjUma2iXWunuq8z3BC3DLI=";
  };

  appServerSrc = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${version}/codex-app-server-x86_64-unknown-linux-musl.tar.gz";
    hash = "sha256-t1PECfI0QQdaAtAaMJA/b4EpfoWvCi5TxsrtNmgAzis=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    glibc
    ncurses
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -r bin codex-package.json codex-path codex-resources "$out/"

    tar -xzf "$appServerSrc"
    install -Dm755 codex-app-server-x86_64-unknown-linux-musl "$out/bin/codex-app-server"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Lightweight coding agent that runs in your terminal";
    homepage = "https://github.com/openai/codex";
    license = licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "codex";
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
}
