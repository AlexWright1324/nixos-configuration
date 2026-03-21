{ config, ... }:
{
  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;

    networks = {
      "10-ethernet" = {
        matchConfig.Name = "en*";
        /*
          networkConfig = {
            DHCP = "ipv4";
          };
          dhcpV4Config = {
            RouteMetric = 100;
          };
        */
        address = [
          "192.168.1.2/24"
        ];
        routes = [
          {
            Gateway = "192.168.1.1";
          }
        ];
        networkConfig = {
          DNS = "127.0.0.1";
          IPv6AcceptRA = true;
        };
        linkConfig.RequiredForOnline = "routable";
      };

      "20-wireless" = {
        matchConfig.Name = "wl*";
        networkConfig = {
          DHCP = "ipv4";
          IgnoreCarrierLoss = "3s";
        };
        dhcpV4Config = {
          RouteMetric = 600;
        };
        linkConfig.RequiredForOnline = "routable";
      };
    };
  };

  networking = {
    hostName = "xyber";
    wireless = {
      enable = true;
      secretsFile = config.age.secrets.tshotc.path;
      networks = {
        "The Scruffy House on the Corner" = {
          pskRaw = "ext:tshotc";
        };
      };
    };

    useDHCP = false;
  };
}
