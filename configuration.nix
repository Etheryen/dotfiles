# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  ...
}: let
  unstable = import <nixos-unstable> {
    config = config.nixpkgs.config;
  };
in {
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = unstable.linuxPackages_latest;
  };

  networking = {
    hostName = "nixos";
    networkmanager.enable = true; # nmcli or nmtui.
  };

  time.timeZone = "Europe/Warsaw";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR

  services = {
    pipewire = {
      enable = true;
      # pulse.enable = true;
    };
    xserver = {
      enable = true;
      autoRepeatDelay = 200;
      autoRepeatInterval = 1000 / 35; # Interval to repeat rate
      windowManager.i3.enable = true;
      xkb.layout = "pl";
      displayManager.sessionCommands = ''
        ${pkgs.xhost}/bin/xhost +SI:localuser:etheryen
        ${pkgs.xset}/bin/xset b off
        ${pkgs.redshift}/bin/redshift -O 3500
      '';
    };
    displayManager.ly.enable = true;

    picom.enable = true;

    libinput.touchpad = {
      naturalScrolling = true;
      tapping = false;
    };

    chrony.enable = true;
    fwupd.enable = true;

    udev.extraRules = ''
      SUBSYSTEM=="power_supply", ATTR{online}=="0", RUN+="${pkgs.writeShellScript "on-battery" ''
        export DISPLAY=:0
        /run/wrappers/bin/su etheryen -c "${pkgs.xset}/bin/xset dpms 600 600 600"
        /run/wrappers/bin/su etheryen -c "${pkgs.xset}/bin/xset s 600 600"
      ''}"
      SUBSYSTEM=="power_supply", ATTR{online}=="1", RUN+="${pkgs.writeShellScript "on-ac" ''
        export DISPLAY=:0
        /run/wrappers/bin/su etheryen -c "${pkgs.xset}/bin/xset -dpms"
        /run/wrappers/bin/su etheryen -c "${pkgs.xset}/bin/xset s off"
      ''}"
    '';
  };

  users.users.etheryen = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    packages = with unstable; [
      tree
    ];
  };

  programs = {
    firefox.enable = true;
    # Dynamic libraries fix
    nix-ld = {
      enable = true;
      libraries = with unstable; [
        # Add any missing dynamic libraries for unpackaged programs
        # here, NOT in environment.systemPackages
        stdenv.cc.cc.lib
        zlib
      ];
    };
  };

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "obsidian"
    ];

  environment.pathsToLink = ["/include"];

  environment.systemPackages = with unstable; [
    # Basics
    git
    vim
    wget
    file
    zip
    unzip
    jq

    # Workflow
    neovim
    nodejs
    cargo
    tree-sitter
    fd
    fzf
    ripgrep
    alacritty
    lazygit
    delta
    bat

    helix
    vis

    # Misc
    brightnessctl
    feh
    flameshot
    htop
    btop
    picom
    redshift
    stow
    xclip
    xhost
    xss-lock
    parallel

    # C
    gcc
    clang
    binutils
    gnumake
    clang-tools
    gdb
    cpplint

    # C libs
    raylib

    # Go
    go

    # Python
    (python3.withPackages (
      ps:
        with ps; [
          matplotlib
          numpy
          scipy
          pandas
          scikit-learn
          seaborn
          raylib
        ]
    ))
    uv
    # basedpyright
    ty
    ruff

    # Nix
    nil
    statix
    alejandra

    # Pdf
    zathura

    # Typst
    typst
    tinymist

    # Haskell
    ghc

    # Lua
    stylua

    # Notes
    obsidian

    # Larp
    fastfetch
    polybar

    # AI
    opencode
    pi-coding-agent

    # Passwords
    # bitwarden-desktop

    # Emulation
    qemu
  ];

  fonts = {
    fontconfig.allowBitmaps = true;
    packages = with unstable; [
      iosevka
      cozette
      monocraft
      miracode
      departure-mono
      terminus_font
      ultimate-oldschool-pc-font-pack
      aporetic
      ioskeley-mono.standard
      scientifica
      fixedsys-excelsior
    ];
  };

  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "etheryen";
    dataDir = "/home/etheryen";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  # networking.nat.enable = true;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
}
