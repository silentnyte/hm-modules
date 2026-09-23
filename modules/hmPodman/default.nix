{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config.hmModules.hmPodman;
in {
  options.hmModules.hmPodman = {
    enable = mkEnableOption "Podman";
  };

  config = mkIf cfg.enable {
    services.podman.enable = true;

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
