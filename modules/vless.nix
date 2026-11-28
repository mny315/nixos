{ config, lib, pkgs, ... }:

let
  # Tunnel and profiles
  tunName = "vless0";
  vpn = config.local.vpn;
  useXray = vpn.profile == "apple";
  secretFile = "${vpn.secretsDirectory}/${vpn.profile}.json";

  # Xray config generator
  prepareXrayConfig = pkgs.writeText "vless-xray-config.py" ''
    """Assemble the primary/fallback Xray config from systemd credentials."""

    import copy
    import json
    import os
    from pathlib import Path
    import tempfile


    def build_config(primary_profile, reserve_profile, *, mark=8228, port=10830):
        primary = copy.deepcopy(primary_profile["outbounds"][0])
        if (primary.get("protocol") != "vless"
                or primary.get("streamSettings", {}).get("network") != "xhttp"
                or primary["streamSettings"].get("security") != "reality"):
            raise ValueError("Expected the private VLESS XHTTP REALITY primary profile")
        if (reserve_profile.get("type") != "vless" or reserve_profile.get("transport")
                or not reserve_profile.get("tls", {}).get("reality", {}).get("enabled")):
            raise ValueError("Expected the VLESS TCP REALITY fallback profile")

        primary["tag"] = "primary"
        primary["streamSettings"].setdefault("sockopt", {})["mark"] = mark
        tls = reserve_profile["tls"]
        reserve = {
            "tag": "reserve",
            "protocol": "vless",
            "settings": {"vnext": [{
                "address": reserve_profile["server"],
                "port": reserve_profile["server_port"],
                "users": [{"id": reserve_profile["uuid"], "encryption": "none",
                           "flow": reserve_profile.get("flow", "")}],
            }]},
            "streamSettings": {
                "network": "raw",
                "security": "reality",
                "sockopt": {"mark": mark},
                "realitySettings": {
                    "serverName": tls["server_name"],
                    "fingerprint": tls.get("utls", {}).get("fingerprint", "chrome"),
                    "password": tls["reality"]["public_key"],
                    "shortId": tls["reality"]["short_id"],
                    "spiderX": "/",
                },
            },
            "mux": {"enabled": False},
        }
        return {
            "log": {"loglevel": "warning", "access": "none", "dnsLog": False},
            "inbounds": [{
                "tag": "system-vpn",
                "listen": "127.0.0.1",
                "port": port,
                "protocol": "socks",
                "settings": {"auth": "noauth", "udp": True},
            }],
            "outbounds": [primary, reserve],
            "routing": {
                "rules": [{"type": "field", "network": "tcp,udp", "balancerTag": "preferred-vpn"}],
                "balancers": [{
                    "tag": "preferred-vpn",
                    # Only the main profile is a candidate; fallback never wins on latency.
                    "selector": ["primary"],
                    "fallbackTag": "reserve",
                    "strategy": {"type": "random"},
                }],
            },
            "observatory": {
                "subjectSelector": ["primary"],
                "probeUrl": "https://www.gstatic.com/generate_204",
                "probeInterval": "15s",
                "enableConcurrency": True,
            },
        }


    def main():
        credentials = Path(os.environ["CREDENTIALS_DIRECTORY"])
        target = Path(os.environ["RUNTIME_DIRECTORY"]) / "config.json"
        config = build_config(
            json.loads((credentials / "primary.json").read_text()),
            json.loads((credentials / "reserve.json").read_text()),
        )
        os.umask(0o077)
        fd, temporary = tempfile.mkstemp(prefix="config-", dir=target.parent)
        try:
            with os.fdopen(fd, "w") as output:
                json.dump(config, output, indent=2)
                output.write("\n")
            os.replace(temporary, target)
        finally:
            Path(temporary).unlink(missing_ok=True)


    if __name__ == "__main__":
        main()
  '';
in
{
  # VPN profile options
  options.local.vpn = {
    profile = lib.mkOption {
      type = lib.types.enum [ "default" "usa" "apple" ];
      default = "default";
      description = "Primary VPN profile; apple uses Xray for XHTTP with automatic fallback.";
    };
    reserveProfile = lib.mkOption {
      type = lib.types.enum [ "default" "usa" ];
      default = "default";
      description = "Fallback profile for the XHTTP primary; default is the existing NL server.";
    };
    secretsDirectory = lib.mkOption {
      type = lib.types.str;
      default = "/home/mny315/.local/share/nixos-secrets";
      description = "Private profiles: default.json and usa.json (sing-box), apple.json (Xray); outside the repository.";
    };
  };

  config = {
    # Xray compatibility checks
    assertions = lib.optionals useXray [
      {
        assertion = lib.versionAtLeast pkgs.xray.version "26.10.31";
        message = "The XHTTP VPN needs Xray 26.10.31 or newer.";
      }
      {
        assertion = lib.all
          (inbound: (inbound.type or "") != "tun" || (inbound.auto_redirect_output_mark or 8228) == 8228)
          config.services.sing-box.settings.inbounds;
        message = "Xray's bypass mark must match sing-box's auto_redirect_output_mark (8228).";
      }
    ];

    # Allow local network admins to toggle the VPN from the bar.
    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id === "org.freedesktop.systemd1.manage-units" &&
              action.lookup("unit") === "sing-box.service" &&
              (action.lookup("verb") === "start" || action.lookup("verb") === "stop") &&
              subject.local && subject.active && subject.isInGroup("networkmanager")) {
            return polkit.Result.YES;
          }
        });
      '';
    };

    # TUN and nftables
    networking.firewall.checkReversePath = false;
    networking.firewall.trustedInterfaces = [ tunName ];
    networking.nftables.enable = true;

    # sing-box tunnel
    services.sing-box = {
      enable = true;

      # Allow Cronet's linker flag.
      package = pkgs.sing-box.overrideAttrs (old: {
        env = old.env // {
          CGO_LDFLAGS_ALLOW = "-l:libcronet[.]a";
        };
      });

      settings = {
        log = {
          level = "info";
          timestamp = true;
        };

        dns = {
          servers = [
            {
              type = "https";
              tag = "cloudflare";
              server = "1.1.1.1";
              server_port = 443;
              path = "/dns-query";
              detour = "proxy";
            }
          ];

          final = "cloudflare";
          strategy = "ipv4_only";

          # Match domain exceptions through TUN.
          reverse_mapping = true;
        };

        inbounds = [
          {
            type = "tun";
            tag = "tun-in";

            interface_name = tunName;
            address = [ "172.19.0.1/30" ];
            mtu = 1500;

            auto_route = true;
            # Block IPv6 bypass.
            strict_route = true;
            auto_redirect = true;
            stack = "system";
          }
        ];

        # Load private profiles at service start.
        outbounds = [
          (if useXray then {
            type = "socks";
            tag = "proxy";
            server = "127.0.0.1";
            server_port = 10830;
            version = "5";
            bind_interface = "lo";
          } else {
            _secret = secretFile;
            quote = false;
          })
          {
            type = "direct";
            tag = "direct";
          }
        ];

        route = {
          auto_detect_interface = true;
          final = "proxy";

          rules = [
            {
              port = 53;
              action = "hijack-dns";
            }

            # Direct routes for DTF, Minecraft and its hosting panel
            {
              domain_suffix = [ "dtf.ru" ];
              action = "route";
              outbound = "direct";
            }

            {
              domain = [ "siemens.cringe.team" "anycast.joinserver.xyz" ];
              domain_suffix = [ ".siemens.cringe.team" ".joinserver.xyz" ];
              ip_cidr = [ "31.57.117.1/32" ];
              port = [ 25565 25953 ];
              action = "route";
              outbound = "direct";
            }

            {
              domain = [ "mgr.hosting-minecraft.pro" ];
              ip_cidr = [ "5.252.32.9/32" ];
              port = [ 443 25565 25953 ];
              action = "route";
              outbound = "direct";
            }

            {
              ip_is_private = true;
              outbound = "direct";
            }
          ];
        };
      };
    };

    # sing-box dependencies and profile checks
    systemd.services.sing-box = {
      unitConfig.RequiresMountsFor = vpn.secretsDirectory;
      requires = lib.optional useXray "vless-xray.service";
      after = lib.optional useXray "vless-xray.service";
      serviceConfig = {
        # Replace the default capability lists with TUN permissions.
        CapabilityBoundingSet = [ "" "CAP_NET_ADMIN" "CAP_NET_RAW" ];
        AmbientCapabilities = [ "" "CAP_NET_ADMIN" "CAP_NET_RAW" ];
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        UMask = "0077";

        # The privileged pre-start check can read private profiles.
        ExecStartPre = lib.mkBefore (lib.optionals (!useXray) [
          "+${pkgs.writeShellScript "check-vpn-profile" ''
            set -eu
            ${pkgs.jq}/bin/jq -e '
              type == "object" and .type == "vless" and .tag == "proxy"
              and (.uuid | type == "string" and length > 0)
            ' ${lib.escapeShellArg secretFile} >/dev/null
          ''}"
        ]);
      };
    };

    # Start and stop Xray with sing-box.
    systemd.services.vless-xray = lib.mkIf useXray {
      description = "VLESS XHTTP primary with automatic fallback";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      partOf = [ "sing-box.service" ];
      unitConfig.RequiresMountsFor = vpn.secretsDirectory;
      serviceConfig = {
        Type = "exec";
        DynamicUser = true;
        RuntimeDirectory = "vless-xray";
        RuntimeDirectoryMode = "0700";
        LoadCredential = [
          "primary.json:${secretFile}"
          "reserve.json:${vpn.secretsDirectory}/${vpn.reserveProfile}.json"
        ];
        ExecStartPre = [
          "${pkgs.python3}/bin/python3 ${prepareXrayConfig}"
          "${pkgs.xray}/bin/xray run -test -config /run/vless-xray/config.json"
        ];
        ExecStart = "${pkgs.xray}/bin/xray run -config /run/vless-xray/config.json";
        Restart = "on-failure";
        RestartSec = 5;
        UMask = "0077";
        # Allow Xray to mark sockets for TUN bypass.
        AmbientCapabilities = [ "CAP_NET_RAW" ];
        CapabilityBoundingSet = [ "CAP_NET_RAW" ];
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectClock = true;
        ProtectHostname = true;
        RestrictSUIDSGID = true;
        RestrictRealtime = true;
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        SystemCallArchitectures = "native";
        RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" ];
        LimitNOFILE = 65536;
        TasksMax = 256;
        MemoryMax = "384M";
      };
    };
  };
}
