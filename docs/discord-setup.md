# Running the game as a Discord Activity (PC)

Facts below were read on 2026-12-07 from:
- A = https://docs.discord.com/developers/activities/building-an-activity
- L = https://docs.discord.com/developers/activities/development-guides/local-development
- N = https://docs.discord.com/developers/activities/development-guides/networking
- S = https://registry.npmjs.org/@discord/embedded-app-sdk/latest (SDK 2.5.0)

This game is single-player and needs no login, so no server and no client secret are needed (A: the secret is only used to turn an `authorize` code into a token on a server).

## What is already done in the repo

- `export_presets.cfg` adds a small script to the exported `index.html`. It does nothing unless the URL has `frame_id` and `instance_id` (Discord adds these). In a normal browser or on the phone it is skipped.
- Inside Discord it loads `./discord-sdk.mjs`, creates `new DiscordSDK('YOUR_DISCORD_APPLICATION_ID')` and awaits `ready()` (A, step 3).
- Why the SDK is a local file and not a CDN link: Discord runs the Activity behind a Content Security Policy. Requests to any non-mapped outside address fail with `blocked:csp` (N, "Using External Resources"). A relative `./discord-sdk.mjs` goes through your own mapping and works.

## Steps for the owner

1. Turn on Developer Mode in Discord: User Settings > App Settings > Advanced (L, "Web"/desktop). Needed to see your in-development Activity.
2. Create an application at https://discord.com/developers/applications (A, step 2). Pick a team if others will test; unreleased Activities launch only for you and your team (A).
3. Left sidebar > Activities > Settings: tick "Enable Activities". Under Supported Platforms tick Desktop (L: the shelf hides Activities for unticked platforms).
4. Copy the Application ID (General Information; A calls it the Client ID, "almost always the same").
5. Put the ID in the exported page. In `export_presets.cfg`, in the `html/head_include=` line, replace `YOUR_DISCORD_APPLICATION_ID` with it, then re-export (the ID is public, not a secret). Alternative: edit `build/web/index.html` after export.
6. Get the SDK file into the build. Godot's export does not create it and `build/web/` is gitignored, so after every fresh clone run:
   `curl -L "https://esm.sh/@discord/embedded-app-sdk@2.5.0/es2022/embedded-app-sdk.bundle.mjs" -o build/web/discord-sdk.mjs`
   (single 159 KB file, no imports; checked 2026-12-07. Version 2.5.0 is the npm "latest" from S. Upgrading means changing the version in that URL.) Alternatively bundle it with npm; the docs use Vite (A).
7. Host the contents of `build/web/` over HTTPS (L: HTTPS is required for desktop/web Discord). Options, you choose:
   - itch.io HTML5 or GitHub Pages / Cloudflare Pages / Netlify: free static hosting, needs an account; gives a stable https URL. Make sure `.wasm` and `.pck` upload (large files, ~53 MB total).
   - A tunnel (cloudflared or ngrok) to `python3 -m http.server` on your PC: no account for cloudflared quick tunnels, URL changes each run, PC must stay on (L). The L page warns to reset the mapping afterwards if you do not own the domain.
   - Your own web server/VPS with HTTPS: full control, you maintain it.
   No special headers are needed: the export has `thread_support=false`, so no SharedArrayBuffer/COOP/COEP.
8. Activities > URL Mappings: prefix `/`, target your host name without `https://` (for example `my-game.pages.dev`). Target must be a directory, not a file (L).
9. Launch: in a Discord test server, join a voice channel, open the App Launcher / the rocket "Activity shelf", pick your app (L). Quick local test without a mapping is possible with "Application URL Override" in the launch flow (L), but then traffic skips the proxy, so test with the mapping before calling it done.
10. If it stays blank: open Discord's console/logs (L, "Logging"; Developer Mode needed) and look for `blocked:csp` or `Discord SDK failed`.

## Keeping secrets out of the repo

Never commit the Client Secret or a bot token (A, "Secure Your Secrets"). Not needed for this game. If you later add login, keep them in a `.env` on the server, and add `.env` to `.gitignore`.

## Checklist for the evidence screenshot

Save as `production/qa/evidence/story-005-discord-pc/discord-desktop-<what>.png`, then open it to check:
1. Activity opens in the Discord desktop app (not a browser tab) and the start screen shows.
2. Start a match; screenshot with the units and all buttons visible.
3. Resize the Discord window smaller and larger (and try a call/fullscreen toggle); no button is cut off.
4. Right double-click a unit: menu opens. Use mind control and pick a target.
5. Click once before expecting sound (browsers block audio until a click).
6. Console shows `Discord SDK ready` and no `blocked:csp` errors.
7. Open the same build URL in a normal browser and on the phone: the game still starts, no errors.

## Not found in the docs

I did not find Activity window sizes for desktop in the pages above; the game uses a 1402x648 stretch with expand aspect and the canvas fills the frame, so test sizes by hand (step 3 of the checklist).
