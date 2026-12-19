{
  flake.modules.homeManager.feynman = { self', ... }: {
    home.packages = [ self'.packages.feynman ];
  };
}
