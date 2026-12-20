{ ... }:

{
  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "serenity";
        "server role" = "standalone server";
        "security" = "user";
        "map to guest" = "never";
        "server min protocol" = "SMB3";
        "hosts allow" = "192.168.3.0/24 110.110.0.0/10 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
      };

      craig = {
        "path" = "/ironwolf/documents/craig";
        "valid users" = "craig";
        "read only" = "no";
        "browseable" = "yes";
        "create mask" = "0600";
        "directory mask" = "0700";
      };

      mary = {
        "path" = "/ironwolf/documents/mary";
        "valid users" = "mary";
        "read only" = "no";
        "browseable" = "yes";
        "create mask" = "0600";
        "directory mask" = "0700";
      };

      shared = {
        "path" = "/ironwolf/documents/shared";
        "valid users" = "@subspace";
        "force group" = "subspace";
        "read only" = "no";
        "browseable" = "yes";
        "create mask" = "0660";
        "directory mask" = "2770";
      };

      media = {
        "path" = "/ironwolf/media";
        "valid users" = "@subspace";
        "force group" = "subspace";
        "read only" = "no";
        "browseable" = "yes";
        "create mask" = "0664";
        "directory mask" = "2775";
      };
    };
  };

  # Lets Windows machines find the server under Network
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };
}
