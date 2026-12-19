# WoW: Forever project inventory for a local model

**Inventory baseline:** 2026-12-11; installed AddOns were rechecked during continuation.  
**Repository:** `E:\documents\ChatGPT\wow addons\askah-feed`  
**Current checkout branch:** `claude/codex-handoff-dec10`  
**Project:** `wow addons`; this conversation is the project hub.

This is an index and working handoff, not a claim that the entire game has been
exhaustively scraped. Use the linked source files and current Forever sources
for each new request. Refresh version/state details before acting: the working
tree has uncommitted parallel changes, and some handoff prose still reflects
older versions.

## Start here

1. [`AGENTS.md`](../../AGENTS.md) is the main agent instruction and source map.
2. [`docs/API.md`](../../docs/API.md) describes the public data branch, Blizzard
   namespaces/endpoints, feed path, and secret boundaries. Use the no-key public
   data path first. **Never open or print credential/sync files.**
3. [`notes/codex-work-handout.md`](../../notes/codex-work-handout.md) records
   workstream ownership, guide standards, shared constraints and the current
   Prot Warrior research source log.
4. [`README.md`](../../README.md) summarizes the repo and feed lifecycle.
5. Use [`docs/Prot-Warrior-BiS.md`](../../docs/Prot-Warrior-BiS.md),
   [`reports/Warrior-PvP-Second-Spec.md`](../../reports/Warrior-PvP-Second-Spec.md),
   and the plans in `notes/` for the current character/build context; verify
   that their dated facts are still current before making a recommendation.

## Project structure and data flow

| Location | Purpose / continuation notes |
|---|---|
| `addons/AskAH/` | Installed-source mirror for AskAH: AH/vendor/profit advice, item/spec comparisons, effects, guides, professions, Full guide window and purchase workflow. Main files include `Tooltip.lua`, `Effects.lua`, `SellAdvice.lua`, `Deals.lua`, `Data.lua`, `Blizz.lua`, `Guides.lua`, `BiS.lua`, `Shop.lua`, `UI.lua`. |
| `addons/AskQuest/` | Installed-source mirror for AskQuest: quest chart/rewards/chains, Forever overlays, AV tracker/guide, Road to 60, coordinates, transport markers. `QuestData.lua`, `Objectives.lua`, and `Route.lua` are generated; edit their generators/data sources instead of hand-editing generated tables. |
| `addons/!QuietErrors/` | Optional error-list addon. The owner currently has BugGrabber/BugSack; this addon is noted as not installed. |
| `AskAH/Feed/` and `.github/` | Separate source copies/scripts for the public auction/game-data feed. `AskAH/Feed/AskStatic.ps1` and `addons/AskAH/Feed/AskStatic.ps1` must remain identical. Do not change feed cadence, remote settings or the scheduled PC sync unless explicitly requested. |
| `data` branch (remote) | Public, no-key outputs: `FeedData.lua`, `BlizzData.lua`, `BlizzQuests.lua`, and static JSON. These are generated from Blizzard Forever APIs; this is the normal starting point for item, recipe, quest reward and market facts. |
| `pc` branch (remote) | Owner-specific house group/realm/auction IDs. Keep private identifiers out of reports. |
| `tools/road-to-60/` | Generates `Route.lua` and the Road to 60 doc from Questie Forever data. `route.py` is the editable route source; `audit.py`/`fix.py` check ordering/phases. It expects a local Questie DB copy and generated caches not shipped in the repo. |
| `tools/av-guide/` | Generates the AV guide. Scripts/tests contain old sandbox paths; do not assume they run as-is. The owner currently asked not to run tests unless explicitly requested. |
| `research/forever-reference/` | Reusable model-oriented source/inventory notes. Keep findings dated, linked and confidence-labeled. |

Feed flow: GitHub Actions runs the public feed scripts against `dynamic-forever`
and `static-forever`, publishes generated output to the `data` branch, and the
PC sync task downloads that output into the addon folders. The game itself does
not access the network; it reads addon Lua at login or `/reload`.

## Current checkout and installed-copy caveats

- Current checkout is on `claude/codex-handoff-dec10` and is **dirty**. On
  inventory, modified paths included the AskAH/AskQuest source and docs, the
  agent instructions, Prot BiS notes, plus new guide/report files. Read `git
  status --short` immediately before editing. Do not reset or overwrite another
  workstream's changes.
- The working-copy TOCs currently identify AskAH **0.19.9** and AskQuest
  **0.9.10**. A read-only check of the live AddOns folder found AskAH **0.20.2**,
  AskQuest **0.9.18**, and AskPvP **0.6.7** installed. The checkout is behind
  the game. It has no AskPvP folder; do not copy this older checkout over the
  installed addons or claim it contains the live fixes.
- AskAH's installed 0.20.0+ gear scoring uses WoWSims Forever weights for
  Arms and Fury from level 50, with PvP/PvE modes, hit-value falloff, weapon
  skill damage penalties, and a level-58+ Protection score. It detects the
  active talent tree and can show both dual-spec builds. Proc and Weaponmaster
  effects are modeled separately and are not covered by the README's item-swap
  simulation validation. Treat the PvP survival weighting as a design choice,
  not a sim output.
- AskQuest's installed tree has dedicated **BiSGuide.lua** and **HyjalGuide.lua**
  step-by-step guides in addition to the Road to 60 and AV guides. The Hyjal
  guide opens with `/aq hyjal`; the BiS guide with `/aq bis`. AskAH's full
  Guides picker is present in the installed `Shop.lua`, with a one-click
  minimize/restore control and the unified guide list.
- AskPvP is a separate installed addon. Its `/pvp` window combines honor/set
  planning with battleground guides and measured capture/flag/win timers. Its
  daily tracking retains the most recent 60 days. Keep it separate from
  AskQuest and AskAH when syncing or diagnosing load errors.
- The latest dated character snapshot in the Claude project chat was saved
  after a `/reload` at level 59, with a two-handed mace skill of 91. These are
  historical SavedVariables observations, not live state; refresh after a
  new `/reload` before character-specific recommendations.
- Game install: `F:\games\World of Warcraft\_forever_\Interface\AddOns`;
  it is outside the repo and may be outside the current write sandbox. Treat
  the repo as the source of work. Only install after a permitted/approved write,
  compare destination timestamps first, and preserve a rollback copy.
- The AskQuest reputation-tooltip attempts initially targeted the retired
  `ReputationWatchBar` global, which explains why the owner saw no tooltip:
  Forever now uses `StatusTrackingBarManager`. Current `AV.lua` finds the
  reputation bar via `barContainers` and `StatusTrackingBarInfo.BarsEnum`, with
  the old global as a fallback, then attaches a transparent hover layer to
  that frame. Its detailed tooltip shows localized standing, total rep,
  current-rank points and percentage, and points remaining to the next rank;
  Exalted is handled as the cap. The installed file has a timestamped backup
  and matches the workspace SHA256. The owner needs `/reload` and must confirm
  it in game. No validation is recorded yet.
- Questie’s AV hitch was previously investigated. The owner reverted the
  experimental Questie marker changes and confirmed the original markers were
  back. A new marker-preserving, batched work copy exists separately under
  `Questie-AV-review/` but was not installed; do not apply it without review.

## Workstreams and durable product requirements

The Claude handout established parallel, writable workstreams. Delegate a
task to its owner and coordinate before touching overlapping files:

- **Guide/quest data:** Prot Warrior BiS, item-by-item farm route, leveling,
  prerequisites, Forever-specific source checks. Coordinate with AskAH on
  display/integration files.
- **AskAH UI/AH:** one-click entry to the complete guide picker, a single
  minimap-menu entry named “Guides,” and a visible one-click minimize/restore
  button while playing. Keep live AskQuest checklist behavior: completion
  ticks, XP/rep progress, map pins and AV tracking.
- **AskPvP:** separate honor pacing, gear-set planning and battleground timers;
  do not merge this feature into AskAH or AskQuest without the owner's request.
- **Standalone Warrior PvP research:** separate report, not addon content.
  Compare the second-spec options for a level-55 Alliance Prot Warrior through
  60, distinguishing leaderboard evidence, ordinary-player builds, guide
  advice and anecdote.
- **Questie AV performance:** preserve all desired map markers while avoiding
  the map-open hitch; no UI takeover. The previous optimization was reverted
  at the owner's request; any new patch must be reviewed and explicitly tested
  in-game by the owner.

Future guides should use Road to 60 and AV as the model: actionable steps,
sequence, prerequisites, coordinates/NPCs where known, explanations for
optional steps, automatic progress where game data permits, and a minimizable
live checklist. Do not convert them into read-only text or silently replace the
current format.

## Owner context and interaction preferences

- The owner plays WoW: Forever as an Alliance Protection Warrior and asks
  character-specific questions. Older handoff says Richard, Gnome, level 56;
  a later PvP request says level 55. **Treat level, gear, skills and completed
  quests as stale; read relevant SavedVariables or ask only if the answer
  requires it.** Never echo account IDs or unrelated private details.
- Professions historically recorded: Alchemy 291, Tailoring 232, First Aid,
  Cooking; verify current skills before advice.
- Accuracy is the main priority. Prefer Forever API/client/QuestieDB data,
  Blizzard hotfixes, server-observed drops, then Forever-specific community
  sources. Label Classic-derived source/loot assumptions and player reports.
- For quick gameplay questions, answer the immediate question first, using the
  context already given (especially location/BG/class). Keep answers short;
  reserve extensive sourcing/detail for guides and reports.
- The owner explicitly does not want computer control. Use source inspection,
  APIs and normal web search; do not manipulate the game/desktop UI.
- The owner asked for questions in an agent's workstream to be handled by that
  workstream, and for agents to coordinate on overlapping tasks.
- The owner previously instructed not to run tests unless requested. This
  conflicts with older `AGENTS.md` guidance to compile/test changes; follow the
  current explicit no-tests instruction unless the owner asks to test.

## Evidence and uncertainty policy

Recommended source order:

1. Blizzard Forever hotfixes, live Forever API output and the public feed output.
2. Forever client records and Questie/QuestieDB Forever data; verify live in
   game when a crucial quest giver, prerequisite or marker remains uncertain.
3. Forever-specific DBs and guides (The Forever Era, ForeverDB, Wowhead Forever,
   Forever Dungeon Journal, WOWBIS, etc.), with each site's limits documented.
4. Player reports/forums/socials and raid-log observations as anecdotal or
   sampled evidence, never proof of a complete drop table or causal result.
5. Classic Era data only to discover candidates when Forever lacks data. Label
   every such source/claim as Classic-derived and unconfirmed for Forever.

For an item, separate item existence/stats/effect data from where it drops:
Forever API presence proves the item record, not the loot source. For quests,
distinguish server data, QuestieDB route data, game-observed prerequisites and
old Classic chain assumptions. Keep URLs, access date, supported claim and
confidence with every source. New patches change frequently; refresh dates.

## Safety and consistency constraints

- Never read out or include `config.json`, `sync.json`, tokens, OAuth material,
  secrets, `sync-state.json`, logs, private `state/` or `static/` files. Use
  `.example.json` templates and public data-branch outputs instead.
- Do not edit `AskAH/Feed/config.json` or feed schedules/remote variables as
  part of addon features. The feed appears operational.
- Do not overwrite SavedVariables while WoW is running; for personalization,
  read the relevant fields only and don't include account IDs in the handoff.
- Keep duplicated AskAH/AskQuest `Effects.lua` files byte-identical.
- Keep root `AskAH/Feed/AskStatic.ps1` identical to the addon copy.
- Record current source dates and uncertainty in docs/notes. Avoid stating
  Classic facts as Forever facts.

## Outstanding items to verify before work

See the dated list in `AGENTS.md` (`Current state and open items`) and the
handout for the latest task status. They mention: Nauticus-based boat/zeppelin
timers not started; QuestieDB feed ID generation PR needing rebasing; older PC
copy of `AskStatic.ps1`; missing set bonuses 1789–1793 intentionally omitted;
`/aqcheck` may expose route mistakes; Road to 60 simulator results are not
real-game validation. These statuses may now be stale; check before resuming.

The related Codex chats currently include the project hub and separate PvP
research; an older shield research chat remained under another project and may
need the owner to move it in the sidebar. Do not block a game question on chat
organization.
