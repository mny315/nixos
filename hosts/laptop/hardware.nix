{ pkgs, ... }:

{
  # Intel graphics
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
    libvdpau-va-gl
    intel-compute-runtime
  ];

  environment.variables.LIBVA_DRIVER_NAME = "iHD";

  # NVIDIA PRIME
  hardware.nvidia.prime = {
    offload.enable = true;
    offload.enableOffloadCmd = true;
    intelBusId = "PCI:0@0:2:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };
}
