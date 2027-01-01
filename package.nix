{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/FiveNightsAtFreddysSisterLocation".
  # null: ~/.local/share/five-nights-at-freddys-sister-location
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  # Two small Windows programs that are loaded with the game, see the folder mouse
  helper = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "five-nights-at-freddys-sister-location-helper";
    src = ./mouse;
    buildPhase = ''
      $CC -O2 -Wall -Wextra -static -o start.exe start.c
      $CC -O2 -Wall -Wextra -static -shared -o mouse.dll mouse.c
    '';
    installPhase = "install -Dm644 -t $out start.exe mouse.dll";
  };

  wrapperArgs = [
    "--set" "FIVENIGHTSATFREDDYSSISTERLOCATION_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FIVENIGHTSATFREDDYSSISTERLOCATION_DIR="''${FIVENIGHTSATFREDDYSSISTERLOCATION_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "five-nights-at-freddys-sister-location";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./five-nights-at-freddys-sister-location ./icon.png ./mouse ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "five-nights-at-freddys-sister-location";
      desktopName = "Five Nights at Freddy's: Sister Location";
      comment = "A technician below Circus Baby's Pizza World";
      exec = "five-nights-at-freddys-sister-location";
      icon = "five-nights-at-freddys-sister-location";
      categories = [ "Game" ];
      startupWMClass = "five nights at freddy's sister location.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 five-nights-at-freddys-sister-location $out/bin/five-nights-at-freddys-sister-location
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/five-nights-at-freddys-sister-location.png
    mkdir -p $out/share/five-nights-at-freddys-sister-location
    tar -xzf ${dxvk} -C $out/share/five-nights-at-freddys-sister-location --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/five-nights-at-freddys-sister-location ${lib.escapeShellArgs wrapperArgs} --set FIVENIGHTSATFREDDYSSISTERLOCATION_DXVK $out/share/five-nights-at-freddys-sister-location/d3d9.dll --set FIVENIGHTSATFREDDYSSISTERLOCATION_HELPER ${helper}
  '';

  meta = {
    description = "Setup and launcher for Five Nights at Freddy's: Sister Location (2016) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/five-nights-at-freddys-sister-location";
    license = lib.licenses.mit;
    mainProgram = "five-nights-at-freddys-sister-location";
    platforms = [ "x86_64-linux" ];
  };
}
