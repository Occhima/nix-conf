{ inputs, ... }:
let
  secretsDir = ./vault;
  generatedSecretsDir = ./generated;
  identityDir = ./identity;
  rekeyedDir = ./rekeyed;
in
{
  flake-file.inputs = {
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [ inputs.agenix-rekey.flakeModule ];

  perSystem = {
    agenix-rekey = {
      collectHomeManagerConfigurations = false;
    };
  };

  flake.modules.nixos.agenix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib)
        mkOption
        mkMerge
        mkDefault
        ;
      inherit (lib.strings) optionalString;

      cfg = config.modules.secrets.agenix;
      persist = config.environment.persistence ? "/persist";
    in
    {
      imports = [
        inputs.agenix-rekey.nixosModules.default
        inputs.agenix.nixosModules.default
      ];

      options.modules.secrets.agenix = {
        masterKeys = mkOption {
          description = "Paths to master SSH public keys (e.g., YubiKey identities)";
          example = [ "./identity/yubi-identity.pub" ];
          default = [
            {
              identity = identityDir + "/yubi-id.pub";
              pubkey = lib.fileContents (identityDir + "/yubi-id.recipient");
            }
          ];
        };
        extraPub = mkOption {
          default = [ (identityDir + "/backup.pub") ];
          description = "Additional public keys to use for encryption, mostly backup keys";
        };
      };
      config = mkMerge [
        {
          age.rekey.masterIdentities = cfg.masterKeys;
        }
        {
          age = {
            rekey = {
              # Keep these apart: `agenix generate` deletes every .age file in
              # generatedSecretsDir that has no generator.
              inherit secretsDir generatedSecretsDir;
              agePlugins = with pkgs; [
                age-plugin-fido2-hmac
                age-plugin-yubikey
              ];
              storageMode = mkDefault "local";
              localStorageDir = rekeyedDir + "/${config.networking.hostName}";
              extraEncryptionPubkeys = cfg.extraPub;
            };

            identityPaths = [
              "${optionalString persist "/persist"}/var/lib/agenix/host.key"
            ];
          };
        }
      ];
    };
}
