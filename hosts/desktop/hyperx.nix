{ inputs, ... }:

{
  # HyperX service
  imports = [ inputs.hyperx-cloud-3-switchd.nixosModules.default ];

  # Prevent silence gating at low volume.
  services.pipewire.wireplumber.extraConfig."51-hyperx-quiet-audio" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "node.name" = "~alsa_output.usb-HP__Inc_HyperX_Cloud_III_S_Wireless_.*";
          }
        ];
        actions.update-props = {
          "dither.noise" = 2;
        };
      }
    ];
  };
}
