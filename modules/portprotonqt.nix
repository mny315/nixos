{ pkgs, inputs, ... }:

let
  # Python environment
  python = pkgs.python3;
  pythonEnv = python.withPackages (ps: with ps; [
    babel
    dbus-fast
    evdev
    libarchive-c
    orjson
    pefile
    pillow
    psutil
    pyside6
    pygame
    qrcode
    rapidfuzz
    requests
    tqdm
    vdf
    websocket-client
  ]);

  # Runtime dependencies
  runtimeDeps = with pkgs; [
    bash
    bluez
    cabextract
    coreutils
    curl
    exiftool
    file
    findutils
    gawk
    gnugrep
    gnused
    gnutar
    gzip
    libnotify
    lsof
    mesa-demos
    networkmanager
    p7zip
    pciutils
    procps
    psmisc
    pulseaudio
    rsync
    squashfsTools
    udisks2
    unzip
    upower
    util-linux
    wget
    which
    xdg-utils
    xz
    zenity
    zstd
  ];

  # Steam FHS environment
  steamRun = (pkgs.steam.override {
    extraPkgs = _: runtimeDeps;
    # Share /tmp with host launchers.
    privateTmp = false;
  }).run;

  # Restore the caller's working directory inside Steam FHS.
  portprotonFhs = pkgs.writeShellScript "portproton-fhs" ''
    set -euo pipefail
    original_dir="$PWD"
    cd "''${HOME:-/tmp}"
    export PORTPROTON_NIX_STEAM_RUN=1
    exec ${steamRun}/bin/steam-run ${pkgs.runtimeShell} -c '
      set -e
      case "$1" in
        /etc|/etc/*) cd -- "/.host-etc''${1#/etc}" ;;
        *) cd -- "$1" ;;
      esac
      shift
      exec "$@"
    ' portproton-fhs "$original_dir" "$@"
  '';

  # PortProtonQt package
  portprotonqt = pkgs.stdenv.mkDerivation {
    pname = "portprotonqt";
    version = "1.3.1";
    src = inputs.portprotonqt-src;

    nativeBuildInputs = [
      pkgs.meson
      pkgs.ninja
      pkgs.pkg-config
      pkgs.qt6.wrapQtAppsHook
      pythonEnv
    ];

    buildInputs = [
      pkgs.vulkan-loader
      pkgs.qt6.qtbase
      pkgs.qt6.qtimageformats
      pkgs.qt6.qtsvg
    ];

    dontWrapQtApps = true;

    mesonFlags = [
      "-Dpython_purelibdir=${python.sitePackages}"
      "-Dudev_rulesdir=lib/udev/rules.d"
    ];

    postInstall = ''
      # Move the upstream entry point behind the FHS launcher.
      mkdir -p "$out/libexec"
      mv "$out/bin/portprotonqt" "$out/libexec/portprotonqt"

      # Use the interpreter with PortProtonQt's dependencies.
      sed -i '1c\#!${pythonEnv}/bin/python3' "$out/libexec/portprotonqt"

      # Disable nested pressure-vessel under steam-run.
      substituteInPlace "$out/share/portproton/scripts/functions_helper" \
        --replace-fail \
        'pw_init_runtime () {' \
        $'pw_init_runtime () {\n  if [[ "''${PORTPROTON_NIX_STEAM_RUN:-0}" == 1 ]]; then\n    export PW_USE_RUNTIME=0\n  fi'

      # Use the active NixOS driver's NGX DLLs for DLSS.
      substituteInPlace "$out/share/portproton/scripts/functions_helper" \
        --replace-fail \
        "FIND_NVNGX=\"\$(dirname \$(find /usr/* -type f -name \"nvngx.dll\" 2>/dev/null | head -n 1 | awk '{print \$1}'))\"" \
        'if [[ "''${PORTPROTON_NIX_STEAM_RUN:-0}" == 1 ]] \
            && [[ -f /run/opengl-driver/lib/nvidia/wine/nvngx.dll ]] \
            && [[ -f /run/opengl-driver/lib/nvidia/wine/_nvngx.dll ]]; then
                FIND_NVNGX=/run/opengl-driver/lib/nvidia/wine
            else
                FIND_NVNGX="$(find /usr/* -type f -name nvngx.dll -print -quit 2>/dev/null | head -n 1)"
                FIND_NVNGX="''${FIND_NVNGX%/*}"
            fi' \
        --replace-fail \
        'if [[ -n "$FIND_NVNGX" ]] ; then' \
        'if [[ -f "$FIND_NVNGX/nvngx.dll" && -f "$FIND_NVNGX/_nvngx.dll" ]] ; then'

      # Point the upstream desktop entry at this package.
      substituteInPlace \
        "$out/share/applications/ru.linux_gaming.PortProtonQt.desktop" \
        --replace-fail \
        "Exec=portprotonqt %u" \
        "Exec=$out/bin/portprotonqt %u"
    '';

    preFixup = ''
      # Add Qt paths to the Python entry point.
      wrapQtApp "$out/libexec/portprotonqt" \
        --prefix PYTHONPATH : "$out/${python.sitePackages}" \
        --prefix PATH : "${pythonEnv}/bin"

      # Launch PortProtonQt inside Steam FHS.
      cat > "$out/bin/portprotonqt" <<EOF
#!${pkgs.runtimeShell}
export APPDIR="$out"
exec ${portprotonFhs} "$out/libexec/portprotonqt" "\$@"
EOF
      chmod +x "$out/bin/portprotonqt"

      # Expose the FHS runner for diagnostics.
      ln -s ${portprotonFhs} "$out/bin/portproton-fhs"

      # Run Wine with a PortProton runner and prefix.
      cat > "$out/bin/portproton-wine" <<EOF
#!${pkgs.runtimeShell}
set -euo pipefail

if [ "\$#" -lt 3 ]; then
  echo "usage: portproton-wine <runner> <prefix> <wine-command> [args...]" >&2
  echo "example: portproton-wine GE-PROTON11-1 CLEAR reg query 'HKLM\\Software\\Microsoft\\WindowsRuntime'" >&2
  exit 2
fi

runner="\$1"
prefix="\$2"
shift 2

data_root="\$HOME/.config/data"
if [ -n "\''${XDG_CONFIG_HOME:-}" ]; then
  data_root="\$XDG_CONFIG_HOME/data"
fi

runner_root="\$data_root/dist/\$runner"
prefix_root="\$data_root/prefixes/\$prefix"
wine="\$runner_root/files/bin/wine"

if [ ! -x "\$wine" ]; then
  echo "portproton-wine: Wine runner not found: \$wine" >&2
  exit 1
fi

if [ ! -d "\$prefix_root" ]; then
  echo "portproton-wine: prefix not found: \$prefix_root" >&2
  exit 1
fi

exec ${portprotonFhs} env WINEPREFIX="\$prefix_root" "\$wine" "\$@"
EOF
      chmod +x "$out/bin/portproton-wine"
    '';

    postFixup = ''
      test -x "$out/bin/portprotonqt"
      test -x "$out/bin/portproton-fhs"
      test -x "$out/bin/portproton-wine"
      test -x "$out/libexec/portprotonqt"
      test -f "$out/${python.sitePackages}/portprotonqt/app.py"
      test -f "$out/share/applications/ru.linux_gaming.PortProtonQt.desktop"
      test -x "$out/share/portproton/scripts/start.sh"
      test -f "$out/share/portproton/scripts/functions_helper"
      grep -Fq 'PORTPROTON_NIX_STEAM_RUN' \
        "$out/share/portproton/scripts/functions_helper"
      grep -Fq 'FIND_NVNGX=/run/opengl-driver/lib/nvidia/wine' \
        "$out/share/portproton/scripts/functions_helper"
      bash -n "$out/share/portproton/scripts/functions_helper"

      # Check that PortProtonQt finds its installed start.sh.
      APPDIR="$out" \
        PYTHONPATH="$out/${python.sitePackages}" \
        ${pythonEnv}/bin/python3 -c \
        'from portprotonqt.config import get_portproton_start_command; assert get_portproton_start_command() == ["'$out'/share/portproton/scripts/start.sh"]'

      # Verify the wrapped interpreter and its imports.
      test "$(head -n 1 "$out/libexec/.portprotonqt-wrapped")" = \
        '#!${pythonEnv}/bin/python3'

      PYTHONPATH="$out/${python.sitePackages}" \
        ${pythonEnv}/bin/python3 -c \
        "import PySide6, pygame, babel, portprotonqt; import portprotonqt.localization"

      # Verify that helpers inherit the packaged Python.
      grep -Fq '${pythonEnv}/bin' "$out/libexec/portprotonqt"
    '';

    doCheck = false;

    meta = {
      description = "PortProtonQt built from source and run in Steam's FHS environment";
      homepage = "https://github.com/Boria138/PortProtonQt";
      license = pkgs.lib.licenses.gpl3Only;
      platforms = [ "x86_64-linux" ];
      mainProgram = "portprotonqt";
    };
  };
in
{
  # Package and group access
  users.groups.portprotonqt = { };
  users.users.mny315 = {
    packages = [ portprotonqt ];
    extraGroups = [ "portprotonqt" ];
  };

  # Device rules
  services.udev.packages = [ portprotonqt ];

  # Polkit rules
  security.polkit = {
    enable = true;
    extraConfig = builtins.readFile
      "${inputs.portprotonqt-src}/build-aux/share/polkit-1/rules.d/ru.linux_gaming.PortProtonQt.rules";
  };
}
