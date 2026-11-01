{
  config,
  lib,
  pkgs,
  ...
}:
with lib; let
  cfg = config.hmModules.hmPodman;
in {
  options.hmModules.hmPodman = {
    enable = mkEnableOption "Rootless Podman user service and auto-pruning configuration";

    autoPrune = mkOption {
      type = types.nullOr (types.enum ["daily" "weekly"]);
      default = "weekly";
      description = "Schedule for periodically pruning unused Podman resources via hmTidy, or null to disable.";
    };
  };

  config = mkIf cfg.enable {
    services.podman.enable = true;

    hmModules.hmTidy.jobs.podman-prune = mkIf (cfg.autoPrune != null && (config.hmModules.hmTidy.enable or false)) {
      description = "Prune unused Podman containers, images, and build cache";
      schedule = cfg.autoPrune;
      command = "${pkgs.podman}/bin/podman system prune -af";
    };

    # systemd.user.services.podman.path = [
    #   # Required for rootless Podman to locate newuidmap and newgidmap wrappers (in /run/wrappers/bin)
    #   # at boot. A direct PATH injection is needed because the generated service drop-in (overrides.conf)
    #   # overrides and discards systemd's global DefaultEnvironment.
    #   "/run/wrappers"
    # ];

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
