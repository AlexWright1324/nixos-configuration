{ ... }:

{
  imports = [
    ./home-assistant.nix
    ./cloudflared.nix
    ./vaultwarden.nix
    ./sunshine.nix
    ./coredns.nix
    ./rtl-sdr.nix
    # ./kanidm.nix pain in the neck ahh
    ./caddy.nix
    ./samba.nix
    ./immich
  ];

  services = {
    openssh.enable = true;
  };
}
