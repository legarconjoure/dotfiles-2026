# Client-Only Pages → Find the Data API

Use when a page renders everything client-side: `web_extract` returns only boilerplate (About/FAQ/legal)
and browser `innerText` is nearly empty (SPA with no server-rendered content). The DOM is the wrong
layer — the site's JSON data endpoint is the source of truth.

## Procedure

1. `curl` the page HTML; find the JS bundle reference (`src="/assets/*.js"`).
2. `curl` the bundle; grep for the data endpoint:
   `grep -oE "https?://[^\"']+\.json" bundle.js | sort -u` — look for a `DATA_ROOT`-style constant
   or per-mode metadata URLs (e.g. `<root>/tv/countries_metadata.json`).
3. Fetch the JSON matching the route shape. Directory sites usually key data by the same URL
   segments (`/tv/au/<id>` → `<root>/tv/countries/au.json`); resolve the route param/ID (nanoid,
   slug) inside the JSON.
4. Verify the resolved artifact before reporting it — a stream URL via `curl -sL | head` or
   `ffprobe`, an image via size check, a record by re-fetching it.

## Why the DOM fails

The entity view mounts after a data fetch the bot can't trigger, so the rendered page shows only a
sidebar/list or almost no text. The data layer is usually plain, cacheable JSON — cheaper and more
reliable than driving the browser.

## Worked example (Famelack)

`famelack.com/tv/au/<nanoid>`: web_extract returned only the About/FAQ page; the browser showed a
channel list without the target. Grepping the JS bundle found `https://data.famelack.com/` +
`countries/<cc>.json`; `tv/countries/au.json` resolved the nanoid to the channel record (name + HLS
stream URL), verified live with ffprobe.
