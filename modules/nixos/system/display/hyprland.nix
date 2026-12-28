{
  flake.modules.nixos.display-hyprland = {
    programs.hyprland.enable = true;
    services.displayManager.defaultSession = "hyprland";
    environment.etc."greetd/environments".text = "Hyprland";
  };
}
