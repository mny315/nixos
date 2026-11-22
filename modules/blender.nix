{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  wayland,
  libdecor,
  libx11,
  libxi,
  libxxf86vm,
  libxfixes,
  libxrender,
  libxkbcommon,
  libGLU,
  libglvnd,
  numactl,
  SDL2,
  libdrm,
  ocl-icd,
  openal,
  alsa-lib,
  libpulseaudio,
  libsm,
  libice,
  zlib,
  vulkan-loader,
}:

let
  runtimeLibraries = [
    wayland libdecor libx11 libxi libxxf86vm libxfixes libxrender
    libxkbcommon libGLU libglvnd numactl SDL2 libdrm ocl-icd
    stdenv.cc.cc.lib openal alsa-lib libpulseaudio libsm libice zlib
    vulkan-loader
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blender-bin";
  version = "5.2.3";

  # Upstream binaries include the CUDA kernels and OptiX backend. The default
  # nixpkgs build omits these, so Cycles cannot use NVIDIA GPUs out of the box.
  src = fetchurl {
    url = "https://download.blender.org/release/Blender5.2/blender-${finalAttrs.version}-linux-x64.tar.xz";
    hash = "sha256:78486c018b4443efe5e75ab54c290ed8c15abafd249b862c2c9ce2530a918eec";
  };

  nativeBuildInputs = [ makeWrapper ];
  dontConfigure = true;
  dontBuild = true;
  # Keep the bundled libraries and their relative RPATHs intact.
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/libexec/blender" "$out/bin" \
      "$out/share/applications" "$out/share/icons/hicolor/scalable/apps"
    cp -a . "$out/libexec/blender/"

    patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" \
      "$out/libexec/blender/blender"
    for python in "$out"/libexec/blender/*/python/bin/python3*; do
      if [[ -f "$python" && ! -L "$python" ]]; then
        patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" "$python"
      fi
    done

    makeWrapper "$out/libexec/blender/blender" "$out/bin/blender" \
      --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib:${lib.makeLibraryPath runtimeLibraries}"
    cp blender.desktop "$out/share/applications/"
    cp blender.svg "$out/share/icons/hicolor/scalable/apps/"
    substituteInPlace "$out/share/applications/blender.desktop" \
      --replace-fail 'Exec=blender' "Exec=$out/bin/blender"
    runHook postInstall
  '';

  meta = {
    description = "Blender LTS with upstream CUDA and OptiX support";
    homepage = "https://www.blender.org/";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "blender";
  };
})
