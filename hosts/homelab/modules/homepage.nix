{
  vars,
  config,
  ...
}:
{
  # Homepage config
  services.homepage-dashboard = {
    enable = true;
    environmentFiles = [ config.age.secrets.homepageVarPiholeAppPassword.path ];
    widgets = [
      {
        resources = {
          cpu = true;
          cputemp = true;
          memory = true;
          units = "metric";
          network = true;
          uptime = true;
        };
      }
      {
        resources = {
          label = "NVMe";
          disk = "/";
        };
      }
      {
        resources = {
          label = "SSD";
          disk = "/mnt/ssd";
        };
      }
      {
        resources = {
          label = "HDD";
          disk = "/mnt/hdd";
        };
      }
    ];
    services = [
      {
        "Group" = [
          {
            Nextcloud = {
              icon = "nextcloud-white.svg";
              href = "http://nextcloud.${vars.homelab.domain}";
            };
          }
          {
            Pihole = {
              icon = "pi-hole.svg";
              href = "http://pihole.${vars.homelab.domain}";
              widgets = [
                {
                  type = "pihole";
                  url = "https://pihole.${vars.homelab.domain}";
                  version = 6;
                  key = "{{HOMEPAGE_VAR_PIHOLE_APP_PASSWORD}}";
                }
              ];
            };
          }
          {
            Vaultwarden = {
              icon = "vaultwarden-light.svg";
              href = "http://vaultwarden.${vars.homelab.domain}";
            };
          }
        ];
      }
    ];
  };

  # Nginx reverse proxy
  services.nginx.virtualHosts = {
    "dashboard.${vars.homelab.domain}" = {
      forceSSL = true;
      useACMEHost = "${vars.homelab.domain}";
      locations."/" = {
        proxyPass = "http://127.0.0.1:8082";
      };
    };

    "dashboard.arpa" = {
      locations."/" = {
        return = "301 https://dashboard.${vars.homelab.domain}$request_uri";
      };
    };
  };
}
