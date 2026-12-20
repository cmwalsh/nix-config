{ ... }:

{
  sops = {
    defaultSopsFile = ../../secrets/shared.yaml;
    useSystemdActivation = true;

    age.generateKey = false;
    age.keyFile = "/var/lib/sops/age/keys.txt";
    age.sshKeyPaths = [];
    gnupg.sshKeyPaths = [];
  };
}
