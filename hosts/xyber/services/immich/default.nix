{ config, pkgs, ... }:
{
  services = {
    immich = {
      enable = true;
      port = 2283;
      host = "0.0.0.0";
      openFirewall = true;
      mediaLocation = "/storage/immich";
      accelerationDevices = [ "/dev/dri/renderD128" ];
    };

    caddy.virtualHosts."immich.alexjameswright.net".extraConfig = ''
      reverse_proxy localhost:2283
    '';

    udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="block", ENV{ID_FS_TYPE}=="vfat|exfat", ENV{ID_BUS}=="usb", RUN+="${pkgs.systemd}/bin/systemctl start --no-block immich-upload@%k.service"
    '';

    home-assistant.config.mqtt.sensor = [
      {
        name = "Immich Upload Status";
        state_topic = "immich-upload/status";
        icon = "mdi:sd";
      }
    ];
  };

  systemd.services."immich-upload@" = {
    description = "Upload %i to Immich";
    after = [ "immich.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = false;
      ExecStart =
        let
          immich-upload = pkgs.callPackage ./package.nix { };
        in
        "${immich-upload}/bin/immich-upload %i";

      # Let udev settle
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 2";
    };
    environment = {
      CONFIG_FILE = config.age.secrets.immich-upload.path;
    };
  };

  users.users.immich.extraGroups = [
    "video"
    "render"
  ];

  environment.systemPackages = with pkgs; [
    immich-cli
  ];
}
