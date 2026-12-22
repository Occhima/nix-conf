flake_var := env_var('FLAKE')
flake := if flake_var =~ '^\.*$' { justfile_directory() } else { flake_var }

default:
    @just --list

# <- Reload direnv
[group('dev')]
reload:
    direnv reload
alias r:= reload

# <- Reload direnv and runs flake check
[group('dev')]
check:
    @just reload
    nix flake check --show-trace |& nom
alias ch := check

# <- Reload direnv, runs flake-checker ( That's not nix flake check! )
[group('dev')]
flake-check:
    @just reload
    nix run github:DeterminateSystems/flake-checker
alias fc := flake-check

# <- Reloads all the checks:  direnv, nix flake check and flake-checker ( That's not nix flake check! )
[group('dev')]
full-check:
    @just reload
    @just flake-check
    @just check
    @just fmt
alias fu := full-check

# <- Reload direnv and show current flake
[group('dev')]
show:
    nix flake show

# <- Reload direnv and runs nix-unit tests ( one day with namaka )
[group('dev')]
unit-tests:
    @just reload
    nix-unit --flake .#tests
alias ut := unit-tests

#  <- Runs tree format
[group('dev')]
fmt:
    treefmt

# <- Locks all nix tree format
[group('dev')]
lock:
    nix flake lock
    nix flake lock ./modules/flake/_dev
alias lo := lock

# <- Inspects flake output
[group('dev')]
inspect:
    nix-inspect --path .



# <- Runs system lint
[group('dev')]
lint:
    deadnix .
alias l := lint

# <- Runs configured pre commit
[group('dev')]
pre-commit:
  pre-commit run

alias pc := pre-commit

# <- clean the nix store and optimise it
[group('dev')]
clean:
    nh clean all -K 3d
    nix store optimise
alias c := clean


# <- clean the nix store and optimise it the old way
[group('dev')]
oldclean:
    nix-collect-garbage
    nix store optimise
alias oc := oldclean

# <- setup our nixos builder
[group('rebuild')]
[linux]
[private]
builder goal *args:
    nh os {{ goal }} -- {{ args }}

[group('rebuild')]
prepare-password host=`uname -n` root="":
    #!/usr/bin/env bash
    set -euo pipefail
    host={{quote(host)}}
    root={{quote(root)}}
    [[ $host =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*$ ]] || exit 2
    path=$(nix eval --raw --no-write-lock-file {{quote(flake)}}"#nixosConfigurations.$host.config.users.users.occhima.hashedPasswordFile")
    case "$root" in
      "") [[ $host == "$(uname -n)" || ( $path == /var/lib/* && $(uname -r) == *icrosoft* ) ]] ||
            { echo "Run on the target host or specify /mnt for an installation." >&2; exit 2; } ;;
      /mnt) mountpoint -q /mnt || { echo "Mount /mnt first." >&2; exit 2; } ;;
      /run/nixos-login.????????) ;; # private directory for disko-install
      *) exit 2 ;;
    esac
    if [[ $host == beyond ]]; then
      dir=modules/den/aspects/hosts/beyond
      pub=$(sudo ssh-keygen -y -P '' -f "$root/persist/etc/ssh/ssh_host_ed25519_key" | cut -d' ' -f1,2)
      [[ $pub == "$(cut -d' ' -f1,2 "$dir/host.pub")" ]] || { echo "Beyond host key mismatch." >&2; exit 1; }
      if [[ ! -e $dir/login.age && ! -L $dir/login.age ]]; then
        agenix generate -a "$dir/login.age" || { rm -f -- "$dir/login.age"; exit 1; }
      fi
      agenix rekey -a
      nix eval --raw --no-write-lock-file .#nixosConfigurations.beyond.config.age.secrets.login-beyond.file >/dev/null
      exit 0
    fi
    [[ $path == /* && $path == */occhima.hash ]] || exit 2
    sudo /run/current-system/sw/bin/bash -euc '
      export PATH=/run/current-system/sw/bin
      umask 077
      set -o pipefail -o noclobber
      [[ -t 0 && ! -e $1 && ! -L $1 && $(realpath -m -- "$1") == "$1" ]] ||
        { echo "Refusing to replace $1 or follow a link." >&2; exit 1; }
      IFS= read -rsp "New local password for occhima: " a; echo
      IFS= read -rsp "Repeat: " b; echo
      [[ -n $a && $a == "$b" ]] || { echo "Empty or mismatched passwords." >&2; exit 1; }
      hash=$(printf "%s\n" "$a" | mkpasswd --stdin --method=yescrypt)
      unset a b
      [[ $hash == "\$y\$"* ]] || exit 1
      mkdir -p -- "${1%/*}"
      printf "%s\n" "$hash" > "$1"
      echo "Prepared $1"
    ' prepare-password "$root$path"

# <- Rekey all agenix keys
[group('rebuild')]
rekey:
    agenix rekey -a
alias rk := rekey


# <- we have this setup incase i ever want to go back and use the old stuff
[group('rebuild')]
[linux]
[private]
classic goal *args:
    sudo nixos-rebuild {{ goal }} --flake {{ flake }} {{ args }} |& nom

# <- rebuild the boot
[group('rebuild')]
boot *args: (builder "boot" args)

# <- test what happens when you switch
[group('rebuild')]
test-switch *args: (builder "test" args)
alias ts := test-switch

# <- switch the new system configuration
[group('rebuild')]
switch *args: (builder "switch" args)
alias s := switch

# <- switch home-manager configuration
[group('rebuild')]
home-switch host="":
    home-manager switch --flake {{ flake }}#occhima@$([[ -z "{{host}}" ]] && hostname || echo "{{host}}")
alias hs := home-switch

# <- TODO Deploys the config on a machine using deploy-rs ( no remote build )
[group('rebuild')]
install host:
    deploy -cid {{host}}
alias i := install

# <- Deploys the config on a machine using nixos-install ( no remote build )
[group('rebuild')]
classic-install host: (prepare-password host "/mnt")
    #!/usr/bin/env bash
    set -euo pipefail
    sudo nixos-install --flake {{quote(flake)}}#{{quote(host)}} |& nom
alias ci := classic-install

[group('rebuild')]
partition-install host disk device hostkey="":
    #!/usr/bin/env bash
    set -euo pipefail
    host={{quote(host)}}
    path=$(nix eval --raw --no-write-lock-file {{quote(flake)}}"#nixosConfigurations.$host.config.users.users.occhima.hashedPasswordFile")
    stage=$(sudo mktemp -d /run/nixos-login.XXXXXXXX)
    trap 'sudo rm -r -- "$stage"' EXIT
    if [[ $host == beyond ]]; then
      key={{quote(hostkey)}}
      [[ -n $key ]] || { echo "Pass the target SSH host key as the fourth argument." >&2; exit 2; }
      path=/persist/etc/ssh/ssh_host_ed25519_key
      sudo install -Dm600 -o root -g root -- "$key" "$stage$path"
    fi
    just prepare-password "$host" "$stage"
    sudo nix run {{quote(flake)}}#disko-install -- --flake {{quote(flake)}}"#$host" \
        --disk {{quote(disk)}} {{quote(device)}} --extra-files "$stage$path" "$path" |& nom
alias pi := partition-install

# <- Partitions the disk using disko
[group("rebuild")]
partition disko_file:
    sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount {{disko_file}}
alias pa := partition

# <- Builds home configuration
[group("rebuild")]
build-home home-config:
    nix run nixpkgs#home-manager -- switch -b backup --flake {{ flake }}#{{ home-config }}
alias bh := partition

# <- build the package, you must specify the package you want to build
[group('package')]
build pkg:
    nix build {{ flake }}#{{ pkg }} --log-format internal-json -v |& nom --json

# <- build the iso image, you must specify the image you want to build ( not working yet ) TODO
[group('package')]
iso image: (build "nixosConfigurations." + image + ".config.system.build.isoImage")

# <- build the iso image and burn it to a USB device (example: /dev/sdX)
[group('package')]
bb-iso image device:
    @just iso {{ image }}
    iso_path="$$(ls -1 result/iso/*.iso | head -n 1)"
    @echo "Burning {{ image }} ISO to {{ device }} from $$iso_path"
    sudo dd if="$$iso_path" of={{ device }} bs=4M status=progress conv=fsync
    sync


# <- build the .qcow2 image
[group('package')]
vm image: (build "nixosConfigurations." + image + ".config.system.build.vmWithDisko")

# <- run a VM for a specified host (defaults to face2face)
[group('package')]
run-vm host="face2face":
    nix run .#run-vm -- {{host}} |& nom

# <- build the tarball, you must specify the host you want to build ( not working yet ) TODO
[group('package')]
tar host:
    nix run {{ flake }}#nixosConfigurations.{{ host }}.config.system.build.tarballBuilder

[private]
verify *args:
    nix-store --verify {{ args }}
alias v := verify

# <- repairs the nix store from any breakages it may have
[group('dev')]
repair: (verify "--check-contents --repair")
alias re := repair


# update the lock file, if inputs are provided, only update those, otherwise update all
[group('dev')]
update *input:
    nix flake update {{ input }} --refresh
alias u := update

# <- bump every `:pin` in doom's packages.el to the latest upstream commit
[group('dev')]
doom-pins:
    #!/usr/bin/env bash
    set -euo pipefail
    file="{{ flake }}/modules/home-manager/editor/emacs/doom/doom-cfg/packages.el"
    # ponytail: assumes :host github, extend the URL if other hosts get pinned
    awk 'BEGIN { RS = "\\(package! " } /:pin/ {
      repo = pin = ""; branch = "HEAD"
      if (match($0, /:repo "[^"]+"/))   repo   = substr($0, RSTART + 7, RLENGTH - 8)
      if (match($0, /:branch "[^"]+"/)) branch = substr($0, RSTART + 9, RLENGTH - 10)
      if (match($0, /:pin "[^"]+"/))    pin    = substr($0, RSTART + 6, RLENGTH - 7)
      if (repo && pin) print repo, branch, pin
    }' "$file" | while read -r repo branch pin; do
      new=$(git ls-remote "https://github.com/$repo" "$branch" | head -1 | cut -f1)
      if [ -z "$new" ]; then echo "skip $repo: no ref $branch"; continue; fi
      [ "$new" = "$pin" ] && continue
      sed -i "s/$pin/$new/" "$file"
      echo "$repo: ${pin:0:7} -> ${new:0:7}"
    done
alias dp := doom-pins
