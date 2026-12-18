# NixOS modules

Everything under `modules/nixos/` and `modules/iso/` defines
`flake.modules.nixos.<name>`. Importing a module turns it on. The few
options left hold data: monitor layout, boot device, main user.

| Area           | Modules (some of them)                                                                                                                                          |
| -------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Base           | `system-assertions`, `nix`, `nixpkgs-config`, `nh`, `environment-*`                                                                                             |
| Accounts       | `accounts` (policy + HM wiring)                                                                                                                                 |
| Hardware       | `cpu-amd`, `cpu-intel`, `gpu-nvidia`, `gpu-amd`, `gpu-intel`, `bluetooth`, `yubikey`, `ssd`, `monitors`, `media-sound-pipewire`, `media-video`, `input-devices` |
| Network        | `network`, `networkmanager`, `firewall`, `blocker`, `vpn-openvpn`, `vpn-tailscale`                                                                              |
| Boot & display | `boot-grub`, `boot-kernel`, `boot-plymouth`, `boot-secure-boot`, `display-wayland`, `display-x11`, `display-portals`, `login-ly`, `login-greetd`, `login-sddm`  |
| Storage        | `disko-base`, `disko-<host>`, `impermanence`                                                                                                                    |
| Security       | `security-auth`, `security-kernel`, `security-apparmor`, `security-auditd`, `security-clamav`                                                                   |
| Services       | `sshd`, `steam`, `systemd`, `oom`, `firmware`, `flatpak-daemon`, `appimage`, `nix-ld`                                                                           |
| Virtualisation | `podman-host`, `docker-engine`, `distrobox-host`, `qemu`, `vm`, `microvm-config`, `pentesting-container`                                                        |
| Secrets        | `agenix` (hosts add their own `age.rekey.hostPubkey`)                                                                                                           |
| Roles          | `graphical`, `laptop`, `headless`, `wsl`                                                                                                                        |

Groupings (`system-base`, `workstation`, `gaming-workstation`, `iso-base`)
are in `modules/den/aspects/nixos.nix`.
