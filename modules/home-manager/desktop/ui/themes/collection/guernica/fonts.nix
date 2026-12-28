{
  flake.modules.homeManager.themes-guernica = { pkgs, ... }: {
    home.packages = [
      pkgs.nerd-fonts._0xproto
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.nerd-fonts.iosevka
      pkgs.ioskeley-mono.nf
      (pkgs.iosevka-comfy.comfy.override {
        iosevka = pkgs.iosevka.override { nodejs_latest = pkgs.nodejs; };
      })
    ];

    stylix.fonts = {
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };

      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };

      monospace = {
        package = pkgs.ioskeley-mono.nf;
        name = "IoskeleyMono Nerd Font Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };

      sizes = {
        applications = 11;
        desktop = 11;
        terminal = 12;
      };
    };
  };
}
