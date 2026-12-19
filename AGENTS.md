# AGENTS.md: how to work on the owner's WoW: Forever addons

For every coding agent on this project (Codex, Claude, others). Read all of it
before changing anything. Last updated **2026-12-19** by Claude.

This exact file lives in two places; keep them identical:
- `E:\documents\ChatGPT\wow addons\askah-feed\AGENTS.md` (git repo `pwoo32/askah-feed`)
- `F:\games\World of Warcraft\_forever_\Interface\AddOns\AGENTS.md` (live install)

`E:\documents\ChatGPT\wow addons\AGENTS.md` is a short pointer to this file.
More detail: `docs/API.md` (APIs, data URLs, credentials) and
`research/forever-reference/README.md` (Forever source map) in the repo.

## 1. The owner and how to talk to them

- **Wrong in-game info is what frustrates the owner most.** Every fact an addon
  or a reply shows (quest giver, prerequisite, level, drop source, recipe
  skill, vendor, price, set bonus, capture time) must be checked against
  **WoW: Forever** data, not Classic Era memory or Classic guides. If you can't
  verify it, mark it unverified in the code (`warn=` in Route.lua, `-- approx`
  comments) and say so in the reply. Never present a guess as fact.
- When there's a choice, pick the most accurate option over speed or
  convenience, and say what you picked.
- Replies: plain, short sentences. First line is the result or the answer.
  Then only what the owner must know or do, with exact in-game steps
  (`/reload`, the slash command to type). No walls of text, no jargon.
- Quick in-game questions: answer the question first, briefly, using what the
  owner already told you (class, level, faction, zone, battleground). Don't
  ask them to re-confirm facts they gave. Save long sourced detail for guides.
- An ability that won't fire: check the action-bar entry first (right spell,
  current rank, stale button or macro) before theories about rage, stance,
  range or bugs.
- Be honest about what you can see. The cloud feed reads game data and
  auctions; it can't see the live character, action bars or combat. Saved
  data is only as fresh as the last `/reload` or logout.
- Don't take over or screenshot the owner's desktop or game unless they ask.
  Use addon source, SavedVariables, APIs and web research.

## 2. How work is done here (follow every step)

1. **Look outside first.** Before building any feature, search for outside
   data sources, official or community APIs, existing addons and the newest
   WoW: Forever info (hotfixes land almost daily). If a better option exists,
   tell the owner up front, even if it needs setup from them. Examples:
   Nauticus for boat times instead of a home-grown timer; QuestieDB read live
   instead of a bundled snapshot; WoWSims Forever runs for gear weights.
2. **Forever data, never Classic.** See section 7 for the order of sources.
3. **Check the real character before recommending.** Read SavedVariables
   (`AskAH.lua`: class, level, professions and skill, rep, gear, bags and
   bank, completed quests, AH prices) and confirm each requirement (skill,
   reputation, level, class, quest prerequisites) is met, or say what's
   missing. Example: the Cenarion Herb Bag needs Tailoring 230 and Friendly
   with Cenarion Circle; say both.
4. **Guides are written for a child.** Step by step: "Go to X (zone x, y).
   Talk to Y and accept A, B, C. Kill Z around (x, y) until you have N. Go
   back to Y and turn in." Each guide exists as a doc and inside the addon
   (window + map pins) with the same content, ticking itself off from the
   completed-quest list.
5. **Test what you can, and say what wasn't tested.** Syntax-check every
   changed Lua file under Lua 5.1, run logic with stubs or a simulator where
   possible, and write "not tested in the real game" when that's true. Ask the
   owner to `/reload` and report BugSack errors or `/aqcheck` entries.
6. **Install, then report.** Back up, copy the changed files into the live
   AddOns folder, bump the `.toc` version, then reply with the new version and
   what to type in game.
7. **Ask before anything that can't be undone:** merging or closing PRs,
   deleting files, force-pushing, changing the live feed's schedule, secrets
   or the `data`/`pc` branches. Editing files, opening a PR and installing an
   addon update with a backup are fine without asking.
8. **Keep notes.** Plans and decisions go in `notes/` in the repo.
   Hotfix-driven stat-weight changes go in `notes/forever-balance-log.md`.

## 3. Where the truth is (important: the repo is behind)

**The live PC install is the source of truth.** Claude threads have been
editing the AddOns folder directly since Dec 11, so the repo is stale:

| Addon | Live PC (Dec 19) | Repo branch `claude/codex-handoff-dec10` | `main` |
|---|---|---|---|
| AskAH | 0.20.2 | 0.19.3 | older (Dec 9) |
| AskQuest | 0.9.18 | 0.9.2 | older |
| AskPvP | 0.6.7 | not in repo | not in repo |

Before editing code: start from the PC file, not the repo copy. Before a PR:
branch from the latest `main`, copy the current PC files into `addons/`, and
say in the PR that it syncs the PC. Never copy repo files over newer PC files.

Paths on the PC (Windows 11, PowerShell 5.1):
- Game: `F:\games\World of Warcraft\_forever_\`
- Addons: `...\_forever_\Interface\AddOns\` (`AskAH`, `AskQuest`, `AskPvP`)
- Backups: `...\Interface\AddOns\AskAH-backups\` (e.g. `Shop.lua.0.20.1.bak`).
  This folder has no `.toc`, so the game ignores it.
- SavedVariables (account-wide): `...\_forever_\WTF\Account\<ACCOUNT>\SavedVariables\`
  `AskAH.lua`, `AskQuest.lua`, `AskPvP.lua`. WoW writes them on `/reload` or
  logout. **Read-only for agents.** Never write them while the game runs.
- Codex workspace: `E:\documents\ChatGPT\wow addons\`. The repo checkout is
  `askah-feed\` (branch `claude/codex-handoff-dec10`, with uncommitted work).
  The workspace folder itself is an empty git repo; don't commit there.

## 4. The addons (all `## Interface: 16001`, author Philip Woo)

Load order is the `.toc` order. A new file or any `.toc` change needs a full
game restart; Lua edits load with `/reload`.

### AskAH (`/askah`)
Gold and gear tooltip helper. Hover an item: AH price, vendor price,
auction-it / vendor-it / keep-it after cut and deposit, and for gear "can you
wear it" and "is it an upgrade" scored for your spec. Also a deals window,
sales and flip tracking, deposits at risk, a Guide tab and a Full guide window.
- `Core.lua` slash commands, AH hook. `Options.lua` settings. `UI.lua`, `Style.lua`.
- `Data.lua` reads live game data into `AskAHDB` (AH scans with
  `C_AuctionHouse.ReplicateItems`, character, bags, bank, reputations).
  `Data.DetectAH()` picks faction vs neutral AH.
- `Tooltip.lua` the main feature. `Effects.lua` values Equip/Use/Chance-on-hit
  and set bonuses (`FALLBACK_SETS` for sets the API lacks).
- `SimData.lua` (generated from WoWSims Forever runs) + `SimScore.lua`: gear
  weights for Arms / Fury / Fury 2H, PvE and PvP profiles, with hit, crit and
  weapon-skill curves (0.20.0). What the sim can't see is added and labelled.
- `SellAdvice.lua` AH-or-vendor math. `Deals.lua` deals window. `Flips.lua`
  records what deals really earned and real vendor payouts. `Sales.lua`,
  `Deposits.lua`.
- `Feed.lua` merges `FeedData.lua` (cloud AH snapshots). `Blizz.lua` reads
  `BlizzData.lua` (items, stats, sets, recipes, vendor prices). Both data
  files are generated; never hand-edit them.
- `Professions.lua`, `ProfTips.lua`, `Guides.lua` profession routes.
  `Knowledge.lua` Guide tab text. `BiS.lua` Prot pre-raid BiS. `Shop.lua` the
  Full guide window (`/askah route [profession]`) with an AH shopping list.
  Buying only starts from the player's click on Buy; never call the AH
  frame's own code.
- Sell rule: under 35% chance to sell per listing at the best AH, vendor it
  unless one listing beats the vendor by half again (`LONG_SHOT`).

### AskQuest (`/aq`)
Best quest here / most gold / most XP, reward and worth-it panel, chains into
dungeons, coordinates, boat markers, Questie tracker coordinates.
- `Core.lua` question parsing and ranking. `Reward.lua` reward value (reuses
  AskAH prices and spec; has its own `Weights`).
- Generated, **don't hand-edit**: `QuestData.lua`, `Objectives.lua`,
  `Route.lua` (from `tools/road-to-60/`), `AVGuide.lua` (from
  `tools/av-guide/`), `BlizzQuests.lua` (feed).
- `Live.lua` reads installed QuestieDB at load. `Forever.lua` hand-kept
  hotfix overrides. `Chain.lua`, `Guide.lua`, `AV.lua` (AV rep plan and match
  tracker), `BiSGuide.lua`, `HyjalGuide.lua`, `Hooks.lua`, `Coords.lua`,
  `TrackerCoords.lua`, `Transport.lua`, `QuestieTip.lua`, `Minimap.lua`,
  `Blocked.lua` (names the addon behind "action blocked" errors).
- Road to 60 (`/aq 60`, `/aq next`, `/aqcheck`): edit
  `tools/road-to-60/route.py`, regenerate, never hand-edit the table.
  `/aqcheck` lists givers who didn't offer an expected quest: **read it first
  when the owner says a guide is wrong.**
- Reward scan, tracker tags and the giver check pause in battlegrounds and
  instances (they lagged 40-player AV). Keep it that way.

### AskPvP (`/pvp`, minimap button)
Honor pace and PvP set plan, battleground guides, capture / flag / win timers.
- `Honor.lua`: honor (currency 1792, cap from `maxQuantity`), rank = renown
  of major faction 2800 via `C_MajorFactions`, Marks of Honor (AV 20560,
  AB 20559, WSG 20558, Darkspear Islands 274895), BG reps (Stormpike 730,
  League of Arathor 509, Silverwing 890, Theramore 2799). The classic
  `GetPVP*`/`UnitPVPRank` calls return nothing on Forever.
- `Timers.lua`: gate countdown, capture bars from `C_AreaPoiInfo` icons
  (Forever: AB and Darkspear Islands 60 s, AV 5 min), win clock, queue time.
  Joined mid-capture with no game value: show "taking", never a guessed time.
- `Guide.lua`: how each Forever battleground is won, the Alliance plan, the
  Arms warrior's job. `Minimap.lua`, `Style.lua`.

### Shared rule
`AskAH\Effects.lua` and `AskQuest\Effects.lua` must stay byte-identical.
Edit one, copy to the other, compare hashes.

### Not ours
Questie, QuestieDB, ForeverDungeonJournal, LayerSwap, SpecKeeper, Bagnon,
BetterBlizz*, InFlight, BugGrabber/BugSack and the rest are third-party. Read
them as data sources; don't edit them. `!QuietErrors` is in the repo but not
installed.

## 5. Data pipeline

1. `.github/workflows/feed.yml` (repo `pwoo32/askah-feed`) runs every 5 min on
   GitHub Actions: `feed-once.sh` runs `AskAH/Feed/AskAHFeed.ps1` (Blizzard
   `dynamic-forever` auctions: prices, sell rates, "did my auction sell") then
   `AskAH/Feed/AskStatic.ps1` (`static-forever` game data when the build
   changes, Classic Era `classic1x` as fallback), and publishes to the `data`
   branch only when something changed.
2. On the PC, `AskAH\Feed\Sync.ps1` (scheduled task every 5 min) downloads
   `FeedData.lua`, `BlizzData.lua`, `BlizzQuests.lua` from `data` and uploads
   the owner's auction IDs to the `pc` branch.
3. Addons can't use the network. New data loads only on `/reload` or login.
4. Root `AskAH/Feed/AskStatic.ps1` (cloud) and `addons/AskAH/Feed/AskStatic.ps1`
   must stay identical. Scripts must run in PowerShell 5.1 and `pwsh` on Linux.

| Data | Where | Refreshed by |
|---|---|---|
| AH prices, sell rates | `FeedData.lua` (`data` branch -> PC) | Cloud feed, 5 min |
| Items, vendor prices, stats, effects, sets, recipes | `BlizzData.lua` | `AskStatic.ps1` on build change |
| Quest gold/XP/rewards | `BlizzQuests.lua` | `AskStatic.ps1`, daily |
| Quest list, objectives | `QuestData.lua`, `Objectives.lua` | QuestieDB Forever + cMaNGOS gold |
| Road to 60 / AV guide | `Route.lua`, `AVGuide.lua` | `tools/` generators |
| Hotfix quest overrides | `AskQuest\Forever.lua` | Hand-kept |
| Stat weights | `Tooltip.lua`, `SimData.lua`, `Reward.lua` | Sims + hand-kept, logged in `notes/forever-balance-log.md` |
| The character | SavedVariables | WoW, on `/reload` or logout |

Every source file has a header naming its sources and the date read. Keep it
up to date when you change data.

## 6. WoW: Forever facts and pitfalls

- Forever is a 1.x-style game on the modern client (Interface 16001, client
  1.60.x): modern APIs (`C_AuctionHouse`, `C_Reputation`, `C_QuestLog`,
  `C_CurrencyInfo`, `C_MajorFactions`) with its own balance and content
  (Darkspear Islands battleground, Commerce Authority, Tier 0.5 via Deliana,
  Forever-only set versions such as Valor 1682).
- In battlegrounds some values are secret: check `issecretvalue` before
  reading or comparing, or the addon errors.
- **Price at live listings** (latest feed snapshot or the owner's scan), not
  averages. AH cut: 5% faction, 15% neutral. Deposit: 60% of vendor price
  (48 h); unstackables at neutral 300%. Detect the AH by the auctioneer
  (`UnitFactionGroup("npc")`), not the zone.
- Use `C_Reputation.GetNumFactions` / `GetFactionDataByIndex` first.
- Stamina = 15 health (hotfix 2026-12-01). Healing and absorbs +25%
  (2026-12-08). Warrior changes on Dec 15. When a hotfix touches warriors,
  stats, armor or enemy damage, update weights and log it.
- **Taint:** never replace methods on Blizzard frames; use `hooksecurefunc`
  and events. Open the map only with `C_Map.OpenWorldMap`.
- Known differences that bit us: Mooncloth needs Tailoring 230; many quest
  givers, prerequisites and levels changed (Hyjal chain; Shaw's quest needs
  "A Shaw Deal"); Eastern Plaguelands, Stormwind and Redridge maps were
  redrawn so Classic coordinates are wrong there.

## 7. How to verify a fact (in this order)

1. The owner's own game data (SavedVariables: skills, prices, sales,
   completed quests) and what they saw in game.
2. Forever addon databases on the PC: Questie / QuestieDB (quests, givers,
   prerequisites, coordinates), ForeverDungeonJournal (dungeon loot, Tier 0.5).
3. Blizzard API `static-forever` / `dynamic-forever` (via the `data` branch).
4. Forever sites that read the client data: outof.games/realms/forever,
   guildorder.com/games/wow_forever, wowforeverdb, wow-forever.gg,
   foreverchanges.pro, wago.tools; Blizzard WoW: Forever hotfix posts.
   Wowhead, Icy Veins, Mobalytics often block automated reads.
5. Classic Era sources only as a last resort, labelled
   "Classic-derived, unverified on Forever".

## 8. Working rules with other agents

Claude threads and Codex may edit the same files, sometimes the same day.
- Re-read a file right before editing it. Make targeted edits; never write a
  whole file from an old copy. Don't reformat files.
- Before copying into AddOns, check the file's modified time hasn't changed
  since you read it. If it has, someone else edited it: merge, don't overwrite.
- Back up the file you replace into `AddOns\AskAH-backups\` as
  `<file>.<old version>.bak`.
- One change = one `## Version:` bump in that addon's `.toc`, plus a README
  line if behaviour changed. Say which files changed.
- Lua check: there is no Lua on the PC (Dec 19). Use a Lua 5.1 `luac -p` or
  `loadstring` check where you have one (a sandbox, or ask the owner before
  installing Lua). Never skip saying what wasn't checked.
- Secrets: never read out, copy or commit `AskAH\Feed\config.json`
  (Blizzard API keys), `sync.json` (GitHub token), `sync-state.json`, logs,
  `state/`, `static/`, `~/.codex/auth.json`, or account IDs. Calling Blizzard
  directly uses the keys already on the PC through the scripts; never ask for
  them in chat.
- Git: commit to a branch, never push to `main`, `data` or `pc` directly.
  Open PRs go stale fast: branch from the latest `main`. Ask before merging.

## 9. The owner's character

- **Richard**, Gnome Warrior, Alliance, **level 60** (Dec 19). Prot tank for
  PvE (pre-raid BiS, Valor -> Tier 0.5) and Arms for PvP (AskPvP, honor and
  the Premier Plate set). Spec auto-detects (shield = Prot).
- Professions (last confirmed Dec 10, re-check SavedVariables): Alchemy,
  Tailoring (to Mooncloth, pattern from Qia in Everlook), First Aid, Cooking.
  An alt warrior with Skinning + Mining also appears in saved data.
- Rep goals: Stormpike Guard (AV), Commerce Authority, Cenarion Circle.
- Plays the AH for gold, mostly at the Stormwind (faction) AH.

## 10. Open items (Dec 19)

- Sync the repo with the live PC (AskAH 0.20.2, AskQuest 0.9.18, AskPvP
  0.6.7 not yet in git). Ask the owner before opening that PR.
- Boat and zeppelin times: plan is to read Nauticus (not installed as of
  Dec 19; InFlight is). Check before building a home-grown timer.
- Road to 60 and AV walkthroughs were simulator-tested only; fix from
  `/aqcheck` and the owner's reports.
- Item sets 1789-1793 (Season of Discovery leftovers) have no bonus data;
  left out on purpose.

## 11. In game

`/reload`, `/askah`, `/askah help`, `/askah route`, `/askah feed`,
`/aq`, `/aq 60`, `/aq next`, `/aq av`, `/aqcheck`, `/pvp`. Errors show in
BugSack.
