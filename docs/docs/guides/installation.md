# Installing

From the `voyager` ISO or any NixOS installer with flakes enabled.

For `motherboard`, use the [server installer](motherboard.md). It selects the
disk by ID and provisions the local admin password.

## Workstations with a disko layout

The layouts are in `modules/flake/disko/<host>.nix`. Check the disk device
there first. This wipes the disk.

```bash
git clone https://github.com/Occhima/nix-conf /tmp/nix-conf
cd /tmp/nix-conf
sudo nix run github:nix-community/disko/latest -- \
  --mode destroy,format,mount --flake .#<host>
sudo nixos-install --flake .#<host>
```

`just partition-install <host> <disk> <device>` does both steps with
`disko-install`.

## Hosts without one

Partition and mount `/mnt` yourself, then run:

```bash
sudo nixos-install --flake .#<host>
```

## After the first boot

The workstations use impermanence. Anything not listed in the persistence
config is gone after a reboot. Clone the repo to `~/.config/flake` (that is
where `$FLAKE` points). Copy
`/persist/etc/ssh/ssh_host_ed25519_key.pub` to
`modules/den/aspects/hosts/<host>/host.pub` and run `just rekey`, or the
secrets will not decrypt.
