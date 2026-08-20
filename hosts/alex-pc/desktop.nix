{ pkgs, ... }:

{
  # Graphics
  services = {
    displayManager = {
      plasma-login-manager = {
        enable = true;
      };
      autoLogin.enable = true;
      autoLogin.user = "alexw";
    };
    desktopManager = {
      plasma6.enable = true;
    };
    xserver = {
      enable = true;
      #autorun = false;
      exportConfiguration = true;
      excludePackages = with pkgs; [
        xterm
      ];
    };
    libinput = {
      enable = true;
      mouse = {
        accelProfile = "flat";
      };
      touchpad = {
        accelProfile = "flat";
      };
    };
    dbus.implementation = "broker";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  fonts = {
    fontDir.enable = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
    ];
  };

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    extraConfig.pipewire = {
      "92-latency" = {
        "context.properties" = {
          "link.max-buffers" = 128;
          "default.clock.rate" = 48000;
          "default.clock.quantum" = 2048;
          "default.clock.min-quantum" = 1024;
          "default.clock.max-quantum" = 4096;
        };
      };
      "10-airplay" = {
        "context.modules" = [
          {
            name = "libpipewire-module-raop-discover";
            # increase the buffer size if you get dropouts/glitches
            # args = {
            #   "raop.latency.ms" = 500;
            # };
          }
        ];
      };
    };
  };
}
