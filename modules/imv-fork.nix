{ inputs, lib, pkgs, ... }:

let
  # imv fork
  imvFork = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "imv-mny315";
    version = "5.0.1-mny315-${builtins.substring 0 7 inputs.imv-fork.rev}";
    src = inputs.imv-fork;
    outputs = [ "out" "man" ];
    strictDeps = true;

    nativeBuildInputs = with pkgs; [
      asciidoc
      docbook_xsl
      libxslt
      meson
      ninja
      pkg-config
      wayland-scanner
    ];

    buildInputs = with pkgs; [
      bashNonInteractive
      glib
      icu
      inih
      libGL
      libxkbcommon
      pango
      libx11
      libxcb
      wayland
      wayland-protocols
      libtiff
      libpng
      libjpeg_turbo
      librsvg
      libnsgif
      libnsbmp
      libheif
      libjxl
      libwebp
      qoi
      lcms2
    ];

    # Build features and image backends
    mesonFlags = [
      (lib.mesonOption "windows" "all")
      (lib.mesonEnable "test" true)
      (lib.mesonEnable "man" true)
    ] ++ map (backend: lib.mesonEnable backend true) [
      "farbfeld"
      "libtiff"
      "libpng"
      "libjpeg"
      "librsvg"
      "libnsgif"
      "libnsbmp"
      "libheif"
      "libjxl"
      "libwebp"
      "qoi"
      "lcms2"
    ];

    postPatch = ''
      substituteInPlace meson.build \
        --replace-fail "version: '5.0.1'" "version: '${finalAttrs.version}'"
    '';

    postInstall = ''
      substituteInPlace "$out/share/applications/imv.desktop" \
        --replace-fail "Exec=imv %F" "Exec=$out/bin/imv %F"
    '';

    doCheck = true;
    nativeCheckInputs = [
      pkgs.tinyxxd
      pkgs.writableTmpDirAsHomeHook
    ];
    checkInputs = [ pkgs.cmocka ];

    doInstallCheck = true;
    nativeInstallCheckInputs = [ pkgs.versionCheckHook ];
    versionCheckProgramArg = "-v";

    meta = {
      description = "mny315 image viewer with directory navigation, trash undo and cropping";
      homepage = "https://github.com/mny315/imv";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
      mainProgram = "imv";
    };
  });

in
{
  # imv package
  users.users.mny315.packages = [ imvFork ];
  system.build.imv-fork = imvFork;

  # Image file associations
  home-manager.users.mny315.xdg.mimeApps.defaultApplications = lib.genAttrs [
    "image/x-farbfeld"
    "image/tiff"
    "image/tiff-fx"
    "image/png"
    "image/x-png"
    "image/jpeg"
    "image/jpg"
    "image/pjpeg"
    "image/svg+xml"
    "image/gif"
    "image/bmp"
    "image/x-bmp"
    "image/heif"
    "image/avif"
    "image/jxl"
    "image/webp"
    "image/qoi"
  ] (_: [ "imv.desktop" ]);
}
