{ lib, ... }:
{
  boot = {
    plymouth = {
      enable = true;
      theme = "breeze";
    };

    consoleLogLevel = 3;

    loader = {
      timeout = 3;
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        edk2-uefi-shell.enable = true;
        windows."11" = {
          efiDeviceHandle = "HD2b";
        };
        consoleMode = "max";
      };
    };

    kernelModules = [ "kvm-amd" ];
    kernelParams = [
      "quiet"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"

      # KVM-AMD
      "amd_iommu=on"
      "iommu=pt"
    ];

    # RTL8821AE WiFi Driver options
    extraModprobeConfig = ''
      options rtl8821ae ips=0 msi=0 aspm=0
    '';

    initrd = {
      verbose = false;
      systemd.enable = true;

      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "usbhid"
      ];
    };

    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  hardware = {
    enableAllFirmware = true;
    amdgpu = {
      overdrive = {
        enable = true;
        ppfeaturemask = "0xffffffff";
      };
      opencl.enable = true;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    bluetooth.enable = true;
    steam-hardware.enable = true;
    rtl-sdr.enable = true;
    cpu.amd.updateMicrocode = true;
  };

  # HIP Libraries
  /*
    systemd.tmpfiles.rules =
      let
        rocmEnv = pkgs.symlinkJoin {
          name = "rocm-combined";
          paths = with pkgs.rocmPackages; [
            rocblas
            hipblas
            clr
          ];
        };
      in
      [
        "L+    /opt/rocm   -    -    -     -    ${rocmEnv}"
      ];
  */
  networking = {
    hostName = "Alex-PC-NixOS";
    networkmanager.enable = true;
    useDHCP = lib.mkDefault true;
    firewall.enable = false;
  };
}
