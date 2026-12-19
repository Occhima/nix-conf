{ moduleWithSystem, ... }:
{
  flake.modules.homeManager.antigravity = moduleWithSystem (
    { self', ... }:
    {
      home.packages = [ self'.packages.antigravity ];
    }
  );
}
