{
  lib,
  config,
  hmUser ? null,
  ...
}:
with lib; let
  cfg = config.hmModules.hmQuadletNix;
in {
  options.hmModules.hmQuadletNix = {
    enable = mkEnableOption "Quadlet Nix user service generator and storage driver integration";
    storageDriver = mkOption {
      type = types.nullOr (types.enum ["overlay" "btrfs"]);
      default = null;
      description = "The storage driver to use for rootless Podman.";
    };
  };

  config = mkIf cfg.enable {
    virtualisation.quadlet.enable = true;
    virtualisation.quadlet.autoEscape = true;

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
  };
}
