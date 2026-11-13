{
  config,
  lib,
  pkgs,
  hmUser ? null,
  osConfig ? {},
  ...
}:
with lib; let
  cfg = config.hmModules.hmPodman;
in {
  options.hmModules.hmPodman = {
    enable = mkEnableOption "Rootless Podman user service, storage, Quadlet, and auto-pruning configuration";

    enableService = mkOption {
      type = types.bool;
      default = !(osConfig.nsModules.nsPodman.enable or false);
      description = "Enable Home Manager's services.podman user service (auto-disabled when nsModules.nsPodman is active on NixOS).";
    };

    autoPrune = mkOption {
      type = types.nullOr (types.enum ["daily" "weekly"]);
      default = "weekly";
      description = "Schedule for periodically pruning unused Podman resources via hmTidy, or null to disable.";
    };

    storageDriver = mkOption {
      type = types.nullOr (types.enum ["overlay" "btrfs"]);
      default = null;
      description = "The storage driver to use for rootless Podman.";
    };

    enableQuadlet = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Quadlet Nix user service generator for rootless containers.";
    };

    enableWslSocket = mkOption {
      type = types.bool;
      default = osConfig.wsl.enable or false;
      description = "Expose a Docker-compatible localhost TCP API socket for Windows/WSL integration.";
    };

    wslSocketPort = mkOption {
      type = types.port;
      default = 2375;
      description = "Localhost TCP port for the Podman API socket when enableWslSocket is enabled.";
    };
  };

  config = mkIf cfg.enable {
    warnings =
      optional ((osConfig.nsModules.nsPodman.enable or false) && cfg.enableService)
      "hmModules.hmPodman.enableService is enabled while nsModules.nsPodman.enable is active on the host; Home Manager's services.podman will shadow NixOS's /etc/systemd/user/podman.{socket,service}.";

    services.podman = mkIf cfg.enableService {
      enable = true;
      settings.containers.network.dns_bind_port = mkDefault 1153;
    };

    virtualisation.quadlet = mkIf cfg.enableQuadlet {
      enable = mkDefault true;
      autoEscape = mkDefault true;
    };

    xdg.configFile."containers/storage.conf" = mkIf (cfg.storageDriver != null) {
      text = ''
        [storage]
        driver = "${cfg.storageDriver}"
        runroot = "/run/user/${
          if hmUser != null
          then toString hmUser.uid
          else "1000"
        }/containers"
        graphroot = "${config.home.homeDirectory}/.local/share/containers/storage"

        ${optionalString (cfg.storageDriver == "btrfs") ''
          [storage.options.btrfs]
          # Leverages modern kernel feature to avoid metadata lookups locking the OS
          min_free_space = "5%"
        ''}
      '';
    };

    systemd.user.sockets.podman-tcp = mkIf cfg.enableWslSocket {
      Unit.Description = mkDefault "Podman API TCP Socket (Docker-compatible for Windows)";
      Socket = {
        ListenStream = mkDefault "127.0.0.1:${toString cfg.wslSocketPort}";
        ReusePort = mkDefault true;
      };
      Install.WantedBy = mkDefault ["sockets.target"];
    };

    systemd.user.services.podman-tcp = mkIf cfg.enableWslSocket {
      Unit.Description = mkDefault "Podman API TCP Service";
      Service = {
        ExecStart = mkDefault "${pkgs.podman}/bin/podman system service --time=0";
        Environment = mkDefault [
          "PATH=/run/wrappers/bin:${pkgs.podman}/bin:/run/current-system/sw/bin"
        ];
      };
    };

    hmModules.hmTidy.jobs.podman-prune = mkIf (cfg.autoPrune != null && (config.hmModules.hmTidy.enable or false)) {
      description = "Prune unused Podman containers, images, and build cache";
      schedule = cfg.autoPrune;
      command = "${pkgs.podman}/bin/podman system prune -af";
    };

    programs.fish.shellAbbrs = {
      pl = "podman logs";
      plf = "podman logs -f";
      psh = {
        expansion = "podman exec -it % /bin/sh";
        setCursor = true;
      };
      prun = {
        expansion = "podman run --rm -it % /bin/sh";
        setCursor = true;
      };
    };
  };
}
