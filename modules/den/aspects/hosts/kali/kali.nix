{ den, nixos, ... }:
{
  den.aspects.kali = {
    includes = [
      den.batteries.hostname
      (nixos "kali-vm")
    ];
  };
}
