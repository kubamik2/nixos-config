{
  pkgs,
  agenixRegistry,
  vars,
  config,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware.nix
    ../../modules/default.nix
    ./modules
  ];

  modules = {
    core.enable = true;
    programs = {
      nh.enable = true;
      eza.enable = true;
      agenix = {
        enable = true;
        enabledSecrets = [
          "homepageVarPiholeAppPassword"
          "acmeDuckdnsToken"
          "vaultwardenAdminToken"
          "homelabNextcloudResticPassword"
        ];
      };
    };
  };

  # Boot
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  # Networking
  networking = {
    hostName = "homelab";
    networkmanager.enable = true;
    interfaces.enp0s31f6 = {
      ipv4.addresses = [
        {
          address = vars.homelab.ipv4;
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = {
      address = vars.homelab.gateway;
      interface = "enp0s31f6";
    };
    nameservers = [ "8.8.8.8" ];
  };

  # Time zone
  time.timeZone = "Europe/Warsaw";

  # User
  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    packages = with pkgs; [ ];
    openssh.authorizedKeys.keys = [ agenixRegistry.keys.homelabSSH.public ];
  };
  nix.settings.trusted-public-keys = [ agenixRegistry.keys.homelabNixSigningKey.public ];

  environment.systemPackages = with pkgs; [
    neovim
  ];

  services.nginx.enable = true;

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

  # OpenSSH
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Do not change
  system.stateVersion = "26.05";
}
