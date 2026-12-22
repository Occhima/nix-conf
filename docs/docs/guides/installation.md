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

The recipe compares the SSH host key in `/persist/etc/ssh` with `host.pub`.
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

Use the Voyager ISO or any NixOS installer with flakes. Check the device in
`modules/flake/disko/<host>.nix` before partitioning. **Partitioning erases
the selected disk.** Skip it for a mounted target.

```bash
read -r -p 'Target host name: ' host
sudo nix run .#disko -- --mode destroy,format,mount --flake ".#$host"
```

When replacing Beyond, **before installation** securely restore the matching
private host key to `/mnt/persist/etc/ssh/ssh_host_ed25519_key` (root, 0600)
or provision a fresh Ed25519 host key there. For a new key, verify its
fingerprint on the machine, update and stage only the public key in
`modules/den/aspects/hosts/beyond/host.pub` and have the master identity
available for rekeying. Keep the original encrypted files until recovery works.

With the target mounted at `/mnt`, run `nix develop -c just classic-install <host>`.
Alternatively, `just partition-install <host> <disk> <device>` combines both steps
and wipes the disk. For Beyond, supply the target's private host key path
outside the repo as a fourth argument. Disko copies it via `--extra-files`.
Never add a private host key, password or unencrypted hash to Git.
