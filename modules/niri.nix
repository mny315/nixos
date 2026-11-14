{ lib, pkgs, ... }:

let
  # Niri exposes lock readiness through logind instead of Hyprland's protocol.
  hypridle = pkgs.hypridle.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      (pkgs.writeText "hypridle-logind-lock.patch" ''
        --- a/src/core/Hypridle.cpp
        +++ b/src/core/Hypridle.cpp
        @@ -11,6 +11,7 @@
         #include <algorithm>
         #include <thread>
         #include <mutex>
        +#include <cstdlib>
         #include <hyprutils/os/Process.hpp>

         CHypridle::CHypridle() {
        @@ -101,7 +102,11 @@
                 exit(1);
             }

        -    if (!m_sWaylandState.lockNotifier)
        +    // Niri publishes LockedHint only once all outputs are fully locked.
        +    m_useLogindLockedHint = !m_sWaylandState.lockNotifier && std::getenv("NIRI_SOCKET");
        +    const bool hasLockNotifier = m_sWaylandState.lockNotifier || m_useLogindLockedHint;
        +
        +    if (!hasLockNotifier)
                 Debug::log(WARN,
                            "Compositor is missing hyprland-lock-notify-v1!\n"
                            "general:inhibit_sleep=3, general:on_lock_cmd and general:on_unlock_cmd will not work.");
        @@ -118,15 +123,15 @@
                     m_inhibitSleepBehavior = SLEEP_INHIBIT_NORMAL;
                     break;
                 case 2: { // auto (enable, but wait until locked if before_sleep_cmd contains hyprlock, or loginctl lock-session and lock_cmd contains hyprlock.)
        -            if (m_sWaylandState.lockNotifier && std::string{*SLEEPCMD}.contains("hyprlock"))
        +            if (hasLockNotifier && std::string{*SLEEPCMD}.contains("hyprlock"))
                         m_inhibitSleepBehavior = SLEEP_INHIBIT_LOCK_NOTIFY;
        -            else if (m_sWaylandState.lockNotifier && std::string{*LOCKCMD}.contains("hyprlock") && std::string{*SLEEPCMD}.contains("lock-session"))
        +            else if (hasLockNotifier && std::string{*LOCKCMD}.contains("hyprlock") && std::string{*SLEEPCMD}.contains("lock-session"))
                         m_inhibitSleepBehavior = SLEEP_INHIBIT_LOCK_NOTIFY;
                     else
                         m_inhibitSleepBehavior = SLEEP_INHIBIT_NORMAL;
                 } break;
                 case 3: // wait until locked
        -            if (m_sWaylandState.lockNotifier)
        +            if (hasLockNotifier)
                         m_inhibitSleepBehavior = SLEEP_INHIBIT_LOCK_NOTIFY;
                     break;
                 default: Debug::log(ERR, "Invalid inhibit_sleep value: {}", *INHIBIT); break;
        @@ -139,7 +144,7 @@
             }

             setupDBUS();
        -    if (m_inhibitSleepBehavior != SLEEP_INHIBIT_NONE)
        +    if (m_inhibitSleepBehavior != SLEEP_INHIBIT_NONE && !(m_inhibitSleepBehavior == SLEEP_INHIBIT_LOCK_NOTIFY && m_isLocked))
                 inhibitSleep();
             enterEventLoop();
         }
        @@ -487,6 +492,18 @@
             }
         }

        +static void handleDbusSessionProperties(sdbus::Message msg) {
        +    std::string interface;
        +    std::map<std::string, sdbus::Variant> changed;
        +    msg >> interface >> changed;
        +    if (interface != "org.freedesktop.login1.Session" || !changed.contains("LockedHint"))
        +        return;
        +    if (changed.at("LockedHint").get<bool>())
        +        g_pHypridle->onLocked();
        +    else
        +        g_pHypridle->onUnlocked();
        +}
        +
         static void handleDbusSleep(sdbus::Message msg) {
             const std::string MEMBER = msg.getMemberName();

        @@ -608,6 +625,15 @@
                 proxy->callMethod("GetSession").onInterface("org.freedesktop.login1.Manager").withArguments(std::string{"auto"}).storeResultsTo(path);

                 m_sDBUSState.connection->addMatch("type='signal',path='" + path + "',interface='org.freedesktop.login1.Session'", ::handleDbusLogin);
        +        if (m_useLogindLockedHint) {
        +            m_sDBUSState.connection->addMatch(
        +                "type='signal',sender='org.freedesktop.login1',path='" + path +
        +                    "',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'",
        +                ::handleDbusSessionProperties);
        +            auto session = sdbus::createProxy(*systemConnection, sdbus::ServiceName{"org.freedesktop.login1"}, path);
        +            m_isLocked = session->getProperty("LockedHint").onInterface("org.freedesktop.login1.Session").get<bool>();
        +            Debug::log(LOG, "Using logind LockedHint notifications for Niri");
        +        }
                 m_sDBUSState.connection->addMatch("type='signal',path='/org/freedesktop/login1',interface='org.freedesktop.login1.Manager'", ::handleDbusSleep);
                 m_sDBUSState.login = sdbus::createProxy(*m_sDBUSState.connection, sdbus::ServiceName{"org.freedesktop.login1"}, sdbus::ObjectPath{"/org/freedesktop/login1"});
             } catch (std::exception& e) { Debug::log(WARN, "Couldn't connect to logind service ({})", e.what()); }
        --- a/src/core/Hypridle.hpp
        +++ b/src/core/Hypridle.hpp
        @@ -62,6 +62,7 @@
             bool    m_bTerminate    = false;
             bool    isIdled         = false;
             bool    m_isLocked      = false;
        +    bool    m_useLogindLockedHint = false;
             int64_t m_iInhibitLocks = 0;

             enum {
      '')
    ];
  });
in
{
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  services.libinput.enable = true;

  # Portals
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = false;
  };

  programs.hyprlock.enable = true;
  services.hypridle = {
    enable = true;
    package = hypridle;
  };
  # This session uses Niri; the module's default PATH also pulls in Hyprland.
  systemd.user.services.hypridle.path = lib.mkForce [ pkgs.hyprlock pkgs.procps ];

  home-manager.users.mny315 = {
    imports = [
      ../hm/niri.nix
      ../hm/theme/hyprlock.nix
    ];

    # Hypridle
    xdg.configFile."hypr/hypridle.conf".text = ''
      general {
          # The local Hypridle package also accepts Niri's logind LockedHint.
          inhibit_sleep = 3
          # Niri already forwards ScreenSaver inhibitors through Wayland.
          ignore_dbus_inhibit = true
          lock_cmd = ${pkgs.procps}/bin/pidof hyprlock || ${pkgs.hyprlock}/bin/hyprlock
          before_sleep_cmd = ${pkgs.systemd}/bin/loginctl lock-session
          after_sleep_cmd = ${pkgs.writeShellScript "hypridle-niri-monitors-on" ''
            if [ -n "''${NIRI_SOCKET:-}" ]; then
              exec ${pkgs.niri}/bin/niri msg action power-on-monitors
            fi
          ''}
      }

      listener {
          timeout = 1000
          on-timeout = ${pkgs.systemd}/bin/loginctl lock-session
      }

      listener {
          timeout = 1030
          on-timeout = ${pkgs.writeShellScript "hypridle-niri-monitors-off" ''
            if [ -n "''${NIRI_SOCKET:-}" ]; then
              exec ${pkgs.niri}/bin/niri msg action power-off-monitors
            fi
          ''}
      }
    '';
  };
}
