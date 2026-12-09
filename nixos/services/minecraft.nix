{ pkgs, ... }:

{
  services.minecraft-servers = {
    enable = true;
    eula = true;
    openFirewall = true;
    dataDir = "/srv/minecraft";

    servers.homestead = {
      enable = true;
      autoStart = true;
      package = pkgs.fabricServers.fabric-1_20_1;
      jvmOpts = "-Xms4G -Xmx10G";

      serverProperties = {
        server-port = 25565;
        motd = "NixCraft Homestead";
        difficulty = "normal";
        gamemode = "survival";
        max-players = 10;
        view-distance = 12;
        simulation-distance = 10;
        white-list = true;
        enforce-whitelist = true;
      };

      # Player name = UUID (look up at https://mcuuid.net)
      whitelist = {
        NemusGB = "136f9b97-393e-4765-954d-ff963e959295";
        Oink2013 = "c5e36990-3f7b-431b-a89d-17de77a20db4";
        Owlottie = "fe11ba9e-f5e3-4fe8-8c3a-669691c768c0";
      };

      operators = {
        NemusGB = "136f9b97-393e-4765-954d-ff963e959295";
      };

      # The modpack is fetched twice below (once for mods, once for config).
      # Both blocks must be identical; Nix only downloads it once.
      #
      # First build: leave packHash as the AAAA... placeholder. The build will
      # fail and print the real hash ("got: sha256-..."). Paste that into BOTH
      # blocks and rebuild.
      #
      # To update Homestead: change the url in both blocks to the new .mrpack,
      # reset both packHash lines to the placeholder, and repeat.

      # Mods are read-only symlinks into the Nix store
      symlinks = {
        mods = (pkgs.fetchModrinthModpack {
          url = "https://cdn.modrinth.com/data/6HvKwSky/versions/6C8Kc0Ea/Homestead%202.0.2.mrpack";
          packHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          side = "server";
        }) + "/mods";
      };

      # Config is copied in, because some mods need to write to their config files
      files = {
        config = (pkgs.fetchModrinthModpack {
          url = "https://cdn.modrinth.com/data/6HvKwSky/versions/6C8Kc0Ea/Homestead%202.0.2.mrpack";
          packHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          side = "server";
        }) + "/config";
      };
    };
  };
}
