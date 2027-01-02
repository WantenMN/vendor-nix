{ stdenv, lib, fetchurl, autoPatchelfHook }:

stdenv.mkDerivation rec {
  pname = "neovim-nightly";
  version = "nightly-022726f128a1";

  src = fetchurl {
    url = "https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz";
    hash = "sha256-CcePZuA6WFeVjD56G/wwtWY2ZFqjar+4LzAkbt+7DYQ=";
  };

  sourceRoot = "nvim-linux-x86_64";

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin lib share $out/
    runHook postInstall
  '';

  meta = {
    description = "Neovim nightly from the official upstream release";
    homepage = "https://github.com/neovim/neovim";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "nvim";
  };
}
