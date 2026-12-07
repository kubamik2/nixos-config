{
  vars,
  ...
}:
{
  # Pihole config
  services.pihole-ftl = {
    enable = true;
    openFirewallDNS = true;
    openFirewallWebserver = true;
    queryLogDeleter.enable = true;
    privacyLevel = 3;
    settings = {
      dns = {
        upstreams = [
          "9.9.9.9"
          "1.1.1.1"
        ];
        hosts = [
          "${vars.homelab.ipv4} nextcloud.arpa"
          "${vars.homelab.ipv4} pihole.arpa"
          "${vars.homelab.ipv4} dashboard.arpa"
          "${vars.homelab.ipv4} vaultwarden.arpa"
        ];
      };
      webserver.api = {
        pwhash = vars.homelab.pihole.webserver.pwhash;
        app_pwhash = vars.homelab.pihole.webserver.app_pwhash;
        allow_destructive = false;
      };
      misc.readOnly = true;
    };

    lists = [
      {
        url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
        type = "block";
        enabled = true;
        description = "hagezi blocklist";
      }
    ];
  };

  # Pihole web interface config
  services.pihole-web = {
    enable = true;
    ports = [ "127.0.0.1:8081" ];
  };

  # Nginx reverse proxy
  services.nginx.virtualHosts = {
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
}
