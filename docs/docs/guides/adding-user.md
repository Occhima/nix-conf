# Adding a user

A user is one aspect in `modules/den/aspects/users/<name>.nix`. Copy
`occhima.nix` and trim it. It has three parts:

- `user`: the NixOS account (password, keys, groups).
- `homeManager`: home modules and identity.
- `includes`: groupings from `modules/den/aspects/home.nix` (`shell`,
  `editors`, `desktop`, ...).

Then add `users.<name> = { };` to a host in `modules/den/hosts.nix`.

For a standalone Home Manager config, add `den.homes.x86_64-linux.<name>`
in the same file. Modules that read host facts take `osConfig ? { }`, so they
also evaluate when there is no host.
