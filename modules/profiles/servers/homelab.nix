{
  config,
  helpers,
  agenixRegistry,
  ...
}:
helpers.mkOptionalModule config {
  path = "profiles.servers.homelab";
  description = "Homelab server profile";
  moduleConfig = {
    # Agenix config
    modules.programs.agenix = {
      enable = true;
      enabledKeys = [
        "homelabSSH"
        "homelabNixSigningKey"
      ];
    };

    # Nix signing keys
    nix.settings.secret-key-files = [ config.age.secrets.homelabNixSigningKey.path ];

    # SSH config
    programs.ssh = {
      hosts = {
        homelab = {
          order = 12;
          HostName = "192.168.33.123";
          User = "admin";
          IdentityFile = config.age.secrets.homelabSSH.path;
          IdentitiesOnly = true;
          AddKeysToAgent = "60m";
        };
      };
      knownHosts = {
        homelab = {
          publicKey = agenixRegistry.machines.homelab;
          hostNames = [ "192.168.33.123" ];
        };
      };
    };
  };
}
