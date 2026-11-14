{ inputs, ... }:

{
  # Keep the package and service settings on the same flake revision.
  imports = [ inputs.hyperx-cloud-3-switchd.nixosModules.default ];

  services.pipewire.wireplumber.extraConfig."51-hyperx-quiet-audio" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          {
            "node.name" = "~alsa_output.usb-HP__Inc_HyperX_Cloud_III_S_Wireless_.*";
          }
        ];
        actions.update-props = {
          # Keep very quiet playback from triggering the headset's silence gate.
          "dither.noise" = 2;
        };
      }
    ];
  };
}
