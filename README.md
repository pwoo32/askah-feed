# askah-feed

The owner's **WoW: Forever** addons and the cloud feed that keeps them supplied
with auction house and game data.

- **Coding agents (Codex, Claude): read [`AGENTS.md`](AGENTS.md) first.** It has
  the owner's preferences, how the project is run, where every piece of data
  lives, Forever pitfalls, and the current open items.
- **APIs, data access and credentials:** [`docs/API.md`](docs/API.md).

## What's here

| Path | What |
|---|---|
| `addons/AskAH/` | **AskAH** (`/askah`): item tooltips with AH price, auction-or-vendor advice and upgrade scoring for your spec; deals window; sales and deposits; Guide tab (gold, leveling, Prot BiS, Commerce Authority); Full guide window with every profession route and an AH shopping list that buys for you |
| `addons/AskQuest/` | **AskQuest** (`/aq`): best/most XP/most gold quests anywhere, reward and worth-it panels, quest chains, coordinates, boat docks; **Road to 60** (`/aq 60`, `/aq next`, `/aqcheck`) with step-by-step walkthroughs; Alterac Valley step-by-step guide, plan and tracker (`/aq av`) |
| `addons/!QuietErrors/` | Keeps Lua errors in a list (`/errors`) instead of popping up |
| `notes/` | Plans and decisions: Prot BiS, Tailoring to Mooncloth, AV farm, Forever balance log, taint lessons |
| `tools/road-to-60/` | Generates AskQuest's `Route.lua` and the Road to 60 doc from Questie's Forever database |
| `research/` | Early quest XP/gold research (superseded by the live data) |
| `docs/API.md` | Blizzard API, data branch URLs, credentials, running the feed |
| `AskAH/Feed/`, `AskQuest/QuestData.lua` | The feed scripts the cloud runs (keep `AskStatic.ps1` identical to `addons/AskAH/Feed/AskStatic.ps1`) |
| `.github/workflows/feed.yml`, `.github/feed-once.sh` | The cloud feed |
| `pc/` | Sync scripts for the PC (same as `addons/AskAH/Feed/`) |

Current versions: AskAH 0.19.3, AskQuest 0.9.2 (Dec 11, 2026).

## Install

1. Copy `addons/AskAH` and `addons/AskQuest` into
   `World of Warcraft\_forever_\Interface\AddOns\` (each folder must hold its
   `.toc` directly). Optional: `addons/!QuietErrors`.
2. Restart the game (new files and `.toc` changes need a full restart;
   later Lua changes load with `/reload`).
3. For live prices, run `AddOns\AskAH\Feed\Install-Sync.cmd` once (see below).
   In game: `/askah`, `/askah help`, `/aq`, `/aq 60`.

Optional addons they work with: Questie and QuestieDB (strongly recommended:
quest data, givers, coordinates), TomTom, Pawn, AskMrRobot, Bagnon.

## How the data flows

```
Blizzard Game Data API (Forever namespaces)
        |  every 5 min, GitHub Actions (feed.yml -> feed-once.sh)
        v
  data branch: FeedData.lua, BlizzData.lua, BlizzQuests.lua, static/, state/, feed.log
        |  every 5 min, Sync.ps1 on the PC (Install-Sync.cmd)
        v
  Interface\AddOns\AskAH\ and \AskQuest\   ->  /reload in game
```

- **`AskAHFeed.ps1`**: auction snapshots for your house group (prices,
  listings, sell rates, sales by hour, "did my auction sell").
- **`AskStatic.ps1`**: Blizzard game data when the build changes (items,
  vendor prices, gear stats and effect text, item sets, recipes, quest
  rewards), with Classic Era data only as a fallback.
- **`pc` branch**: `mine.lua`, uploaded by `Sync.ps1`: your house group, realm
  and your own auction IDs (from AskAH's SavedVariables), so the feed can tell
  you what sold.
- The game can't reach the internet, so data loads only on `/reload` or login.

Anyone can read the published data without a key:
`https://raw.githubusercontent.com/pwoo32/askah-feed/data/FeedData.lua`
(also `BlizzData.lua`, `BlizzQuests.lua`, `feed.log`).

## Settings (GitHub: Settings > Secrets and variables > Actions)

| Name | Kind | What |
|---|---|---|
| `BLIZZARD_CLIENT_ID` | secret | from https://develop.battle.net/access/clients |
| `BLIZZARD_CLIENT_SECRET` | secret | same |
| `REGION` | variable (optional) | `us` (default), `eu`, `kr`, `tw` |
| `FEED_GROUP` | variable (optional) | your house group, if AskAH can't work it out (yours is 5) |
| `TZ` | variable (optional) | time zone for sales by hour, default `America/New_York` |

On the PC, `AddOns\AskAH\Feed\config.json` holds the same Blizzard client
for the local scripts, and `sync.json` holds a fine-grained GitHub token
(Contents read/write on this repo only) for uploading your auctions. Both stay
on the PC and are git-ignored.

## Running and checking the feed

- Actions tab > **AH feed** > Run workflow: run it now (tick the box to
  re-download all game data).
- `feed.log` on the `data` branch says what each pass did.
- Each run loops for about 5.5 hours, then starts the next run itself; a
  3-hourly cron restarts the chain if it breaks. To stop: cancel the running
  run or disable the workflow.
- GitHub turns off schedules in public repos after 60 days without commits;
  the feed's own commits count, but if it stops, re-enable it in the Actions tab.
- On the PC: `Feed\sync.log` shows downloads; `Remove-Sync.cmd` stops syncing.
