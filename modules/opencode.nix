{ lib, pkgs, ... }:

let
  # CUDA build for the RTX 5080
  llamaServer = pkgs.llama-cpp-cuda.overrideAttrs (old: {
    cmakeFlags = builtins.filter
      (flag: !(lib.hasPrefix "-DCMAKE_CUDA_ARCHITECTURES" flag))
      old.cmakeFlags
      ++ [ (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" "120") ];
  });

  # Local Qwen model
  modelName = "Qwen3.6-35B-A3B";
  model = pkgs.fetchurl {
    url = "https://huggingface.co/unsloth/Qwen3.6-35B-A3B-GGUF/resolve/a483e9e6cbd595906af30beda3187c2663a1118c/Qwen3.6-35B-A3B-UD-IQ3_S.gguf";
    sha256 = "66a3ca888ce13482b40c333db2432c0ebde3a7b13754fc29f0c6f5e89703ec66";
  };
  port = 8081;

  # Qwen coding preset
  generation = {
    temperature = 0.6;
    top_p = 0.95;
    top_k = 20;
    min_p = 0.0;
    presence_penalty = 0.0;
    repeat_penalty = 1.0;
    reasoning_budget_tokens = -1;
    chat_template_kwargs.enable_thinking = true;
  };

  # Local model server
  serverSettings = {
    host = "127.0.0.1";
    inherit port model;
    alias = modelName;
    ctx-size = 65536;
    parallel = 1;
    gpu-layers = "auto";
    fit = "on";
    fit-target = 2048;
    fit-ctx = 65536;
    flash-attn = "on";
    cache-type-k = "q8_0";
    cache-type-v = "q8_0";
    batch-size = 512;
    ubatch-size = 128;
    jinja = true;

    # Sampling and reasoning
    temp = generation.temperature;
    top-p = generation.top_p;
    top-k = generation.top_k;
    min-p = generation.min_p;
    presence-penalty = generation.presence_penalty;
    repeat-penalty = generation.repeat_penalty;
    reasoning = "on";
    reasoning-format = "deepseek";
    reasoning-budget = generation.reasoning_budget_tokens;
    n-predict = 32768;
  };
  serverCommand = [ (lib.getExe' llamaServer "llama-server") ]
    ++ lib.cli.toCommandLine (name: {
      option = "--${name}";
      sep = null;
      explicitBool = false;
      formatArg = lib.generators.mkValueStringDefault { };
    }) serverSettings;

  # Run the model while local OpenCode clients are active.
  lifecycle = ''
    #!${lib.getExe pkgs.python3}
    import fcntl
    import os
    from pathlib import Path
    import signal
    import subprocess
    import sys
    from threading import Event
    import time
    import urllib.error
    import urllib.request

    REAL_OPENCODE = "${pkgs.opencode}/bin/opencode"
    SYSTEMCTL = "${pkgs.systemd}/bin/systemctl"
    SERVER_COMMAND = ${builtins.toJSON serverCommand}
    UNIT = "opencode-model.service"
    HEALTH_URL = "http://127.0.0.1:${toString port}/health"
    IDLE_SECONDS = 180

    def client_lock():
        directory = Path(os.environ["XDG_RUNTIME_DIR"]) / "opencode-model"
        directory.mkdir(mode=0o700, exist_ok=True)
        return os.open(directory / "clients.lock", os.O_RDWR | os.O_CREAT, 0o600)

    def serve():
        lock = client_lock()
        child = None
        stopping = Event()
        for sig in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
            signal.signal(sig, lambda *_: stopping.set())
        try:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                pass
            else:
                return 0  # A manual start with no OpenCode clients loads nothing.
            child = subprocess.Popen(SERVER_COMMAND)
            idle_since = None
            while not stopping.wait(0.5):
                code = child.poll()
                if code is not None:
                    return code if code >= 0 else 128 - code
                try:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                except BlockingIOError:
                    idle_since = None
                    continue
                if idle_since is None:
                    idle_since = time.monotonic()
                if time.monotonic() - idle_since >= IDLE_SECONDS:
                    # Hold the exclusive lock until shutdown completes.
                    return 0
                fcntl.flock(lock, fcntl.LOCK_UN)
            return 0
        finally:
            if child is not None and child.poll() is None:
                child.terminate()
                try:
                    child.wait(timeout=15)
                except subprocess.TimeoutExpired:
                    child.kill()
                    child.wait()
            os.close(lock)

    def command_index(args):
        # Skip values of global options before the subcommand.
        value_options = {"--log-level", "--completions", "--server", "--session", "-s", "--prompt"}
        index = 0
        while index < len(args):
            word = args[index]
            if word == "--":
                return None
            if not word.startswith("-"):
                return index
            index += 2 if word in value_options else 1
        return None

    def needs_model(args):
        # Skip the local model for admin commands and remote clients.
        if any(word in ("--help", "-h", "--version", "-v", "--completions") for word in args):
            return False
        if any(word.startswith("--completions=") for word in args):
            return False
        if any(word == "--server" or word.startswith("--server=") for word in args):
            return False
        administrative = {
            "upgrade", "update", "uninstall", "api", "debug", "auth", "mcp",
            "plugin", "models", "stats", "session", "service", "reload", "pair",
        }
        index = command_index(args)
        return index is None or args[index] not in administrative

    def local_args(args):
        # Tie each standalone server to its foreground client.
        index = command_index(args)
        if index is not None and args[index] == "serve":
            return args
        if any(word in ("--standalone", "--no-standalone") or word.startswith("--standalone=") for word in args):
            return args
        if index is not None and args[index] in ("run", "mini", "acp"):
            return [*args[:index + 1], "--standalone", *args[index + 1:]]
        return ["--standalone", *args]

    def chat(args):
        lock = client_lock()
        child = None
        cancelled = Event()
        def relay(sig, _frame):
            if child is None:
                cancelled.set()
            elif sig != signal.SIGINT:
                child.send_signal(sig)
        for sig in (signal.SIGTERM, signal.SIGHUP, signal.SIGINT):
            signal.signal(sig, relay)
        try:
            fcntl.flock(lock, fcntl.LOCK_SH)
            subprocess.run([SYSTEMCTL, "--user", "start", UNIT], check=True)
            deadline = time.monotonic() + 180
            restarts = 2
            opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
            announced = False
            while True:
                if cancelled.is_set():
                    return 130
                try:
                    with opener.open(HEALTH_URL, timeout=2) as response:
                        if response.status == 200:
                            break
                except (OSError, urllib.error.URLError):
                    pass
                if not announced:
                    print("OpenCode: загружаю локальную модель…", file=sys.stderr, flush=True)
                    announced = True
                active = subprocess.run([SYSTEMCTL, "--user", "is-active", "--quiet", UNIT]).returncode == 0
                if not active and restarts:
                    # Retry if the previous server has just stopped.
                    subprocess.run([SYSTEMCTL, "--user", "start", UNIT], check=True)
                    restarts -= 1
                elif not active or time.monotonic() >= deadline:
                    raise RuntimeError("модель не запустилась; см. journalctl --user -u " + UNIT)
                cancelled.wait(0.5)
            # Pass the lease to the foreground CLI.
            child = subprocess.Popen([REAL_OPENCODE, *local_args(args)], pass_fds=(lock,))
            code = child.wait()
            return code if code >= 0 else 128 - code
        finally:
            os.close(lock)

    if __name__ == "__main__":
        try:
            args = sys.argv[1:]
            if args == ["--opencode-model-server"]:
                code = serve()
            elif needs_model(args):
                code = chat(args)
            else:
                os.execv(REAL_OPENCODE, [REAL_OPENCODE, *args])
            raise SystemExit(code)
        except (RuntimeError, subprocess.CalledProcessError) as error:
            print("opencode: " + str(error), file=sys.stderr)
            raise SystemExit(1)
  '';

  # OpenCode configuration
  settings = {
    "$schema" = "https://opencode.ai/config.json";
    model = "local-qwen/${modelName}";
    update = "disable";
    websearch.provider = "random";
    providers.local-qwen = {
      name = "Local Qwen (RTX 5080)";
      package = "@opencode/ai/providers/openai-compatible";
      settings = {
        baseURL = "http://127.0.0.1:${toString port}/v1";
        apiKey = "local";
      };
      models.${modelName} = {
        name = "Qwen3.6 35B-A3B · IQ3_S · 64K";
        limit = { context = 65536; output = 32768; };
        capabilities = {
          tools = true;
          input = [ "text" ];
          output = [ "text" ];
          temperature = true;
          reasoning.supported = true;
        };
        compatibility = {
          reasoningField = "reasoning_content";
          maxTokensField = "max_tokens";
        };
        body = generation;
        cost = { input = 0; output = 0; };
      };
    };
  };

  # OpenCode instructions for NixOS
  instructions = ''
    Ты работаешь на NixOS. Для инструментов используй временные
    Nix-окружения по умолчанию, без постоянной установки пакетов.
    Сначала прочитай инструкции проекта и описание его окружения.
    Если проект предоставляет devShell, выполняй команды через
    nix develop --no-write-lock-file --command <команда>.
    Если проект использует shell.nix, используй nix-shell --run '<команда>'.
    Для разовых утилит используй
    nix shell nixpkgs#<пакет> --command <команда>.
    Если в flake.lock проекта закреплён nixpkgs, добавляй --inputs-from .,
    чтобы использовать пакеты из этой версии. Отсутствующую команду
    получай через временное окружение; не ищи случайные бинарники в /nix/store.
    Используй команды и флаги, актуальные для установленных версий.
    Перед незнакомой или сомнительной командой проверь --version и --help;
    если знаний не хватает, ищи актуальную официальную документацию
    в интернете. Не выдумывай синтаксис; если проверить не удалось,
    прямо сообщи об этом.
    Без явного запроса пользователя не устанавливай пакеты постоянно
    через nix profile install, nix-env, глобальные pip/npm или установщики;
    не запускай скачанные generic Linux-бинарники вместо Nix-пакетов.
    Без явного запроса не меняй системную конфигурацию, flake.lock,
    не обновляй и не пересобирай систему. Временные окружения и команды
    проекта должны быть обычным способом работы, а не крайним вариантом.
  '';
in
{
  # OpenCode and the on-demand model
  home-manager.users.mny315 = {
    home.packages = [ pkgs.opencode ];
    home.file.".local/bin/opencode" = {
      text = lifecycle;
      executable = true;
      force = true;
    };
    xdg.configFile = {
      "opencode/opencode.json" = {
        text = builtins.toJSON settings;
        force = true;
      };
      "opencode/AGENTS.md" = {
        text = instructions;
        force = true;
      };
      "systemd/user/opencode-model.service".force = true;
    };
    # Start the model on demand.
    systemd.user.services.opencode-model = {
      Unit.Description = "Local Qwen for open OpenCode clients";
      Service = {
        Type = "exec";
        ExecStart = "%h/.local/bin/opencode --opencode-model-server";
        Restart = "on-failure";
        RestartSec = 2;
        KillMode = "control-group";
        TimeoutStopSec = 20;
        NoNewPrivileges = true;
        UMask = "0077";
      };
    };
  };
}
