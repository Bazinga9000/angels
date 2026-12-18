{
  flake.aspects.ssh = {
    description = ''
      Configures SSH and adds authorized keys from ./keys.nix
    '';

    nixos = {
      services.openssh = {
        enable = true;
        hostKeys = [
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
          }
          {
            type = "mldsa44-ed25519";
            path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
          }
        ];
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };
    };
  };
}
