# TARGET_FLAKE, PASSWORD_FILE, SUBSTITUTERS and TRUSTED_KEYS come from the flake.
set -euo pipefail
die() {
  printf '%s\n' "$*" >&2
  exit 1
}

install=false
if [[ ${1:-} == --install ]]; then
  install=true
  shift
fi
[[ $# == 1 ]] || die 'Usage: install-motherboard [--install] /dev/disk/by-id/ID'
disk=$1
[[ $disk =~ ^/dev/disk/by-id/[[:alnum:]_.:+-]+$ && -L $disk && -b $disk ]] ||
die 'Select a disk symlink under /dev/disk/by-id.'
[[ $(lsblk -dnro TYPE "$disk") == disk ]] || die 'Select the whole disk, not a partition.'
lsblk -o PATH,SIZE,MODEL,SERIAL,TYPE,MOUNTPOINTS "$disk"

args=(
  --flake "$TARGET_FLAKE" --disk system "$disk" --write-efi-boot-entries
  --option extra-substituters "$SUBSTITUTERS"
  --option extra-trusted-public-keys "$TRUSTED_KEYS"
)
if [[ $install == false ]]; then
  exec disko-install --dry-run "${args[@]}"
fi

[[ $EUID == 0 ]] || die 'Run the installation as root.'
[[ -d /sys/firmware/efi ]] || die 'Boot the installer in UEFI mode.'
[[ $(lsblk -dnro RO "$disk") == 0 ]] || die 'This disk is read-only.'
usage=$(lsblk -nro TYPE,MOUNTPOINTS "$disk")
while read -r kind mounted; do
  [[ ( $kind == disk || $kind == part ) && -z $mounted ]] ||
  die 'Disk in use. Check mounts, swap, LVM and encrypted volumes.'
done <<< "$usage"

target=$(readlink -e "$disk")
printf 'All data on %s (%s) will be erased.\n' "$disk" "$target" >&2
read -r -p 'Type the full by-id path to confirm: ' answer
[[ $answer == "$disk" ]] || die 'Cancelled.'

umask 077
hash=$(mktemp /run/motherboard-password.XXXXXXXX)
trap 'rm -f -- "$hash"' EXIT
read -r -s -p 'Local sudo password for occhima: ' password
printf '\n' >&2
read -r -s -p 'Repeat password: ' repeat
printf '\n' >&2
[[ -n $password && $password == "$repeat" ]] || die 'Empty or mismatched passwords.'
printf '%s\n' "$password" | mkpasswd --stdin --method=yescrypt > "$hash"
unset password repeat
[[ -s $hash ]] || die 'No password hash was produced.'
[[ $(readlink -e "$disk") == "$target" ]] || die 'The selected disk changed.'
disko-install "${args[@]}" --extra-files "$hash" "$PASSWORD_FILE"
