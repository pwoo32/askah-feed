# WoW: Forever balance changes applied to AskAH / AskQuest gear scoring

The daily check reads Blizzard's WoW: Forever hotfix posts and patch notes,
adds new entries here, and updates the stat weights in AskAH/Tooltip.lua and
AskQuest/Reward.lua (function Weights) when a change affects them.

Sources checked:
- https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-december-1-2026 (running hotfix post)
- https://www.wowhead.com/forever/news
- https://endgametools.com/en/wow-forever/patch-notes
- https://foreverchanges.pro/patch-notes (also lists changes found in game data)
Community / guide sweep (stat weights and analysis):
- https://wowhandbook.com/classes/warrior/stat-priority/ (numeric Prot and Arms weights)
- https://wowforeverbislist.com/preraid/warrior/protection/ (Prot EP, WoWSims)
- https://conquestcapped.com/guides/wow-forever/wow-forever-protection-warrior-stat-priority/
- https://www.icy-veins.com/wow-forever/protection-warrior-tank-pve-stat-priority
- https://www.wowhead.com/forever/guide/classes/warrior/protection/bis-gear (and news comments)
- Blizzard WoW: Forever forums (General Discussion, hotfix thread replies), r/wowforever (blocked for automated reads)

## Applied
- 2026-12-01 hotfix: Stamina gives 15 health per point (was 10); outdoor enemies +20% damage; dungeons 50+ +10%.
  -> HP_PER_STA = 15; Prot damage/threat stats x0.75, avoidance x0.83; Arms Stamina 0.25 -> 0.4. (AskAH 0.15.1, AskQuest 0.8.1)
- 2026-12-01 hotfix: item bleeds no longer reduced by armor -> already counted at full value.
- 2026-11-04 hotfix: Defensive Stance threat +80% (was 30%), Defiance up to +20% -> part of the Prot x0.75 on threat stats.
- 2026-11-03 hotfix: Two-Handed Weapon Specialization +2/4/6% -> Arms prefers two-handers (already).

- 2026-12-02 community sweep: no guide has published post-hotfix weights yet. Re-based on wowhandbook (updated Dec 1):
  Prot Dodge 0.36, Parry 0.31, Block 0.3, Defense 1.5, Weapon DPS 3.78, Block value 0.25 (forum note: blocks stop a fixed
  amount, so they matter less as mobs hit harder). Arms Hit 2.09/rating, Crit 1.07, Agi 0.83, AP 0.45, Weapon DPS 6.4,
  Stamina 0.3 (0.18 x1.5 + harder world mobs). (AskAH 0.15.2, AskQuest 0.8.2)
- 2026-12-01 (game data, foreverchanges.pro): Weaponmaster now teaches passive weapon specializations; talent detection unchanged.

## Seen, no scoring effect
- 2026-12-01: food/potion/bandage +25%, other classes' changes, cooking/engineering recipes.
- 2026-11-25: Weaponmaster reapply fix (BG deaths); AV creature tuning.
- 2026-11-16/23: Fury Unbridled Wrath/Flurry with HS/Cleave; Mortal Strike spellbook fix.
- 2026-12-03 check: no new WoW: Forever hotfix after Dec 1. Dec 2 Blizzard hotfix list (bluetracker, posted Dec 3) covers Midnight/MoP Classic/SoD/TBC/Era/Hardcore only, incl. a parry/dodge-from-stats fix not stated for Forever. MetaForge balance view latest entry Nov 16. Icy Veins rage-rework article (pre-launch, no date): rage per swing = speed x3.46 (1H) / x4.50 (2H), crits give no extra rage; no new weights. No guide posted new numeric weights.
- 2026-12-03 hotfix (Wowhead news 384091): Paladin Eye for an Eye fixes, Discombobulator Ray dismount fix, Dire Maul Tribute buffs end on death, Rogue/Warlock/Paladin fixes. No warrior, stat, armor, enemy damage or item stat changes. Guides (Icy Veins, Method, conquestcapped) show no new numeric weights since Dec 1.
- 2026-12-04 hotfix (bluetracker, posted Dec 5): Hunter damage nerfs (Hunter's Mark / Trueshot Aura ranged AP, Arcane Shot -30%, Lone Wolf 15%, Volley cd), Blackmaw Hold Purge fix, Great Masquerade quest fix. Ranged AP only, no warrior or melee stat effect. No new guide weights.
- 2026-12-04 (foreverchanges.pro, hotfixes Dec 4 and Dec 7): warrior PvP sets redesigned: Battleplate of Glory 3pc Challenging Shout cd -5 min, 5pc Last Stand cd -60 s; Battlegear of Glory 5pc Bloodrage cd -30 s. Cooldown bonuses only, level 60 PvP gear; set bonus text is read from the tooltip, no weight change. Other classes: Paladin/Rogue/Priest/Shaman/Druid tuning. Dec 5 build 71309: no notes, no data changes.

## 2026-12-06 full update (AskAH 0.16.2, AskQuest 0.8.4)
- AH deposit, measured from 190+ of the user's own Forever posts (all 48h) and AH mail: deposit = 60% of vendor
  price at both faction and Blackwater/neutral AHs; unstackable items (recipes, bags, gear) at neutral = 300%.
  Cut confirmed 5% faction / 15% neutral. Old default (5%/15% "per 12h") was ~12x low; Deals.lua used it for every deal.
  -> SellAdvice DEPOSIT_DEFAULT + median-learned per AH and stackable/unstackable; Deals uses S.DepositRate.
  Sources: own data; wowfah.com/guides/wow-forever-auction-house-changes (5/20/60% by duration, cut 5%/15%);
  min deposit 1c since Nov 17 maintenance (teamoverpowered.com).
- Blizzard API static data (static-1.60.1_70399) checked against hotfixes: Iron Grenade 125c, Minor Arcane Elixir 5c,
  Mild Spices 1c, bag recipes 5 bolts, Rage of the Storm 16 Str/3.6, Channeler's Ring SP, Bronze Mace BoE all present.
  3,208 items only exist in the Classic Era fallback: the game's own data now wins for those (price, stats, binding).
- AskQuest map taint: 24x "SetPassThroughButtons blocked" in combat (Tanaris/Un'Goro, Dec 5) + CopyToClipboard
  forbidden. Cause: OpenWorldMap()/WorldMapFrame:SetMapID() from addon code. Now only C_Map.OpenWorldMap is used.
- Forever.lua: Gleaning Our Future (98310) Ironforge rep note (Nov 23 hotfix; 98313 isn't in any data).
- Dec 3/4/5 hotfixes and build 71309: no item price, quest reward or AH changes (see above entries).
- New community data sources found (not wired in yet): gBlaku/wow-forever-kb (daily JSON/CSV/SQLite, wago.tools
  client DB2 + Questie + vmangos drops), foreverfraddons/forever-db (twice-daily merged DB incl. drops, vendors).
- 2026-12-07 check: Blizzard running post still at Dec 4; nothing new for Dec 5-6. Dec 7 rollout = the Dec 4 list already logged.
- 2026-12-07 hotfix (Wowhead 384134): no warrior changes. Some items now show the expertise they already gave (e.g. Deathbone 5pc); AskAH already reads expertise wording from tooltips, so these now count. Slaying potions RAP fix, Draconic Infused Emblem proc fix, Dec 4 class tuning (Druid/Paladin/Priest/Rogue/Shaman) went live. No new guide weights.
- 2026-12-08 hotfix (Wowhead 384153): healing/absorb sources +25% to match the Stamina change (Healthstones, Jang'thraze absorb proc, Talisman of Arathor etc.; read from live tooltips, no code change); Lesser Arcanum of Constitution health +50% (tooltip not yet updated); Iceblade Hacker/Warblade of Caer Darrow/Dreadfrost Saber no longer double-proc from Execute or non-damaging attacks. No warrior class changes.
  -> Fixed: "+N Health" now counts as N/15 Stamina (was N/10, missed in the Dec 1 change); "+N HP" wording now read; Lesser Arcanum of Constitution (enchant 1503) counted as +150 health. (AskAH 0.18.9, AskQuest 0.8.5)
- 2026-12-09 hotfix (classicwowforever mirror of Blizzard post): Lesser Deflection (bracer) and Deflection (necklace) enchants now give their stated +5 Defense (was +2); AskAH already read the +5 from tooltips, now correct. World buffs in all capitals, Strat Dathrohan/Grimm fixes. No warrior or set changes. Also confirmed 2026-12-09 from Philip's Forever Dungeon Journal addon: set 189 Battlegear of Valor = 16730-16737, same boss drops as classic; Tier 0.5 chain uses them. AskAH 0.18.13 added built-in Valor set bonuses (feed BlizzData has sets = {}).
- 2026-12-10: added AskAH/BiS.lua (Guide tab 'Prot BiS': pre-raid list, run order, Onyxia). Sources LootGuard 12-07, timesaver 12-09, wowbis 12-07; drops verified in ForeverDungeonJournal Data/Dungeons.lua. TODO when published: Barrow Deeps / Hyjal Summit tank loot -> B.RAID in BiS.lua. (AskAH 0.18.18)
- 2026-12-11 check (Dec 10 hotfix; Wowhead 384192, Warcraft Tavern Dec 10, foreverchanges.pro game data): Barrow Deeps and Hyjal Summit enemy melee -25% plus boss health/ability nerfs; Onyxia enrage 12 min (was 10); Rend, Emberseer, Valthalak now Elite; Chromatic Elite Guards respawn with Drakkisath; Draconic Infused Emblem unique-equipped; Tier 1 sets get a second 4pc (+24 AP on Battlegear of Glory etc., read from tooltips); pet damage -17%. Raid-only enemy damage, no dungeon/outdoor change, so no weight change. No warrior class, stat, enchant or proc changes. Dec 11: nothing posted yet.
  Barrow Deeps loot names (wowtbc.gg, no stats/IDs yet): plate Chillhowl's Dominion, Deepwell Armguards, Venomclasp Gauntlets, Crown of the Blackmaw, Undertow Legplates, Talusguard Legplates; shield Barrow Bastion (trash); Deepscar Knucklebreaker, The Tangleclaw; Ring of Violet Diamonds; The Hanging Thread. TODO: add tank pieces to BiS.lua B.RAID once stats are published.
