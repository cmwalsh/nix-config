{ config, ... }:

{
  security.acme = {
    acceptTerms = true;
    defaults.email = "admin@sbsp.uk";

    certs."sbsp.uk" = {
      domain = "*.sbsp.uk";
      dnsProvider = "cloudflare";
      dnsResolver = "1.1.1.1:53";
      group = "nginx";

      credentialFiles = {
        "CF_DNS_API_TOKEN_FILE" = config.sops.secrets."cloudflare/api_token".path;
      };
    };
  };
}
