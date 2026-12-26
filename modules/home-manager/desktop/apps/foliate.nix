{
  flake.modules.homeManager.foliate = { config, ... }: {
    programs.foliate.enable = true;

    xdg.mimeApps = {
      enable = true;
      defaultApplicationPackages = [ config.programs.foliate.package ];
    };
  };
}
