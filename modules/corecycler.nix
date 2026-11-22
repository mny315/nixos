{ config, inputs, lib, pkgs, ... }:

let
  inherit (config.boot.kernelPackages) kernel;
  user = "mny315";
  coStateSource = pkgs.writeText "corecycler-co-state.py" ''
    """Persist manually applied CO values and restore them once after each boot."""

    import json
    import sys
    import time
    from pathlib import Path

    from corecycler.config.paths import atomic_write, user_home


    def profile_path():
        return user_home() / ".config/corecycler/persistent-co.json"


    def cpu_identity(topology):
        return {
            "name": topology.model_name,
            "family": topology.family,
            "model": topology.model,
            "cores": sorted(topology.cores),
        }


    def read_offsets(smu, topology):
        offsets = {str(cid): smu.get_co_offset(cid) for cid in sorted(topology.cores)}
        if any(type(value) is not int for value in offsets.values()):
            raise ValueError("Cannot read all current CO offsets; saved profile was kept")
        return offsets


    def save_current(smu, topology):
        profile = {"cpu": cpu_identity(topology), "offsets": read_offsets(smu, topology)}
        path = profile_path()
        path.parent.mkdir(parents=True, exist_ok=True)
        atomic_write(path, json.dumps(profile, indent=2) + "\n")


    def restore_profile(smu, topology, profile):
        if profile.get("cpu") != cpu_identity(topology):
            raise ValueError("Saved CO profile belongs to a different CPU/topology")
        offsets = profile.get("offsets", {})
        low, high = smu.commands.co_range
        if set(offsets) != {str(cid) for cid in topology.cores} or any(
            type(value) is not int or not low <= value <= high for value in offsets.values()
        ):
            raise ValueError("Invalid or incomplete saved CO offsets")
        original = read_offsets(smu, topology)
        changed = []
        for cid in sorted(topology.cores):
            key = str(cid)
            if original[key] == offsets[key]:
                continue
            changed.append(cid)
            if not smu.set_co_offset(cid, offsets[key]):
                for previous in reversed(changed):
                    smu.set_co_offset(previous, original[str(previous)])
                raise RuntimeError(f"Failed to restore core {cid}; attempted rollback")
            print(f"Restored core {cid} CO to {offsets[key]}", flush=True)


    def main():
        from PySide6.QtCore import QLockFile

        from corecycler.engine.topology import detect_topology
        from corecycler.smu.commands import detect_generation, get_commands
        from corecycler.smu.driver import RyzenSMU, core_map_blocked

        mode = sys.argv[1] if len(sys.argv) == 2 else ""
        if mode not in ("save", "restore"):
            raise ValueError("Usage: python -m corecycler.co_state save|restore")
        if mode == "restore" and not profile_path().exists():
            return

        state_dir = user_home() / ".local/state/corecycler"
        state_dir.mkdir(parents=True, exist_ok=True)
        marker = state_dir / "co-restore-boot-id"
        boot_id = Path("/proc/sys/kernel/random/boot_id").read_text()
        if mode == "restore" and marker.exists() and marker.read_text() == boot_id:
            return

        lock_dir = user_home() / ".local/share/corecycler"
        lock_dir.mkdir(parents=True, exist_ok=True)
        lock = QLockFile(str(lock_dir / "corecycler.lock"))
        if not lock.tryLock(0):
            if mode == "restore":
                print("CoreCycler is running; deferring CO restore until it exits", flush=True)
                raise SystemExit(75)
            raise RuntimeError("CoreCycler is running; refusing to change its CO offsets")
        try:
            # The user manager can start before the system SMU permission service.
            for attempt in range(30):
                if RyzenSMU.is_available():
                    topology = detect_topology()
                    commands = get_commands(
                        detect_generation(topology.family, topology.model, topology.model_name)
                    )
                    if commands is None or not commands.has_co:
                        raise ValueError("CPU does not support Curve Optimizer")
                    smu = RyzenSMU(commands)
                    if smu.check_writable()[0]:
                        break
                if attempt == 29:
                    raise RuntimeError("ryzen_smu is unavailable or not writable")
                time.sleep(1)
            smu.set_topology(topology)
            if core_map_blocked(smu) is not None:
                raise ValueError(smu.core_map_error)
            if mode == "save":
                save_current(smu, topology)
                print(f"Saved current CO offsets to {profile_path()}")
            else:
                restore_profile(smu, topology, json.loads(profile_path().read_text()))
                atomic_write(marker, boot_id)
        finally:
            lock.unlock()


    if __name__ == "__main__":
        main()
  '';
  coStateTests = pkgs.writeText "corecycler-test-co-state.py" ''
    """Local CO persistence: validation, rollback, login restore and manual GUI writes."""

    import json
    import sys
    from types import SimpleNamespace
    from unittest.mock import MagicMock

    import pytest

    from corecycler import co_state as cs


    @pytest.fixture
    def setup_state(tmp_path, monkeypatch):
        monkeypatch.setattr(cs, "user_home", lambda: tmp_path)
        topology = SimpleNamespace(model_name="Test CPU", family=26, model=68, cores={0: None, 1: None})
        smu = MagicMock()
        smu.commands.co_range = (-60, 60)
        smu.get_co_offset.side_effect = lambda cid: [-45, -30][cid]
        smu.set_co_offset.return_value = True
        return topology, smu


    def test_save_reads_hardware_and_failed_read_keeps_profile(setup_state):
        topology, smu = setup_state
        cs.save_current(smu, topology)
        saved = cs.profile_path().read_text()
        assert json.loads(saved)["offsets"] == {"0": -45, "1": -30}
        smu.get_co_offset.side_effect = lambda cid: None
        with pytest.raises(ValueError):
            cs.save_current(smu, topology)
        assert cs.profile_path().read_text() == saved


    @pytest.mark.parametrize("offsets", [{"0": -45}, {"0": -61, "1": 0}, {"0": True, "1": 0}])
    def test_invalid_offsets_never_write(setup_state, offsets):
        topology, smu = setup_state
        with pytest.raises(ValueError):
            cs.restore_profile(smu, topology, {"cpu": cs.cpu_identity(topology), "offsets": offsets})
        smu.set_co_offset.assert_not_called()


    def test_different_cpu_never_writes(setup_state):
        topology, smu = setup_state
        with pytest.raises(ValueError):
            cs.restore_profile(smu, topology, {"cpu": {"name": "Other CPU"}})
        smu.set_co_offset.assert_not_called()


    def test_restore_skips_unchanged_and_verifies_via_driver(setup_state):
        topology, smu = setup_state
        cs.restore_profile(smu, topology, {"cpu": cs.cpu_identity(topology), "offsets": {"0": -45, "1": -25}})
        smu.set_co_offset.assert_called_once_with(1, -25)


    def test_partial_restore_rolls_back_including_failed_core(setup_state):
        topology, smu = setup_state
        smu.set_co_offset.side_effect = [True, False, True, True]
        with pytest.raises(RuntimeError, match="rollback"):
            cs.restore_profile(smu, topology, {"cpu": cs.cpu_identity(topology), "offsets": {"0": -40, "1": -25}})
        assert [call.args for call in smu.set_co_offset.call_args_list] == [(0, -40), (1, -25), (1, -30), (0, -45)]


    def test_login_restore_and_once_per_boot(setup_state, monkeypatch):
        import PySide6.QtCore as qt
        import corecycler.engine.topology as topology_module
        import corecycler.smu.commands as commands
        import corecycler.smu.driver as driver

        topology, smu = setup_state
        cs.save_current(smu, topology)
        smu.get_co_offset.side_effect = lambda cid: 0
        smu.check_writable.return_value = (True, "ok")
        smu.core_map_error = None
        factory = MagicMock(return_value=smu)
        factory.is_available.return_value = True
        monkeypatch.setattr(driver, "RyzenSMU", factory)
        monkeypatch.setattr(topology_module, "detect_topology", lambda: topology)
        monkeypatch.setattr(commands, "get_commands", lambda generation: smu.commands)
        monkeypatch.setattr(qt, "QLockFile", MagicMock())
        monkeypatch.setattr(sys, "argv", ["co_state", "restore"])
        cs.main()
        assert [call.args for call in smu.set_co_offset.call_args_list] == [(0, -45), (1, -30)]
        cs.main()
        assert smu.set_co_offset.call_count == 2


    def test_gui_saves_manual_changes_and_ignores_dry_run(setup_state, monkeypatch):
        from PySide6.QtWidgets import QApplication

        import corecycler.gui.smu_tab as tab_module

        topology, smu = setup_state
        app = QApplication.instance() or QApplication([])
        assert app is not None
        monkeypatch.setattr(tab_module, "QMessageBox", MagicMock())
        tab = tab_module.SMUTab()
        tab._topology = topology
        tab._smu = smu
        tab._save_persistent_co()
        assert json.loads(cs.profile_path().read_text())["offsets"]["0"] == -45
        cs.profile_path().unlink()
        tab._dry_run_cb.setChecked(True)
        tab._save_persistent_co()
        assert not cs.profile_path().exists()
        tab._dry_run_cb.setChecked(False)
        smu.get_co_offset.side_effect = lambda cid: None
        tab._save_persistent_co()
        tab_module.QMessageBox.warning.assert_called_once()


    def test_busy_restore_retries_latest_profile_after_gui_closes(setup_state, monkeypatch):
        import PySide6.QtCore as qt
        import corecycler.engine.topology as topology_module
        import corecycler.smu.commands as commands
        import corecycler.smu.driver as driver

        topology, smu = setup_state
        cs.save_current(smu, topology)
        lock = MagicMock()
        lock.tryLock.side_effect = [False, True]
        factory = MagicMock(return_value=smu)
        factory.is_available.return_value = True
        smu.check_writable.return_value = (True, "ok")
        smu.core_map_error = None
        monkeypatch.setattr(driver, "RyzenSMU", factory)
        monkeypatch.setattr(topology_module, "detect_topology", lambda: topology)
        monkeypatch.setattr(commands, "get_commands", lambda generation: smu.commands)
        monkeypatch.setattr(qt, "QLockFile", lambda path: lock)
        monkeypatch.setattr(sys, "argv", ["co_state", "restore"])

        with pytest.raises(SystemExit) as busy:
            cs.main()
        assert busy.value.code == 75
        factory.assert_not_called()
        smu.set_co_offset.assert_not_called()
        assert not (cs.user_home() / ".local/state/corecycler/co-restore-boot-id").exists()

        # A manual change while the GUI is open must supersede the old profile.
        smu.get_co_offset.side_effect = lambda cid: [-40, -25][cid]
        cs.save_current(smu, topology)
        smu.get_co_offset.side_effect = lambda cid: 0
        cs.main()
        assert [call.args for call in smu.set_co_offset.call_args_list] == [(0, -40), (1, -25)]
        lock.unlock.assert_called_once()
        cs.main()
        assert smu.set_co_offset.call_count == 2


    @pytest.mark.parametrize("scenario", ["save", "invalid", "missing", "locked", "unsupported", "unavailable", "map"])
    def test_command_guards_and_save(setup_state, monkeypatch, scenario):
        import PySide6.QtCore as qt
        import corecycler.engine.topology as topology_module
        import corecycler.smu.commands as commands
        import corecycler.smu.driver as driver

        topology, smu = setup_state
        lock = MagicMock()
        lock.tryLock.return_value = scenario != "locked"
        factory = MagicMock(return_value=smu)
        factory.is_available.return_value = scenario != "unavailable"
        smu.check_writable.return_value = (True, "ok")
        smu.core_map_error = "unknown map" if scenario == "map" else None
        monkeypatch.setattr(driver, "RyzenSMU", factory)
        monkeypatch.setattr(topology_module, "detect_topology", lambda: topology)
        monkeypatch.setattr(commands, "get_commands", lambda generation: None if scenario == "unsupported" else smu.commands)
        monkeypatch.setattr(qt, "QLockFile", lambda path: lock)
        monkeypatch.setattr(cs.time, "sleep", lambda seconds: None)
        monkeypatch.setattr(sys, "argv", ["co_state", "invalid" if scenario == "invalid" else "save"])
        if scenario == "missing":
            monkeypatch.setattr(sys, "argv", ["co_state", "restore"])
            cs.main()
            factory.assert_not_called()
        elif scenario == "save":
            cs.main()
            assert json.loads(cs.profile_path().read_text())["offsets"] == {"0": -45, "1": -30}
        else:
            with pytest.raises((ValueError, RuntimeError)):
                cs.main()
            smu.set_co_offset.assert_not_called()
  '';
  coStatePatch = pkgs.writeText "corecycler-persistent-co.patch" ''
    --- a/src/corecycler/gui/smu_tab.py
    +++ b/src/corecycler/gui/smu_tab.py
    @@ -149,7 +149,7 @@
             # warning
             warn = QLabel(
                 "\u26a0 CO offsets set via SMU are VOLATILE \u2014 they reset on reboot. "
    -            "Use BIOS for persistent values. Requires ryzen_smu kernel module and root access."
    +            "Manual changes are saved automatically and restored after login."
             )
             warn.setWordWrap(True)
             warn.setStyleSheet(f"color: {theme.COLOR_ORANGE}; padding: 8px;")
    @@ -278,7 +278,7 @@
                 f"Confirm CO Write{dry_tag}",
                 f"{detail}\n\n"
                 "This will modify CPU voltage curve settings via the SMU.\n"
    -            "  \u2022 Values are VOLATILE and reset on reboot.\n"
    +            "  \u2022 Manual values are saved and restored automatically after login.\n"
                 "  \u2022 Your BIOS PBO settings are NOT affected.\n"
                 "  \u2022 Incorrect values may cause instability until next reboot.\n\n"
                 "Continue?",
    @@ -334,6 +334,7 @@

             success = self._smu.set_co_offset(core_id, value)
             if success:
    +            self._save_persistent_co()
                 row = self._core_row_map().get(core_id)
                 if row is not None:
                     self._table.setItem(row, 2, _item(str(value)))
    @@ -365,6 +366,7 @@
                     if not self._smu.set_co_offset(core_id, value):
                         failed.append(core_id)

    +            self._save_persistent_co()
                 if failed:
                     QMessageBox.warning(self, "Error", f"Failed to set CO for cores: {failed}")
                 else:
    @@ -398,6 +400,7 @@
                     for core_id in self._spinboxes:
                         self._smu.set_co_offset(core_id, 0)
                     self._read_all_co()
    +            self._save_persistent_co()
             finally:
                 self._apply_all_btn.setEnabled(True)
                 self._reset_btn.setEnabled(True)
    @@ -430,12 +433,26 @@
                 return

             ok, failed = self._smu.restore_co_offsets()
    +        self._save_persistent_co()
             if ok:
                 self._read_all_co()
                 QMessageBox.information(self, "Restored", "CO offsets restored from backup.")
             else:
                 QMessageBox.warning(self, "Partial Failure", f"Failed to restore CO for cores: {failed}")
                 self._read_all_co()
    +
    +    def _save_persistent_co(self) -> None:
    +        if not self._smu or not self._topology or self._dry_run_cb.isChecked():
    +            return
    +        from corecycler.co_state import save_current
    +
    +        try:
    +            save_current(self._smu, self._topology)
    +        except (OSError, ValueError, RuntimeError) as error:
    +            QMessageBox.warning(
    +                self, "CO Profile Not Saved",
    +                f"CO changes could not be saved for the next login:\n{error}",
    +            )

         def set_tuner_running(self, running: bool) -> None:
             """Disable CO write operations while the auto-tuner controls SMU.
  '';
  corecycler = inputs.corecycler.packages.${pkgs.stdenv.hostPlatform.system}.full.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ coStatePatch ];
    postPatch = (old.postPatch or "") + ''
      cp ${coStateSource} src/corecycler/co_state.py
      cp ${coStateTests} tests/test_co_state.py
    '';
  });
  # Use Kbuild's install target so signing and compression match this kernel.
  ryzenSmu = (pkgs.callPackage "${inputs.corecycler}/nix/ryzen-smu.nix" {
    inherit kernel;
  }).overrideAttrs (old: {
    makeFlags = kernel.commonMakeFlags ++ (old.makeFlags or [ ]);
    dontStrip = true;
    installPhase = ''
      runHook preInstall
      moduleMakeFlags=()
      concatTo moduleMakeFlags makeFlags makeFlagsArray
      make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
        "''${moduleMakeFlags[@]}" M="$PWD" \
        INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=kernel/drivers/ryzen_smu \
        INSTALL_MOD_STRIP=1 modules_install
      runHook postInstall
    '';
  });
  corecyclerPython = pkgs.python3.withPackages (ps: [ ps.pyside6 ]);
  coState = pkgs.writeShellScript "corecycler-co-state" ''
    export PYTHONPATH=${corecycler}/${pkgs.python3.sitePackages}
    exec ${corecyclerPython}/bin/python -m corecycler.co_state "$@"
  '';
in

{
  environment.systemPackages = [ corecycler ];
  boot.extraModulePackages = [ ryzenSmu ];
  boot.kernelModules = [ "msr" "ryzen_smu" "nct6683" ];
  boot.kernel.sysctl."kernel.dmesg_restrict" = lib.mkDefault 0;

  users.groups.corecycler = { };
  users.users.${user}.extraGroups = [ "corecycler" ];
  services.udev.extraRules = ''
    SUBSYSTEM=="msr", KERNEL=="msr[0-9]*", GROUP="corecycler", MODE="0640"
  '';
  systemd.services.corecycler-smu-permissions = {
    description = "Set ryzen_smu sysfs permissions for corecycler group";
    after = [ "systemd-modules-load.service" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "/sys/kernel/ryzen_smu_drv/smu_args";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set -euo pipefail
      for node in smu_args mp1_smu_cmd rsmu_cmd smn; do
        chgrp corecycler "/sys/kernel/ryzen_smu_drv/$node"
        chmod 0660 "/sys/kernel/ryzen_smu_drv/$node"
      done
    '';
  };
  # CoreCycler enforces per-core affinity through AllowedCPUs scopes.
  # systemd's default user@ delegation omits cpuset.
  systemd.services."user@".serviceConfig.Delegate = [ "cpu" "cpuset" "memory" "pids" ];

  systemd.user.services.corecycler-restore-co = {
    description = "Restore saved CoreCycler Curve Optimizer offsets";
    unitConfig.ConditionUser = user;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${coState} restore";
      # Retry a busy GUI or any failed restore after the same safety delay.
      Restart = "on-failure";
      RestartSec = "3min";
      RemainAfterExit = true;
      TimeoutStartSec = 45;
    };
  };

  # Leave time after login to lower an unstable saved undervolt in the GUI.
  # The restore reads the profile at execution time, including any new values.
  systemd.user.timers.corecycler-restore-co = {
    description = "Restore saved Curve Optimizer offsets three minutes after login";
    wantedBy = [ "default.target" ];
    unitConfig.ConditionUser = user;
    timerConfig = {
      OnActiveSec = "3min";
      AccuracySec = "1s";
      Unit = "corecycler-restore-co.service";
    };
  };
}
