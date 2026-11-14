{ config, pkgs, ... }:

let
  launcher = pkgs.stdenv.mkDerivation {
    pname = "steam-controller-launcher";
    version = "1";
    dontUnpack = true;
    passAsFile = [ "source" ];
    source = ''
      #define _POSIX_C_SOURCE 200809L
      #include <ctype.h>
      #include <errno.h>
      #include <fcntl.h>
      #include <glob.h>
      #include <limits.h>
      #include <poll.h>
      #include <signal.h>
      #include <stdbool.h>
      #include <stdio.h>
      #include <stdlib.h>
      #include <string.h>
      #include <dirent.h>
      #include <sys/stat.h>
      #include <sys/types.h>
      #include <sys/wait.h>
      #include <time.h>
      #include <unistd.h>

      enum { MAX_CONTROLLERS = 64, SCAN_INTERVAL_MS = 3000, LAUNCH_INTERVAL_MS = 15000 };
      struct controller {
          char name[NAME_MAX + 1];
          int fd;
          bool pressed, present, warned;
      };

      static long long monotonic_ms(void) {
          struct timespec now;
          if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) {
              perror("clock_gettime");
              exit(EXIT_FAILURE);
          }
          return (long long)now.tv_sec * 1000 + now.tv_nsec / 1000000;
      }

      static bool controller_node(const char *name) {
          char path[PATH_MAX], line[256];
          unsigned bus, vendor = 0, product = 0;
          snprintf(path, sizeof(path), "/sys/class/hidraw/%s/device/uevent", name);
          FILE *file = fopen(path, "r");
          if (!file) return false;
          while (fgets(line, sizeof(line), file)) {
              if (sscanf(line, "HID_ID=%x:%x:%x", &bus, &vendor, &product) == 3) break;
          }
          fclose(file);
          if (vendor != 0x28de || product < 0x1302 || product > 0x1305) return false;
          if (product == 0x1304 || product == 0x1305) {
              // Puck interfaces 2–5 are controller slots; interface 6 is its dock.
              snprintf(path, sizeof(path), "/sys/class/hidraw/%s/device/../bInterfaceNumber", name);
              file = fopen(path, "r");
              if (!file) return false;
              unsigned interface = 0;
              int found = fscanf(file, "%x", &interface);
              fclose(file);
              if (found != 1 || interface < 2 || interface > 5) return false;
          }
          return true;
      }

      static void close_controller(struct controller *controller) {
          if (controller->fd >= 0) close(controller->fd);
          controller->fd = -1;
          controller->pressed = false;
      }

      static void scan_controllers(struct controller *controllers, size_t *count) {
          glob_t nodes = {0};
          int result = glob("/sys/class/hidraw/hidraw*", 0, NULL, &nodes);
          if (result != 0 && result != GLOB_NOMATCH) {
              globfree(&nodes);
              return;
          }
          for (size_t i = 0; i < *count; ++i) controllers[i].present = false;
          for (size_t i = 0; i < nodes.gl_pathc; ++i) {
              const char *name = strrchr(nodes.gl_pathv[i], '/') + 1;
              if (strlen(name) > NAME_MAX || !controller_node(name)) continue;
              size_t index = 0;
              while (index < *count && strcmp(controllers[index].name, name)) ++index;
              if (index == *count) {
                  if (*count == MAX_CONTROLLERS) continue;
                  controllers[index] = (struct controller){ .fd = -1 };
                  strcpy(controllers[index].name, name);
                  ++*count;
              }
              struct controller *controller = &controllers[index];
              controller->present = true;
              if (controller->fd >= 0) continue;
              char path[PATH_MAX];
              snprintf(path, sizeof(path), "/dev/%s", name);
              controller->fd = open(path, O_RDONLY | O_NONBLOCK | O_CLOEXEC);
              if (controller->fd < 0) {
                  if (!controller->warned) fprintf(stderr, "Cannot read %s: %s\n", path, strerror(errno));
                  controller->warned = true;
              } else {
                  controller->warned = false;
                  fprintf(stderr, "Watching Steam Controller: %s\n", path);
              }
          }
          globfree(&nodes);
          for (size_t i = 0; i < *count;) {
              if (controllers[i].present) { ++i; continue; }
              close_controller(&controllers[i]);
              controllers[i] = controllers[--*count];
          }
      }

      static bool steam_running(void) {
          DIR *processes = opendir("/proc");
          if (!processes) return true;
          bool running = false;
          struct dirent *entry;
          while ((entry = readdir(processes))) {
              if (!isdigit((unsigned char)entry->d_name[0])) continue;
              char path[PATH_MAX], name[32];
              struct stat info;
              snprintf(path, sizeof(path), "/proc/%s", entry->d_name);
              if (stat(path, &info) != 0 || info.st_uid != getuid()) continue;
              snprintf(path, sizeof(path), "/proc/%s/comm", entry->d_name);
              FILE *file = fopen(path, "r");
              if (!file) continue;
              running = fgets(name, sizeof(name), file) && !strcmp(name, "steam\n");
              fclose(file);
              if (running) break;
          }
          closedir(processes);
          return running;
      }

      static bool steam_button(struct controller *controller, const unsigned char *report, size_t size) {
          if (size >= 2 && (report[0] == 0x46 || report[0] == 0x79) && report[1] == 1)
              controller->pressed = false;
          if (size < 6 || (report[0] != 0x42 && report[0] != 0x45 && report[0] != 0x47)) return false;
          // SDL Triton format: report ID, sequence, little-endian u32 buttons.
          // Steam is bit 16 of the buttons, i.e. byte 4, bit 0 of the report.
          bool pressed = (report[4] & 1) != 0;
          bool rising = pressed && !controller->pressed;
          controller->pressed = pressed;
          return rising;
      }

      static bool launch_steam(void) {
          pid_t child = fork();
          if (child < 0) { perror("fork"); return false; }
          if (child == 0) {
              // Keep the NixOS Steam wrapper and its configured extraArgs.
              execl("${pkgs.systemd}/bin/systemd-run", "systemd-run",
                    "--user", "--collect", "--quiet", "--unit=steam-controller-steam",
                    "--working-directory=${config.home.homeDirectory}",
                    "/run/current-system/sw/bin/steam", (char *)NULL);
              perror("systemd-run");
              _exit(127);
          }
          long long deadline = monotonic_ms() + 5000;
          int status;
          while (true) {
              pid_t result = waitpid(child, &status, WNOHANG);
              if (result == child) return WIFEXITED(status) && WEXITSTATUS(status) == 0;
              if (result < 0 && errno != EINTR) { perror("waitpid"); return false; }
              if (monotonic_ms() >= deadline) {
                  kill(child, SIGKILL);
                  while (waitpid(child, &status, 0) < 0 && errno == EINTR) {}
                  fprintf(stderr, "systemd-run timed out\n");
                  return false;
              }
              struct timespec delay = { .tv_nsec = 20000000 };
              nanosleep(&delay, NULL);
          }
      }

      int main(void) {
          struct controller controllers[MAX_CONTROLLERS] = {0};
          struct pollfd fds[MAX_CONTROLLERS];
          size_t count = 0;
          long long next_scan = 0, last_launch = -LAUNCH_INTERVAL_MS;
          while (true) {
              long long now = monotonic_ms();
              if (now >= next_scan) {
                  scan_controllers(controllers, &count);
                  next_scan = now + SCAN_INTERVAL_MS;
              }
              for (size_t i = 0; i < count; ++i)
                  fds[i] = (struct pollfd){ .fd = controllers[i].fd, .events = POLLIN };
              long long remaining = next_scan - monotonic_ms();
              int ready = poll(fds, count, remaining > 0 ? (int)remaining : 0);
              if (ready < 0) {
                  if (errno == EINTR) continue;
                  perror("poll");
                  return EXIT_FAILURE;
              }
              for (size_t i = 0; i < count; ++i) {
                  if (fds[i].revents & POLLIN) {
                      unsigned char report[4096];
                      ssize_t size = read(controllers[i].fd, report, sizeof(report));
                      if (size < 0 && (errno == EAGAIN || errno == EINTR)) continue;
                      if (size <= 0) { close_controller(&controllers[i]); continue; }
                      if (!steam_button(&controllers[i], report, (size_t)size)) continue;
                      now = monotonic_ms();
                      if (now - last_launch < LAUNCH_INTERVAL_MS || steam_running()) continue;
                      if (launch_steam()) {
                          last_launch = monotonic_ms();
                          fprintf(stderr, "Steam button pressed: started steam-controller-steam.service\n");
                      } else {
                          fprintf(stderr, "Could not launch Steam\n");
                      }
                  } else if (fds[i].revents & (POLLERR | POLLHUP | POLLNVAL)) {
                      close_controller(&controllers[i]);
                  }
              }
          }
      }
    '';
    buildPhase = ''
      runHook preBuild
      $CC -std=c11 -O2 -Wall -Wextra -Werror -x c "$sourcePath" -o steam-controller-launcher
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      install -Dm755 steam-controller-launcher "$out/bin/steam-controller-launcher"
      runHook postInstall
    '';
  };
in

{
  # The Steam Controller's Guide button is a vendor HID report, not an XKB key.
  # Steam's existing udev rules grant the active user access to this device.
  systemd.user.services.steam-controller-launcher = {
    Unit = {
      Description = "Launch Steam with the Steam Controller button";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "NIRI_SOCKET";
    };

    Service = {
      ExecStart = "${launcher}/bin/steam-controller-launcher";
      Restart = "on-failure";
      RestartSec = 3;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
