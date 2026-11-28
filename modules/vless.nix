{ config, lib, pkgs, ... }:

let
  # Tunnel and profiles
  tunName = "vless0";
  vpn = config.local.vpn;
  profiles = vpn.runtimeProfiles;
  useXray = builtins.elem "apple" profiles;
  selection = "/var/lib/ananke-vless/profile";
  profileLabels = {
    apple = "Apple XHTTP (automatic fallback)";
    default = "Netherlands";
    usa = "USA";
  };
  profilePattern = lib.concatStringsSep "|" profiles;
  allowedUnit = lib.concatMapStringsSep " ||\n              " (id:
    ''action.lookup("unit") === "ananke-vless-profile@${id}.service"''
  ) profiles;
  secretsDirectory = lib.escapeShellArg vpn.secretsDirectory;
  systemctl = "${pkgs.systemd}/bin/systemctl";

  selectedProfile = pkgs.writeShellScript "ananke-vless-selected-profile" ''
    if [ -f ${selection} ]; then
      read -r saved < ${selection} || true
      case "$saved" in
        ${profilePattern}) printf '%s\n' "$saved"; exit 0 ;;
      esac
    fi
    printf '%s\n' ${lib.escapeShellArg vpn.profile}
  '';

  checkProfile = pkgs.writeShellScript "ananke-vless-check-profile" ''
    set -eu
    case "$1" in
      apple)
        ${pkgs.jq}/bin/jq -e '
          .outbounds[0] as $outbound
          | $outbound.protocol == "vless"
          and $outbound.streamSettings.network == "xhttp"
          and $outbound.streamSettings.security == "reality"
        ' ${secretsDirectory}/apple.json >/dev/null
        ${pkgs.jq}/bin/jq -e '
          .type == "vless" and .transport == null and .tls.reality.enabled == true
        ' ${secretsDirectory}/${vpn.reserveProfile}.json >/dev/null
        ;;
      default|usa)
        ${pkgs.jq}/bin/jq -e '
          .type == "vless" and .tag == "proxy"
          and (.uuid | type == "string" and length > 0)
        ' ${secretsDirectory}/"$1.json" >/dev/null
        ;;
      *)
        exit 1
        ;;
    esac
  '';

  prepareSingBoxProfile = pkgs.writeShellScript "ananke-vless-prepare-sing-box" ''
    set -eu
    profile=$(${selectedProfile})
    ${checkProfile} "$profile"
    if [ "$profile" = apple ]; then
      ${systemctl} is-active --quiet vless-xray.service
      exit
    fi
    config="$RUNTIME_DIRECTORY/config.json"
    temporary=$(mktemp "$RUNTIME_DIRECTORY/config.XXXXXX")
    trap 'rm -f "$temporary"' EXIT
    ${pkgs.jq}/bin/jq --slurpfile profile ${secretsDirectory}/"$profile.json" '
      (.outbounds[] | select(.tag == "proxy")) = $profile[0]
    ' "$config" > "$temporary"
    chown --reference="$config" "$temporary"
    mv -f "$temporary" "$config"
  '';

  selectProfile = pkgs.writeShellScript "ananke-vless-select-profile" ''
    set -eu
    case "$1" in
      ${profilePattern}) ;;
      *) exit 1 ;;
    esac
    exec 9>"$STATE_DIRECTORY/lock"
    ${pkgs.util-linux}/bin/flock -x 9
    previous=$(${selectedProfile})
    [ "$1" != "$previous" ] || exit 0
    ${checkProfile} "$1"

    write_profile() {
      local temporary
      temporary=$(mktemp "$STATE_DIRECTORY/profile.XXXXXX")
      if ! { printf '%s\n' "$1" > "$temporary" &&
             chmod 0644 "$temporary" &&
             mv -f "$temporary" ${selection}; }; then
        rm -f "$temporary"
        return 1
      fi
    }

    if ! ${systemctl} is-active --quiet sing-box.service; then
      write_profile "$1"
      exit
    fi
    ${systemctl} stop sing-box.service
    had_selection=false
    if [ -f ${selection} ]; then
      had_selection=true
    fi
    if ! write_profile "$1"; then
      ${systemctl} start sing-box.service
      exit 1
    fi
    if ${systemctl} start sing-box.service; then
      exit 0
    fi
    ${systemctl} stop sing-box.service
    if "$had_selection"; then
      write_profile "$previous"
    else
      rm -f ${selection}
    fi
    ${systemctl} start sing-box.service
    exit 1
  '';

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
    runtimeProfiles = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [ "default" "usa" "apple" ]);
      default = [ vpn.profile ];
      description = "Provisioned VLESS profiles available for live selection in Ananke.";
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
    assertions = [
      {
        assertion = builtins.elem vpn.profile profiles && lib.unique profiles == profiles;
        message = "VLESS runtime profiles must be unique and include the default profile.";
      }
    ] ++ lib.optionals useXray [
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

    environment.etc."ananke/vless.json".text = builtins.toJSON {
      defaultProfile = vpn.profile;
      profiles = map (id: { inherit id; label = profileLabels.${id}; }) profiles;
    };

    # Allow local network admins to operate the VPN from the bar.
    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id !== "org.freedesktop.systemd1.manage-units" ||
              !subject.isInGroup("networkmanager")) {
            return;
          }
          // Ananke runs under the user's systemd manager outside the login scope.
          var userManager = /^user@[0-9]+[.]service$/.test(subject.system_unit);
          if (!(subject.local && subject.active) && !userManager) {
            return;
          }
          var verb = action.lookup("verb");
          if (action.lookup("unit") === "sing-box.service" &&
              (verb === "start" || verb === "stop")) {
            return polkit.Result.YES;
          }
          if (verb === "start" && (${allowedUnit})) {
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

        # The pre-start hook replaces the proxy outbound for direct VLESS profiles.
        outbounds = [
          {
            type = "socks";
            tag = "proxy";
            server = "127.0.0.1";
            server_port = 10830;
            version = "5";
            bind_interface = "lo";
          }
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
      wants = lib.optional useXray "vless-xray.service";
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

        ExecStartPre = lib.mkAfter [
          "+${prepareSingBoxProfile}"
          "${lib.getExe config.services.sing-box.package} check -c /run/sing-box/config.json"
        ];
        ExecStartPost = "${pkgs.writeShellScript "ananke-vless-wait-for-tunnel" ''
          for attempt in {1..50}; do
            [ ! -e /sys/class/net/${tunName}/ifindex ] || exit 0
            sleep 0.1
          done
          echo "sing-box did not create ${tunName}" >&2
          exit 1
        ''}";
      };
    };

    systemd.services."ananke-vless-profile@" = {
      description = "Select VLESS profile %i";
      unitConfig.RequiresMountsFor = vpn.secretsDirectory;
      serviceConfig = {
        Type = "oneshot";
        StateDirectory = "ananke-vless";
        StateDirectoryMode = "0755";
        TimeoutStartSec = 80;
        ExecStart = "${selectProfile} %i";
      };
      path = [ pkgs.coreutils ];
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
        ExecCondition = "${pkgs.writeShellScript "ananke-vless-wants-xray" ''
          test "$(${selectedProfile})" = apple
        ''}";
        LoadCredential = [
          "primary.json:${vpn.secretsDirectory}/apple.json"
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
