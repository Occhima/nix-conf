# Adding a host

1. Add it to `modules/den/hosts.nix`:

   ```nix
   den.hosts.x86_64-linux.myhost.users.occhima = { };
   ```

   For WSL, also set `wsl.enable = true;` and include the `wsl` aspect.

2. Create `modules/den/aspects/hosts/myhost/myhost.nix`:

   ```nix
   { den, nixos, ... }:
   {
     den.aspects.myhost = {
       includes = [
         den.aspects.workstation
       ]
       ++ (map nixos [
         "laptop"
         "cpu-intel"
         "gpu-nvidia"
         "login-greetd"
         "disko-myhost"
       ]);
       nixos = {
         # monitors, boot device, other host data
       };
     };
   }
   ```

   Den uses the inventory name as the hostname.

3. Disko, if you need it: copy one of the layouts in `modules/flake/disko/`.
   It exports `diskoConfigurations.myhost` and the `disko-myhost` module.

4. New hosts receive no vault entries by default. For a local login, follow the
   [password provisioning steps](installation.md). Only Beyond imports agenix.

5. `git add` the new files, then build:

   ```bash
   nix build .#nixosConfigurations.myhost.config.system.build.toplevel
   ```
