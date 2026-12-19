# WoW: Forever API and project data reference

**Checked:** 2026-12-11  
**Purpose:** A source map for future guide, quest, item, profession, Auction House, and addon work. This is a practical snapshot, not a promise that undocumented endpoints or community datasets will remain stable.

## How data reaches the addons

```text
Blizzard Forever API (authenticated static + dynamic calls)
                 │
                 ▼
     AskAH feed scripts / GitHub Actions
                 │ publishes public snapshots
                 ▼
     repository `data` branch (keyless reads)
                 │ scheduled local sync
                 ▼
 AskAH Lua tables loaded by the WoW client on /reload
```

The addon-facing data is not a live Blizzard API connection. The feed fetches/caches upstream data and publishes generated Lua/JSON snapshots; the local sync copies those snapshots to the addon. For quest route/giver/objective detail, QuestieDB is a separate game-client dataset rather than a field guaranteed by Blizzard's quest endpoint.

| Layer | Project location / artifact | What it is useful for | Important boundary |
|---|---|---|---|
| Public feed snapshot | `data` branch: `FeedData.lua`, `BlizzData.lua`, `BlizzQuests.lua`, `static/*.json`, `feed.log` | Current published AH observations; item stats/effect text/sets/recipes; quest XP, gold, and reward items | Feed scope and recency are finite; it is not the full game database. Auction listings can contain account/market context, so use only the minimum records needed. |
| Feed implementation | `AskAH/Feed/AskStatic.ps1`, `AskAH/Feed/AskAHFeed.ps1`, `.github/feed-once.sh`, `.github/workflows/feed.yml` | Field mappings, source endpoints, cache and retry behavior | Do not execute credential-reading scripts casually; this research task did not run them. |
| Addon consumers | `addons/AskAH/Feed.lua`, `addons/AskAH/Blizz.lua` | Actual Lua table schema and tooltip consumers | A value being present in source data does not prove the UI currently displays or interprets it correctly. |
| Quest routing | Questie + QuestieDB Forever data on the PC / upstream QuestieDB | Quest giver/objective coordinates, prerequisite graph, map markers | Verify installed Questie and QuestieDB versions/flavor. Classic database rows are not evidence for Forever without corroboration. |
| Dungeon sources | ForeverDungeonJournal addon | Dungeon loot and Tier 0.5 chains | Separate source and update cadence; verify version and in-game result. |

## Blizzard API: what is official and what is Forever-specific

Blizzard's generic WoW Game Data API uses regional hosts, a namespace on each request, and static/dynamic/profile namespace families. Blizzard's standard API documentation and OAuth model do not, in the sources reviewed, formally document a Forever product namespace. The Forever namespace names and endpoint behavior below are therefore **observed/probed and project-implemented**, not a Blizzard compatibility guarantee. The strongest direct live confirmation is the project's current successful feed/build log; public community probes are useful but time-bound.

### Auth boundary

- App-only game-data retrieval uses OAuth 2.0 **client credentials**: exchange a client ID and client secret at `https://oauth.battle.net/token`, then send the returned bearer token to the regional API host.
- API client credentials and GitHub publishing/sync tokens are secrets. Never read their values into chat, logs, generated docs, commits, or shell output. Never copy them into a research file.
- A user-authorized profile/account request is a different OAuth flow and grants access to personal account data. Nothing in this project reference needs that flow.
- For ordinary investigation, prefer the public `data` branch and other keyless sources below. Do not create credentials or modify feed settings to answer a question that the existing snapshots can answer.

Official/general references: [Blizzard Game Data API documentation](https://develop.battle.net/documentation/world-of-warcraft/game-data-apis), [Blizzard OAuth guide](https://develop.battle.net/documentation/guides/using-oauth), [Blizzard OAuth client sample](https://github.com/Blizzard/oauth-client-sample), and Blizzard's [WoW API discussion on namespaces and static/dynamic data](https://us.forums.blizzard.com/en/blizzard/t/getting-started-with-the-wow-api/12097/1). The developer portal has moved/redirected over time; if an official documentation URL fails, do not substitute a Classic assumption for Forever behavior.

### Namespaces and endpoints implemented in this project

For this project's US feed, the code uses the US regional API host and namespaces of the form `static-forever-us` and `dynamic-forever-us`. `static-classic1x-us` is a limited fallback for missing item records; anything obtained through it must retain a **Classic-derived** provenance label and must not silently be described as Forever-confirmed.

| Data | Endpoint shape in project | Kind | Notes |
|---|---|---|---|
| Current build probe | `/data/wow/item/2589` | static | Inspect response links/namespace and feed logs to detect a changed static build. Do not pin a versioned namespace without checking. |
| Items | `/data/wow/item/{id}`; `/data/wow/search/item?id=[...]&orderby=id&_pageSize=1000` | static | The search result and full item endpoint can omit rows or fields. Item data is not guaranteed to enumerate every item in the game. |
| Item sets | `/data/wow/item-set/index`, `/data/wow/item-set/{id}` | static | Project notes that the index omits some sets; `FALLBACK_SETS` in `Effects.lua` is an explicit exception list. |
| Professions/recipes | `/data/wow/profession/index`, `/data/wow/profession/{id}`, `/data/wow/profession/{id}/skill-tier/{tierId}`, `/data/wow/recipe/{id}` | static | Recipe learn sources and skill-up behavior may need client/community confirmation; endpoint presence is not proof of vendor availability or Forever skill color. |
| Quests | `/data/wow/quest/{id}`, `/data/wow/search/quest?orderby=id` | static | Project cache covers XP, gold, and reward items. Quest prerequisites, objective locations, and route logic generally need QuestieDB or other corroboration. |
| Auctions | `/data/wow/ruleset/{rulesetId}/auctions/{houseId}` and `/commodities` | dynamic | The API is ruleset/house-based. This project uses `If-Modified-Since` where available; 304 means unchanged snapshot, not missing data. Prices are copper. |

The repo's API document and scripts are the authority for what this project currently requests. A community probe of the post-launch API found `static-forever-{region}`, `dynamic-forever-{region}`, and `profile-forever-{region}` namespaces, ruleset-based auction houses, and no region-wide commodities endpoint. That probe also showed that the static alias can resolve to a versioned namespace and that item records may 404 even when an item appears in an auction feed. Treat those details as a dated observation, not a complete official specification: [WoW: Forever API notes](https://mhuijskens.com/WoWForever/Api/) (author reports last checked 2026-11-05).

**Scope distinction:** Project feed scripts chiefly use static and dynamic data. Do not assume this project currently uses the `profile-forever` namespace or that profile endpoints have been enabled for this character. Profile data may be personal and stale until logout; avoid it unless a specific question requires it and access is authorized.

## Project data artifacts and schemas

See [`docs/API.md`](../../docs/API.md) for the repo-maintained raw URLs and richer operational notes. The safe, no-key starting point is the public `data` branch:

| Artifact | Content (as documented in this repo) | Practical use |
|---|---|---|
| `FeedData.lua` | AH snapshot prices/listings, sell rates, hourly sales observations | Current pricing, supply, and liquidity estimates. Always record when the snapshot was fetched and which house group it represents. |
| `BlizzData.lua` | Item identity, quality/levels/vendor price, gear stats and effect text, sets, recipes | Tooltip comparisons and lookup. Effect text is descriptive source data; proc/on-use strength still needs a model and combat/context assumptions. |
| `BlizzQuests.lua` | Quest XP, gold, reward items | Reward comparison and leveling notes; not a complete quest guide. |
| `static/items.json`, `gear.json`, `sets.json`, `recipes.json`, `quests.json` | JSON cache counterparts to generated static records | Convenient parsing and source inspection. |
| `feed.log` | Feed pass records with timestamps (America/New_York per repo docs) | Check freshness, failures, and what a pass actually refreshed. Never paste unrelated private log data. |
| `state/house-<id>.json` | Per-house listing/sell-rate tracking state | Only inspect targeted aggregate fields needed for the task; avoid republishing raw owner-specific market observations. |

Raw URLs documented by the repository (keyless reads):

- `https://raw.githubusercontent.com/pwoo32/askah-feed/data/FeedData.lua`
- `https://raw.githubusercontent.com/pwoo32/askah-feed/data/BlizzData.lua`
- `https://raw.githubusercontent.com/pwoo32/askah-feed/data/BlizzQuests.lua`
- `https://raw.githubusercontent.com/pwoo32/askah-feed/data/feed.log`
- JSON uses the same base followed by `static/items.json`, `static/gear.json`, `static/sets.json`, `static/recipes.json`, or `static/quests.json`.

The repo's `docs/API.md` records a project-specific mapping between auction house IDs and server groups. It is a community mapping, not an API guarantee. Reconfirm current region/ruleset/index before interpreting house IDs; do not infer the owner's current market solely from a stale ID mapping.

## Source hierarchy and confidence labels

For a Forever gameplay claim, record which source supports it and whether that source is direct, extracted, inferred, or Classic-derived. Resolve disagreements in this order, while considering the question:

1. **Current in-game observation/client behavior** for mechanics, tooltip text, skill-up colors, vendor stock, quest availability, and addon behavior. If the player reports a different current UI result, pause and reconcile rather than insisting on a database row.
2. **Current Forever-specific game client data** (DBC/client data) and current, matching Forever addon databases for spell/item/quest identity. Preserve the exact addon/database version and flavor. Questie/QuestieDB is especially useful for quest objective, prerequisites, and map coordinates, but these are versioned extracted data.
3. **Current Blizzard `static-forever` data** for fields actually returned by its endpoint; inspect returned values and links, not assumptions about Classic API parity.
4. **Current Forever-specific community databases and logs** for observed sources, drops, recipes, and changes. Examples listed below; tag claims as community-verified and seek a second source for disputed/rare drops.
5. **Project snapshots** (`BlizzData`, `BlizzQuests`, `FeedData`) for exactly what the feed collected and when. These are convenient copies, not independent confirmation of the upstream claim.
6. **Classic Era/Vanilla references** only as a hypothesis generator. Mark every such value `Classic-derived/unverified on Forever` until confirmed by Forever client data, official Forever response, current in-game evidence, or multiple strong Forever sources.

Suggested evidence tags in future files: `FOREVER_API`, `FOREVER_CLIENT_DATA`, `IN_GAME_OBSERVED` (include character/date/context if appropriate), `QUESTIEDB_VERSION`, `COMMUNITY_OBSERVED`, `PROJECT_FEED_TIMESTAMP`, `CLASSIC_DERIVED_UNVERIFIED`, and `INFERENCE`. Separate the fact from interpretation. For “best” gear/build questions, distinguish raw stats from effect modeling, PvE/PvP context, player skill/gear, and sample limitations.

## Additional public sources

These sources can complement the API. They have different ownership, update cadence, and standards; they are not interchangeable with Blizzard or in-game confirmation.

| Source | Best use | Caution |
|---|---|---|
| [Questie](https://github.com/Questie/Questie) and [QuestieDB](https://github.com/Questie/QuestieDB) | Addon code, quest database format, objective and coordinate coverage | Pin the matching Forever release/data export; do not patch or disable global map features to solve a narrow performance issue without a reversible, scoped change. |
| ForeverDungeonJournal (installed addon / its project source) | Dungeon loot and Tier 0.5 route context | Verify its Forever branch/version and actual in-game drops. |
| [ForeverDB](https://foreverdb.net/developers) | Community profession/recipe data and developer access | Its own docs distinguish data seen on Forever from imported/Classic-derived rows; preserve that provenance. |
| [outof.games WoW Forever](https://www.outof.games/realms/forever) and [GuildOrder WoW Forever](https://guildorder.com/games/wow_forever) | Cross-check item, set, quest/client records | Community presentation may lag changes; confirm an exact item/quest ID and game version. |
| [WoW Forever API notes](https://mhuijskens.com/WoWForever/Api/) | Endpoint probing, namespace and ruleset behavior | Undocumented, author-tested snapshot, last checked 2026-11-05; re-probe before relying on a route. |
| [Forever Changes](https://foreverchanges.pro/) and [gBlaku WoW Forever KB](https://gblaku.github.io/wow-forever-kb/api/) | Community change tracking and searchable client-derived data | Confirm timestamps, source, version, and whether entries are observed in Forever. |
| [Forever DB merged project](https://github.com/foreverfraddons/forever-db) | Another merged community dataset | Inspect source lineage and update timestamp; do not treat a merge as independent corroboration if it imports the same upstream data. |
| [Blizzard WoW: Forever news](https://worldofwarcraft.blizzard.com/en-us/news) and Blizzard forums | Official announcements/hotfix context | Search for the specific Forever item/zone/patch; general Classic or retail notices may not apply. |

Forum/social posts are useful for discovering reports and hypotheses, especially for server-specific quirks, AH activity, PvP builds, and addon bugs. A single post is anecdotal. Record date, ruleset/region, patch, sample size, and whether the author reports personal testing. Do not present “consensus” from a handful of posts as a measured population statistic.

## Safe retrieval workflow

1. **Start with the exact question and its data needs.** For an item comparison, identify item IDs and required stats/effect text; for a quest, identify quest ID and whether the question concerns reward, prerequisites, or pathing; for AH pricing, identify the region/ruleset/house and snapshot time.
2. **Read this repository's docs and public snapshot first.** Use the raw `data` branch URLs above, or in a local checkout use `git fetch origin data` and `git show origin/data:<relative-path>`. `git fetch` updates refs; it does not require running the feed. Do not check out or modify the data branch for routine reads.
3. **Inspect only relevant records.** Avoid dumping full auction feeds or state files into chat. Keep item IDs, necessary fields, source URL, namespace, and observation timestamp. Treat listing-level market data and SavedVariables as user-specific and private.
4. **Check freshness in `feed.log` and the artifact metadata.** A stale feed is evidence only for its recorded time. A 404 or absent row means “not returned by this endpoint/cache,” not “does not exist in game.”
5. **For missing/ambiguous fields, cross-check current Forever sources.** Check current QuestieDB for quest routes, current client data for item/recipe/spell identity, and at least one independent Forever-specific source for disputed drops or learn sources. Verify the exact region/ruleset/patch.
6. **Only use authenticated API access when a required field is unavailable in keyless data and credentials have been supplied through an approved secret mechanism.** Do not inspect credential files or invoke scripts that load them just to discover what they contain. Prefer a reviewed, read-only request to the exact endpoint; do not trigger the feed publication, upload, or scheduled job unless that operation is explicitly part of the task.
7. **Log provenance, not secrets.** Record access date, endpoint/namespace (without bearer token), response status, build/header, source version, and known limitations. Never log Authorization headers or OAuth responses.
8. **Make addon changes from a reviewable work copy.** Compare source and current installed version where allowed; avoid writing into the live game installation unless an approved permission grant covers it. Keep changes focused and reversible.

## Known limits to preserve in future work

- Forever API behavior is partly undocumented and can change without notice. Check the live feed and current endpoint response before relying on a path or namespace.
- Blizzard's item endpoints are not a complete searchable dump of all game items; auction item references can exist even when a static item call is missing/404.
- The API provides structured item/profession/quest fields, but it does not by itself answer every gameplay question: proc chance/uptime, encounter suitability, recipe acquisition route, current vendor stock, quest chain route, or average PvP gearing may need client data, in-game observation, or community evidence.
- `BlizzQuests` rewards are not a substitute for a quest walkthrough. QuestieDB adds route and objective data but also has version and provenance limits.
- Item tooltip effect text can be incomplete or plain descriptive text. Evaluating a weapon or trinket requires weapon speed/type, stats, proc/on-use effects and cooldown, fight length, target type, mitigation, and the player's exact spec/context. Do not reduce every comparison to item level or primary stats.
- Auction snapshots describe supply and price at a point in time. They do not guarantee a sale, a current price, or that all house listings are represented in one snapshot.
- Classic Era data is structurally tempting but can differ in Forever tuning, items, professions, quest flags, or ruleset behavior. Keep the label visible until Forever-specific evidence replaces it.

## Sources and access date

All links checked or reviewed on **2026-12-11**. Local project documentation and code were read read-only; no credentials or secret-bearing files were opened, no feed was run, no addon was installed, and no test was run for this reference.

- Blizzard [Game Data API documentation](https://develop.battle.net/documentation/world-of-warcraft/game-data-apis) and [OAuth guide](https://develop.battle.net/documentation/guides/using-oauth) (generic platform contract; Forever namespace availability is not established by those documents).
- Blizzard [OAuth client sample](https://github.com/Blizzard/oauth-client-sample).
- Blizzard forum [Getting started with the WoW API](https://us.forums.blizzard.com/en/blizzard/t/getting-started-with-the-wow-api/12097/1) (general namespace/static/dynamic explanation).
- Community Forever endpoint probe: [WoW: Forever API notes](https://mhuijskens.com/WoWForever/Api/) (last author-checked 2026-11-05).
- Community Forever recipe data docs: [ForeverDB developers](https://foreverdb.net/developers).
- Project references: [`docs/API.md`](../../docs/API.md), [`AskAH/Feed/AskStatic.ps1`](../../AskAH/Feed/AskStatic.ps1), [`AskAH/Feed/AskAHFeed.ps1`](../../AskAH/Feed/AskAHFeed.ps1), [`addons/AskAH/Feed.lua`](../../addons/AskAH/Feed.lua), [`addons/AskAH/Blizz.lua`](../../addons/AskAH/Blizz.lua), [`.github/workflows/feed.yml`](../../.github/workflows/feed.yml).
