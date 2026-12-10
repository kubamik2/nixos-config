{
  vars,
  config,
  ...
}:
{
  # Open up ports needed for Nginx
  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  # ACME config needed for SSL
  security.acme = {
    acceptTerms = true;
    certs."${vars.homelab.domain}" = {
      dnsProvider = "duckdns";
      extraDomainNames = [ "*.${vars.homelab.domain}" ];
      environmentFile = config.age.secrets.acmeDuckdnsToken.path;
      group = "nginx";
    };
  };

  services.nginx = {
    enable = true;

    # Reverse proxies
    virtualHosts = {
      # Nextcloud
      "nextcloud.${vars.homelab.domain}" = {
        forceSSL = true;
        useACMEHost = "${vars.homelab.domain}";
      };

      "nextcloud.arpa" = {
        locations."/" = {
          return = "301 https://nextcloud.${vars.homelab.domain}$request_uri";
        };
      };

      # Vaultwarden
      "vaultwarden.${vars.homelab.domain}" = {
        forceSSL = true;
        useACMEHost = "${vars.homelab.domain}";
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.vaultwarden.config.ROCKET_PORT}";
        };
      };

      "vaultwarden.arpa" = {
        locations."/".return = "301 https://vaultwarden.${vars.homelab.domain}$request_uri";
      };

      # Homepage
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

      # Pihole
      "pihole.${vars.homelab.domain}" = {
        forceSSL = true;
        useACMEHost = "${vars.homelab.domain}";
        locations."/" = {
          proxyPass = "http://127.0.0.1:8081";
        };
      };

      "pihole.arpa" = {
        locations."/" = {
          return = "301 https://pihole.${vars.homelab.domain}$request_uri";
        };
      };
    };
  };
}
