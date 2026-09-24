{...}: {
  home = {
    username = "ci";
    homeDirectory = "/home/ci";
    stateVersion = "25.11";
  };

  # Enable sample custom HM modules to validate syntax and options
  hmGit.enable = true;
  hmShells.enable = true;
  hmPodman.enable = true;
  hmQuadletNix.enable = true;
}
