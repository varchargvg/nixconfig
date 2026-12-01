{ ... }:
{
  # AdGuard Home and Unbound removed. Restoring native system DNS.
  services.resolved = {
    enable = true;
    dnssec = "false";
    fallbackDns = [
      "8.8.8.8"
      "1.1.1.1"
    ];
  };
}
