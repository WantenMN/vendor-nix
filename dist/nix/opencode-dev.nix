{
  lib,
  fetchurl,
  appimageTools,
}:

# OpenCode Dev desktop channel (official AppImage; no build from source).
# Generated + verified by CI (vendor-all.yml on branch main): version, URL,
# and hash are refreshed from the official dev update API.
let
  pname = "opencode-dev";
  version = "0.0.0-dev-1467";
  src = fetchurl {
    url = "https://opencode.ai/files/bin/0.0.0-dev-1467/opencode-desktop-linux-x86_64.AppImage";
    hash = "sha256-3thMyC3CewLNwciuD6Tb4kxu9v99ihO/g2u84d0/K6s=";
  };
  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm644 ${appimageContents}/usr/share/applications/ai.opencode.desktop.dev.desktop \
      $out/share/applications/opencode-dev.desktop
    cp -r ${appimageContents}/usr/share/icons $out/share/
  '';

  meta = {
    description = "OpenCode Dev desktop application";
    homepage = "https://github.com/anomalyco/opencode";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
