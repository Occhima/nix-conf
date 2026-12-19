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
- Define Home Manager features under `flake.modules.homeManager.<name>`.
  When several files implement one feature, let them contribute to the same
  module. If a tool also has its own public module, add it to the group's
  `imports` in the same file, as in `modules/home-manager/shells/cli/bat.nix`.
  The NixOS `environment` and `iso` modules follow the same pattern.
  Keep a separate Den include for tools that a policy matches with
  `hasAspect`. A Home Manager import alone does not add a Den aspect.
- Something with a system half and a home half: write both modules and pair
  them in one Den aspect. `hyprland`, `flatpak` and `podman` in
  `modules/den/aspects/home.nix` do this.
- Put package expressions in `modules/packages/_<name>/package.nix`. Add
  the name to `modules/packages/packages.nix` for a plain `pkgs.callPackage`.
  Keep a dedicated module for extra arguments, policy or custom outputs.
- Flake input: declare `flake-file.inputs.<name>` in the module that uses it,
  then run `nix run .#write-flake`.
- Helper: add it to `flake.lib.custom` in `modules/lib/` and read it from
  `config.flake.lib.custom`.

## Packages in modules

Den supplies `self'` and `inputs'` for the target system. Use
`self'.packages.<name>` for this flake and `inputs'.<input>.packages.<name>`
for other flakes. Use the outer `inputs` argument for imports from other
flakes. The target module's `_module.args` are resolved after imports.

For a module that should work outside Den, use `moduleWithSystem` as in
`modules/home-manager/editor/antigravity.nix`.

## Guernica

Edit the Polykai palette in
`modules/home-manager/desktop/ui/themes/collection/guernica/colors.nix`.
Stylix and both login themes use these colors. The QML files keep their own
preview colors so each Quickshell variant can run directly from source.

For an app-specific theme, define `themes-guernica-<target>` and add its
application to `targets` in `modules/den/aspects/themes/guernica.nix`. Den
includes the theme when the user has that application. Keep simple Stylix
switches in `targets/stylix-targets.nix`.

## Tests

A nix-unit suite is an attrset of `{ expr; expected; }` cases, registered in
`modules/flake/_dev/tests/unit/default.nix`. `testOutputs.nix` has the checks
that run against the real configurations.
