# Home Manager modules

Home Manager modules are exported as `flake.modules.homeManager.<name>`.
The tools in `cli-core`, `cli-shell` and `cli-git` remain available individually.
Each file adds its own module to the group's `imports`. Den selects those groups
in `modules/den/aspects/home.nix` and supplies `email` separately for Git.
Zellij and OpenCode keep their own aspects so Guernica can detect them.

| Area        | Modules (some of them)                                                                                                                                                |
| ----------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Base        | `home`, `xdg`, `persistence`                                                                                                                                          |
| Shells      | `shell-zsh`, `shell-nushell`, `prompt-starship`                                                                                                                       |
| CLI tools   | `bat`, `eza`, `fzf`, `ripgrep`, `jq`, `atuin`, `direnv`, `gh`, `lazygit`, `jujutsu`, `yazi`, `zellij`, `zoxide`, `password-store`, …                                  |
| Editors     | `neovim`, `emacs-doom`, `vscode`, `antigravity`                                                                                                                       |
| Development | `python`, `c`, `julia`, `haskell`, `r`, `beancount`                                                                                                                   |
| Desktop     | `browser-zen-beta`, `browser-brave`, `browser-nyxt`, `browser-qutebrowser`, `terminal-kitty`, `terminal-ghostty`                                                      |
| Wayland UI  | `hyprland` (merged from many fragment files), `niri`, `quickshell-runtime`, `caelestia-dock`, `waybar-dock`, `anyrun`, `rofi`, `hyprlock`, `mako-notifier`, `wlogout` |
| Themes      | `themes-stylix`, `themes-guernica` (targets merge from `targets/`)                                                                                                    |
| Apps        | `flatpak`, `spotify`, `discord`, `calibre`, `grimblast`, `flameshot`, `lutris`                                                                                        |
| Services    | `espanso`, `podman`, `maestral`, `cachix`, `clipboard`                                                                                                                |
| Topics      | `web`, `data`, `ai`, `opensky`, `dev`, `science`, `finance`, `pentesting`                                                                                             |

A module that reads host config takes `osConfig ? { }`, so it also evaluates
in the standalone home.
