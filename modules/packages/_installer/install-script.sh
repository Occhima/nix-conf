#!/usr/bin/env bash
# Reinstalls one of the machines in this flake: choose it, review the disks,
# type its name, and the steps run in order. The first failure stops the run.

repo=https://github.com/Occhima/nix-conf.git
flake=$(realpath -m -- "${FLAKE_DIR:-$HOME/.config/flake}")
log=/tmp/installer-disk.log

export NIX_CONFIG="extra-experimental-features = nix-command flakes
${NIX_CONFIG:-}"
export GUM_CHOOSE_CURSOR_FOREGROUND=3 GUM_CHOOSE_HEADER_FOREGROUND="" GUM_CHOOSE_SHOW_HELP=false
export GUM_INPUT_CURSOR_FOREGROUND=3 GUM_INPUT_PLACEHOLDER="" GUM_INPUT_SHOW_HELP=false

fail() {
  printf '%s\n' "$@" >&2
  exit 1
}

row() { printf '%-9s %s\n' "$1" "$2"; }

# Everything mounted (or used as swap) from the target disks, one per line.
mounts() {
  lsblk -J -o MOUNTPOINTS "${disks[@]}" |
    jq -r '.blockdevices[] | recurse(.children[]?) | .mountpoints[]? // empty'
}

times=()
current=""
step() {
  local number=$((${#times[@]} + 1)) start=$SECONDS
  current="$number  $1"
  printf '\n'
  gum style --foreground 3 --bold "$current"
  "$2"
  times+=("$(printf '%-28s %d:%02d' "$current" $(((SECONDS - start) / 60)) $(((SECONDS - start) % 60)))")
  current=""
}

on_exit() {
  local status=$?
  if ((status)) && [[ -n $current ]]; then
    printf '\nStopped at: %s\n' "$current" >&2
    if mountpoint -q /mnt; then
      echo "The disk is still mounted at /mnt. Run this again to continue from there." >&2
    fi
  fi
}
trap on_exit EXIT

prepare_disk() {
  local script
  script=$(nix build --no-link --print-out-paths --no-write-lock-file \
    "$flake#nixosConfigurations.$host.config.system.build.destroyFormatMount")
  # disko traces every command on stderr, its passphrase prompts use stdout
  if ! "$script/bin/disko-destroy-format-mount" --yes-wipe-all-disks 2> "$log"; then
    tail -n 15 "$log" >&2
    fail "Full log: $log"
  fi
}

create_host_key() {
  local key=/mnt/persist/var/lib/agenix/host.key
  install -d -m700 "${key%/*}"
  [[ -e $key ]] || age-keygen -o "$key" 2> /dev/null || fail "Could not write $key"
  age-keygen -y "$key" > "$flake/modules/den/aspects/hosts/beyond/host.pub"
}

prepare_login() {
  nix develop "$flake" -c just -f "$flake/justfile" prepare-password "$host" /mnt
}

install_system() {
  nixos-install --no-root-password --flake "$flake#$host"
}

copy_config() {
  local owner
  owner=$(awk -F: '$1 == "occhima" { print $3 ":" $4 }' /mnt/etc/passwd)
  [[ -n $owner ]] || fail "User occhima is missing from the installed system."
  mkdir -p /mnt/persist/flake-install
  cp -aT "$flake" /mnt/persist/flake-install
  chown -R "$owner" /mnt/persist/flake-install
}

[[ $EUID == 0 ]] || fail "Run as root: sudo custom-installtools"
[[ -d /sys/firmware/efi ]] || fail "Boot the installer in UEFI mode. Every machine here boots with UEFI."

if [[ ! -e $flake/flake.nix ]]; then
  echo "Downloading the configuration to $flake"
  git clone --quiet "$repo" "$flake"
fi

echo "Reading machines from $flake"
# motherboard has its own installer
hosts=$(nix eval --impure --raw --expr "
  let f = builtins.getFlake \"git+file://$flake\"; in
  builtins.concatStringsSep \"\n\" (builtins.attrNames (removeAttrs
    (builtins.intersectAttrs f.nixosConfigurations f.diskoConfigurations) [ \"motherboard\" ]))")
host=$(gum choose --header "Which machine is this?" <<< "$hosts") || fail "Cancelled. Nothing was changed."

info=$(nix eval --json --no-write-lock-file "$flake#nixosConfigurations.$host.config" --apply 'c: {
  disks = map (d: d.device) (builtins.attrValues c.disko.devices.disk);
  hash = c.users.users.occhima.hashedPasswordFile;
}')
mapfile -t disks < <(jq -r '.disks[]' <<< "$info")
hash=$(jq -r .hash <<< "$info")

for disk in "${disks[@]}"; do
  [[ -b $disk ]] || fail "$host expects $disk, which is not in this computer. Disks found:" \
    "$(lsblk -dno PATH,SIZE,MODEL)" "Set the right one in modules/flake/disko/$host.nix"
done

mounted=$(mounts)
if grep -qvE '^(/mnt(/.*)?)?$' <<< "$mounted"; then
  fail "The disks of $host are in use by the running system:" "$mounted" "Boot the installer USB instead."
fi

erase=true
if [[ -n $mounted ]]; then
  choice=$(gum choose --header "The disk of $host is already mounted at /mnt" \
    "Continue with it as it is" "Erase it and start over") || fail "Cancelled. Nothing was changed."
  [[ $choice == Erase* ]] || erase=false
elif mountpoint -q /mnt; then
  fail "Another disk is mounted at /mnt. Unmount it first."
fi

printf '\n'
gum style --foreground 3 --bold "$host"
row Config "$flake ($(git -C "$flake" log -1 --format='%h, %cs'))"
for disk in "${disks[@]}"; do
  row Disk "$disk ($(lsblk -dno MODEL,SIZE "$disk" | xargs))"
done
if [[ $host == beyond ]]; then
  row Secrets "Encrypted again for this machine. Connect the YubiKey now"
fi
if $erase; then
  row Erases "Everything on these disks:"
  lsblk -o NAME,SIZE,FSTYPE,LABEL "${disks[@]}" | sed 's/^/          /'
else
  row Erases "Nothing. The mounted disk is used as it is"
fi
printf '\n'

answer=$(gum input --prompt "Type $host to start: ") || fail "Cancelled. Nothing was changed."
[[ $answer == "$host" ]] || fail "The name does not match. Nothing was changed."

if $erase; then step "Erase and mount disk" prepare_disk; fi
if [[ $host == beyond ]]; then step "Create host key" create_host_key; fi
# prepare-password never replaces a password that is already there
if [[ ! -e /mnt$hash ]]; then step "Prepare login" prepare_login; fi
step "Install system" install_system
step "Copy configuration" copy_config

printf '\n'
gum style --foreground 3 --bold "$host is installed"
printf '%s\n' "${times[@]}"
printf '\n%s\n' "The configuration is in /persist/flake-install on the new system."
if [[ $host == beyond ]]; then
  echo "Commit host.pub and the rekeyed secrets from there. Without them, a rebuild"
  echo "from GitHub cannot read the secrets."
fi
echo "Remove the USB stick and restart: reboot"
