{ ... }:
{
  networking.wg-quick.interfaces = {
    wg0 = {
      address = [ "192.168.5.4/32" ];
      dns = [ "192.168.5.1" ];
      privateKeyFile = "/etc/wireguard/wg0.key";
      peers = [
        {
          publicKey = "i8XYKauAfCAQIAzuZthTlPeweH3LDZgpwiC6lloclxM=";
          allowedIPs = [ "0.0.0.0/0" ];
          endpoint = "open.altameemi.com:51821";
        }
      ];
    };
  };
}
