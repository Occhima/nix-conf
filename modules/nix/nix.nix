# stolen from: https://github.com/isabelroses/dotfiles/blob/main/modules/base/nix/nix.nix
let
  # Settings meaningful in any nix.conf (system or user level).
  commonSettings = {
    substituters = [
      "https://nix-community.cachix.org"
      "https://hyprland.cachix.org"
      "https://devenv.cachix.org"
      "https://cache.nixos-cuda.org"
    ];

    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "occhima.cachix.org-1:Uzuoh9jCigJUFzRKj6OAgHsgwfDZ23hhJIBUru3aULI="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];

    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # continue building derivations even if one fails
    # this is important for keeping a nice cache of derivations, usually because I walk away
    # from my PC when building and it would be annoying to deal with nothing saved
    keep-going = true;

    log-lines = 30;

    warn-dirty = false;

    http-connections = 50;

    # littrally a CVE waiting to happen <https://x.com/puckipedia/status/1693927716326703441>
    accept-flake-config = false;

    # IFD allowed: nix-doom-emacs-unstraightened reads derivation outputs during
    # eval (doom-intermediates.drv), so evaluation requires it.
    allow-import-from-derivation = true;

    # for direnv GC roots
    keep-derivations = true;
    keep-outputs = true;

    use-xdg-base-directories = true;
  };
in
{
  flake.modules.nixos.nix =
    {
      pkgs,
      ...
    }:
    {
      nix = {
        gc = {
          automatic = true;
          options = "--delete-older-than 3d";
        };
        optimise = {
          automatic = true;
          dates = [ "04:00" ];
        };

        settings = commonSettings // {
          auto-optimise-store = pkgs.stdenv.hostPlatform.isLinux;

          # Refuse to use substituted paths that carry no valid signature from a
          # trusted key. Default is true but making it explicit prevents accidental
          # override via flake nixConfig or environment variables.
          require-sigs = true;

          allowed-users = [
            "root"
            "@wheel"
          ];
          max-jobs = "auto";
          sandbox = pkgs.stdenv.hostPlatform.isLinux;
          system-features = [
            "nixos-test"
            "kvm"
          ];
        };
      };
    };

  # User-level nix.conf for homes outside NixOS; daemon-only knobs
  # (sandbox, allowed-users, ...) stay in the NixOS module above.
  flake.modules.homeManager.nix =
    {
      pkgs,
      lib,
      ...
    }:
    {
      nix = {
        package = lib.mkDefault pkgs.nix;
        settings = commonSettings;
      };
    };
}
