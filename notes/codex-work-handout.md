> **Superseded (Dec 31, 2026).** This Dec 11 handout is history. Its rules "the repo checkout is newer than the installed copy", "do not write to the game installation" and "do not run tests" no longer apply. Follow `AGENTS.md` and `WORKBOARD.md`.

# AskAH / AskQuest work handout

## Goal

Make the detailed guide format the default across the addon, let a player open a guide in one click and minimize/reopen the guide window in one click, and rebuild the Protection Warrior BiS guide as a detailed, evidence-backed plan for WoW: Forever.

## Workstreams

### Guide and quest data

- Owner: Guide/Quest agent.
- Scope: Prot Warrior pre-raid and raid BiS, item-by-item acquisition route, leveling/gear priorities, quest prerequisites, vendors, dungeon and raid sources, and accurate Forever-specific notes.
- Files: `addons/AskAH/BiS.lua`, `docs/Prot-Warrior-BiS.md` (create if needed), and this handout's source log.
- Check current Forever guide sites, game data, and player/forum reports. Distinguish verified data from player opinion or unknown drops.
- Coordinate with the AskAH agent if quest data or guide rendering needs joint changes; agree on file ownership before overlapping edits.
- Do not edit auction scanning/purchase logic, feed settings, installed AddOns, or run tests.

### AskAH guide window and auction house UX

- Owner: AskAH agent.
- Scope: one-click access to existing guides, including live AskQuest Road to 60 and Alterac Valley checklists; one-click minimize and reopen while playing; one minimap-menu option labeled Guides that opens the full guide picker. Hiding/closing a guide should leave a visible restore button so reopening does not require the minimap path. Preserve AskQuest auto-completion, XP/reputation progress, pins, match tracking and existing auction house behavior. Do not duplicate its guide text into a read-only view.
- Files: `addons/AskAH/Shop.lua`, `addons/AskAH/README.md`, relevant AskQuest route/API files and addon version metadata, coordinating with the Guide/Quest agent on overlapping quest content.
- Do not edit feed settings, installed AddOns, or run tests.

### Guide authoring standard for future guides

Use the existing Road to 60 and Alterac Valley guides as the model. Guides should be complete and ordered, with clear goals/prerequisites, actionable steps, NPC/zone/coordinates where known, and brief reasons for optional steps. Progress should follow the player's actual quest, match or other game state automatically where possible. Keep completion marks, navigation and progress visible in a live checklist that is easy to use while playing; support minimizing it to a small restore button. Label uncertain facts and player reports clearly. This standard applies to new guide work; don't rewrite the existing guides just to standardize their prose.

### Standalone Warrior PvP research

- Owner: PvP research agent.
- Scope: compare current WoW: Forever Warrior PvP builds for a level-55 Alliance Protection Warrior choosing a second spec, including top-end, common, accessible and hybrid options through level 60.
- File: `reports/Warrior-PvP-Second-Spec.md` (separate report, not addon content).
- Explain evidence quality, popularity data versus guide recommendations and anecdotes, talent choices, playstyles, gear, and trade-offs.
- Do not edit addon files or run tests.

## Shared constraints

- The repo checkout is the working source; it is newer than the installed copy.
- Keep changes in this project checkout. Do not write to the game installation.
- Do not display or edit secrets in `AskAH/Feed/config.json` or other secret-bearing files.
- Do not change scheduled tasks or remote feed settings.
- Do not run tests unless the user asks.

## Source log

Add current URLs, access dates, and what each source supports. Cite server-specific item/quest facts separately from general Classic-derived guidance. Mark disagreements and uncertain raid loot clearly.

### Prot Warrior BiS research (Dec 11, 2026)

- [The Forever Era Prot pre-raid list](https://theforeverera.com/en/bis/warrior/protection/pre-raid/) — build 1.60.1.71346 (Dec 9) flags items present in Forever server data, but explicitly says its acquisition/drop sources are mostly Classic 1.12 data and its list is an unsimulated stat score. Used to discover gear candidates and current requirements; Classic-derived drops are labeled unconfirmed.
- [The Forever Era Verek's Collar](https://theforeverera.com/en/items/11755/) and [Talisman of Evasion](https://theforeverera.com/en/items/13177/) — server-sent item values/requirements; pages say drop locations/rates come from Classic data and are not yet confirmed. Both are useful level-55 comparison candidates, not guaranteed farms.
- [WoWhead Forever Prot Warrior BiS](https://www.wowhead.com/forever/guide/classes/warrior/protection/bis-gear) — balanced/defensive/offensive/budget distinctions, 440 Defense and hit/expertise conventions, Shield Block and gear effect considerations, and explicit uncertainty around newly opened raid damage/gear.
- [Method Prot Warrior BiS and stats](https://www.method.gg/wow-forever/class-guides/protection-warrior/bis-gear-and-stats) — stat priorities and older gear route; updated Nov 30 and its pre-raid section is marked work in progress, so not treated as the latest slot authority.
- [METAMMO current-client Prot list](https://metammo.com/wow-forever/bis/protection-warrior) — generated from client build 1.60.1.71346, Dec 9; discovers high-score candidates but lists several with unknown acquisition sources. Not used as a farm plan.
- [Blizzard Dec 1 hotfix](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-1-2026) — verifies the Stamina change applies above 20 points (15 health per point thereafter).
- [Blizzard Dec 9 hotfix](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-9-2026) — recent hotfix check; no Prot-specific gear change was used to justify the recommendations.
- [Reddit 440 Defense discussion](https://www.reddit.com/r/wowforever/comments/1yhjgdl/tanks_how_important_does_440_defense_seem_for/) and [first-week Protection Warrior tank thread](https://www.reddit.com/r/wowforever/comments/1yhlzfg/i_am_a_prot_warrior_what_do_i_need_to_do_to_tank/) — mixed anecdotal reports; used only to flag uncertainty, not as proof of a tank threshold.
- [Wowhead Forever Undermine Real currency guide](https://www.wowhead.com/forever/guide/currency/tarnished-undermine-real-overview) — updated Nov 26; eligible dungeon bosses at level 52+ can drop Reals once per boss/day; mini-bosses excluded and last bosses may drop three. Distinguish this dungeon threshold from the level-55 player quest.
- [Wowhead Forever Show Me the Money!](https://www.wowhead.com/forever/quest=83934/show-me-the-money) — quest details/comments say previously held Reals do not complete the objective; take quest before looting a new Real. Quest-level gate and boss eligibility are separate.
- [WOWBIS Protection Warrior list](https://wowbis.app/bis/warrior/protection/) — last reviewed Dec 11; names current Hyjal drops and provides a provisional stat-weight ranking. Treat ranking as a heuristic, not a sim; its acquisition coverage is incomplete.
- [WoWForeverRaid sampled raid loot](https://wowforeverraid.com/raid-loot) — live loot observations Dec 11; all Hyjal bosses represented, Barrow only partial and final prison bosses still unobserved. Observed items prove drops were seen, not exhaustive loot tables or rates.
- [ForeverDB Sentinel's Gloves](https://foreverdb.net/item/250552-sentinels-gloves) and [Sentinel's Waistguard](https://foreverdb.net/item/250572-sentinel-s-waistguard) — new Forever craft item data/stat/level evidence; recipe access still needs in-game confirmation.
- [Swing Timer Prot Warrior phase-one simulation](https://swingtimer.com/bis/protection-warrior/) — WoWSims Forever model with Undead, single target, raid buffs/consumes and a 120-second window; illustrates simulated threat/survival trade-off, not a personalized Alliance result.
- [WoWSims Forever issue #964](https://github.com/wowsims/forever/issues/964) — small player combat-log sample for Ironfoe proc estimate; anecdotal, not official proc tuning.
- [ConquestCapped Forever T0.5 walkthrough](https://conquestcapped.com/guides/wow-forever/wow-forever-tier-0-5-questline/) — keeps Three Kings and names Executor Asharell in Burning Steppes; conflicts with Wowhead Forever BiS text claiming the step was removed. Current Questie-backed route evidence supports retaining it; follow live quest log.
- [The Forever Era Warrior Prot pre-raid list](https://theforeverera.com/en/bis/warrior/protection/pre-raid/) — Dec 10, client 1.60.1.71346; item-seen flags and stats support candidate discovery. It explicitly says dungeon/quest source tables are Classic-derived; T0.5 items have no equip-level minimum even though the chain starts at 58. It does not score procs/set bonuses.
- [Swing Timer Protection Warrior phase-one sim](https://swingtimer.com/bis/protection-warrior/) — WoWSims Forever model; the balanced result assumes an Undead, one target, raid buffs/consumes and a 120-second sample. It supports a modeled threat/survival comparison and Greenhammer/Evergreen Shield picks, not an Alliance-specific BiS claim.
- [WoWSims Forever issue #964](https://github.com/wowsims/forever/issues/964) — small combat-log sample estimating Ironfoe proc rates and extra-attack count; useful as anecdotal evidence only, not official tuning.

### AskQuest watched reputation bar (Dec 11, 2026)

- [Warcraft Wiki: `C_Reputation.GetWatchedFactionData`](https://warcraft.wiki.gg/wiki/API%3AC_Reputation.GetWatchedFactionData) — current-reaction thresholds and standing support calculating progress through the watched faction's current rank. Used as the primary API; the legacy `GetWatchedFactionInfo()` remains a fallback.
- [Warcraft Wiki: `GetWatchedFactionInfo`](https://warcraft.wiki.gg/wiki/API_GetWatchedFactionInfo) — documents the legacy `name, standing, min, max, value, factionID` tuple used by the fallback.
- Current Blizzard FrameXML’s reputation watch bar overlay displays standing progress but not a percentage tooltip by default. The AskQuest addition hooks the existing `OnEnter`, appends a rounded percentage to the same overlay, and leaves the watched faction and Blizzard event scripts untouched. This was checked against current FrameXML/UI source on Dec 11; Forever’s exact frame files were not independently retrieved.

### Fury Warrior PvP gear guide (Dec 12, 2026)

- [Timesaver Fury PvP guide](https://timesaver.gg/guides/wow-forever/warrior/fury/pvp) — updated Dec 8 and verified after Dec 11 hotfixes; the exact 17/34/0 talent list, top-100 split prevalence, and PvP gear sample. It is a ladder sample with mixed builds, not a controlled 17/34-only BiS sim.
- [AOTC Fury PvP build and gear](https://www.aotc.gg/forever/warrior/fury/pvp) — current separate top-100 by K/D; reports 17/34/0 as 42% and gear per item. The sample contains multiple builds and some shield users, so frequencies are popularity signals, not a guaranteed dual-wield set.
- [The Forever Era Fury Warrior level-60 list](https://theforeverera.com/en/bis/warrior/fury/60/) — updated Dec 10, client build 1.60.1.71346; current item stats/presence and heuristic scoring. Its listed acquisition routes are generally Classic-derived. Its PvE scoring is not treated as a PvP ranking.
- [The Forever Era item database](https://theforeverera.com/en/items/) and linked [Forever item pages for new PvP candidates](https://www.wowhead.com/forever/item=272637/premier-mortarplate-shoulders), [Howler's Furs](https://www.wowhead.com/forever/item=272414/howlers-furs), [Valiant's Waistguard](https://www.wowhead.com/forever/item=272403/valiants-waistguard), [Cutthroat's Signet](https://www.wowhead.com/forever/item=272408/cutthroats-signet), and [Timbermaw Tunic](https://www.wowhead.com/forever/item=252484/timbermaw-tunic) — current item identifiers; presence does not prove legacy drops or quest routes.
- [Drustvar Forever armory: Max Dmg](https://drustvar.com/forever/character/us/max-dmg) — one current level-60 17/34/0 Warrior PvP character snapshot; corroborates real gear diversity, not a ranking.
- [ConquestCapped Fury Warrior PvP gear](https://conquestcapped.com/guides/wow-forever/fury-warrior-pvp-gear/) — weapon-style and progression context; Classic-derived acquisition details are marked uncertain unless separately seen in Forever.
- [Wowhead Forever Undermine Reals](https://www.wowhead.com/forever/guide/currency/tarnished-undermine-real-overview) and [Show Me the Money!](https://www.wowhead.com/forever/quest=83934/show-me-the-money) — current currency rules used for level-60 Waistguard/Signet routes; eligible dungeon boss level and player quest level are separate.
- [Blizzard Dec 9 hotfixes](https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-9-2026) — checked to avoid attributing unsupported Fury gear changes to the hotfix.
- The installed `addons/AskAH/BlizzData.lua` static item snapshot is build `1.60.1_70399`, older than current Forever client build `1.60.1.71346` (current item pages checked Dec 12). Do not treat this cache as current item authority. Rebuild the static item cache from the current Blizzard/Forever item API if current item coverage is incomplete or displayed stats disagree; no feed/config or remote settings changes are part of this guide work.
- Detailed item shortlist and route with Forever-vs-Classic confidence labels: [`docs/Fury-Warrior-PvP-Gear.md`](../docs/Fury-Warrior-PvP-Gear.md). AskAH implementation: `addons/AskAH/BiS.lua`, in a separate `Fury PvP` section; existing Prot data remains intact.
