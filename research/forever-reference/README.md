# WoW: Forever — Start Here for Any Model

**Snapshot date:** 2026-12-11  
**Workspace:** `E:\documents\ChatGPT\wow addons`  
**Working repository:** `E:\documents\ChatGPT\wow addons\askah-feed`  
**Current branch:** `claude/codex-handoff-dec10` (check `git status` before editing; worktree is shared and already contains other changes)

This is the portable entry point for another model continuing WoW: Forever questions or addon work. It is a maintained map and workflow, not a copy of the entire game database. Use current data sources for each specific question; the world, auction snapshots, client build, and guides change.

## Load these files first

1. [`../../AGENTS.md`](../../AGENTS.md) — owner preferences, coding rules, repo map, installed paths, open work and security boundaries.
2. [`project-inventory.md`](project-inventory.md) — current project/addon status, workstreams, owner context, uncertainty rules and known gaps.
3. [`api-data.md`](api-data.md) — Blizzard/Forever API behavior, local feed artifacts, endpoint map, and safe data retrieval.
4. [`web-sources.md`](web-sources.md) — current official, Forever-specific, guide, addon-code, forum and social source directory with evidence labels.
5. [`../../docs/API.md`](../../docs/API.md) — operational detail and keyless public feed URLs. Never open credential or sync files.
6. For the active subject, read the matching addon code, guide, source log or report linked in the inventory. Do not assume this dated snapshot is still current.

## Prompt block for a local model

> You are helping with this owner's WoW: Forever game and the AskAH/AskQuest addons. Read `AGENTS.md` and `research/forever-reference/README.md` before acting. The owner values correct, Forever-specific answers above speed. Do not substitute Classic knowledge without labeling it as unverified. For quick gameplay questions, answer directly and briefly using context already given (character, level, faction, location, battleground). For detailed guides or research, be thorough, step-by-step, and cite claim-level sources. Use current in-game data, Blizzard Forever API/feed outputs, matching Forever client/QuestieDB data, and current Forever-specific sources; distinguish observed facts from guides, imported Classic data, and anecdotes. If the owner says the UI behaved differently, treat that as evidence and fix the diagnosis. Do not control or inspect the desktop/game UI. Do not read, print, copy, or commit credentials, tokens, private sync/state/log data. Preserve the working tree and coordinate by the task ownership in the handout. Never change feed schedules/remote settings casually. Syntax-check changed Lua and test logic where you can (see AGENTS.md section 2); state what was not game-verified. If the exact fact is uncertain, say what is known and what still needs checking instead of guessing.

## How to answer “what is best?”

- First identify the actual situation: WoW: Forever build, character level/spec/faction, current gear/skills/reputation, PvP vs PvE, solo vs premade, budget and AH region when relevant. Use fresh SavedVariables or ask only for information needed to answer; never expose account identifiers.
- Separate **what the item/quest/recipe is** from **where/how it is obtainable**. An API item record does not prove a Forever drop, vendor, recipe trainer, quest prerequisite, or current availability.
- Prefer exact Forever client/API/QuestieDB data and current in-game observation. Check Blizzard hotfixes for recent changes. Use Forever databases and guides as corroboration, recording build/date and stated caveats.
- Treat forum/social posts, auction snapshots, leaderboard samples and loot logs as dated, biased observations. Do not turn a few posts into measured “consensus.”
- Treat Classic Era data only as a lead when Forever data is missing. Label every such claim `Classic-derived / unverified on Forever` until corroborated.
- For gear, include proc/on-use/set effects when available and make the assumptions visible. A stat score, simulator, leaderboard, and popularity sample answer different questions.
- For recipes and professions, verify the player's current skill and completed steps before recommending a skill-up; keep leveling advice separate from a buy/craft-for-profit comparison.

## Data layers at a glance

| Need | Best starting point | What it does not prove |
|---|---|---|
| Auction price/liquidity | Public `data` branch `FeedData.lua` / static house snapshots; note region, house group and timestamp | Another realm/faction's live price; current sale probability outside the snapshot model |
| Item stats, item effects, recipes and sets | `BlizzData.lua` / JSON from `static-forever`; then Forever client/community cross-check | A loot source or acquisition route; full tooltip/effect behavior when the record is incomplete |
| Quest reward XP/gold/items | `BlizzQuests.lua` from `static-forever` | Full route/prerequisite/objective/coordinates; use matching QuestieDB and in-game log |
| Quest givers/objectives/coordinates and route graph | Current Forever Questie/QuestieDB data, generated AskQuest data and in-game confirmation | Accuracy of an older Questie export or Classic-derived relation |
| Dungeon drops/Tier 0.5 | Current ForeverDungeonJournal/client observations and dated Forever logs | Complete loot tables or rates from one observed drop |
| Balance, recipes, server-side rule changes | Current official WoW: Forever hotfix page | Unlisted mechanics or undocumented implementation details |
| Current community builds and gear | Dated guides, sampled leaderboards, raid/loot submissions and forums | Representative prevalence, causal win rates, or a guaranteed personal best |
| Blizzard API integration | `docs/API.md`, `api-data.md`, the existing feed scripts and public snapshots | That an undocumented Forever namespace will remain stable; don't expose API client secrets |

The repo's data branch is public and is normally the no-key route. `static-forever` is an observed Blizzard API namespace used by this project; it is not fully documented by Blizzard. `static-classic1x` is only a fallback for missing records and must retain Classic provenance. The addon itself cannot make network requests; data arrives via generated Lua and syncs on login or `/reload`.

## Project map and task ownership

- **AskAH (`addons/AskAH/`)**: item/AH/vendor advice, profitability, gear comparisons/effects, professions, and guide windows. Key files: `Tooltip.lua`, `Effects.lua`, `SellAdvice.lua`, `Deals.lua`, `Data.lua`, `Blizz.lua`, `BiS.lua`, `Shop.lua`, `UI.lua`.
- **AskQuest (`addons/AskQuest/`)**: quest/reward/chain panels, Road to 60, AV guide/tracker, coordinates, Questie integration, transport. Generated files (`QuestData.lua`, `Objectives.lua`, `Route.lua`) should be changed through their generator/source instead of hand-editing large tables.
- **Questie/QuestieDB**: separate installed addons, key source for map pins and Forever quest data. The owner wants AV markers retained while reducing map-open stutter. A previous experimental map refresh was reverted; review any new optimization carefully.
- **Guide/Quest workstream**: detailed Prot Warrior BiS and step-by-step guide content; coordinate with AskAH for rendering.
- **AskAH workstream**: one-click access to all live guides; one minimap item “Guides”; one-click minimize/restore while playing; keep AskQuest progress/pins/AV state live.
- **PvP research workstream**: separate report for the owner's second spec, not addon content. The owner mainly PvPs solo, sometimes with friends, rarely a full premade.
- See [`../../notes/codex-work-handout.md`](../../notes/codex-work-handout.md) for detailed scopes and source log. Threads/agents may write and coordinate; protect shared files and do not roll back other work.

## Owner context (stale values must be refreshed)

- The owner plays an Alliance Gnome Protection Warrior in WoW: Forever and asks for character-aware advice. The repo handoff last recorded level 56 on Dec 10, while a later chat called the character level 55. **Do not assume the current level.** Check current SavedVariables/character state when relevant, or state exactly what needs confirmation.
- Previously recorded professions: Alchemy 291, Tailoring 232, First Aid, Cooking. Those skills may have changed; re-read relevant current values before profession advice. Do not recommend recipes below the current skill as future skill-ups.
- Realm notes historically identify US2 Realm 9 RP PvP / Alliance and AH house group 5. Confirm the current house mapping and snapshot before giving price advice.
- The user's current AskQuest reputation bar target is Stormpike Guard. For percentage, compute progress within the watched faction's current reaction thresholds; do not change the selected faction.

## Immediate feature and reload status

The latest workspace and installed `AskQuest/AV.lua` resolve the bar through `StatusTrackingBarManager` and its Reputation enum (with a legacy-frame fallback). The hover tooltip shows faction name, localized standing, total faction rep, current-rank points and percentage, and points remaining to the next standing; Exalted is shown as the highest standing. Earlier attempts targeted the retired `ReputationWatchBar` global and could not fire on Forever's current UI. The detailed-tooltip version has a backup at `AV.lua.bak-codex-20261211-1600` and identical workspace/install SHA256 (`3D140E8B…CA315662`). It needs `/reload`; the owner has not yet confirmed this revision in game. Do not ask the owner to control-share their desktop.

## Safety and project workflow

- The working repo is [`../../`](../../). The installed copy is `F:\games\World of Warcraft\_forever_\Interface\AddOns`; only copy to it when the active request and sandbox approval permit it. Back up files first, compare timestamps, then verify installed hashes without dumping unrelated SavedVariables.
- Never open or display `AskAH/Feed/config.json`, `sync.json`, tokens, OAuth material, private logs, `state/` or `static/` owner data. Use `.example.json` and public feed snapshots for documentation.
- The auction feed and PC sync have been functioning. Do not change remote settings/scheduled tasks unless clearly needed and explicitly requested.
- Keep root and addon copies of `AskStatic.ps1` identical; keep `AskAH/Effects.lua` and `AskQuest/Effects.lua` byte-identical.
- Respect the owner's current instruction not to run tests unless asked. Do not claim real-game validation unless the owner reports the result.
- Keep changes small, update version/docs as appropriate, preserve existing in-progress edits, and cite current source URLs with date and what the source supports.
