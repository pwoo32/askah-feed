# APIs and data access (for Codex and other agents)

Everything the addons use from outside the game, how to reach it, and where
the credentials live. **No keys are stored in this repo or in the handoff
zip.** Never print, copy or commit `config.json`, `sync.json` or a token.

## 1. Read the live data with no key at all (start here)

The cloud feed publishes its output to the public `data` branch every few
minutes. For most work (checking prices, sell rates, item data, quest
rewards) read these instead of calling Blizzard:

| File | Raw URL | What |
|---|---|---|
| `FeedData.lua` | https://raw.githubusercontent.com/pwoo32/askah-feed/data/FeedData.lua | AH snapshots for the owner's house group: prices, listings, sell rates, sales by hour |
| `BlizzData.lua` | https://raw.githubusercontent.com/pwoo32/askah-feed/data/BlizzData.lua | Items (name, quality, levels, vendor price), gear stats + effect text, item sets, recipes |
| `BlizzQuests.lua` | https://raw.githubusercontent.com/pwoo32/askah-feed/data/BlizzQuests.lua | Quest XP, gold and reward items for every known Forever quest |
| `feed.log` | https://raw.githubusercontent.com/pwoo32/askah-feed/data/feed.log | What each feed pass did (times are America/New_York) |
| `static/*.json` | `.../data/static/items.json`, `gear.json`, `sets.json`, `recipes.json`, `quests.json`, `state.json` | The same data as JSON caches |
| `state/house-<id>.json` | `.../data/state/house-123.json` etc. | Per-house tracking state (listings seen, sell-rate counts) |

Or `git fetch origin data` and `git show origin/data:FeedData.lua`.

Record formats are documented at the top of `AskAH/Feed/AskStatic.ps1`
(items, gear, sets, recipes, quests) and `addons/AskAH/Feed.lua` (FeedData).

## 2. Blizzard Game Data API (needs the owner's API client)

- **Auth:** OAuth client credentials. `POST https://oauth.battle.net/token`
  with HTTP Basic `client_id:client_secret` and body
  `grant_type=client_credentials`. Returns `access_token` (valid ~24 h).
  Send it as `Authorization: Bearer <token>`.
- **Host:** `https://us.api.blizzard.com` (region `us`; eu/kr/tw also exist).
- **Namespaces** (query `?namespace=...&locale=en_US`):
  - `static-forever-us`: WoW: Forever game data (items, recipes, quests, sets)
  - `dynamic-forever-us`: Forever auction houses
  - `static-classic1x-us`: Classic Era data, used **only** as a fallback for
    items Forever's data lacks (mark anything taken from it as Classic)
- **Endpoints the scripts use:**
  - Auctions: `/data/wow/ruleset/1/auctions/{houseId}` and
    `/data/wow/ruleset/1/auctions/{houseId}/commodities` (dynamic). Send
    `If-Modified-Since` to get a cheap 304 between hourly snapshots.
  - Houses (community-mapped, the API doesn't name them): group 1 = 110/113/116,
    2 = 111/114/117, 3 = 112/115/118, 4 = 119/120/121, 5 = 123/124/125
    (alliance / horde / blackwater-neutral). US "RP PvP" realms are group 5,
    which is the owner's group.
  - Items: `/data/wow/item/{id}`, `/data/wow/search/item?id=[a,b]&orderby=id&_pageSize=1000`
  - Item sets: `/data/wow/item-set/index`, `/data/wow/item-set/{id}` (Forever's
    index misses some sets; see `FALLBACK_SETS` in `Effects.lua`)
  - Professions/recipes: `/data/wow/profession/index`, `/data/wow/profession/{id}`,
    `/data/wow/profession/{id}/skill-tier/{tierId}`, `/data/wow/recipe/{id}`
  - Quests: `/data/wow/quest/{id}`, `/data/wow/search/quest?orderby=id`
  - Build check: `/data/wow/item/2589` (the `namespace=static-...` in its
    links gives the current game build)
  - `addons/AskAH/Feed/Probe-Api.ps1` tries many more endpoints and writes
    what Forever answers (`Probe-Api.cmd` on the PC).
- **Limits:** 100 requests/second, 36,000/hour. The scripts run 12 at a time.
- Blizzard hasn't documented the Forever namespaces; check `feed.log` if
  something stops working.

### Where the credentials are

| Place | What's there | Who uses it |
|---|---|---|
| GitHub repo secrets `BLIZZARD_CLIENT_ID`, `BLIZZARD_CLIENT_SECRET` | The owner's Blizzard API client | The cloud feed (`.github/workflows/feed.yml`) |
| `F:\games\World of Warcraft\_forever_\Interface\AddOns\AskAH\Feed\config.json` (owner's PC) | `{ "clientId", "clientSecret", "region": "us" }` | The local scripts (`Run-Feed.cmd`, `AskAHFeed.ps1`, `AskStatic.ps1`, `Probe-Api.ps1`) |
| `...\AskAH\Feed\sync.json` (owner's PC) | `{ "repo": "pwoo32/askah-feed", "token": "<fine-grained GitHub token>" }` | `Sync.ps1` (uploads the owner's auction IDs to the `pc` branch) |

### How Codex gets API access (pick one; nothing goes in the repo)

- **Codex running on the owner's PC** (CLI or app opened on the AddOns
  folder): the scripts already read `AskAH\Feed\config.json`. Run them as
  they are; don't open or print that file.
- **Codex in the cloud:** the owner adds `BLIZZARD_CLIENT_ID` and
  `BLIZZARD_CLIENT_SECRET` as secrets/environment variables in the Codex
  environment settings. Then create a temporary config, run, and delete it,
  the same way the GitHub workflow does:

  ```bash
  pwsh -NoProfile -Command '$c=[ordered]@{clientId=$env:BLIZZARD_CLIENT_ID;clientSecret=$env:BLIZZARD_CLIENT_SECRET;region="us"}; $c|ConvertTo-Json|Set-Content AskAH/Feed/config.json'
  ASKAH_CLOUD=1 pwsh -NoProfile -File AskAH/Feed/AskAHFeed.ps1
  pwsh -NoProfile -File AskAH/Feed/AskStatic.ps1
  rm -f AskAH/Feed/config.json
  ```

  (`config.json` is in `.gitignore`.) The cloud needs network access to
  `oauth.battle.net` and `us.api.blizzard.com`.
- **Codex only needs to read data:** use section 1, no key needed.

## 3. Running the feed

- **Cloud (normal):** GitHub Actions, `AH feed` workflow, every 5 minutes.
  Actions tab > AH feed > Run workflow runs it now (tick "rebuild static" to
  re-download all game data). Output goes to the `data` branch.
- **PC sync:** `AskAH\Feed\Install-Sync.cmd` (scheduled, hidden, every 5 min)
  runs `Sync.ps1`, which downloads the `data` files into the addon folders.
  In game, `/reload` loads them. `Remove-Sync.cmd` stops it.
- **Local feed (old, not needed):** `Run-Feed.cmd` / `Install-Schedule.cmd`
  run the same scripts on the PC with `config.json`.
- **One pass by hand:** `.github/feed-once.sh` (what the workflow runs).

## 4. Other data sources (no key)

| Source | Use |
|---|---|
| Questie / QuestieDB addons on the PC (`Interface\AddOns\Questie\Database\`, `QuestieDB\`) | Forever quests, givers, prerequisites, coordinates, objectives. QuestieDB is also on GitHub (Questie/QuestieDB) |
| ForeverDungeonJournal addon on the PC | Dungeon loot tables, Tier 0.5 chain |
| outof.games/realms/forever | Forever client data: items, item sets, quests |
| guildorder.com/games/wow_forever | Forever items and sets (second source) |
| wowforeverdb, wow-forever.gg, foreverchanges.pro | Items, patterns, data-mined changes |
| gBlaku/wow-forever-kb (gblaku.github.io/wow-forever-kb/api/) | Daily JSON/CSV/SQLite of items, sources, quests (not wired in yet) |
| foreverfraddons/forever-db | Twice-daily merged DB (not wired in yet) |
| Blizzard WoW: Forever hotfix posts, wowhead.com/forever/news | Balance changes (log them in `notes/forever-balance-log.md`) |

Wowhead, Icy Veins and Mobalytics usually block automated reads.

## 5. The owner's own data (read-only)

`F:\games\World of Warcraft\_forever_\WTF\Account\<ACCOUNT>\SavedVariables\AskAH.lua`
(`AskAHDB`: characters with class, level, stats, professions and skill,
reputations, completed quests, gear, bags, bank; AH scans; sales) and
`AskQuest.lua` (`AskQuestDB`: completed quests, `/aqcheck` reports, AV
tracker). WoW rewrites them on `/reload` or logout; never edit them while
the game is running.
