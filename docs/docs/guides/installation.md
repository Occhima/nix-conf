# Installing

For `motherboard` use the [server installer](motherboard.md). For other hosts,
run commands at the repo root. Keep an admin console open until the new login
and sudo work. Stop on errors.

## Existing Beyond

Use the configured master identity and a **new**, unique login password.
The former initial password is public. Rotate it wherever else you used it.

```bash
nix develop -c just prepare-password beyond &&
  nix flake check --no-build --no-write-lock-file &&
  sudo nixos-rebuild test --flake .#beyond
```

The recipe compares the agenix host key in `/persist/var/lib/agenix` with `host.pub`.
On first use, `agenix generate` encrypts a yescrypt hash as
`modules/den/aspects/hosts/beyond/login.age`. `agenix rekey` prepares the
machine copy in `modules/nixos/secrets/rekeyed/beyond/`. Both are staged.
Rerunning the recipe preserves the original hash. Never select dummy values.
Review `git diff --cached --stat` and retain both encrypted files with the config.

`test` activates the password immediately. Log in on another TTY and run
`sudo -k true` there. Only then run `sudo nixos-rebuild switch --flake .#beyond`.
If either check fails, keep the admin session open. An old generation may
restore the public password.

Agenix reads the persistent host key at activation. It provides the hash
at `/run/agenix/login-beyond` (root, 0400) before NixOS updates accounts.
The master identity is only required to re-encrypt a secret for a host.
The LUKS passphrase is independent.

## Other workstations and WSL

Run `nix develop -c just prepare-password <host>` on the target once, then
test and switch as above with that host name. The root-only hash stays at
`/persist/var/lib/nixos/occhima.hash`, or `/var/lib/nixos/occhima.hash` on
Crescendoll. These machines receive no agenix secrets.

## New machines

Boot the Voyager ISO in UEFI mode and run `sudo custom-installtools`. It lists
the machines, shows what is on their disks and asks for the machine name before
erasing anything. The disks come from `modules/flake/disko/<host>.nix`. It stops
at the first error. Run it again to continue on the mounted disk.

For Beyond, connect the master YubiKey. The installer creates a new agenix host
key, writes its public half to `host.pub` and re-encrypts the secrets for it.
The configuration is copied to `/persist/flake-install`: commit `host.pub` and
`modules/nixos/secrets/rekeyed/beyond/` from there after the first boot.

To do it by hand, **which also erases the disks**, run in a clone of the repo:

```bash
read -r -p 'Target host name: ' host
sudo nix run ".#nixosConfigurations.$host.config.system.build.destroyFormatMount"
```

For Beyond, create the host key next, as root:

```bash
install -d -m700 /mnt/persist/var/lib/agenix
age-keygen -o /mnt/persist/var/lib/agenix/host.key
age-keygen -y /mnt/persist/var/lib/agenix/host.key > modules/den/aspects/hosts/beyond/host.pub
```

Then run `nix develop -c just classic-install <host>`.
Alternatively, `just partition-install <host> <disk> <device>` combines both steps
and wipes the disk. For Beyond, supply the target's private host key path
outside the repo as a fourth argument. Disko copies it via `--extra-files`.
Never add a private host key, password or unencrypted hash to Git.

### Without the master YubiKey

The backup YubiKey or the recovery USB can re-encrypt the secrets. With the USB,
decrypt its identity into memory, never onto the disk or into the repo:

```bash
umask 077
age -d -o /dev/shm/recovery.key <usb>/U.age
```

Temporarily add this next to `collectHomeManagerConfigurations` in
`modules/nixos/secrets/agenix.nix`. For the backup YubiKey, use the path of its
`B.identity` file instead:

```nix
extraDecryptionArgs = [ "-i" "/dev/shm/recovery.key" ];
```

Then use only that identity. A warning about an unknown primary identity is expected:

```bash
export AGENIX_REKEY_PRIMARY_IDENTITY=none AGENIX_REKEY_PRIMARY_IDENTITY_ONLY=true
nix develop -c agenix rekey -a
```

To replace the lost YubiKey, put the new key's identity in `yubi-id.pub` and its
recipient in `yubi-id.recipient` (`modules/nixos/secrets/identity/`), then run
`agenix update-masterkeys` and `agenix rekey -a` with the same variables.
Finally remove the temporary line and `/dev/shm/recovery.key`.
