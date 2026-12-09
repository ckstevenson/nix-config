{ lib
, appimageTools
, fetchurl
,
}:

let
  pname = "longshot-launcher";
  version = "1.2.0";
in
appimageTools.wrapType2 {
  inherit pname version;

  src = fetchurl {
    url = "https://git-cdn.magicbean.dev/MagicBeanDev/LongshotLauncher/releases/download/v${version}/LongshotLauncher-v${version}-x86_64.AppImage";
    hash = "sha256-wenmjtfeeIlfXEPG7b7FvCUlTYCyOkb4Vt+ygeWYgzo=";
  };

  extraInstallCommands = ''
        mkdir -p $out/share/applications
        cat > $out/share/applications/longshot-launcher.desktop <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Longshot Launcher
    Exec=longshot-launcher %U
    Terminal=false
    Categories=Game;
    EOF
  '';

  meta = {
    description = "Launcher that builds the native Longshot Ocarina of Time recompilation";
    homepage = "https://longshot.magicbean.dev/";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
