# AGENTS.md: handoff for coding agents (Codex, Claude, others)

This repo holds the owner's own World of Warcraft **WoW: Forever** addons
(AskAH, AskQuest, !QuietErrors) and the GitHub Actions auction-house feed that
keeps AskAH's prices current. Claude normally works on it; Codex is the backup.
Read this whole file before changing anything. Last updated 2026-12-11
(AskAH 0.19.3, AskQuest 0.9.2). Start with "Current state and open items".
**APIs, data URLs and how to get credentials: [`docs/API.md`](docs/API.md).**

If you were opened in the PC's `Interface\AddOns` folder instead of the repo:
the repo is https://github.com/pwoo32/askah-feed, and its `addons/` folder
mirrors the `AskAH`, `AskQuest` and `!QuietErrors` folders here.

## The owner's preferences (read first)

- **Wrong in-game info is the thing that frustrates the owner most.** Every
  fact the addons show (quest giver, prerequisite, level, drop source, recipe
  skill, vendor, price, set bonus) must be checked against **WoW: Forever**
  data, not Classic Era memory or Classic guides. If you can't verify a fact,
  mark it unverified in the code (`warn=` in Route.lua, `-- approx` comments)
  and say so in your reply. Never present a guess as fact.
- "Do the best thing for the most accurate results": when there's a choice,
  pick accuracy over speed or convenience, and say what you picked.
- Replies in plain, short sentences. Lead with the result. Give exact in-game
  steps (`/reload`, which command to type).

## How this project is run (work the same way)

Claude runs this project in parallel threads, one per task, and the owner
wants Codex to follow the same process:

1. **Look outside first.** Before building anything, search for outside data
   sources, official or community APIs, existing addons, and the newest
   WoW: Forever info (hotfixes land almost daily). If a better option exists,
   tell the owner up front, even if it needs setup from them (example:
   Nauticus for boat times instead of a home-grown timer; QuestieDB read live
   instead of a bundled snapshot).
2. **Forever data, never Classic.** See "How to verify a fact" below.
3. **Check the real character before recommending.** Read the owner's
   SavedVariables (`AskAH.lua`: class, level, professions and skill, rep,
   gear, bags/bank, completed quests, AH prices) and confirm every
   requirement (profession skill, reputation standing, level, class, quest
   prerequisites) is met or say what's missing. Example: the Cenarion Herb
   Bag needs Tailoring 230 and Friendly with Cenarion Circle; say both.
4. **Guides are written for a child.** Step by step: "Go to X (zone x, y).
   Talk to Y and accept A, B, C. Kill Z around (x, y) until you have N. Go
   back to Y and turn in." Every guide exists both as a doc and inside the
   addon (window + map pins), with the same content, ticking itself off
   from the completed-quest list.
5. **Test what you can, and say plainly what wasn't tested.** Compile every
   changed Lua file under Lua 5.1 (`loadstring`), run logic with stubs or a
   simulator where possible, and state "not tested in the real game" when
   that's true. Ask the owner to `/reload` and report errors (`/errors`,
   BugSack) or `/aqcheck` entries.
6. **Install, then report.** Copy changed files to the PC AddOns folder
   (check the file's modified time first so you don't overwrite another
   agent's change), bump the `.toc` version, then reply with the version and
   what to type in game.
7. **Short, outcome-first replies.** First line: what changed or the answer.
   Then only what the owner needs to know or do. No walls of text.
8. **Ask before anything that can't be undone:** merging PRs, closing PRs,
   deleting files, changing the live feed. Opening a PR, editing files on a
   branch and installing an addon update (with a backup) are fine.
9. **Keep notes.** Plans and decisions go in `notes/` (and the project
   files); hotfix-driven weight changes go in `notes/forever-balance-log.md`.

## Standing rule from the owner

Before building any feature, look beyond the obvious approach: check for
outside data sources, official or community APIs, existing addons/tools, and
recent changes (search the web for the newest info; WoW: Forever gets hotfixes
almost daily). Tell the owner up front about a better option, even if it needs
setup from them. Write replies in plain, short sentences.

## Repo layout

| Path | What |
|---|---|
| `addons/AskAH/` | AskAH addon source, exactly as installed in `Interface\AddOns\AskAH` |
| `addons/AskQuest/` | AskQuest addon source |
| `addons/!QuietErrors/` | Small error-catcher addon (not currently installed; the owner uses BugGrabber + BugSack) |
| `notes/` | Decisions and plans: `forever-balance-log.md` (hotfix -> stat-weight changes), `deposit-guard.md` (taint lesson), `prot-bis-plan.md`, `tailoring-to-mooncloth.md`, `av-farm-plan.md` |
| `docs/API.md` | Blizzard API (auth, namespaces, endpoints), the public `data` branch URLs, where credentials live, how to run the feed |
| `research/` | Early quest reward CSV |
| `tools/road-to-60/` | Python that generates `addons/AskQuest/Route.lua` and the Road to 60 doc from Questie's Forever database (see "Road to 60" below) |
| `.github/workflows/feed.yml`, `.github/feed-once.sh` | Cloud AH feed (runs every 5 min on Actions) |
| `AskAH/Feed/AskAHFeed.ps1`, `AskAH/Feed/AskStatic.ps1` | **The only copies of the feed scripts.** The cloud feed runs them; the PC no longer has them |
| `AskQuest/QuestData.lua` | Copy the feed reads to know which quest IDs to look up |
| `pc/` | Scripts for the owner's PC (`Sync.ps1` etc.); same files as `addons/AskAH/Feed/` |
| `data` branch | Feed output: `FeedData.lua`, `BlizzData.lua`, `BlizzQuests.lua`, `state/`, `static/`, `feed.log`. Replaced each run |
| `pc` branch | `mine.lua`, uploaded by the PC: house group, realm, the owner's own auction IDs |

The `addons/` snapshot was re-synced from the live PC install on 2026-12-13
(slimming pass: old local-feed files removed, dead code removed, stale saved
prices pruned at login).
The owner plays only Alliance, so `addons/AskQuest/QuestData.lua` and
`Objectives.lua` have Horde-only quests (faction 2) stripped, except 7877 which
Route.lua uses; the root `AskQuest/QuestData.lua` the feed reads is still the
full list. The PC's `sync.json` has `"dropHouses": ["horde"]`, so `Sync.ps1`
leaves the Horde auction house out of `FeedData.lua`. Restore both for a Horde
character (QuestData/Objectives are in git history before this change). Earlier: snapshot taken from the live PC install on 2026-12-10
20:30 UTC (AskAH 0.19.3, AskQuest 0.9.1, !QuietErrors 1.0.0); AskQuest was
re-synced on 2026-12-11 05:55 UTC (0.9.2, AV guide and AV-lag fixes). `FeedData.lua`,
`BlizzData.lua` and `BlizzQuests.lua` are committed as empty stubs: the real
ones are generated and come from the `data` branch.

**AskStatic.ps1 lives only at `AskAH/Feed/AskStatic.ps1`** (the cloud feed
runs it; the PC copies and the old local-feed scripts were removed on
2026-12-13 to slim the install, `addons/AskAH/Feed/` now holds only the sync
scripts). It writes a 10th `|`-field of URL-encoded spell descriptions
into each gear record (read by `addons/AskAH/Blizz.lua` as `effects`), and
looks up item sets that gear names but Forever's set index leaves out (e.g.
Battlegear of Valor, 189), Forever first, then Classic Era. Note that
`sets = {}` on BlizzData.lua's second line is only the empty table; the sets
are filled further down the file.

## Where things live on the owner's PC (Windows)

- Game: `F:\games\World of Warcraft\_forever_\`
- Addons: `F:\games\World of Warcraft\_forever_\Interface\AddOns\` (`AskAH`, `AskQuest`, plus Questie, QuestieDB, Bagnon, Details, BugGrabber/BugSack and others)
- Account-wide SavedVariables: `...\_forever_\WTF\Account\<ACCOUNT>\SavedVariables\AskAH.lua` and `AskQuest.lua` (`AskAHDB`, `AskQuestDB`; `QuietErrorsDB` if installed). WoW writes them on `/reload` or logout and keeps `.bak` copies.
- Per-character settings: `...\WTF\Account\<ACCOUNT>\<Realm>\<Character>\`
- Feed on the PC: `Interface\AddOns\AskAH\Feed\` holds `Sync.ps1` + `sync.json` (GitHub token) and the older local-feed scripts + `config.json` (Blizzard API keys). **Never read out, copy or commit `config.json`, `sync.json`, `sync-state.json`, `*.log`, `state/`, `static/`.** `.gitignore` covers them under `addons/`.
- WoW only loads `.lua`/`.toc` listed in the `.toc`; extra files (this AGENTS.md, README.md) in the AddOns folder are ignored by the game.

## What each addon does

### AskAH (`/askah`, version in `AskAH.toc`)
Tooltip helper for gold and gear. Hover an item: AH price, vendor price,
auction-it/vendor-it/keep-it verdict after cut and deposit, and for gear "can
you wear it" and "is it an upgrade" scored for your spec. Also a deals window
at the AH, sales tracking, deposits at risk, guide tab, item level display.
Load order is the `.toc` order. Key files:
- `Core.lua`: slash commands, search, AH hook. `Options.lua`: settings page.
- `Data.lua`: reads live game data into `AskAHDB` (AH scans via `C_AuctionHouse.ReplicateItems`, character, bags, bank, reputations). `Data.DetectAH()` picks faction vs neutral AH.
- `Tooltip.lua`: the main feature; spec stat weights (`HP_PER_STA = 15`). `Effects.lua`: values Equip/Use/Chance-on-hit and set bonuses.
- `SellAdvice.lua`: AH-or-vendor math (cut, deposit, sell chance, per-AH learned deposit). `Deals.lua`, `Sales.lua`, `Deposits.lua`.
- `Feed.lua` merges `FeedData.lua` (Blizzard AH snapshots) at login. `Blizz.lua` reads `BlizzData.lua` (items, gear stats, sets, recipes, vendor prices).
- `Professions.lua`, `ProfTips.lua`, `Guides.lua`: profession routes and "you need this to level X". `Knowledge.lua`: guide tab content (gold routes, leveling, Commerce Authority, talents).
- `BiS.lua`: Prot Warrior pre-raid BiS list and route for the Guide tab (ticks what you own). Tier 0.5 on Forever: Deliana (Ironforge, 58) trades the 8 Valor pieces for a tank Heroism version.
- `Shop.lua`: the Full guide window (`/askah route [profession]`, also `shop`). Since 0.19.3 it lists every guide down the left: all professions with a guide (each with its shopping list), the Guide tab's topics in full (Gold, Prot BiS, Commerce Authority, leveling, class), and AskQuest's Road to 60 and AV, which open in AskQuest's windows. A profession route shows every step, mats, trainers, recipes, and an AH shopping list that buys from the cheapest listings. Purchases only start from the player's click on Buy (hardware event); confirm is automatic only if the server quote is within 5% of the shown price. Never calls the AH frame's own code.
- `ItemLevel.lua`, `UI.lua`, `Style.lua`.
- Sell advice rule (0.18.17+): under a 35% chance to sell per listing at the best AH, vendor it unless one listing beats the vendor by half again (`LONG_SHOT` in SellAdvice.lua). Sell chances are per AH (faction vs neutral differ a lot).

### AskQuest (`/aq`)
Ask "best quest here", "most gold in Arathi", etc. and get a ranked chart;
reward and worth-it panel at quest givers and in the quest log; chains that
lead into dungeons; coordinates box; boat/zeppelin markers; Questie tracker
coordinates. Key files: `Core.lua` (question parsing, ranking), `Reward.lua`
(reward value, upgrade check; reuses AskAH prices/spec if loaded),
`QuestData.lua` + `Objectives.lua` (**generated, don't hand-edit**),
`Live.lua` (reads installed QuestieDB live), `Blizz.lua` (`BlizzQuests.lua`
from the feed), `Forever.lua` (hand-kept Forever hotfix overrides),
`Chain.lua`, `Guide.lua` (Prot Warrior route), `Route.lua` (Road to 60,
**generated**, see below), `AV.lua` (Alterac Valley rep plan and a
match tracker), `AVGuide.lua` (`/aq av`: step-by-step AV guide shown in the
Route window via `R.Register`; generated by `tools/av-guide/gen_guide.py`,
tested with `tools/av-guide/run.py`, whose paths point at the old sandbox), `BiSGuide.lua` (`/aq bis`: Prot pre-raid BiS, where to get every piece, same window; hand-written, sources in its header; uses the `info = true` step flag so the overview step never becomes "next"), `Hooks.lua`, `UI.lua`,
`Coords.lua`, `Transport.lua`, `TrackerCoords.lua`, `Blocked.lua` (names the
addon behind "action blocked" errors).

### Road to 60 (`/aq 60`, `/aq next`, `/aqcheck`)
The window was redesigned on Dec 10: phases and steps on the left, the
selected step on the right with why it's in the route and a **"Do this, in
order"** walkthrough (accept these quests from this NPC at x, y; kill these
mobs / click this object / loot this item around x, y; turn in here). The
line you're on is gold with ">>"; lines tick as you accept, complete and turn
in quests; clicking a line pins it on the map or opens it in Questie. A
56-60 route for an Alliance Prot Warrior: Hyjal, every dungeon quest,
keys and attunements (UBRS, Onyxia, Scholomance, Barrow Deeps), Tier 0.5 and
the raids that opened Dec 9. Steps tick from the completed-quest list.
`/aqcheck` lists quest givers who didn't offer a quest the route expected
(recorded in game): **read this list first when the owner says the guide is
wrong**. `Route.lua` is generated by `tools/road-to-60/` (`route.py` is the
step data; `fix.py` orders prerequisites; `lua.py` writes the Lua table;
`md.py` the doc; `audit.py` checks against Questie's blacklist and Forever
content phases). The scripts read the Questie addon's Forever database files
from a copy of the PC's `Interface\AddOns\Questie\Database\` (paths at the
top of `qlib.py`/`audit.py`; point them at your copy). `walk.py` builds the
"Do this, in order" lines, `why.py` holds each step's reason, `tab.py` writes
the doc's step-by-step tab, `route_head.lua`/`route_tail.lua` wrap the data
(the tail is the window code). **Not included:** the pickled QuestieDB
caches the scripts load (`qdb.pkl`, `items.pkl`) and `done.txt` (completed
quest IDs from SavedVariables). Rebuild them from the Questie/QuestieDB
Forever database files and `AskQuestDB` before running. Edit `route.py`,
then regenerate; don't hand-edit the big table in Route.lua.

### !QuietErrors (`/errors`)
Replaces the Lua error handler and keeps errors in a list instead of popping
them up. Touches no Blizzard frame.

**`Effects.lua` is shared:** `addons/AskAH/Effects.lua` and
`addons/AskQuest/Effects.lua` must stay byte-identical. Edit one, copy to the other.

## How the AH feed and sync work

1. `.github/workflows/feed.yml` runs every 5 minutes on GitHub Actions (each
   run loops ~5.5 h then re-dispatches itself; a 3-hourly cron restarts a
   broken chain). Secrets: `BLIZZARD_CLIENT_ID`, `BLIZZARD_CLIENT_SECRET`.
   Variables: `REGION` (us), `FEED_GROUP`, `TZ` (America/New_York).
2. `feed-once.sh` restores state from the `data` branch, writes a temp
   `config.json` from secrets, runs `AskAHFeed.ps1` (Blizzard
   `dynamic-forever` auction snapshots -> prices, sell rates, "did my auction
   sell") then `AskStatic.ps1` (`static-forever` game data when the build
   changes, Classic Era `classic1x` as fallback), and force-publishes to `data`
   only if something changed.
3. On the PC, `Sync.ps1` (scheduled task, hidden, every 5 min + at logon via
   `Install-Sync.cmd`) downloads `FeedData.lua`/`BlizzData.lua`/`BlizzQuests.lua`
   from `data` into the addon folders and uploads the owner's auction IDs
   (from SavedVariables) to the `pc` branch.
4. Addons can't use the network. New data loads in game only on `/reload` or login.

Scripts must run in both Windows PowerShell 5.1 (PC) and `pwsh` on Linux (Actions).

## Data inventory (where every piece of data lives)

| Data | Where | Made by / refreshed |
|---|---|---|
| AH prices, sell rates, "did it sell" | `FeedData.lua` on the `data` branch, synced to `AskAH\FeedData.lua` on the PC | Cloud feed, every 5 min (Blizzard `dynamic-forever` auctions) |
| Items, vendor prices, gear stats, effect text, item sets, recipes | `BlizzData.lua` (`data` branch -> PC); cache JSON in `data:static/` | `AskStatic.ps1` when Blizzard's build changes; Classic Era fallback for items Forever lacks |
| Quest gold/XP/rewards (Blizzard) | `BlizzQuests.lua` (`data` branch -> PC `AskQuest\`) | `AskStatic.ps1`, daily refresh |
| Quest list, levels, zones, popularity | `addons/AskQuest/QuestData.lua` (generated, don't edit) | QuestieDB Forever + cMaNGOS gold; `Live.lua` adds new quests from the installed QuestieDB at load |
| Quest objectives | `addons/AskQuest/Objectives.lua` (generated) | QuestieDB Forever + cMaNGOS |
| Road to 60 steps and walkthroughs | `addons/AskQuest/Route.lua` (generated) | `tools/road-to-60/` from Questie's Forever DB |
| Forever hotfix overrides for quests | `addons/AskQuest/Forever.lua` | Hand-kept from Blizzard hotfix notes |
| Stat weights | `addons/AskAH/Tooltip.lua`, `addons/AskQuest/Reward.lua` (`Weights`) | Hand-kept; log in `notes/forever-balance-log.md` |
| Item-set bonuses the API lacks | `FALLBACK_SETS` in `Effects.lua` | Hand-kept from outof.games Forever pages |
| Profession routes, trainers, recipe sources | `addons/AskAH/Guides.lua`, `ProfTips.lua` | Guide sites cut to Forever-checked steps; see `notes/tailoring-to-mooncloth.md` |
| Gold/leveling guide text, Commerce Authority | `addons/AskAH/Knowledge.lua` | Hand-kept, sources in the file header |
| Prot BiS | `addons/AskAH/BiS.lua`, `notes/prot-bis-plan.md` | Consensus of 7 Forever BiS lists, Dec 10 |
| AV plan | `addons/AskQuest/AV.lua`, `notes/av-farm-plan.md` | Hotfix notes + player reports; tracker records real numbers |
| Quest XP/gold table (early research) | `research/quest-rewards/alliance-quest-rewards.csv` | Nov 17 snapshot, superseded by QuestData/BlizzQuests |
| The owner's character | SavedVariables `AskAH.lua` (`AskAHDB.chars`), `AskQuest.lua` | Written by WoW on `/reload`/logout; read-only for you |

Every source file has a header comment naming its sources and the date
they were read. Keep that up when you change data.

## WoW: Forever specifics and pitfalls learned

- **Forever is not Classic Era.** It's a 1.x-style game on the modern client
  (`## Interface: 16001`, modern APIs like `C_AuctionHouse`, `C_Reputation`,
  `C_QuestLog`) with its own balance. Verify every Classic fact (drop, quest
  reward, recipe, vendor price, stat) against Forever sources before using it.
  Blizzard data: `static-forever` / `dynamic-forever` namespaces; ~3,200 items
  exist only in Classic Era data, and the game's own data wins for those.
- **Price at live listings, not averages.** Use the current lowest real
  listings (latest feed snapshot or the owner's own scan) to price items and
  advice, not a historical or market average.
- **Detect which AH is open by the auctioneer**, not the zone:
  `UnitFactionGroup("npc")` (Alliance/Horde = faction AH; nil/Neutral =
  goblin AH in Booty Bay, Gadgetzan, Everlook). Zone-only detection once saved
  a neutral scan as faction prices. `/askah ahtype` overrides.
- **AH economics (measured on Forever):** cut 5% faction, 15% neutral.
  Deposit = 60% of vendor price (48 h) at both; unstackable items at neutral
  = 300%. Minimum deposit 1c. See `notes/forever-balance-log.md`.
- **Use the newer reputation API:** `C_Reputation.GetNumFactions` /
  `C_Reputation.GetFactionDataByIndex` first, `GetFactionInfo` only as a fallback.
- **Stamina = 15 health** on Forever (hotfix 2026-12-01, was 10). "+N Health"
  counts as N/15 Stamina. Healing/absorbs got +25% on 2026-12-08.
- **Taint:** never replace methods on Blizzard frames (e.g. the AH sell frame's
  `GetDepositAmount`); it blocks the Post button. Use `hooksecurefunc` and
  events only. Open the world map only with `C_Map.OpenWorldMap` (calling
  `OpenWorldMap()`/`WorldMapFrame:SetMapID()` caused combat taint).
- **Stat weights follow hotfixes.** When a Forever hotfix touches warrior,
  stats, armor or enemy damage, update `Tooltip.lua` weights and
  `AskQuest/Reward.lua` `Weights`, and log it in `notes/forever-balance-log.md`.
- **How to verify a fact against Forever (in order):** the owner's own game
  data (SavedVariables `AskAH.lua`: skills, prices, sales, completed quests);
  the Questie and QuestieDB addons' Forever database on the PC (quests,
  givers, prerequisites, coordinates; Questie 1.1.12 as of Dec 9); the
  ForeverDungeonJournal addon on the PC (dungeon loot, Tier 0.5 chain); the
  Blizzard API `static-forever` data (via the feed's `data` branch);
  outof.games/realms/forever and guildorder.com/games/wow_forever (both read
  the Forever client data; item-set pages work); wowforeverdb, wow-forever.gg.
  Wowhead, Icy Veins and Mobalytics usually refuse automated reads.
  Classic Era sources (wowhead classic, classicdb) are only a last resort, and
  must be labelled as such.
- Known Forever differences that bit us: Mooncloth needs Tailoring 230 (not
  250); many quest givers, prerequisites and levels changed (Hyjal chain,
  Shaw's quest needs "A Shaw Deal" first); Eastern Plaguelands, Stormwind
  and Redridge maps were redrawn, so Classic coordinates are wrong there;
  dungeon sets have Forever-only versions (Valor 1682, tank Heroism).
- Good sources: Blizzard WoW: Forever hotfix posts, wowhead.com/forever,
  foreverchanges.pro (data-mined changes), QuestieDB (live quest data),
  community dumps gBlaku/wow-forever-kb and foreverfraddons/forever-db (not yet
  wired in), wago.tools.

## Working rules (keep concurrent edits from clobbering each other)

Several agents (Claude threads, Codex) and the owner may touch the same files.
- Re-read a file right before editing it. Never write a whole file from a copy
  you read earlier; make targeted edits.
- The **live PC install is what runs**. Before editing the repo copy, compare
  with the PC file if you can reach it; if the PC one is newer, start from it.
  When copying to the PC, check the file's modified time hasn't changed since you read it.
- **Open PRs go stale fast.** Several threads work at once. Before opening a
  PR, branch from the latest `main` and copy the current PC files in; don't
  stack PRs on unmerged branches.
- One change = one version bump in that addon's `.toc` (`## Version:`), and a
  README line if behaviour changed.
- Keep a change small and say which files changed. Don't reformat files.
- Never commit secrets. Don't print `config.json` or `sync.json` contents.
- No Lua test harness exists. At least run `luac -p` (Lua 5.1) on changed files
  if available, and ask the owner to `/reload` and check `/errors` or BugSack.

## Install, reload, release

- Install: copy `addons/AskAH` and `addons/AskQuest` (and `addons/!QuietErrors`
  if wanted) into `F:\games\World of Warcraft\_forever_\Interface\AddOns\`.
  Folder must contain the `.toc` directly (`AddOns\AskAH\AskAH.toc`).
- Lua changes load with `/reload`. **New files or `.toc` changes need a full game restart.**
- In game: `/askah`, `/askah help`, `/askah feed`, `/askah blizz`, `/aq`, `/errors`.
- Release zip for another PC: zip the `AskAH` and `AskQuest` folders (with the
  current `FeedData.lua`/`BlizzData.lua`/`BlizzQuests.lua` from the PC or the
  `data` branch, and without `config.json`/`sync.json`/logs/state) plus an
  `INSTALL.txt`. PowerShell: `Compress-Archive -Path AskAH,AskQuest,INSTALL.txt -DestinationPath AskAH-AskQuest-install.zip`.
  The last packaged zip (AskAH 0.14.0) is stale.

## The owner's character (for guide and advice content)

- **Richard**, Gnome **Protection Warrior**, Alliance, **level 56** (Dec 10),
  heading for 60 with the Road to 60 route and the Prot BiS plan (Valor
  pieces -> Tier 0.5). Spec auto-detects (shield = Prot).
- Professions: **Alchemy 291**, **Tailoring 232** (levelling to Mooncloth;
  pattern from Qia, Everlook; ~4-day cooldown; Cenarion Herb Bag needs
  Friendly with Cenarion Circle), **First Aid**, **Cooking** (route to 300).
  The earlier Leatherworking plan was dropped. An alt warrior (level 38,
  Skinning + Mining) also shows up in SavedVariables.
- Reputation goals: **Stormpike Guard** via Alterac Valley (`/aq av`), the
  **Commerce Authority** (Forever faction, Merchant's Favor; Guide tab has
  the route), Cenarion Circle for the herb bag.
- Plays the AH for gold. Prices are usually checked at the Stormwind
  (faction) AH; the neutral AHs sell far less of most things.

## Current state and open items (2026-12-11)

- **Installed and in `addons/`:** AskAH 0.19.3 (full guide view with every
  profession guide in one window, profession route +
  AH shopping list, BiS list, sell-advice fixes, Tailoring route rebuilt for
  Forever, built-in bonuses for item sets the API lacks), AskQuest 0.9.2
  (Road to 60, `/aqcheck`, AV plan and tracker, step-by-step AV guide).
  The quest-log reward scan, the tracker coordinate tags and the Road to 60
  quest-giver check now pause inside battlegrounds and instances (they caused
  lag in 40-player AV); the reward scan retries at most 5 times.
- **Road to 60 walkthroughs** were tested in a simulator only (236 quests,
  no audit issues), not yet in the real game. Fix wrong lines from the
  owner's reports or `/aqcheck`.
- **Boat and zeppelin timers (not started in code; Nauticus not installed
  as of 2026-12-11 04:20 UTC).** Plan: the owner
  installs *Nauticus Classic Resurrected* (CurseForge); then read its files
  in the AddOns folder and feed its live arrive/leave times into
  AskQuest's `Transport.lua` dock markers and banner. Check whether it's
  installed first. Without it, a home-grown timer only learns from rides.
- **QuestieDB quest IDs for the feed (PR 1, open).** `AskStatic.ps1` reads
  `static/questie-ids.txt`, but nothing in `main`'s `feed-once.sh` writes it
  yet. PR 1 adds that; it needs rebasing onto current `main`.
- **PC copy of `AskAH\Feed\AskStatic.ps1` is older** than the repo's (the
  cloud runs the repo copy, so this only matters if the old local feed runs).
- **Item sets 1789-1793** (Season of Discovery leatherworking sets still in
  Forever's recipe list) have no bonus data anywhere; left out on purpose.
- **API access for Codex:** reading data needs no key (public `data`
  branch). Calling Blizzard directly needs the owner's API client: on the PC
  it's already in `AskAH\Feed\config.json`; for Codex in the cloud the owner
  must add `BLIZZARD_CLIENT_ID`/`BLIZZARD_CLIENT_SECRET` to the Codex
  environment's secrets. Never ask for the key in chat or commit it.
- The release zip in the project files (AskAH 0.14.0) is stale; the handoff
  zip (`codex-handoff.zip`) is current.
- `/aqcheck` entries from play: any listed giver means a Route step is wrong;
  fix it in `tools/road-to-60/route.py` with a Forever source, regenerate.
