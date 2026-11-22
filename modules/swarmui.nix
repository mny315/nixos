{ config, lib, pkgs, ... }:

let
  cfg = config.local.swarmui;
  # All provisioning is declared here. No local Python helpers or source patches.
  # Runtime data, environments and downloaded components stay outside the store.
  sources = {
    swarm = { url = "https://github.com/mcmonkeyprojects/SwarmUI.git"; rev = "d347f3061ce9aa19e0d3950e5189415022de6659"; };
    comfy = { url = "https://github.com/Comfy-Org/ComfyUI.git"; rev = "ee34406f56f84f6bc89996b8b77a4bedec98a2b9"; };
    # This upstream fork supports Qwen Image 2.1 directly.
    gguf = { url = "https://github.com/leejet/ComfyUI-GGUF.git"; rev = "ff8d48666758866bcc9e93b22e1e07cb636e084f"; };
  };
  models = [
    { path = "diffusion_models/qwen-image-2.1-step90000-Q5_K_M.gguf"; url = "https://huggingface.co/chatrlabs/Qwen-Image-2.1-Uncensored-Omni-Quantized/resolve/f5265c60e98818d5baa9e5329cea624daabcbece/qwen-image-2.1-step90000-Q5_K_M.gguf"; sha256 = "5f577a47d0c53f524e4bc379aa12dc7dc85c8746379e95e0b6b71bf18f09b62e"; size = 5212543776; }
    { path = "text_encoders/qwen3vl_8b_w4a8.safetensors"; url = "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/aacf31a6d48e707f352ecba714cee0680da3479b/text_encoders/qwen3vl_8b_w4a8.safetensors"; sha256 = "7754425e55e7bea2bfde4dde59a4cc236cb44e5ee9c215ea66ef8d47012824eb"; size = 6312105364; }
    { path = "vae/QwenImage/qwen_image_2.1_vae_bf16.safetensors"; url = "https://huggingface.co/Comfy-Org/Qwen-Image-2.1/resolve/aacf31a6d48e707f352ecba714cee0680da3479b/vae/qwen_image_2.1_vae_bf16.safetensors"; sha256 = "bb21f7473051e1ac368515dd3f2e15cd44d7a11748ee8823e1ddca3e4876b7c9"; size = 675509688; }
  ];
  pythonRequirementsText = ''
# Resolved for Python 3.12, Linux x86_64; torch wheels use the cu130 backend.
aiohappyeyeballs==2.7.1
aiohttp==3.14.5
aiosignal==1.4.0
alembic==1.20.1
annotated-doc==0.0.6
annotated-types==0.8.0
anyio==4.16.0
attrs==26.1.0
av==19.0.2
blake3==1.0.11
certifi==2026.10.23
charset-normalizer==3.5.2
click==8.5.1
comfy-aimdo==0.6.0
comfy-angle==0.1.1
comfy-kitchen==0.2.41
comfyui-embedded-docs==0.5.17
comfyui-workflow-templates-core==0.3.401
comfyui-workflow-templates-json==0.1.136
comfyui-workflow-templates-media-api==0.3.84
comfyui-workflow-templates-media-assets-01==0.1.48
comfyui-workflow-templates-media-assets-02==0.1.33
comfyui-workflow-templates-media-image==0.3.160
comfyui-workflow-templates-media-other==0.3.229
comfyui-workflow-templates-media-video==0.3.101
comfyui_frontend_package==1.59.1
comfyui_workflow_templates==0.11.110
cuda-bindings==13.0.3
cuda-pathfinder==1.9.0
einops==0.8.2
filelock==4.2.11
frozenlist==1.8.0
fsspec==2026.9.0
gguf==0.19.0
h11==0.16.0
hf-xet==1.8.0
httpcore2==2.16.2
httpx2==2.16.2
huggingface_hub==2.4.0
idna==3.20
Jinja2==3.1.6
kornia==0.9.2
kornia_rs==0.2.0
Mako==1.4.3
markdown-it-py==4.3.0
MarkupSafe==3.0.4
mdurl==0.1.2
mpmath==1.3.0
multidict==7.2.1
networkx==3.7
numpy==2.5.5
nvidia-cublas==13.1.0.3
nvidia-cuda-cupti==13.0.85
nvidia-cuda-nvrtc==13.0.88
nvidia-cuda-runtime==13.0.96
nvidia-cudnn-cu13==9.15.1.9
nvidia-cufft==12.0.0.61
nvidia-cufile==1.15.1.6
nvidia-curand==10.4.0.35
nvidia-cusolver==12.0.4.66
nvidia-cusparse==12.6.3.3
nvidia-cusparselt-cu13==0.8.0
nvidia-nccl-cu13==2.28.9
nvidia-nvjitlink==13.0.88
nvidia-nvshmem-cu13==3.4.5
nvidia-nvtx==13.0.85
opencv-python-headless==5.0.0.93
packaging==26.3
pillow==13.0.0
propcache==0.5.4
protobuf==7.36.2
psutil==7.2.2
pydantic==2.14.3
pydantic-settings==2.16.3
pydantic_core==2.50.4
Pygments==2.21.0
PyOpenGL==3.1.10
python-dotenv==1.2.4
PyYAML==6.0.3
regex==2026.11.15
requests==2.34.2
rich==15.0.0
safetensors==0.8.0
scipy==1.18.1
sentencepiece==0.2.3
setuptools==84.2.1
shellingham==1.5.4
simpleeval==1.0.8
spandrel==0.4.2
SQLAlchemy==2.1.9
sympy==1.14.0
tokenizers==0.23.3
torch==2.10.0+cu130
torchsde==0.2.6
torchvision==0.25.0+cu130
tqdm==4.70.1
trampoline==0.1.2
transformers==5.23.0
triton==3.6.0
truststore==0.10.5
typer==0.29.1
typing-inspection==0.4.5
typing_extensions==4.16.0
urllib3==2.8.0
yarl==1.25.1
  '';
  pythonRequirements = pkgs.writeText "swarmui-requirements.txt" pythonRequirementsText;
  environmentVersion = builtins.hashString "sha256" (pythonRequirementsText + sources.comfy.rev + sources.gguf.rev);
  sourcePath = name: "${cfg.dataDir}/sources/${name}-${sources.${name}.rev}";
  modelFiles = map (model: "${cfg.dataDir}/Models/${model.path}") models;
  settings = pkgs.writeText "swarmui-settings.fds" ''
    IsInstalled: true
    InstallDate: 2026-11-17
    LaunchMode: none
    Paths:
        ModelRoot: ${cfg.dataDir}/Models
        SDModelFolder: checkpoints
        SDVAEFolder: vae
        SDLoraFolder: loras
        SDClipFolder: text_encoders
        DataPath: ${cfg.dataDir}/Data
        OutputPath: ${cfg.dataDir}/Output
    Network:
        Host: 127.0.0.1
        Port: ${toString cfg.port}
    Maintenance:
        CheckForUpdates: false
        AutoPullDevUpdates: false
    Metadata:
        EditMetadataWriteJSON: true
    DefaultUser:
        VAEs:
            DefaultQwen21VAE: QwenImage/qwen_image_2.1_vae_bf16.safetensors
  '';
  backends = pkgs.writeText "swarmui-backends.fds" ''
    0:
        type: comfyui_api
        title: Local CUDA (RTX 5080)
        enabled: true
        settings:
            Address: http://127.0.0.1:${toString cfg.backendPort}
            AllowIdle: true
            OverQueue: 0
  '';
  modelPaths = pkgs.writeText "swarmui-model-paths.yaml" ''
    swarmui:
        base_path: ${cfg.dataDir}/Models
        is_default: true
        checkpoints: checkpoints
        diffusion_models: diffusion_models
        text_encoders: text_encoders
        vae: vae
        loras: loras
  '';
  preset = pkgs.writeText "swarmui-default-preset.json" (builtins.toJSON {
    title = "Default";
    description = "Qwen Image 2.1 Uncensored Q5_K_M / RTX 5080 16 GB";
    param_map = {
      model = "qwen-image-2.1-step90000-Q5_K_M.gguf";
      qwenmodel = "qwen3vl_8b_w4a8.safetensors";
      vae = "QwenImage/qwen_image_2.1_vae_bf16.safetensors";
      width = "1024"; height = "1024"; batchsize = "1"; steps = "35";
      cfgscale = "5"; sampler = "er_sde"; scheduler = "simple";
    };
  });
  uiDefaults = pkgs.writeText "swarmui-ui-defaults.json" (builtins.toJSON {
    # A remembered browser parameter suppresses Swarm's Default preset.
    # The encoder must therefore be selected even when the preset is skipped.
    params.qwenmodel = {
      # Swarm's encoder dropdown uses names without the safetensors suffix.
      default = "qwen3vl_8b_w4a8";
      toggleable = false;
    };
  });
  command = pkgs.writeShellScript "swarmui-runtime" ''
    set -euo pipefail
    state=${lib.escapeShellArg cfg.dataDir}
    case "$1" in
      prepare)
        mkdir -p "$state"
        exec 9>"$state/.prepare.lock"
        flock 9
        checkout() {
          local directory="$1" url="$2" revision="$3"
          if [[ -d "$directory/.git" ]] && [[ $(git -C "$directory" rev-parse HEAD 2>/dev/null || true) == "$revision" ]]; then
            return
          fi
          mkdir -p "$directory"
          if [[ ! -d "$directory/.git" ]]; then
            git init "$directory"
            git -C "$directory" remote add origin "$url"
          fi
          git -C "$directory" fetch --depth=1 origin "$revision"
          git -C "$directory" checkout --detach "$revision"
        }
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: source:
          "checkout ${lib.escapeShellArg (sourcePath name)} ${lib.escapeShellArg source.url} ${lib.escapeShellArg source.rev}"
        ) sources)}
        mkdir -p "$state"/{Data,Output,cache,model-checks} \
          "$state/ComfyUI"/{custom_nodes,input,output,user} \
          "$state/Models"/{checkpoints,diffusion_models,text_encoders,vae,loras}
        ln -sfnT ${lib.escapeShellArg (sourcePath "gguf")} "$state/ComfyUI/custom_nodes/ComfyUI-GGUF"
        ln -sfnT ${lib.escapeShellArg "${sourcePath "swarm"}/src/BuiltinExtensions/ComfyUIBackend/ExtraNodes/SwarmComfyCommon"} \
          "$state/ComfyUI/custom_nodes/SwarmComfyCommon"
        if [[ ! -x "$state/venv/bin/python" ]]; then
          uv venv --python /usr/bin/python3 "$state/venv"
        fi
        if [[ $(cat "$state/venv/.nixos-prepared" 2>/dev/null || true) != ${environmentVersion} ]]; then
          uv pip install --python "$state/venv/bin/python" --torch-backend cu130 --only-binary :all: \
            --requirements ${pythonRequirements} \
            --requirements ${lib.escapeShellArg "${sourcePath "comfy"}/requirements.txt"} \
            --requirements ${lib.escapeShellArg "${sourcePath "gguf"}/requirements.txt"}
          uv pip check --python "$state/venv/bin/python"
          printf '%s' ${environmentVersion} > "$state/venv/.nixos-prepared.tmp"
          mv "$state/venv/.nixos-prepared.tmp" "$state/venv/.nixos-prepared"
        fi
        if [[ ! -f ${lib.escapeShellArg "${sourcePath "swarm"}/src/bin/nixos-release/.built"} ]] || \
           [[ ! -f ${lib.escapeShellArg "${sourcePath "swarm"}/src/bin/nixos-release/SwarmUI.dll"} ]]; then
          (cd ${lib.escapeShellArg (sourcePath "swarm")}
           dotnet build src/SwarmUI.csproj --configuration Release --output src/bin/nixos-release
           printf '%s' ${sources.swarm.rev} > src/bin/nixos-release/.built)
        fi
        download() {
          local relative="$1" url="$2" expected="$3" size="$4"
          local destination="$state/Models/$relative" candidate receipt fingerprint
          receipt="$state/model-checks/$expected.stat"
          mkdir -p "$(dirname "$destination")"
          if [[ -f "$destination" ]]; then
            fingerprint=$(stat -c '%s:%y' "$destination")
            if [[ $(stat -c %s "$destination") == "$size" ]] && \
               [[ $(cat "$receipt" 2>/dev/null || true) == "$fingerprint" ]]; then
              echo "Already verified: $relative"
              return
            fi
            candidate="$destination"
          else
            candidate="$destination.part"
            curl --fail --location --show-error --continue-at - --retry 5 --retry-delay 5 \
              --connect-timeout 30 --speed-limit 1024 --speed-time 120 --output "$candidate" "$url"
          fi
          if [[ $(stat -c %s "$candidate") != "$size" ]]; then
            echo "Invalid model size: $candidate; file kept for inspection" >&2
            return 1
          fi
          printf '%s  %s\n' "$expected" "$candidate" | sha256sum --check --status
          if [[ "$candidate" != "$destination" ]]; then mv "$candidate" "$destination"; fi
          stat -c '%s:%y' "$destination" > "$receipt.tmp"
          mv "$receipt.tmp" "$receipt"
        }
        ${lib.concatStringsSep "\n" (map (model:
          "download ${lib.escapeShellArgs [ model.path model.url model.sha256 (toString model.size) ]}"
        ) models)}
        # Server and backend settings are declarative; user profiles/presets remain in Data.
        install -m640 ${settings} "$state/Data/Settings.fds"
        install -m640 ${backends} "$state/Data/Backends.fds"
        install -m640 ${modelPaths} "$state/extra-model-paths.yaml"
        echo "SwarmUI preparation complete"
        ;;
      comfy)
        cd ${lib.escapeShellArg (sourcePath "comfy")}
        exec "$state/venv/bin/python" main.py --listen 127.0.0.1 --port ${toString cfg.backendPort} \
          --base-directory "$state/ComfyUI" --extra-model-paths-config "$state/extra-model-paths.yaml" \
          --reserve-vram 1.5 --cache-none --preview-method latent2rgb --disable-auto-launch
        ;;
      ui)
        cd ${lib.escapeShellArg (sourcePath "swarm")}
        exec dotnet src/bin/nixos-release/SwarmUI.dll --host 127.0.0.1 --port ${toString cfg.port} \
          --launch_mode none --data_dir "$state/Data" --lock_settings true
        ;;
      seed)
        marker="$state/Data/.nixos-default-preset-v1"
        session=$(curl --noproxy '*' --fail --silent --show-error --retry 90 --retry-connrefused \
          --retry-delay 1 --retry-max-time 150 --connect-timeout 2 --max-time 5 \
          --json '{}' http://127.0.0.1:${toString cfg.port}/API/GetNewSession | jq -er .session_id)
        userSession=$(jq -cn --arg session "$session" '{session_id: $session}')
        curl --noproxy '*' --fail --silent --show-error --json "$userSession" \
          http://127.0.0.1:${toString cfg.port}/API/ListT2IParams | \
          jq -c --arg session "$session" --slurpfile defaults ${uiDefaults} \
            '{session_id: $session, edits: ((.param_edits // {}) * $defaults[0])}' | \
          curl --noproxy '*' --fail --silent --show-error --header 'Content-Type: application/json' \
            --data-binary @- http://127.0.0.1:${toString cfg.port}/API/SetParamEdits | jq -e '.success == true'
        if [[ -f "$marker" ]]; then exit 0; fi
        jq --arg session "$session" '. + {session_id: $session}' ${preset} | \
          curl --noproxy '*' --fail --silent --show-error --header 'Content-Type: application/json' \
            --data-binary @- http://127.0.0.1:${toString cfg.port}/API/AddNewPreset | \
          jq -e '.success == true or ((.preset_fail // "") | test("already exists"; "i"))'
        touch "$marker"
        ;;
      *) echo "Expected prepare, comfy, ui or seed" >&2; exit 2 ;;
    esac
  '';
  dotnetSdk = pkgs.dotnetCorePackages.combinePackages [ pkgs.dotnet-sdk_10 pkgs.dotnet-sdk_8 ];
  runtime = pkgs.buildFHSEnv {
    name = "swarmui-runtime";
    targetPkgs = p: with p; [
      python312 uv dotnetSdk git curl cacert coreutils bash gcc util-linux jq
      stdenv.cc.cc.lib zlib glib libGL libglvnd openssl icu
    ] ++ [ (lib.getBin config.hardware.nvidia.package) ];
    runScript = command;
    profile = ''
      export LD_LIBRARY_PATH="/run/opengl-driver/lib:/lib:/usr/lib:''${LD_LIBRARY_PATH:-}"
      export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
    '';
  };
  prepareWithRetry = pkgs.writeShellScript "swarmui-prepare" ''
    until ${runtime}/bin/swarmui-runtime prepare; do
      echo "SwarmUI preparation failed; retrying in 15 seconds" >&2
      sleep 15
    done
  '';
  environment = {
    HOME = cfg.dataDir;
    XDG_CACHE_HOME = "${cfg.dataDir}/cache";
    UV_CACHE_DIR = "${cfg.dataDir}/cache/uv";
    UV_PYTHON_DOWNLOADS = "never";
    NUGET_PACKAGES = "${cfg.dataDir}/cache/nuget";
    DOTNET_CLI_HOME = "${cfg.dataDir}/cache/dotnet";
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_SKIP_FIRST_TIME_EXPERIENCE = "1";
    HF_HOME = "${cfg.dataDir}/cache/huggingface";
    HF_HUB_DISABLE_TELEMETRY = "1";
    PYTHONUNBUFFERED = "1";
  };
  service = {
    User = "swarmui"; Group = "swarmui";
    StateDirectory = lib.removePrefix "/var/lib/" cfg.dataDir;
    StateDirectoryMode = "0750";
    WorkingDirectory = cfg.dataDir;
    UMask = "0027";
    NoNewPrivileges = true;
    ProtectSystem = "strict";
    ProtectHome = true;
    PrivateTmp = true;
    ReadWritePaths = [ cfg.dataDir ];
    Restart = "on-failure"; RestartSec = 10; TimeoutStopSec = 60;
  };
  launcher = pkgs.writeShellApplication {
    name = "swarmui";
    runtimeInputs = [ pkgs.xdg-utils ];
    text = ''xdg-open http://127.0.0.1:${toString cfg.port}/'';
  };
in
{
  options.local.swarmui = {
    enable = lib.mkEnableOption "SwarmUI with CUDA and Qwen Image 2.1 Uncensored Q5_K_M";
    dataDir = lib.mkOption {
      type = lib.types.str; default = "/var/lib/swarmui";
      description = "Persistent models, sources, environments, caches, user settings and images.";
    };
    port = lib.mkOption { type = lib.types.port; default = 7801; };
    backendPort = lib.mkOption { type = lib.types.port; default = 7821; };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      { assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
        message = "SwarmUI requires Linux x86_64 NVIDIA CUDA wheels."; }
      { assertion = cfg.port != cfg.backendPort; message = "SwarmUI and ComfyUI ports must differ."; }
      { assertion = lib.hasPrefix "/var/lib/" cfg.dataDir; message = "SwarmUI dataDir must be under /var/lib/."; }
    ];
    users.groups.swarmui = { };
    users.users.swarmui = {
      isSystemUser = true; group = "swarmui";
      extraGroups = [ "video" "render" ]; home = cfg.dataDir;
    };
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0750 swarmui swarmui -"
      # Adopt an existing user-owned installation without changing file modes.
      "Z ${cfg.dataDir} - swarmui swarmui -"
    ];
    systemd.services.swarmui-prepare = {
      description = "Prepare persistent SwarmUI, CUDA components and verified Qwen weights";
      wants = [ "network-online.target" ]; after = [ "network-online.target" ];
      inherit environment;
      startLimitIntervalSec = 0;
      serviceConfig = service // {
        Type = "oneshot"; RemainAfterExit = true; TimeoutStartSec = "infinity";
        ExecStart = prepareWithRetry;
      };
    };
    systemd.services.swarmui-comfyui = {
      restartTriggers = [ prepareWithRetry ];
      description = "SwarmUI CUDA backend";
      requires = [ "swarmui-prepare.service" ]; after = [ "swarmui-prepare.service" ];
      partOf = [ "swarmui.service" ];
      inherit environment;
      serviceConfig = service // {
        ExecStart = "${runtime}/bin/swarmui-runtime comfy";
        ReadOnlyPaths = modelFiles;
        ExecStartPost = "${pkgs.curl}/bin/curl --noproxy '*' --fail --silent --show-error --retry 90 --retry-connrefused --retry-delay 2 --retry-max-time 180 http://127.0.0.1:${toString cfg.backendPort}/system_stats";
        TimeoutStartSec = 240;
      };
    };
    systemd.services.swarmui = {
      restartTriggers = [ prepareWithRetry ];
      description = "SwarmUI image generation on localhost";
      wantedBy = [ "multi-user.target" ];
      requires = [ "swarmui-prepare.service" ]; wants = [ "swarmui-comfyui.service" ];
      after = [ "swarmui-prepare.service" "swarmui-comfyui.service" ];
      inherit environment;
      serviceConfig = service // {
        ExecStart = "${runtime}/bin/swarmui-runtime ui";
        ExecStartPost = "${runtime}/bin/swarmui-runtime seed";
        ReadOnlyPaths = modelFiles;
        TimeoutStartSec = 180; Restart = "always";
      };
    };
    environment.systemPackages = [ launcher (pkgs.makeDesktopItem {
      name = "swarmui"; desktopName = "SwarmUI";
      genericName = "AI image generation";
      comment = "Qwen Image 2.1: text to image, image editing and masked editing";
      exec = "${launcher}/bin/swarmui"; icon = "applications-graphics";
      categories = [ "Graphics" ]; terminal = false;
    }) ];
    system.build.swarmuiRuntime = runtime;
  };
}
