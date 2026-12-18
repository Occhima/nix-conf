# nix-conf

My NixOS and Home Manager config. The
[README](https://github.com/Occhima/nix-conf#readme) explains the layout.

Short version: every file under `modules/` is a flake-parts module that
defines `flake.modules.<class>.<name>`. Den aspects in `modules/den/` decide
which host and user gets what. A module is on when something imports it.
There are no `enable` flags.

Hosts: `aerodynamic` (laptop), `beyond` and `steammachine` (desktops),
`crescendoll` (WSL), `voyager` (ISO), `phone` (nix-on-droid).
