{
  config,
  lib,
  ...
}: let
  # Automatically discover all user modules under modules/ (ignoring hmTemplate)
  allDiscoveredModules =
    lib.filter (name: name != "hmTemplate" && builtins.pathExists (../modules + "/${name}/default.nix"))
    (builtins.attrNames (builtins.readDir ../modules));

  # Auto-enable all discovered user modules (overrideable with mkDefault)
  autoEnabledModules = lib.genAttrs allDiscoveredModules (_: {enable = lib.mkDefault true;});

  # Optional list of user modules to exclude from test assertion during debugging
  excludedModules = [];
  untestedModules = lib.filter (name: !(lib.elem name excludedModules || (config.hmModules ? ${name} && config.hmModules.${name}.enable))) allDiscoveredModules;
in {
  # Guard: fail CI if any user module in modules/ is not evaluated
  assertions = [
    {
      assertion = untestedModules == [];
      message = "CI coverage failure: The following modules in modules/ are not enabled in tests/ci.nix: ${lib.concatStringsSep ", " untestedModules}";
    }
  ];

  home = {
    username = "ci";
    homeDirectory = "/home/ci";
    stateVersion = "25.11";
  };

  # Mock user context derived from system
  _module.args.hmUser = {
    userName = "ci";
    name = "ci";
    email = "ci@example.com";
    uid = 1000;
  };

  # Mock systemInfo required by hmDbBackup
  _module.args.systemInfo = {
    persistBackupDir = "/tmp/backup";
  };

  # All user modules are automatically enabled via autoEnabledModules
  hmModules = autoEnabledModules;
}
