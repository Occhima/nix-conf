{
  lib,
  self,
  ...
}:
let
  inherit (lib)
    all
    any
    attrNames
    attrValues
    concatMap
    count
    elem
    filter
    hasPrefix
    hasInfix
    hasSuffix
    unique
    ;

  hosts = attrNames self.nixosConfigurations;
  hostConfig = h: self.nixosConfigurations.${h}.config;

  installerHosts = [ "voyager" ];
  persistentHosts = filter (h: !(elem h installerHosts)) hosts;
  homeHosts = filter (h: ((hostConfig h).home-manager.users or { }) ? occhima) hosts;

  homeOf = h: (hostConfig h).home-manager.users.occhima;
  standaloneHome = self.homeConfigurations.occhima.config;
  homes = map homeOf homeHosts ++ [ standaloneHome ];
  isGraphical = h: self.lib.den.hostHasAspect h "graphical";
  desktopHomes = map homeOf (filter isGraphical homeHosts) ++ [ standaloneHome ];

  isDrvPath = p: hasSuffix ".drv" (toString p);

  bindsOf =
    home:
    lib.optionals home.wayland.windowManager.hyprland.enable (
      home.wayland.windowManager.hyprland.settings.bind or [ ]
    );
  bindKey = b: if builtins.isString b then lib.head (lib.splitString "," b) else lib.head b._args;
  bindCommand =
    b:
    if builtins.isString b then
      b
    else
      let
        argument = lib.elemAt b._args 1;
      in
      if builtins.isAttrs argument then argument.expr or "" else toString argument;

  duplicateKeys =
    home:
    let
      keys = map bindKey (bindsOf home);
    in
    filter (k: count (x: x == k) keys > 1) (unique keys);

  userServices = home: attrValues home.systemd.user.services;
  wantedBy = service: service.Install.WantedBy or [ ];

  diskoHosts = filter (h: self.diskoConfigurations ? ${h}) hosts;
  layoutValues =
    key: value:
    if builtins.isList value then
      concatMap (layoutValues key) value
    else if lib.isAttrs value && !(value ? outPath) then
      lib.optional (builtins.isString (value.${key} or null)) value.${key}
      ++ concatMap (layoutValues key) (attrValues value)
    else
      [ ];
  mountpointsOf = h: unique (layoutValues "mountpoint" self.diskoConfigurations.${h});
  contentTypesOf = h: unique (layoutValues "type" self.diskoConfigurations.${h});
in
{
  "installer hosts evaluate their ISO image drvPath" = {
    expr = all (h: isDrvPath (hostConfig h).system.build.isoImage.drvPath) installerHosts;
    expected = true;
  };

  "shell tools are exported individually and enabled for occhima" = {
    expr =
      filter (name: !(self.modules.homeManager ? ${name}) || any (h: !h.programs.${name}.enable) homes)
        [
          "bat"
          "eza"
          "fzf"
          "jq"
          "pandoc"
          "ripgrep"
          "atuin"
          "direnv"
          "navi"
          "nix-your-shell"
          "pay-respects"
          "zoxide"
          "gh"
          "git"
          "jujutsu"
          "lazygit"
        ];
    expected = [ ];
  };

  "Git and Jujutsu share the configured email address" = {
    expr = all (
      home:
      let
        inherit (home.programs) git jujutsu;
        email = home.accounts.email.accounts.usp.address;
      in
      git.settings.user.email == email && jujutsu.settings.user.email == email
    ) homes;
    expected = true;
  };

  "standalone Guernica renders the Polykai palette through Stylix" = {
    expr = lib.getAttrs (attrNames self.lib.guernica.colors) standaloneHome.lib.stylix.colors.withHashtag;
    expected = self.lib.guernica.colors;
  };

  "Guernica still detects Zellij and OpenCode on desktops" = {
    expr = all (
      h:
      let
        inherit ((homeOf h).programs) zellij opencode;
      in
      zellij.settings.copy_command == "wl-copy" && opencode.themes ? guernica
    ) (filter isGraphical homeHosts);
    expected = true;
  };

  "hyprland keybinds are collision free" = {
    expr = concatMap duplicateKeys homes;
    expected = [ ];
  };

  "island keybinds drive the quickshell config the session starts" = {
    expr = all (
      home:
      let
        active = home.programs.quickshell.activeConfig;
        islandBinds = filter (c: hasInfix "ipc call guernica-island" c) (map bindCommand (bindsOf home));
        # Read the one service directly: walking every user service forces the
        # doom-emacs daemon's ExecStart, and with it an IFD nix-unit cannot do.
        serviceStarts = lib.toList (home.systemd.user.services.quickshell.Service.ExecStart or [ ]);
      in
      home.programs.quickshell.configs ? ${active}
      && islandBinds != [ ]
      && all (c: hasInfix "-c ${active}" c) islandBinds
      && all (c: hasInfix "--config ${active}" c) serviceStarts
    ) desktopHomes;
    expected = true;
  };

  "one status bar owns the session" = {
    expr = all (home: home.programs.quickshell.enable -> !home.programs.waybar.enable) homes;
    expected = true;
  };

  "one notification daemon owns the session" = {
    expr = all (
      home:
      let
        backend = home.modules.desktop.notifications.backend;
      in
      (backend == "quickshell") != (home.services.mako.enable or false)
    ) desktopHomes;
    expected = true;
  };

  "one screen locker is enabled" = {
    expr = all (
      home: (home.programs.hyprlock.enable or false) != (home.programs.swaylock.enable or false)
    ) desktopHomes;
    expected = true;
  };

  "session-scoped units only target a compositor that is enabled" = {
    expr = all (
      home:
      all (
        service:
        elem "hyprland-session.target" (wantedBy service) -> home.wayland.windowManager.hyprland.enable
      ) (userServices home)
    ) homes;
    expected = true;
  };

  "compositor daemons follow the compositor session, not the generic one" = {
    expr = all (
      home:
      home.services.hyprpaper.systemdTarget == "hyprland-session.target"
      && home.services.hypridle.systemdTarget == "hyprland-session.target"
    ) desktopHomes;
    expected = true;
  };

  "the island ships the icon font it renders with" = {
    expr = all (
      home: home.programs.quickshell.enable -> any (p: (p.pname or "") == "lucide") home.home.packages
    ) homes;
    expected = true;
  };

  # The EDITOR value itself is not asserted: reading it forces the doom-emacs
  # package, whose IFD nix-unit cannot do.
  "the emacs daemon is the default editor" = {
    expr = all (home: home.services.emacs.enable && home.services.emacs.defaultEditor) homes;
    expected = true;
  };

  "persistent hosts declare a bootloader, a root and an ESP" = {
    expr = all (
      h:
      let
        c = hostConfig h;
        bootable = c.boot.loader.grub.enable || c.boot.loader.systemd-boot.enable;
      in
      if c.wsl.enable or false then
        !bootable
      else
        bootable && c.fileSystems ? "/" && c.fileSystems ? "/boot"
    ) persistentHosts;
    expected = true;
  };

  "disko layouts are mounted by the hosts that use them" = {
    expr = all (
      h:
      let
        c = hostConfig h;
        encrypted = elem "luks" (contentTypesOf h);
      in
      all (m: c.fileSystems ? ${m}) (mountpointsOf h)
      && (encrypted -> (c.boot.initrd.luks.devices or { }) != { })
    ) diskoHosts;
    expected = true;
  };

  "only beyond receives the OpenRouter key, the SSH keys and a login hash" = {
    expr = lib.genAttrs hosts (h: attrNames ((hostConfig h).age.secrets or { }));
    expected = (lib.genAttrs hosts (_: [ ])) // {
      beyond = [
        "login-beyond"
        "openrouter-api-key"
        "ssh-git"
        "ssh-occhima"
      ];
    };
  };

  "beyond installs a root-only hash before users" = {
    expr =
      let
        c = hostConfig "beyond";
        login = c.age.secrets.login-beyond;
      in
      !c.users.mutableUsers
      && c.users.users.occhima.hashedPasswordFile == login.path
      && login.path == "/run/agenix/login-beyond"
      && login.owner == "root"
      && login.mode == "0400"
      && login.generator != null
      && hasSuffix "/hosts/beyond/login.age" (toString login.rekeyFile)
      && elem "agenixInstall" c.system.activationScripts.users.deps
      && !(c.system.preSwitchChecks ? occhima-password)
      && all (s: c.age.secrets.${s}.owner == "occhima") [
        "openrouter-api-key"
        "ssh-git"
        "ssh-occhima"
      ];
    expected = true;
  };

  "agenix generate cannot delete secrets added by hand" = {
    expr =
      let
        inherit ((hostConfig "beyond").age) rekey secrets;
        manual = lib.filterAttrs (_: s: s.generator == null) secrets;
      in
      all (s: !(hasPrefix (toString rekey.generatedSecretsDir) (toString s.rekeyFile))) (
        lib.attrValues manual
      )
      && all (s: builtins.pathExists s.rekeyFile) (lib.attrValues secrets);
    expected = true;
  };

  "beyond secrets use only post-quantum recipients" = {
    expr =
      let
        inherit ((hostConfig "beyond").age) identityPaths rekey;
        backups = concatMap (f: lib.splitString "\n" (lib.fileContents f)) rekey.extraEncryptionPubkeys;
      in
      identityPaths == [ "/persist/var/lib/agenix/host.key" ]
      && hasPrefix "age1pq1" rekey.hostPubkey
      && all (m: hasPrefix "age1tagpq1" m.pubkey) rekey.masterIdentities
      && lib.length backups == 2
      && all (hasPrefix "age1pq1") backups
      && !(elem (lib.trim rekey.hostPubkey) backups);
    expected = true;
  };

  "logins and daemon trust stay separate from application secrets" = {
    expr =
      all (
        h:
        let
          c = hostConfig h;
          u = c.users.users.occhima;
        in
        u.initialPassword == null
        && u.password == null
        && u.hashedPasswordFile != null
        && c.nix.settings.trusted-users == [ "root" ]
        && elem "@wheel" c.nix.settings.allowed-users
      ) persistentHosts
      && all (h: h == "beyond" || (hostConfig h).system.preSwitchChecks ? occhima-password) homeHosts
      && all (home: !(home.home.sessionVariables ? OPENROUTER_API_KEY)) homes
      &&
        (homeOf "beyond").programs.opencode.settings.providers.openrouter.settings.apiKey
        == "{file:/run/agenix/openrouter-api-key}";
    expected = true;
  };

  "ssh stays key-only on persistent hosts" = {
    expr = all (
      h:
      let
        ssh = (hostConfig h).services.openssh;
      in
      ssh.enable -> (ssh.settings.PermitRootLogin == "no" && !ssh.settings.PasswordAuthentication)
    ) persistentHosts;
    expected = true;
  };

  "the pentesting container is private, with no password or autologin" = {
    expr =
      let
        c = hostConfig "steammachine";
        cc = c.containers.pentesting.config;
      in
      c.containers.pentesting.privateNetwork
      && (cc.services.getty.autologinUser or null) == null
      && (cc.users.users.rednix.initialPassword or null) == null
      && cc.services.openssh.settings.PermitRootLogin == "no"
      && !cc.services.openssh.settings.PasswordAuthentication;
    expected = true;
  };

  "no host reopens an insecure electron" = {
    expr = all (
      h:
      !(any (p: hasPrefix "electron-" p) ((hostConfig h).nixpkgs.config.permittedInsecurePackages or [ ]))
    ) hosts;
    expected = true;
  };

  "flatpak in home requires the system service on the same host" = {
    expr = all (
      h: ((homeOf h).services.flatpak.enable or false) -> (hostConfig h).services.flatpak.enable
    ) homeHosts;
    expected = true;
  };

  "only graphical hosts give their users a desktop" = {
    expr = map (h: (homeOf h).wayland.windowManager.hyprland.enable) homeHosts;
    expected = map isGraphical homeHosts;
  };

  "the WSL host stays headless" = {
    expr =
      let
        c = hostConfig "crescendoll";
      in
      c.wsl.enable && !c.services.xserver.enable && !(c.services.displayManager.sddm.enable or false);
    expected = true;
  };

  "motherboard runs CUDA inference without a desktop" = {
    expr =
      let
        host = self.nixosConfigurations.motherboard;
        c = host.config;
      in
      !(isGraphical "motherboard")
      && !(elem "motherboard" homeHosts)
      && !c.services.xserver.enable
      && c.hardware.nvidia.enabled
      && c.hardware.nvidia.open
      && c.services.ollama.enable
      && c.services.ollama.package == host.pkgs.ollama-cuda
      && c.services.ollama.loadModels != [ ]
      && c.services.ollama.environmentVariables.OLLAMA_NO_CLOUD == "1";
    expected = true;
  };

  "motherboard accepts SSH but keeps Ollama on loopback" = {
    expr =
      let
        c = hostConfig "motherboard";
        inherit (c.services) openssh ollama;
        inherit (openssh) settings;
      in
      c.networking.firewall.enable
      && unique c.networking.firewall.allowedTCPPorts == [ 22 ]
      && openssh.enable
      && settings.AllowUsers == [ "occhima" ]
      && settings.AuthenticationMethods == "publickey"
      && settings.AllowTcpForwarding == "local"
      && settings.PermitOpen == "127.0.0.1:11434"
      && settings.GatewayPorts == "no"
      && ollama.host == "127.0.0.1"
      && ollama.port == 11434
      && !ollama.openFirewall;
    expected = true;
  };

  "motherboard gets its admin password from the installer" = {
    expr =
      let
        c = hostConfig "motherboard";
        admin = c.users.users.occhima;
      in
      admin.isNormalUser
      && elem "wheel" admin.extraGroups
      && (with admin.openssh.authorizedKeys; keys ++ keyFiles) != [ ]
      && admin.initialPassword == null
      && admin.hashedPasswordFile != null
      && c.security.sudo.wheelNeedsPassword;
    expected = true;
  };

  "motherboard boots by partition label independently of the installer disk path" = {
    expr =
      let
        c = hostConfig "motherboard";
      in
      c.boot.loader.systemd-boot.enable
      && c.fileSystems."/".device == "/dev/disk/by-partlabel/motherboard-root"
      && c.fileSystems."/boot".device == "/dev/disk/by-partlabel/motherboard-esp";
    expected = true;
  };

  "the dev shell points nh at this flake" = {
    expr =
      let
        shell = self.devShells.x86_64-linux.default;
      in
      shell.NH_FLAKE == "." && shell.NH_OS_FLAKE == "." && shell.FLAKE == ".";
    expected = true;
  };
}
