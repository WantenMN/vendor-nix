{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  bubblewrap,
  fontconfig,
  glib,
  libGL,
  libx11,
  libxext,
  libxcb,
  libxkbcommon,
  nodejs,
  vulkan-loader,
  wayland,
}:

# Official Zed Preview Linux bundle. The rolling pointer is generated and
# verified by vendor-all.yml; the source is the upstream prebuilt tarball.
stdenv.mkDerivation rec {
  pname = "zed-preview";
  version = "1.34.0";

  src = fetchurl {
    url = "https://zed.dev/api/releases/preview/1.34.0/zed-linux-x86_64.tar.gz";
    hash = "sha256-BkcbNumfNeS9jYT3OwWwjx7KoLKlpJsV3URW0PdcjOw=";
  };

  sourceRoot = "zed-preview.app";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    glib
    libGL
    libx11
    libxext
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
    vulkan-loader
    wayland
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/bin $out/share/applications $out/share/icons
    cp -R . $out/opt/zed-preview.app

    # Use nixpkgs' libxkbcommon, which knows the NixOS XKB data path.
    rm -f $out/opt/zed-preview.app/lib/libxkbcommon.so.0 \
      $out/opt/zed-preview.app/lib/libxkbcommon-x11.so.0

    cp -R share/icons/. $out/share/icons/
    install -Dm644 share/applications/dev.zed.Zed-Preview.desktop \
      $out/share/applications/dev.zed.Zed-Preview.desktop

    ln -s $out/opt/zed-preview.app/bin/zed $out/bin/zed
    ln -s $out/bin/zed $out/bin/zeditor

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/opt/zed-preview.app/bin/zed \
      --prefix PATH : "${
        lib.makeBinPath [
          bubblewrap
          nodejs
        ]
      }" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath buildInputs}"
  '';

  meta = {
    description = "High-performance code editor preview channel";
    homepage = "https://zed.dev/releases/preview";
    license = lib.licenses.gpl3Only;
    mainProgram = "zed";
    platforms = [ "x86_64-linux" ];
  };
}
