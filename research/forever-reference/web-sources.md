# WoW: Forever web and community source map

**Checked:** 2026-12-11. This is a source map and evidence policy, not a claim that any one fan database is complete. Forever changes frequently; revisit dated/hotfix sources before giving current advice. Keep URLs and the date checked beside any imported facts.

## Evidence labels

Use these labels in notes and future guides so a later model can judge confidence:

| Label | Meaning | Suitable use |
|---|---|---|
| **Official/live** | Blizzard hotfix, in-game observation on Forever, or a Blizzard-supported interface/API contract verified on this client build | Current rules and observed behavior; still record build/date because hotfixes can change it |
| **Client-derived** | Extracted from the Forever client/build files or API exports (e.g. item/spell strings, icons, maps) | Identity, IDs, displayed fields; does not prove loot, vendor, quest availability, or server behavior |
| **Live community observation** | Dated player submission/log, screenshot, trace, auction observation, or sampled character/loot record | Evidence of an observed event or sampled population; record sample size, region, date, selection bias |
| **Reverse-engineered/imported** | QuestieDB, MaNGOS/VMaNGOS/pfQuest, TrinityCore, old client databases, or inferred spawn/drop relations | Candidate leads only until corroborated on Forever |
| **Guide recommendation** | Editorial route/build/gear ranking or simulation | A recommendation under stated assumptions, not a game fact |
| **Anecdote** | Forum, Discord, Reddit, social or single-player report | Symptom/discovery hypothesis; not prevalence or proof of cause |

Do not merge these evidence types into one “database says” statement. A client record can show an item exists while the item is unobtainable on the server; a Classic drop record can be wrong after a Forever change.

## Official update stream

- [Blizzard: WoW: Forever Hotfixes – December 10, 2026](https://worldofwarcraft.blizzard.com/en-us/news/24315281) (page dated Dec 11; hotfix entries dated Dec 10). This is the primary source for changes such as class fixes, profession recipe cost/skill/reputation adjustments, quests and other server-side updates. The page says it will be updated as more hotfixes apply. Check it before relying on a recently discussed recipe, talent, quest, or balance change.
- [Blizzard: Forever Hotfixes – December 9, 2026](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-9-2026) and [December 8, 2026](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-8-2026) are useful dated snapshots. Prefer the current rolling official page above for present behavior.
- News coverage (for discovery only): [PC Gamer, Dec 9 profession recipe hotfix](https://www.pcgamer.com/games/world-of-warcraft/wow-forever-makes-one-of-its-new-systems-actually-worthwhile-in-its-latest-hotfix/), [GamesRadar, Dec 8 class changes](https://www.gamesradar.com/games/world-of-warcraft/world-of-warcraft-forever-patch-buffs-rogues-and-brings-various-other-class-changes-but-still-leaves-warriors-in-the-dust/). Follow their claims back to Blizzard notes; headlines and interpretation are not authoritative.

## Forever item, quest, spell, NPC and profession data

- [TheWoWDB Forever API and developer notes](https://thewowdb.com/developers/) exposes public, queryable Forever quest/item/spell/NPC/zone and tooltip endpoints, includes dataset/build information and rate guidance, and requests attribution/linking. It is a fan-maintained API, not Blizzard’s official API. Save its build stamp and retrieval date with cached results. Do not treat API presence as proof of live availability or server loot behavior.
- [WoWAzeroth Forever database](https://wowazeroth.com/en-us/database/forever/?context=forever) explicitly separates client-derived item/spell/companion data from quest observations recorded through in-game `C_QuestLog`/LibQuestDB and warns that the client does not contain complete vendor, loot, or server-side location data. Its pages report particular client/observation dates, so confirm the current build before reuse.
- [GearInsight Forever database](https://gearinsight.app/wow/en/forever/db) combines client data with QuestieDB, RXP, vmangos and Forever-change/community observations. Its own page describes beta/provenance and a client build snapshot (observed here as 1.60.1.70790, dated Nov 5). This is useful for cross-checking and discovering leads, not a final authority; compare its snapshot with the current client.
- [Eternadex database](https://eternadex.com/en/datenbank/) and [The Forever Era](https://theforeverera.com/) are additional discovery/index sources for item stats, drops, quest routes and gear. Treat claimed drop/availability facts as unconfirmed until supported by dated Forever evidence.
- [Azeroth Wiki Forever guides](https://azeroth.wiki/forever/guides) includes profession leveling routes (including Cooking) with trainers/recipes/material counts. It is an editorial route: recipe skill bands, vendor stock and AH prices can change; validate against current character skill, recipe availability, trainer and auction data.
- [WoW-Forever.gg professions](https://wow-forever.gg/guides/professions/) and [Everfor.gg professions](https://everfor.gg/guides/professions/) can surface Forever-specific profession systems and route ideas. Check publication/update date and corroborate mechanics against hotfixes/in-game state.

### Data lineage to preserve

- [QuestieDB Forever documentation](https://github.com/Questie/QuestieDB/blob/master/docs/forever.md) describes generated Forever trace data and correction layers. Generated relations, trace submissions and authored corrections have different confidence. The `master` URL moves; pin commit hash in project notes when using code/data.
- [Forever DB data hive](https://github.com/foreverfraddons/forever-db) documents a useful mixed lineage: client exports for IDs/strings, curated QuestieDB/AllTheThings quests, imported MaNGOS/cMaNGOS/pfQuest sources for classic-era relations, and accumulated live player drop observations. It describes rate replacement after a minimum observed sample (20 kills). Treat imported spawn/drop data as hypotheses; live samples are still biased and may be too small.
- [Forever quests repository](https://github.com/tyler3497/forever-quests) explicitly says its QuestieDB/TrinityCore/Norgannon-derived content has not had an in-game cross-check. That disclaimer should travel with any copied record.
- [Forever XP project](https://github.com/Jweyant/forever-xp) describes combining client exports, sims, Questie and classic-derived DBs for routes/exports. It is an example of community data engineering; inspect its date, generated artifacts and license before depending on or redistributing data.

## Guides, gear and PvP population sources

- [The Forever Era Protection Warrior pre-raid guide](https://theforeverera.com/en/bis/warrior/protection/pre-raid/) is a gear candidate/ranking source; determine whether each item source is actually Forever-observed. Heuristic rankings may omit proc value and aren’t a PvP optimizer.
- [Wowhead Forever Protection Warrior BiS](https://www.wowhead.com/forever/guide/classes/warrior/protection/bis-gear) presents multiple gear approaches (e.g. defensive/offensive/budget); treat it as editorial advice and check item acquisition on Forever.
- [WOWBIS Protection Warrior](https://wowbis.app/bis/warrior/protection/) and [Swingtimer/WoWSims Protection Warrior](https://swingtimer.com/bis/protection-warrior/) offer ranking/simulation perspectives. A sim result is conditional on its encounter, talent, buff and stat assumptions; it does not establish duel/BG value or account for every on-use/proc unless modeled.
- [WoW Forever Raid loot records](https://wowforeverraid.com/raid-loot) and [Drustvar Forever Warrior PvP-rank leaderboard](https://drustvar.com/forever/leaderboard/pvp-rank/warrior?region=us) are sampled player-submitted/observed cohorts. Leaderboards show who is tracked and their gear/rank, not all players, representative spec use, or spec-specific win rates. Record scrape date, sample definition, missing profiles and duplicates before calculating averages.
- Class build/forum discussions and Reddit are useful to discover current play patterns, counterarguments, or bugs; do not call anecdotal popularity “consensus” absent multiple independent, dated samples. Search by exact patch/hotfix date and distinguish solo queue, premade, duel and battleground contexts.

## Addon ecosystem, APIs and code

- [Foreverbase addon installation page](https://foreverbase.org/en/addons/install/) documents the Forever AddOns folder convention and installation/restart guidance. Use the official/maintainer distribution link rather than rehosted addon archives.
- [Elite Grind Lab addon compatibility guide](https://elitegrindlab.com/warcraft-forever/addons/) (observed updated Dec 6, build 1.60.1.71309) explains why legacy Classic addons may need a Forever-specific build, and lists compatibility with caveats. “Listed/supported” is not proof every feature works; verify addon release version against current interface number and actual feature behavior.
- [WoW Forever Addons GitHub collection](https://github.com/matejkadlec/forever-addons) and its [Forever UI source fork](https://github.com/matejkadlec/wow-ui-source/tree/forever) provide code examples and API references. Repository is mixed-license: inspect each project’s LICENSE before copying code or assets. Read changelog/branch/commit dates; code for a prior interface revision may be stale.
- [C_Reputation.GetWatchedFactionData API reference](https://warcraft.wiki.gg/wiki/API:C_Reputation.GetWatchedFactionData) is a community-maintained UI API reference useful for reputation bar/tooltip research. Confirm signatures and runtime behavior in the Forever client source/build rather than assuming retail docs map exactly.
- [QuestieDB Forever branch docs](https://github.com/Questie/QuestieDB/blob/master/docs/forever.md) plus the actual [Questie repository](https://github.com/Questie/Questie) are the relevant code/data starting points for Questie markers and quest coverage. For map lag, inspect event frequency, per-frame work, marker count and map-open path in the installed matching build before editing; anecdotal “Questie caused it” needs profiling evidence. Preserve source/version and compare behavior with addons enabled/disabled only when the player can safely do so.
- [Reddit Questie Forever trace/release discussion](https://www.reddit.com/r/classicwow/comments/1wqa9rj/questie_released_for_wow_forever/) notes opt-in quest trace collection. This is community evidence about coverage workflows, not a guarantee that current Questie markers include all Forever quests.

## How to use social/forum reports

Reddit, Discord, forums and social posts should be cited as **reports**, with post date, server/region where known, character level/build, steps to reproduce and whether others corroborated. A post saying “map opening causes stutter” is a lead; it doesn’t distinguish addon CPU, texture loading, driver/game behavior or a specific marker set. Prefer an addon issue with reproducible steps, a trace/profile or maintainer confirmation. Never generalize one player’s economy or AH prices across realms/time.

## Source refresh checklist

1. Check the current [official hotfix page](https://worldofwarcraft.blizzard.com/en-us/news/24315281) and record the effective date before advice on changed mechanics.
2. Record Forever client/interface build for client files, API exports, addons and gear snapshots.
3. For an item/quest claim, triangulate: client/API identity → current in-game observation or dated live report → independent source; keep Classic-derived relations marked unverified.
4. For recommendations, list assumptions (level, faction, spec/talents, solo vs group, PvE/PvP, budget, server/AH timestamp) and explain uncertainty.
5. Pin repository commit/tag and check license before using code or redistributing data. Do not put credentials, tokens, private logs or account details in this reference.

