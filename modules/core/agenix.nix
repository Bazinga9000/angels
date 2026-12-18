{ inputs, ... }:
{
  flake-file.inputs.agenix = {
    url = "github:ryantm/agenix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects.agenix = {
    description = ''
      Enables agenix for provisioning of secrets.
    '';

    nixos =
      { pkgs, ... }:
      {
        imports = [
          inputs.agenix.nixosModules.default
        ];

        age.identityPaths = [
          "/var/lib/agenix/age.key"
          "/etc/ssh/ssh_host_ed25519_key"
        ];

        environment.systemPackages = [
          pkgs.age
          inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };
  };
}
