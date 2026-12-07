{
  pkgs,
  config,
  agenixRegistry,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./wakeupFix.nix
    ./discordFix.nix
    ../../modules/default.nix
  ];

  modules = {
    core.enable = true;
    desktop = {
      plasma.enable = true;
    };
    programs = {
      nh.enable = true;
      piper.enable = true;
      pipewire.enable = true;
      neovim.enable = true;
      eza.enable = true;
    };
    profiles = {
      gaming.enable = true;
      printing = {
        enable = true;
        brother.enable = true;
      };
      servers = {
        homelab.enable = true;
      };
      github.enable = true;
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
    hostName = "nixos-desktop";
    networkmanager.enable = true;
  };

  # Time zone
  time.timeZone = "Europe/Warsaw";

  # Input method
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [
      pkgs.fcitx5-mozc
    ];
  };

  # User
  users.users.kubamik2 = {
    isNormalUser = true;
    description = "Jakub Mikuta";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
    ];
    packages = [ ];
  };

  # Needed for Keychron Launcher
  services.udev.packages = [ pkgs.keychron-udev-rules ];

  # Packages
  environment.systemPackages = with pkgs; [
    # Development
    alacritty
    filezilla
    tmux
    arduino-ide
    intellij-idea
    antigravity-cli
    antigravity-hub

    # Gaming
    prismlauncher
    vintagestory

    # Graphics
    gimp
    freecad
    orca-slicer

    # Multimedia
    easyeffects
    spotify
    vlc

    # Internet
    discord
    firefox
    thunderbird

    # Office
    libreoffice
    obsidian

    # Utilities
    kdePackages.zanshin
    keepassxc
    stow
    steam-run
  ];

  # Programs
  programs = {
    direnv.enable = true;
  };

  # Environment
  environment = {
    sessionVariables = {
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      LIBVA_DRIVER_NAME = "nvidia";
      NIXOS_OZONE_WL = "1";
      HISTCONTROL = "ignoreboth:erasedups";
    };
  };

  # GPU drivers
  services.xserver.videoDrivers = [
    "modesetting"
    "nvidia"
  ];
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    powerManagement.enable = true;
    open = true;
    nvidiaSettings = true;
  };

  # Bluetooth
  hardware.bluetooth.enable = true;

  # OpenSSH
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  virtualisation.docker = {
    enable = false;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  # Do not change
  system.stateVersion = "25.11";
}
