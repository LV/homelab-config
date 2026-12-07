_:

let
  port = 8888;
in
{
  # Search backend for Open WebUI. Bound to localhost and never exposed: it is
  # only reachable by the Open WebUI service on this host.
  services.searx = {
    enable = true;
    openFirewall = false;

    # SEARXNG_SECRET_KEY, substituted into settings.yml by searx-init
    environmentFile = "/var/lib/secrets/searxng.env";

    settings = {
      general.instance_name = "homelab search";

      server = {
        bind_address = "127.0.0.1";
        inherit port;
        secret_key = "$SEARXNG_SECRET_KEY";
        limiter = false; # single local client; the limiter would need valkey
        public_instance = false;
        image_proxy = true;
      };

      search = {
        safe_search = 0;
        formats = [
          "html"
          "json" # required by Open WebUI
        ];
      };

      # Of the engines SearXNG enables by default, none answered from this
      # host's address: google returned nothing, duckduckgo, startpage and
      # brave answered with CAPTCHA or 429, and wikidata failed to start.
      # bing web is disabled upstream, so it has to be enabled here.
      engines = [
        {
          name = "bing";
          disabled = false;
        }
        {
          name = "google";
          disabled = true;
        }
        {
          name = "duckduckgo";
          disabled = true;
        }
        {
          name = "startpage";
          disabled = true;
        }
        {
          name = "brave";
          disabled = true;
        }
      ];
    };
  };
}
