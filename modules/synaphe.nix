{ config, inputs, lib, pkgs, ... }:

let
  user = "mny315";
  # Keep the connection secret outside Git and the world-readable Nix store.
  serviceFile = "${config.users.users.${user}.home}/.local/share/nixos-secrets/synaphe/service.conf";

  source = inputs.synaphe;

  desktopItem = pkgs.makeDesktopItem {
    name = "synaphe";
    desktopName = "Synaphe";
    genericName = "Voice calls";
    comment = "Private voice calls for two people";
    exec = "synaphe";
    # File icons also work in launchers without an SVG loader or a fresh theme cache.
    icon = "${icons}/share/icons/hicolor/256x256/apps/synaphe.png";
    categories = [ "Network" "Telephony" ];
    startupWMClass = "Synaphe";
  };

  icon = pkgs.writeText "synaphe.svg" ''
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="#808080">
      <defs><path id="wing" d="M30 29C21 13 5 9 5 21C4 32 13 37 24 36C13 36 8 44 12 52C16 58 27 49 30 36Z"/></defs>
      <use href="#wing"/><use href="#wing" transform="translate(64 0) scale(-1 1)"/>
      <ellipse cx="32" cy="38" rx="2.5" ry="15"/><ellipse cx="32" cy="21.5" rx="3" ry="3.5"/>
      <path d="M31 21Q29 11 24 13M33 21Q35 11 40 13" fill="none" stroke="#808080" stroke-width="2.6" stroke-linecap="round"/>
    </svg>
  '';

  icons = pkgs.runCommand "synaphe-icons" {
    nativeBuildInputs = [ pkgs.librsvg ];
  } ''
    install -Dm644 ${icon} "$out/share/icons/hicolor/scalable/apps/synaphe.svg"
    for size in 16 24 32 48 64 128 256; do
      directory="$out/share/icons/hicolor/''${size}x''${size}/apps"
      mkdir -p "$directory"
      rsvg-convert --width "$size" --height "$size" \
        --output "$directory/synaphe.png" ${icon}
    done
  '';

  synaphe = pkgs.stdenv.mkDerivation {
    pname = "synaphe";
    version = "0.1.0-${source.shortRev}";
    src = source;
    strictDeps = true;

    # Match the native Wayland app ID to the installed desktop entry.
    postPatch = ''
      substituteInPlace apps/desktop/main.cpp \
        --replace-fail 'QApplication application(argc, argv);' \
          'QApplication application(argc, argv); application.setDesktopFileName("synaphe");'
    '';

    nativeBuildInputs = with pkgs; [
      cmake
      ninja
      pkg-config
      qt6.wrapQtAppsHook
    ];

    buildInputs = with pkgs; [
      qt6.qtbase
      qt6.qtwebsockets
      qt6.qtwayland
      qt6.qtsvg
      livekit-libwebrtc
      openssl
      glib
      libsysprof-capture
      pcre2.dev
      nlohmann_json
    ];

    WEBRTC_ROOT = "${pkgs.livekit-libwebrtc.dev}";
    cmakeFlags = [
      "-DBUILD_TESTING=OFF"
      "-DSYNAPHE_BUILD_GSTREAMER_PROBE=OFF"
    ];

    buildPhase = ''
      runHook preBuild
      cmake --build . --target synaphe --parallel "$NIX_BUILD_CORES"
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 synaphe "$out/bin/synaphe"
      install -Dm644 ${desktopItem}/share/applications/synaphe.desktop "$out/share/applications/synaphe.desktop"
      cp -R ${icons}/share/icons "$out/share/"
      mkdir -p "$out/share/synaphe"
      ln -s ${lib.escapeShellArg serviceFile} "$out/share/synaphe/service.conf"
      runHook postInstall
    '';

    # libwebrtc opens these audio backends dynamically.
    qtWrapperArgs = [
      "--prefix" "LD_LIBRARY_PATH" ":" (lib.makeLibraryPath [ pkgs.pulseaudio pkgs.alsa-lib ])
      "--set-default" "SSL_CERT_FILE" "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
    ];

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      checkHome="$(mktemp -d)"
      mkdir -p "$checkHome/.cache/fontconfig"
      HOME="$checkHome" XDG_CACHE_HOME="$checkHome/.cache" \
        LC_ALL=C.UTF-8 QT_QPA_PLATFORM=offscreen \
        FONTCONFIG_FILE=${pkgs.makeFontsConf { fontDirectories = [ pkgs.dejavu_fonts ]; }} \
        "$out/bin/synaphe" --smoke-test
      runHook postInstallCheck
    '';

    passthru.sourceRevision = source.rev;
    meta = {
      description = "Synaphe voice calls for two people";
      homepage = "https://github.com/mny315/Synaphe";
      platforms = [ "x86_64-linux" ];
      mainProgram = "synaphe";
    };
  };
in
{
  # Remove this module's single desktop import to remove all integration.
  users.users.${user}.packages = [ synaphe ];
  system.build.synaphe = synaphe;
}
