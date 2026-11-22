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

  engine = pkgs.stdenv.mkDerivation {
    pname = "synaphe-engine";
    version = "0.2.0-${source.shortRev}";
    src = source;
    strictDeps = true;
    nativeBuildInputs = with pkgs; [ cmake ninja pkg-config qt6.wrapQtAppsHook ];
    buildInputs = with pkgs; [
      qt6.qtbase qt6.qtwebsockets livekit-libwebrtc glib
      libsysprof-capture pcre2.dev nlohmann_json pulseaudio alsa-lib
    ];
    WEBRTC_ROOT = "${pkgs.livekit-libwebrtc.dev}";
    cmakeFlags = [ "-DBUILD_TESTING=OFF" "-DSYNAPHE_BUILD_GSTREAMER_PROBE=OFF" ];
    buildPhase = ''
      runHook preBuild
      cmake --build . --target synaphe-engine --parallel "$NIX_BUILD_CORES"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      install -Dm755 synaphe-engine "$out/bin/synaphe-engine"
      mkdir -p "$out/share/synaphe"
      ln -s ${lib.escapeShellArg serviceFile} "$out/share/synaphe/service.conf"
      runHook postInstall
    '';
    qtWrapperArgs = [
      "--prefix" "LD_LIBRARY_PATH" ":" (lib.makeLibraryPath [ pkgs.pulseaudio pkgs.alsa-lib ])
      "--set-default" "SSL_CERT_FILE" "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"
    ];
    doInstallCheck = true;
    nativeInstallCheckInputs = [ pkgs.python3 ];
    installCheckPhase = ''
      runHook preInstallCheck
      checkRoot="$(mktemp -d)"
      export XDG_CONFIG_HOME="$checkRoot/config" XDG_DATA_HOME="$checkRoot/data"
      printf '%s\n' '{"command":"snapshot"}' '{"command":"quit"}' | \
        "$out/bin/synaphe-engine" --synthetic > "$checkRoot/events.jsonl"
      python3 - "$checkRoot/events.jsonl" <<'PY_CHECK'
import json, sys
with open(sys.argv[1]) as stream:
    events = [json.loads(line) for line in stream]
if not any(event.get("event") == "snapshot" for event in events):
    raise SystemExit("Installed engine did not return a snapshot")
PY_CHECK
      runHook postInstallCheck
    '';
  };

  synaphe = pkgs.rustPlatform.buildRustPackage {
    pname = "synaphe";
    version = "0.2.0-${source.shortRev}";
    src = source;
    sourceRoot = "source/apps/tauri/src-tauri";
    cargoLock.lockFile = "${source}/apps/tauri/src-tauri/Cargo.lock";
    strictDeps = true;
    nativeBuildInputs = with pkgs; [ pkg-config wrapGAppsHook3 ];
    buildInputs = with pkgs; [
      gtk3 webkitgtk_4_1 libsoup_3 glib-networking dbus libayatana-appindicator
    ];
    postInstall = ''
      ln -s ${engine}/bin/synaphe-engine "$out/bin/synaphe-engine"
      install -Dm644 ${desktopItem}/share/applications/synaphe.desktop "$out/share/applications/synaphe.desktop"
      cp -R ${icons}/share/icons "$out/share/"
    '';
    preFixup = ''
      gappsWrapperArgs+=(
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ pkgs.libayatana-appindicator ]}
      )
    '';
    passthru = { inherit engine; sourceRevision = source.rev; };
    meta = {
      description = "Synaphe Tauri voice calls for two people";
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
