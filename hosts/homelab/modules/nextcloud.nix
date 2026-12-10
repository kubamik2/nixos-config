{
  pkgs,
  vars,
  ...
}:
{
  # Nextcloud config
  services.nextcloud = {
    enable = true;
    package = pkgs.nextcloud35;
    hostName = "nextcloud.${vars.homelab.domain}";
    https = true;
    config = {
      dbtype = "pgsql";
    };
    database.createLocally = true;
    home = "/mnt/ssd/nextcloud";
    settings = {
      maintenance_window_start = 4;
      default_phone_region = "PL";
      trusted_domains = [
        "nextcloud.${vars.homelab.domain}"
      ];
    };
  };

  # Nginx reverse proxy
  services.nginx.virtualHosts = {
    "nextcloud.${vars.homelab.domain}" = {
      forceSSL = true;
      useACMEHost = "${vars.homelab.domain}";
    };
    "nextcloud.arpa" = {
      locations."/" = {
        return = "301 https://nextcloud.${vars.homelab.domain}$request_uri";
      };
    };
  };
}
