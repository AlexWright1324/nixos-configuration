{ pkgs, inputs, ... }:
{
  environment.systemPackages = with pkgs; [
    # CLI
    vim
    htop
    wget
    p7zip
    unrar
    podman-compose
    git-credential-oauth
    fastfetch

    # Android
    android-tools
    scrcpy

    # Gaming
    heroic
    mangohud

    # Desktop
    kdePackages.discover
    kdePackages.krfb

    # Libraries
    qt6.qtimageformats

    # Printing
    orca-slicer

    # Monitorize (testing)
    inputs.monitorize.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  services = {
    udev.extraRules = ''
      # Nearcade — virtual controller udev rules

      # Ensure uinput itself is accessible without root
      KERNEL=="uinput", MODE="0666", GROUP="input", OPTIONS+="static_node=uinput"

      # Xbox 360 Virtual Pad
      SUBSYSTEM=="input", ATTRS{idVendor}=="045e", ATTRS{idProduct}=="028e", TAG+="uaccess"

      # Xbox One Virtual Pad
      SUBSYSTEM=="input", ATTRS{idVendor}=="045e", ATTRS{idProduct}=="02ea", TAG+="uaccess"

      # Xbox Series Virtual Pad
      SUBSYSTEM=="input", ATTRS{idVendor}=="045e", ATTRS{idProduct}=="0b12", TAG+="uaccess"

      # PS4 DualShock 4 Virtual Pad
      SUBSYSTEM=="input", ATTRS{idVendor}=="054c", ATTRS{idProduct}=="09cc", TAG+="uaccess"

      # PS5 DualSense Virtual Pad
      SUBSYSTEM=="input", ATTRS{idVendor}=="054c", ATTRS{idProduct}=="0ce6", TAG+="uaccess"

      # Xbox One Virtual Pad — force joystick identity, suppress mouse/keyboard confusion
      SUBSYSTEM=="input", ATTRS{name}=="Microsoft Xbox*", \
        ENV{ID_INPUT_JOYSTICK}="1", ENV{ID_INPUT_MOUSE}="0", ENV{ID_INPUT_KEY}="0"
    '';
    hardware.openrgb = {
      enable = true;
      package = pkgs.openrgb-with-all-plugins;
      motherboard = "amd";
    };
    openssh.enable = true;
    tailscale.enable = true;
    fwupd.enable = true;
    flatpak.enable = true;
    printing.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
    };
    scx-loader = {
      enable = true;
      schedsPackages = with pkgs; [ scx.full ];
      config = {
        default_sched = "scx_lavd";
        default_mode = "Auto";
      };
    };
    lact.enable = true;
    sunshine = {
      enable = true;
      capSysAdmin = true;
      openFirewall = true;
    };
  };

  programs = {
    # Binaries
    nix-ld.enable = true;
    appimage = {
      enable = true;
      #binfmt = true;
    };

    # Android
    #droidcam.enable = true;

    virt-manager.enable = true;
    partition-manager.enable = true;

    # Desktop
    kde-pim = {
      enable = true;
      kontact = true;
      kmail = true;
    };
    kdeconnect = {
      enable = true;
    };

    # Gaming
    steam = {
      enable = true;
      extest.enable = true;
      extraPackages = with pkgs; [
        nss
        nspr
        SDL2
        libSM
        libICE
        libXt
      ];
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
    gamemode.enable = true;
    gamescope = {
      enable = true;
    };

    git = {
      enable = true;
      config = {
        credential.helper = [
          "cache --timeout 21600"
          "${pkgs.git-credential-oauth}/bin/git-credential-oauth"
        ];
      };
    };
  };

  virtualisation = {
    libvirtd.enable = true;
    containers.enable = true;
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
  };
}
