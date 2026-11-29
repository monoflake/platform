{
  description = "NixOS configuration for a Linux container host";

  inputs = {
    machine.url = "github:monoflake/platform?dir=machine";
    nixpkgs.follows = "machine/nixpkgs";
  };

  outputs =
    { machine, nixpkgs, ... }:
    {
      # The system is the hardware configuration's, `nixpkgs.hostPlatform`.
      nixosConfigurations.alder = nixpkgs.lib.nixosSystem {
        modules = [
          machine.nixosModules.machine
          ./configuration.nix
        ];
      };
    };
}
