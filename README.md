# askah-feed

Also holds the addon source (`addons/`) and `AGENTS.md`, the handoff for coding
agents such as Codex: start there.

Runs the AskAH auction house feed on GitHub every 5 minutes, so prices, sell
rates and "did my auction sell?" keep updating while your PC is off.

## How it fits together

- **`.github/workflows/feed.yml`** runs `AskAH/Feed/AskAHFeed.ps1` (auction
  snapshots, sell rates, your auctions) and then `AskStatic.ps1` (Blizzard game
  data) every 5 minutes (`.github/feed-once.sh` is one pass). Each run does
  passes for about 5.5 hours, then starts the next run itself, because
  GitHub's cron schedule is unreliable; a 3-hourly cron restarts the chain if
  it ever breaks. To stop it: cancel the running run, or disable the workflow. Your Blizzard API keys come from the repo secrets
  `BLIZZARD_CLIENT_ID` and `BLIZZARD_CLIENT_SECRET`.
- **Quest data**: each pass also takes the list of every WoW: Forever quest
  from [QuestieDB](https://github.com/Questie/QuestieDB) (every 6 hours, saved as
  `static/questie-ids.txt`), so `AskStatic.ps1` fetches Blizzard's gold, XP and
  rewards for quests newer than AskQuest's `QuestData.lua`. All quests are looked
  up again once a day, because Blizzard hotfixes quest rewards without a new build.
- **`data` branch**: what the feed writes (`FeedData.lua`, `BlizzData.lua`,
  `BlizzQuests.lua`), its tracking state (`state/`, `static/`) and `feed.log`.
  It is replaced every run, so it never builds up history. A run that finds
  nothing new from Blizzard doesn't publish.
- **`pc` branch**: `mine.lua`, which your PC uploads: your house group, realm and
  the auction IDs of your own listings, taken from AskAH's SavedVariables.
- **`pc/`**: the scripts for your PC. They go in `Interface\AddOns\AskAH\Feed`.
  `Sync.ps1` downloads the newest files and uploads your auctions, hidden, every
  5 minutes and at logon (`Install-Sync.cmd`).

WoW can't reach the internet, so in game you still `/reload` (or log in) to load
what the sync downloaded.

## Settings (Settings > Secrets and variables > Actions)

| Name | Kind | What |
|---|---|---|
| `BLIZZARD_CLIENT_ID` | secret | from https://develop.battle.net/access/clients |
| `BLIZZARD_CLIENT_SECRET` | secret | same |
| `REGION` | variable (optional) | `us` (default), `eu`, `kr`, `tw` |
| `FEED_GROUP` | variable (optional) | your house group, if AskAH can't work it out |
| `TZ` | variable (optional) | time zone for sales by hour, default `America/New_York` |

## Handy

- Actions tab > AH feed > Run workflow: run it now (tick the box to re-download
  all game data).
- `feed.log` on the `data` branch says what each run did.
- GitHub turns off schedules in public repos after 60 days without commits; the
  feed's own commits count, but if it ever stops, re-enable it in the Actions tab.
- Updating the scripts: copy new `AskAHFeed.ps1` / `AskStatic.ps1` into
  `AskAH/Feed/` here, and `QuestData.lua` into `AskQuest/` when AskQuest's quest
  list changes.
