{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  cairo,
  fontconfig,
  freetype,
  glib,
  gtk3,
  libGL,
  libX11,
  libXext,
  libXi,
  libXrender,
  libXtst,
  libappindicator-gtk3,
  pango,
  zlib,
}:

# AB Download Manager's official Linux x64 release (bundled JVM, no source build).
# Generated + verified by CI (vendor-all.yml on branch main): version, URL and
# hash are refreshed from the latest GitHub release and published as a pointer.
stdenv.mkDerivation rec {
  pname = "ab-download-manager";
  version = "1.12.0";

  src = fetchurl {
    url = "https://github.com/amir1376/ab-download-manager/releases/download/v1.12.0/ABDownloadManager_1.12.0_linux_x64.tar.gz";
    hash = "sha256-Yv226OTWSgAMaTqtIv9o2UxuXAd1SPW6itQtkY1/9Lg=";
  };

  sourceRoot = "ABDownloadManager";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    zlib
    glib
    freetype
    alsa-lib
    libGL
    fontconfig
    pango
    cairo
    gtk3
    libappindicator-gtk3
    libX11
    libXext
    libXi
    libXrender
    libXtst
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/${pname}
    cp -r bin lib $out/opt/${pname}/

    mkdir -p $out/bin
    ln -s $out/opt/${pname}/bin/ABDownloadManager $out/bin/${pname}
    ln -s $out/opt/${pname}/bin/ABDownloadManagerCli $out/bin/${pname}-cli

    mkdir -p $out/share/pixmaps
    cp $out/opt/${pname}/lib/ABDownloadManager.png $out/share/pixmaps/${pname}.png
    mkdir -p $out/share/icons/hicolor/512x512/apps
    cp $out/opt/${pname}/lib/ABDownloadManager.png \
      $out/share/icons/hicolor/512x512/apps/${pname}.png

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "com.abdownloadmanager";
      exec = pname;
      icon = pname;
      desktopName = "AB Download Manager";
      startupWMClass = "com-abdownloadmanager-desktop-AppKt";
      categories = [
        "Network"
        "FileTransfer"
      ];
      type = "Application";
    })
  ];

  postFixup = ''
    wrapProgram $out/bin/${pname} \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath buildInputs}"
    wrapProgram $out/bin/${pname}-cli \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath buildInputs}"
  '';

  meta = {
    description = "A modern download manager";
    homepage = "https://github.com/amir1376/ab-download-manager";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
