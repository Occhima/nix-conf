# Working on it

`direnv` loads the dev shell from `modules/flake/_dev/`, which is a separate
flake with its own lock. Run `just` to list the recipes.

```bash
just check        # nix flake check
just unit-tests   # nix-unit, suites in modules/flake/_dev/tests/unit/
just fmt          # treefmt
just lint         # deadnix
just switch       # rebuild the current host
just home-switch  # standalone home-manager
just update       # all inputs, or: just update nixpkgs
just rekey        # agenix-rekey
```

New files have to be `git add`ed before Nix sees them.

## Adding things

- NixOS feature: `modules/nixos/<area>/<name>.nix` defining
  `flake.modules.nixos.<name>`, then import it from an aspect in
  `modules/den/aspects/`.
- Home Manager feature: same, with `flake.modules.homeManager.<name>`.
- Something with a system half and a home half: write both modules and pair
  them in one Den aspect. `hyprland`, `flatpak` and `podman` in
  `modules/den/aspects/home.nix` do this.
- Package: the expression goes in `modules/packages/_<name>/package.nix`, and
  `modules/packages/<name>.nix` exposes it as `perSystem.packages.<name>`.
- Flake input: declare `flake-file.inputs.<name>` in the module that uses it,
  then run `nix run .#write-flake`.
- Helper: add it to `flake.lib.custom` in `modules/lib/` and read it from
  `config.flake.lib.custom`.

## Tests

A nix-unit suite is an attrset of `{ expr; expected; }` cases, registered in
`modules/flake/_dev/tests/unit/default.nix`. `testOutputs.nix` has the checks
that run against the real configurations.
