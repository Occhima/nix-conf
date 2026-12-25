{
  den.aspects.user-root.nixos.users.users.root = {
    hashedPassword = "!";
    openssh.authorizedKeys = {
      keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM/N9m28W8c9Fs9InErjlNRXCwPe1CR9HafzqjTcSis9"
      ];
      keyFiles = [ ../../../nixos/secrets/vault/ssh-occhima.pub ];
    };
  };
}
