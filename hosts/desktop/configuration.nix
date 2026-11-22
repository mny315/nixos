{ ... }:

{
  # Modules
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/corecycler.nix
    ../../modules/opencode.nix
    ../../modules/swarmui.nix
    ./hyperx.nix
    ./hardware.nix
  ];

  # Hostname
  networking.hostName = "desktop";

  local.swarmui.enable = true;

  # Apple XHTTP is primary; the existing NL profile is fallback.
  local.vpn = {
    profile = "apple";
    reserveProfile = "default";
  };

  # Monitor
  home-manager.extraSpecialArgs.niriOutputConfig = ''
    output "GIGA-BYTE TECHNOLOGY CO., LTD. M27Q3 0x01010101" {
        mode "2560x1440@299.999"
        scale 1
        focus-at-startup
    }
  '';

  # NVIDIA
  hardware.nvidia = {
    open = true;

    powerManagement = {
      enable = true;
      kernelSuspendNotifier = true;
    };
  };

  # Locale
  time.timeZone = "Asia/Yekaterinburg";
}
