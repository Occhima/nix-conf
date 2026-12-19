# Motherboard

An x86-64 NixOS server with a GeForce RTX, wired DHCP and no desktop.
Ollama listens on `127.0.0.1:11434`. Only SSH (TCP 22) is open in the host
firewall. Keep SSH on a trusted network and leave router port forwarding off.

## Install from a UEFI live system

Use a checkout that includes the server files. Git must track new files for
the flake to see them. Check that you hold the private key corresponding to
`sshKeys` in `modules/den/aspects/users/occhima.nix`. The installer asks for
a separate local password for `sudo`. SSH accepts only public keys.

**Installation erases the selected disk.** Back up its data first. The disk
gets a 1 GiB EFI partition and a persistent, unencrypted ext4 root for
unattended restarts. Keep the machine physically secure. Choose a whole
disk, checking the model, serial and size against the PC.

```bash
lsblk -o PATH,SIZE,MODEL,SERIAL,TYPE,MOUNTPOINTS
ls -l /dev/disk/by-id/
read -r -p 'Full disk path under /dev/disk/by-id/: ' disk
sudo nix run .#install-motherboard -- "$disk"
```

This preview runs the pinned `disko-install --dry-run`. It downloads the
system closure, including CUDA, from the server's binary caches. Nix accepts
those extra caches only from root, so run it with `sudo`. It leaves the disk
untouched.
To proceed, verify that the preview names the right disk, then run the
following command from the same shell.

```bash
sudo nix run .#install-motherboard -- --install "$disk"
```

Confirm the exact disk path and set the local password. The installer
copies only its hash to `/var/lib/nixos/occhima.hash` outside the Nix store.
Keep this file across rebuilds. Disko mounts by GPT partition labels on
later boots. No disk ID needs to be committed.

## Connect

After reboot, use the local console to run `ip -br address` and
`ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Check the fingerprint
when first connecting. From your client, keep this tunnel running.

```bash
read -r -p 'Server IP: ' server
ssh -NT -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:11434:127.0.0.1:11434 "occhima@$server"
```

In another terminal, wait for the first model download to finish and send a
request. A first boot needs internet access to download the weights.

```bash
curl -fsS http://127.0.0.1:11434/api/tags
curl -fsS http://127.0.0.1:11434/api/generate \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen3:0.6b","prompt":"Responda em português. Quanto é 2+2?","think":false,"stream":false}'
```

On the server, run `ollama ps` just after a request. Check the `PROCESSOR`
column for GPU use and confirm with `nvidia-smi`. The model unloads after
two idle minutes. Use `journalctl -u ollama -u ollama-model-loader -b`
to troubleshoot startup and downloads.

Change `loadModels` or the context limit in `modules/nixos/services/ollama.nix`.
This setup starts with [Qwen3 0.6B](https://ollama.com/library/qwen3:0.6b)
for small requests. Ollama cloud features are disabled. The open NVIDIA
kernel module still uses NVIDIA's proprietary CUDA libraries.

## Verify a change

```bash
nix build .#nixosConfigurations.motherboard.config.system.build.toplevel --no-link
nix build .#bootTests.motherboard -L --no-link
```

The VM checks SSH and the Ollama HTTP endpoint with model downloads disabled.
Verify CUDA on the physical GPU.
