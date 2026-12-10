{
  vars,
  config,
  ...
}:
{
  # Vaultwarden config
  services.vaultwarden = {
    enable = true;
    domain = "vaultwarden.${vars.homelab.domain}";
    environmentFile = config.age.secrets.vaultwardenAdminToken.path;
    backupDir = "/mnt/ssd/vaultwarden-backups";
    config = {
      SIGNUPS_ALLOWED = false;
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      ROCKET_LOG = "critical";
      DATA_FOLDER = "/var/lib/vaultwarden";
    };
  };

  # Create directory for backups
  systemd.tmpfiles.rules = [
    "d ${config.services.vaultwarden.backupDir} 0700 vaultwarden vaultwarden -"
  ];
}
