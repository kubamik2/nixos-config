{
  pkgs,
  agenixRegistry,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware.nix
    ../../modules/default.nix
  ];

  modules = {
    core.enable = true;
    programs = {
      nh.enable = true;
      eza.enable = true;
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
          address = "192.168.33.123";
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = {
      address = "192.168.33.1";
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
