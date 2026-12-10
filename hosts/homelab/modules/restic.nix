{
  pkgs,
  config,
  lib,
  ...
}:
{
  # Fuse config for restic mount
  environment.systemPackages = [ pkgs.fuse ];

  # Restic uses fusermount bin while pkgs.fuse provides fusermount3, so this alias is needed
  security.wrappers.fusermount = {
    owner = "root";
    group = "root";
    source = "${pkgs.fuse}/bin/fusermount3";
    setuid = true;
  };

  # Nextcloud backups
  services.restic.backups."nextcloud" = {
    user = "nextcloud";
    passwordFile = config.age.secrets.homelabNextcloudResticPassword.path;
    repository = "/mnt/hdd/nextcloud-backup";
    paths = [ config.services.nextcloud.home ];
    initialize = true;
    createWrapper = true;
    timerConfig = {
      OnCalendar = "03:00";
      Persistent = true;
    };
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 6"
    ];
    backupPrepareCommand = ''
      ${lib.getExe config.services.nextcloud.occ} maintenance:mode --on
    '';
    backupCleanupCommand = ''
      ${lib.getExe config.services.nextcloud.occ} maintenance:mode --off
    '';
  };

  # Create directories for backups
  systemd.tmpfiles.rules = [
    "d ${config.services.restic.backups."nextcloud".repository} 0700 nextcloud nextcloud -"
  ];
}
