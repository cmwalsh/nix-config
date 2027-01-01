{ pkgs, ... }:

{
  sops.secrets."borg-passphrase" = {
    sopsFile = ../../secrets/serenity.yaml;
  };

  # USB drive: mounts when needed, unmounts after 10 idle minutes
  fileSystems."/mnt/backup" = {
    device = "/dev/disk/by-label/backup";
    fsType = "ext4";

    options = [
      "noauto"
      "nofail"
      "noatime"
      "x-systemd.automount"
      "x-systemd.idle-timeout=10min"
      "x-systemd.device-timeout=30s"
    ];
  };

  services.borgmatic = {
    enable = true;

    settings = {
      source_directories = [
        "/ironwolf/documents"
        "/ironwolf/media/music"
        "/ironwolf/media/photos"
        "/var/lib"
      ];

      source_directories_must_exist = true;

      exclude_patterns = [
        "/ironwolf/media/photos/immich/thumbs"
        "/ironwolf/media/photos/immich/encoded-video"
        "/var/lib/postgresql"
        "/var/lib/redis-immich"
      ];

      # Immich isn't listed because it makes its own dumps
      postgresql_databases = [
        {
          name = "mealie";
          username = "postgres";
        }
      ];

      sqlite_databases = [
        {
          name = "jellyfin";
          path = "/var/lib/jellyfin/data/jellyfin.db";
          sqlite_command = "/run/wrappers/bin/sudo -u jellyfin /run/current-system/sw/bin/sqlite3";
        }
        {
          name = "navidrome";
          path = "/var/lib/navidrome/navidrome.db";
          sqlite_command = "/run/wrappers/bin/sudo -u navidrome /run/current-system/sw/bin/sqlite3";
        }
        {
          name = "audiobookshelf";
          path = "/var/lib/audiobookshelf/config/absdatabase.sqlite";
          sqlite_command = "/run/wrappers/bin/sudo -u audiobookshelf /run/current-system/sw/bin/sqlite3";
        }
      ];

      repositories = [
        {
          path = "/mnt/backup/serenity.borg";
          label = "usb";
        }
      ];

      encryption_passcommand = "cat /run/secrets/borg-passphrase";
      compression = "auto,zstd";

      keep_daily = 7;
      keep_weekly = 4;
      keep_monthly = 12;

      checks = [
        {
          name = "repository";
          frequency = "1 month";
        }
        {
          name = "data";
          frequency = "3 months";
        }
      ];
    };
  };

  # Fail if the drive is missing
  systemd.services.borgmatic = {
    requires = [ "mnt-backup.mount" ];
    after = [ "mnt-backup.mount" ];
  };

  # The empty string clears the packaged schedule
  systemd.timers.borgmatic.timerConfig = {
    OnCalendar = [ "" "*-*-* 03:00:00" ];
    RandomizedDelaySec = "0";
  };

  environment.systemPackages = [ pkgs.sqlite ];
}
