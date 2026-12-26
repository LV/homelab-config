# Open WebUI

A chat UI for LLMs at `https://lap-t480-01.gentoo-fahrenheit.ts.net:8080`,
reachable only over the tailnet. `modules/system/open-webui.nix` holds the
configuration; `modules/system/searx.nix` provides its web search.

The service listens on `127.0.0.1:8080` and is published by
`tailscale-serve-openWebui`, so it gets HTTPS from the node certificate like
every other application here. Nothing is exposed to the LAN or the internet.

HTTPS is not cosmetic: pasting an image from the clipboard and the async
clipboard API both require a secure context, so use the tailnet URL rather than
`http://127.0.0.1:8080` when you want to paste screenshots.

## Signing in

The account is `v@homelab.local`, created from `WEBUI_ADMIN_EMAIL` on the first
start. Its password is `WEBUI_ADMIN_PASSWORD` in
`/var/lib/secrets/open-webui.env`; that value is applied **once**, so changing
the file later does nothing — change the password in Settings → Account.

Signups are closed from the first start (`ENABLE_SIGNUP=False`), so there is no
window to create another account. `POST /api/v1/auths/signup` answers 403.

## State

Everything durable lives in `/var/lib/open-webui` (a symlink to
`/var/lib/private/open-webui`, because the unit runs as a dynamic user): the
SQLite database with chats, prompts and uploaded files, plus the model caches.
It is in the backup list. Replacing it loses chat history; the Nix modules only
recreate the configuration, not the data.

## Models

The OpenAI-compatible connection points at OpenCode Go
(`https://opencode.ai/inference/go/v1`), which serves every chat model over the
Chat Completions API regardless of the model's native protocol.

The picker offers everything the gateway advertises: 36 entries, with the
gateway's own names and descriptions. That is `chatModels = [ ]` in the module.
It is the default because the alternative — editing Nix before trying a model —
costs more than a longer dropdown.

Three kinds of entry in that list do not belong in a chat:

| entries | why |
|---|---|
| `muse-spark-1.2-contributor`, `muse-spark-1.3-contributor`, `iceman-contributor-free`, `beam-contributor` | flagged as training on request data |
| `jev-1.14`, `gemini-decision-1`, `gpt-6-luna-decision` | decision models; not a chat interface |
| `text-embedding-3-small`, `qwen3-embedding-8b`, `gemini-embedding-2` | embeddings |

**To exclude models, you have to allowlist the rest.** Open WebUI's only filter
on an OpenAI connection is `model_ids`, and it is an allowlist: a non-empty
list shows exactly that list, and there is no denylist or per-model hide. So
write every model you want to keep into `chatModels`, for example:

```nix
chatModels = [
  "deepseek-v4.1-flash"
  "gpt-6-luna"
  "claude-haiku-5-5"
];
```

and `make switch`. Model ids are exactly the ones `GET
https://opencode.ai/inference/go/v1/models` returns.

To try a narrower set without rebuilding: **Admin → Settings → Connections →
the OpenCode Go row → cog**, add ids to *Model IDs* and save. It applies
immediately and lasts until the next restart, when Nix takes over again
(`ENABLE_PERSISTENT_CONFIG=False`). Clearing all chips returns to the full list.

Each connection's config is keyed by its base URL in `OPENAI_API_CONFIGS`. It
carries two required headers: the gateway rejects chat calls without
`x-opencode-session` (HTTP 400 `MissingSessionID`), and it asks clients to
identify themselves in `user-agent`. The session value is
`openwebui-{{CHAT_ID}}`, which keeps one session per conversation.

A second provider is another entry in `OPENAI_API_BASE_URLS` (`;`-separated),
one more key in `OPENAI_API_KEYS`, and one more entry in `OPENAI_API_CONFIGS`
keyed by that provider's URL.

Title, tag and search-query generation reuse the selected model unless
`TASK_MODEL` points somewhere else. They are cheap but they do cost.

## Web search

SearXNG runs on `127.0.0.1:8888`, is not served on the tailnet, and exists only
for Open WebUI. Its `engines` list is deliberate: of the engines SearXNG enables
by default, none answered from this host's address — google returned nothing,
and duckduckgo, startpage and brave answered with a CAPTCHA or 429 — while bing
web is disabled upstream. The module enables bing and disables the four
blocked ones. Expect this list to need revisiting if an engine starts blocking
this address; `docs/` has no engine status page, so check by hand:

```bash
curl -s 'http://127.0.0.1:8888/search?q=nixos&format=json' \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print(len(d["results"]), d["unresponsive_engines"])'
```

To use a hosted engine instead, change three lines in the Open WebUI module:

```nix
ENABLE_WEB_SEARCH = "True";
WEB_SEARCH_ENGINE = "kagi";      # or brave, google_pse, tavily, ...
WEB_SEARCH_RESULT_COUNT = "5";
```

and add that engine's key to `/var/lib/secrets/open-webui.env` (for Kagi:
`KAGI_SEARCH_API_KEY`). Keep in mind that Open WebUI asks the task model for
one to three search queries per search-enabled turn, so a metered engine is
billed per query, not per turn.

## Prompts and skills

Both hold reusable instruction text, both live in Open WebUI's database rather
than in this repository, and both survive rebuilds. They differ in where the
text ends up:

| | Prompt | Skill |
|---|---|---|
| created in | **Workspace → Prompts** | **Workspace → Skills** |
| invoked with | `/command` | `$name` |
| text becomes | the user message, visible in the transcript | a **system** message, `append`ed |
| re-applied after the first turn | yes, it is message text in the history | yes, the `$name` mention stays in the stored message and is resolved again on every turn |
| size limit | none | 20 000 characters of injected content; a mention bypasses the 5 000-character preview cap |
| files | text only | a folder with `SKILL.md` plus supporting files, importable as-is |

For instruction-only text that is already a `SKILL.md` in the dotfiles under
`config/agents/skills/` — the tree `modules/home/agents.nix` installs — import
the folder as a Skill rather than pasting a copy into a Prompt: one artifact,
system-level authority, and the transcript stays readable. Use a Prompt when the
`/` trigger matters or the text is a snippet to edit before sending.

Skills that are not mentioned contribute only a name and description line to
the system prompt, so keeping several around costs almost nothing.

## Code interpreter

Running a code block from the chat executes it **in your browser**, not on this
host: `CODE_INTERPRETER_ENGINE` defaults to `pyodide`, and the frontend ships
the whole runtime (509 MB, 304 wheels including `numpy`, `pandas`,
`matplotlib`, `scipy`, `sympy`, `micropip`). Nothing server-side is configured
and nothing here needs to be.

So the host takes no CPU, the sandbox has no filesystem or network path to this
machine, and failures show up in the browser console rather than
`journalctl -u open-webui`.

There is nothing to switch on: `code_execution.enable` defaults to true. The
**Run** button appears in the header of a code block whose fence says `python`
or `py` (or that has no fence and looks like Python), next to Collapse; output,
including matplotlib figures, renders inside the block. A `javascript` or
`bash` fence gets no button.

Server-side execution is a different feature (`jupyter` via
`CODE_EXECUTION_JUPYTER_URL`, or Open Terminal); neither is deployed.

## Uploads and PDFs

Images can be pasted or attached and are sent as data URLs, which the vision
models handle. PDFs are always extracted on this host first: Open WebUI's
attachment path never hands the model a raw PDF, whatever the model advertises.

Extraction is `pypdf` text plus, because `PDF_EXTRACT_IMAGES=True`, OCR of the
images embedded in each page using RapidOCR. That is what recovers axis labels,
legend text and table cells from figure-heavy papers, and it costs CPU time per
page on first upload.

For a figure where the picture itself matters, crop it and paste it into the
chat with a vision model. Layout-aware extraction (docling, marker, MinerU) is
possible via `CONTENT_EXTRACTION_ENGINE`, but each needs an extra server or a
cloud key, so none is deployed.

## Troubleshooting

- **502 Bad Gateway right after a switch or reboot.** Expected: `tailscale
  serve` proxies the port immediately, while Open WebUI spends 30–45 s loading
  an embedding model and running migrations before it answers. Reload once
  `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/health` shows
  200. It is not an ordering problem worth fixing: systemd's `After=` only
  waits for the unit to start, not to become ready, so a fix would mean a
  health check in the Serve unit for a window that lasts less than a minute.
- **`400 MissingSessionID` in the chat** means the session header did not reach
  the request: check that the `OPENAI_API_CONFIGS` key matches
  `OPENAI_API_BASE_URLS` exactly, without a trailing slash.
- **A `401`** is the API key: it is wrong, revoked, or the Go subscription
  lapsed. The model list can still load, which proves nothing.
- **A red web-search status** ("An error occurred while searching the web") is
  normal if SearXNG is down. `systemctl status searx` and the `curl` above are
  the whole diagnosis; chat keeps working.
- **A setting changed in the admin UI reverts after a restart.** That is
  intended: `ENABLE_PERSISTENT_CONFIG=False` makes the environment the source
  of truth, and UI edits are applied in memory only.

```bash
journalctl -u open-webui -f
journalctl -u searx -f
```

## Upgrades

`open-webui` is marked non-free in nixpkgs, so Hydra does not build it and it is
never in the binary cache: a nixpkgs bump that touches it recompiles the Python
package and the frontend here, which takes a while and a few GB. Plan
`make switch` accordingly, and expect the first switch after such a bump to be
slow rather than broken.
