{ ... }:

{
  services.mealie = {
    enable = true;
    listenAddress = "0.0.0.0";
    port = 9000;
    openFirewall = true;

    # Postgres instead of SQLite, set up automatically.
    database.createLocally = true;

    settings = {
      BASE_URL = "https://mealie.sbsp.uk";
      TZ = "Europe/London";
      ALLOW_SIGNUP = "false";
    };
  };
}
