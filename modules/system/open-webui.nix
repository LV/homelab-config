{ lib, ... }:

let
  port = 8080;
  host = "lap-t480-01.gentoo-fahrenheit.ts.net";
  searxPort = 8888;

  # OpenCode Go serves every chat model over the OpenAI Chat Completions API,
  # including models whose native protocol is Responses, Anthropic Messages or
  # Gemini, so one connection covers the whole catalogue.
  goBaseUrl = "https://opencode.ai/inference/go/v1";

  # Models offered in the picker. Empty means everything the gateway
  # advertises (36 models), which is the default: needing to edit this file
  # before trying a new model would be worse than a longer dropdown.
  #
  # This is the only filter Open WebUI has for an OpenAI connection: a
  # non-empty list is an allowlist, and there is no way to exclude individual
  # models. To hide some, list everything to keep, e.g.
  #
  #   chatModels = [ "deepseek-v4.1-flash" "gpt-6-luna" ];
  #
  # Worth excluding: the contributor models (they train on request data), the
  # decision models and the embeddings, none of which hold a chat.
  chatModels = [ ];

  providerConfig = {
    "${goBaseUrl}" = {
      auth_type = "bearer";
      headers = {
        # The gateway answers 400 MissingSessionID without this header, so
        # every chat needs it. {{CHAT_ID}} keeps one session per
        # conversation; the constant prefix keeps the value non-empty for
        # requests with no chat behind them, since empty counts as missing.
        "x-opencode-session" = "openwebui-{{CHAT_ID}}";
        # The gateway asks clients to identify themselves.
        "user-agent" = "openwebui/0.12.2";
      };
    }
    // lib.optionalAttrs (chatModels != [ ]) { model_ids = chatModels; };
  };
in
{
  # open-webui is non-free in nixpkgs (custom license), so it is neither in the
  # binary cache nor allowed by default. Allow this one package only.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "open-webui" ];

  services.open-webui = {
    enable = true;
    host = "127.0.0.1"; # exposed only through tailscale serve
    inherit port;
    openFirewall = false;

    # OPENAI_API_KEYS, WEBUI_SECRET_KEY, WEBUI_ADMIN_PASSWORD
    environmentFile = "/var/lib/secrets/open-webui.env";

    environment = {
      WEBUI_URL = "https://${host}:${toString port}";
      CORS_ALLOW_ORIGIN = "https://${host}:${toString port}";

      # Nix is the source of truth. Settings saved from the admin UI then apply
      # immediately but only until the next restart, instead of silently
      # overriding this file forever.
      ENABLE_PERSISTENT_CONFIG = "False";

      # The admin is created from these on first start and signups are off from
      # the beginning, so there is never a window to register.
      WEBUI_ADMIN_EMAIL = "v@homelab.local";
      WEBUI_ADMIN_NAME = "v";
      ENABLE_SIGNUP = "False";

      # OpenCode Go only; there is no Ollama on this host.
      ENABLE_OLLAMA_API = "False";
      ENABLE_OPENAI_API = "True";
      OPENAI_API_BASE_URLS = goBaseUrl;
      OPENAI_API_CONFIGS = builtins.toJSON providerConfig;
      DEFAULT_MODELS = "deepseek-v4.1-flash";

      # Web search through the local SearXNG
      ENABLE_WEB_SEARCH = "True";
      WEB_SEARCH_ENGINE = "searxng";
      SEARXNG_QUERY_URL = "http://127.0.0.1:${toString searxPort}/search";
      WEB_SEARCH_RESULT_COUNT = "5";

      # pypdf text plus local OCR (RapidOCR) of images embedded in PDFs, so
      # figure labels, axis text and tables reach the model
      PDF_EXTRACT_IMAGES = "True";

      ENABLE_VERSION_UPDATE_CHECK = "False";
      ENABLE_COMMUNITY_SHARING = "False";
      ENABLE_MESSAGE_RATING = "False";
    };
  };

  homelab.tailscaleServe.openWebui = port;
}
