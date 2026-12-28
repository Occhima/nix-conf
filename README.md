# nix-conf

My NixOS and Home Manager config. One flake for my laptop, two desktops,
a GPU server, a WSL box, an installer ISO and my phone.

![desktop](docs/screenshots/desktop.webp)

![bar](docs/screenshots/bar.webp)

Hyprland, a Quickshell bar based on the design of
[Ukishima](https://github.com/amanhex/ukishima), and a theme called Guernica.

## Layout

It follows the [dendritic pattern](https://github.com/mightyiam/dendritic).
Every `.nix` file under `modules/` is a flake-parts module, and
[import-tree](https://github.com/denful/import-tree) loads all of them. There
are no import lists and no `default.nix` files.

A file defines a feature as `flake.modules.<class>.<name>`. Hosts and users
pick features in [Den](https://den.denful.dev) aspects under `modules/den/`,
and Den builds `nixosConfigurations` and `homeConfigurations` from them.
Features have no `enable` options: a module is on if something imports it.

```text
modules/
├── den/           hosts, homes, defaults, aspects (all the wiring)
├── nixos/         NixOS features
├── home-manager/  Home Manager features, toolkits/ for ai, dev, science, ...
├── flake/         systems, nixpkgs, disko layouts, nixvim, deploy-rs
│   └── _dev/      formatter, pre-commit, tests (separate flake + lock)
├── packages/      my packages, source in _<name>/
├── overlays/
├── lib/           helpers, exposed as config.flake.lib.custom
├── iso/
└── templates/
```

Directories starting with `_` are not loaded by import-tree.

A feature looks like this:

```nix
# modules/nixos/hardware/bluetooth.nix
{
  flake.modules.nixos.bluetooth =
    { pkgs, ... }:
    {
      hardware.bluetooth.enable = true;
      environment.systemPackages = [ pkgs.bluetui ];
    };
}
```

Several files can write to the same name and the module system merges them.
Hyprland is split this way under
`modules/home-manager/desktop/ui/window-manager/hyprland/config/`.

A host is an aspect plus an entry in `modules/den/hosts.nix`. `nixos` turns
names into `flake.modules.nixos.*` imports:

```nix
# modules/den/aspects/hosts/steammachine/steammachine.nix
den.aspects.steammachine = {
  includes = [
    den.aspects.gaming-workstation
    den.aspects.pentesting
  ]
  ++ (map nixos [
    "cpu-amd"
    "gpu-nvidia"
    "login-regreet"
    "disko-steammachine"
  ]);
};
```

The groupings (`workstation`, `gaming-workstation`, `shell`, `desktop`, ...)
live in `modules/den/aspects/nixos.nix` and `home.nix`. Only files under
`modules/den/` may touch `den.*`. The `den-boundary` check enforces that.

Inputs are declared in the module that uses them
([flake-file](https://github.com/vic/flake-file)). After changing one, run
`nix run .#write-flake` to regenerate `flake.nix`.

## Hosts

| Host           |                                                    |
| -------------- | -------------------------------------------------- |
| `aerodynamic`  | laptop, Intel + NVIDIA, greetd                     |
| `beyond`       | desktop, AMD + NVIDIA, SDDM, Steam                 |
| `steammachine` | desktop, AMD + NVIDIA, ReGreet, Steam, pentest box |
| `motherboard`  | headless RTX server, Ollama over SSH               |
| `crescendoll`  | WSL                                                |
| `voyager`      | installer ISO                                      |
| `phone`        | nix-on-droid, shares the Home Manager aspects      |

The workstations use disko and impermanence. For the server, see the
[motherboard installation and SSH guide](docs/docs/guides/motherboard.md).

## Usage

Before the first rebuild, follow the [login migration](docs/docs/guides/installation.md).
Run `nix develop -c just prepare-password beyond` on Beyond to create the encrypted
login hash once. Other workstations and WSL keep a local hash. Test a fresh login
and sudo from a second console before switching.

```bash
just              # list recipes
just switch       # nixos-rebuild switch
just home-switch  # standalone home-manager
just check        # nix flake check
just unit-tests   # nix-unit
just fmt
```

`nix flake check` evaluates every host and home, so a broken composition fails
there without building anything. The nix-unit tests in
`modules/flake/_dev/tests/` check helpers and session rules: no keybind
collisions, one bar, one locker, disko layouts mounted, the ISO evaluates.

## Secrets

agenix with [agenix-rekey](https://github.com/oddlama/agenix-rekey). Secrets
added by hand live in `modules/nixos/secrets/vault/`, and the SSH keys made by
`agenix generate` in `modules/nixos/secrets/generated/`. All are granted only to Beyond.
Its root-only login hash lives separately in `modules/den/aspects/hosts/beyond/login.age`.
OpenCode reads the OpenRouter key from its agenix file at runtime.

## Docs

`docs/` has short guides for adding a host or user and for installing.

## Credits

The bar's name and design come from [Ukishima](https://github.com/amanhex/ukishima)
by [amanhex](https://github.com/amanhex), which is built on
[Ricelin](https://github.com/Gakuseei/Ricelin) by
[Gakuseei](https://github.com/Gakuseei). The QML here is a separate implementation
for the Guernica theme.
