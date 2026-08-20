{ ... }:
{
  systemd.services.minecraft-sftp-force-permissions = {
    description = "Inject SGID permission over nix-minecraft directories";
    wantedBy = [ "multi-user.target" ];

    after = [ "systemd-tmpfiles-setup.service" ];

    script = ''
      DATA_DIR="/srv/minecraft"

      if [ -d "$DATA_DIR" ]; then
        for dir in "$DATA_DIR"/*/; do
          if [ -d "$dir" ]; then
            # Add the setgid bit (g+s) without modifying other permissions
            chmod g+s "$dir"
            # Ensure group has full explicit R/W/X just in case
            chmod g+rwx "$dir"
          fi
        done
      fi
    '';

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };

  services.openssh = {
    extraConfig = ''
      Match Group minecraft
          ForceCommand internal-sftp -u 0002
    '';
  };

}
