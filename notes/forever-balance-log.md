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
- 2026-12-11: Fury PvP weights added (W.FURYPVP in AskAH/Tooltip.lua and AskQuest/Reward.lua; Philip asked to see Fury PvP beside Prot and Arms). Sources: conquestcapped Fury PvP stats (Nov 27: Hit to 5%, Str, Crit, Sta, Agi, weapon), timesaver.gg Fury PvP (Dec 8 ladder: Sta, Str, AP, Crit, Agi, Hit). Str 1, AP 0.5, Crit 0.9, Hit 1.6 (0.6 past 5%), Sta 0.8, Agi 0.6, Armor 0.03, weapon DPS 5 (off-hand half). Shown as an extra tooltip line via E.ExtraSpecs (AskAHDB.extraspecs = "off" hides it); compares to gear last worn as Fury. (AskAH 0.20.1, AskQuest 0.9.3)
- 2026-12-12 check: no new WoW: Forever hotfix after Dec 10 (Warcraft Tavern, foreverchanges.pro read Dec 11; only a Dec 11 blue reply on Hunter Explosive Trap). No new guide weights. Nothing to change.
- 2026-12-12 (other thread's Fury PvP research, doc https://claude.ai/artifact/Sy5YsF8sc5mZXAc8LQ27yw): confirms the FURYPVP weights (timesaver ladder: Sta > Str > AP > Crit > Agi > Hit). classicwowforever's 'Dec 11' warrior changes (MS 150%, Iron Will, Enrage) are NOT in Blizzard notes or game data: no weight change.
- 2026-12-13 check (Blizzard running post now 'December 11', Seramate, foreverchanges): Dec 11 = low-rank absorbs/Drain Life buffed, Anara Chillwind nerfs, 30-min elixirs now 1 h, cheaper flasks/elixirs (Flask of Supreme Power 20 Dreamfoil + 6 Silversage, used in Tier 0.5 step 4; Mighty Rage Potion 2 Gromsblood), Undermine Supply Crate yields up. No warrior, stat, enemy-damage or item-stat change: no weight change. WATCH: Blizzard forum (Kaivax, Dec 12) announces Warrior tuning for Dec 15, PvP-focused, Arms list incl. 'Spearing Strike' (https://us.forums.blizzard.com/en/wow/t/2447984/2); re-check FURYPVP/ARMS weights after it lands.
- 2026-12-14 (via the Fury PvP thread): Dec 15 US maintenance warrior changes now official (Blizzard forum 2447984, Dec 12): Mortal Strike 150% weapon damage (was 100%), Spearing Strike generates 15 rage (was 15 cost), Enrage 30% on any hit / 100% on crit, Iron Will 3 points 5/10/15%. TODO after the hotfix post confirms them live: raise ARMS weapon DPS weight (MS scales with weapon damage), recheck FURYPVP crit/Enrage. Arms PvP ladder gear (timesaver Dec 5): The Unstoppable Force 50%, Premier Mortarplate, Brigam Girdle, Premier Plate Leggings.
- 2026-12-14 check: no Forever hotfix after Dec 11; Dec 15 warrior tuning not live yet (re-check after US maintenance). No change.
- 2026-12-15 check (03:41 UTC): no new Forever hotfix since Dec 11; Dec 15 warrior tuning goes live with today's US maintenance, so check again tomorrow. No change.
- 2026-12-16 check: Dec 15 hotfix is LIVE (Blizzard hotfix post 24315281 / bluetracker 639885, Kaivax running thread). Warrior: Mortal Strike 150% weapon damage (was 100%); Spearing Strike generates 15 rage, 15 s cd (was 20), bonus damage vs physical absorbs; Fury Enrage 30% on any hit (2-10%) / 100% on crit (5-25%), 12 s; Iron Will 3 pts 5/10/15%.
  -> ARMS weapon DPS weight 6.4 -> 7.0 in AskAH/Tooltip.lua and AskQuest/Reward.lua (MS share of damage up ~50%; AP also scales MS, so other weights kept). No community post-buff weights yet (Icy Veins, Method, conquestcapped, timesaver checked). Enrage/Iron Will: no gear-stat effect. (AskAH 0.19.11, AskQuest 0.9.15, built on the PC copies)
  Seen, no scoring effect: Paladin/Priest/Shaman healing buffs; Barrow Deeps/Hyjal Summit trash health -15% and boss nerfs; Rock Sentinel Slicer, Matron's Call, Spirit of Eskhandar 4pc now activate (tooltip-read); Shaper's Terrace bosses drop Tarnished Undermine Reals; "The Wild King Must Die" now has a reward (Rix Xizzix, Booty Bay).
- 2026-12-17 check: no Forever hotfix after Dec 15 (search of Blizzard forum thread, Warcraft Tavern, gamerfuzion). No new guide weights. No change.
- 2026-12-18 check: newest Forever hotfix is still Dec 15 (mein-mmo recap; no Dec 16-17 post found). No new guide weights. No change.
- 2026-12-19 check (Wowhead bluetracker copy of Blizzard post 24315281, newest section Dec 17; Blizzard page title already says Dec 18 but no Dec 18 entries yet). The Dec 18 check missed the Dec 16 and Dec 17 sections; both are logged here. No weight change.
  Seen, no scoring effect: Dec 16 Fury Enrage bug fix (correct damage bonus when crit; Dec 15 design, no gear stat involved); Barrow Deeps and Hyjal Summit trash health -15%, melee -10%, plus large boss nerfs, raid only (Wild King health -40%, corrected Dec 17); Dec 17 Darkmoon Card: Heroism no longer gets its bonus proc chance in cities (no effect outside cities); Formula: Enchant Bracer - Agility no longer BoP; Red/Green Winter Hat now Cosmetic; herbs per node +100% and Black Lotus bonus chance; Venomhide Ravasaur no longer needs Raptor Riding; Barrow Deeps ghost teleport and Conquerer credit fix. No new community weights (wow.gg, Warcraft Tavern, Icy Veins: nothing after the Dec 15 warrior tuning).
- 2026-12-20 check (Wowhead bluetracker copy of Blizzard post 24315281, newest section Dec 18). No weight change.
  Seen, no scoring effect: Warrior Iron Will now actually reduces fear/stun duration (bug fix, no gear stat); creature-specific Attack Power set bonuses now also give Ranged AP (warriors use melee AP, already counted); Camping buffs drop to 0 instead of being removed while a similar buff (e.g. Blessing of Wisdom) is active; Reliquary of Tyr quest item multi-loot (Blackmaw Hold); Maraudon Shadowshard Fragments drop for all; Sonya Darkhallow combat/cache fixes; free apprentice riding for paladins/warlocks who missed it. No new community weights (Warcraft Tavern, wow.gg, Icy Veins: nothing after the Dec 15 warrior tuning).
- 2026-12-21 check: newest Forever hotfix still Dec 18 (Blizzard post 24315281, forum thread 2403040, foreverchanges.pro 'December 18'); already logged. No new guide weights (Icy Veins, Method, timesaver, Warcraft Tavern). No change.
- 2026-12-22 check (foreverchanges.pro read Dec 22 00:49 UTC; Blizzard running post still Dec 18; bluetracker "Hotfixes Dec 21" 24315749 is retail/Classic, not Forever). No weight change.
  Seen, no scoring effect: Dec 21 Blizzard forum (t/2457893): Fire/Arcane mage damage +9-19% on Dec 22, more class changes planned for January (WATCH for warrior). Found in game Dec 21: Prot Bastion tooltip now says Physical damage only (game data already worked that way); Dreamless Sleep/Greater Dreamless/Lily Root/Blessed Sunfruit heal ~25% more. PTR 1.60.2.71567 (Dec 19, not live): Bastion Physical-only, Sunder Armor now applies shared "Sundered Armor" (same 450/stack x5; Expose Armor sets its stacks), cheaper Dark Iron Brazier/Drums of Glory/Shroud of Stars etc.
  New Barrow Deeps epics in game data (sources unknown, stats not read yet): Armplates of Dominion (ilvl 75), Destructive Bindings, Worldbreaker Belt, Doomwarden Spaulders (ilvl 72), Ravenlock's War Horn trinket (ilvl 65). TODO: check for tank stats and add to BiS.lua B.RAID with the other Barrow Deeps loot. No new community weights.
- 2026-12-23 check (foreverchanges.pro read Dec 23 00:50 UTC, builds 1.60.1.71542/71619; kovarel.com Dec 22 game-data diff). Newest: Dec 22 hotfix (mage Fire/Arcane damage +9-19% live, Volley/Blizzard line of sight, Sniper Shot shared cd). No warrior class numbers changed. No weight change.
  Seen, no scoring effect: Bastion tooltip now "Physical damage +10% with a shield" (wording only); consumable spell-power coefficients set to 0 (Dragonbreath Chili, Shadow/Frost Oil, Arcane Infused Gem, Venomhide Poison) and 4 item procs casting Fireball/Frostbolt/Chain Lightning/Lightning Shield lose SP scaling (warriors have no SP, so no change); rations/Sunfruit/Dreamless Sleep/Lily Root heal or mana up ~25% (sources disagree which); Felblood Soul Bag 36 shards; Sonya Shadow Sphere -25% (raid); 64 new items with no source/stats (incl. weapons: Expedition's Saltstained Cleaver, Fae Courier's Polearm, Greenseer's Rose Spear, Forgotten Butcher's Crudeblade, Forgotten Craftsman's Workmace).
  WATCH (for the scoring thread, not edited here): Arcanum of Rapidity (head/leg) now "+1% Haste" instead of "+1% Attack Speed". Effects.lua reads "attack speed by N%" -> HASTE; check that the new "Haste" wording is still picked up so the enchant keeps its HASTE value. Barrow Deeps items still have no published stats (Armplates of Dominion ilvl 75).
- 2026-12-24 check (foreverchanges.pro read Dec 24 00:50 UTC, "Latest update: December 23"). No weight change.
  Seen, no scoring effect: Dec 23 hotfix (found in game, no Blizzard notes): hunter/warlock pets and the Summon Hawk hawk now share the master's creature-type attack power (Beastslayer's, Argent Avenger's), and warlock pets share creature-type spell damage (Blessed Wizard Oil). Pet classes only. No warrior, stat, enchant (Arcanum of Rapidity WATCH still open) or enemy-damage change. No new community weights.
- 2026-12-25 check: newest Forever change still Dec 23 (foreverchanges.pro copy from Dec 24 16:00 UTC; Blizzard running post still Dec 18). Already logged. No new guide weights. No change.
- 2026-12-26 check: no Forever hotfix after Dec 23 found (search of Blizzard post, forum, classicwowforever 'Dec 22', trackers; holiday week). No new guide weights. No change.
- 2026-12-27 check: no Forever hotfix after Dec 23 found (Blizzard post still Dec 18, classicwowforever 'Dec 22', trackers). No new guide weights. No change.
- 2026-12-28 check: no Forever hotfix after Dec 23 found (Blizzard post still Dec 18, classicwowforever 'Dec 22'). No new guide weights. No change.
- 2026-12-29 check: newest Forever change still Dec 23 (foreverchanges.pro title 'December 23'; Blizzard post and metammo still Dec 18). No new guide weights. No change.
- 2026-12-30 check: no Forever hotfix after Dec 23 found (Blizzard post still Dec 18, trackers). No new guide weights. No change.
- 2026-12-31 check: no Forever hotfix after Dec 23 found (Blizzard post still Dec 18, trackers). January class changes announced Dec 21 not posted yet. No change.
- 2026-12-31 warlock scoring added, warrior and warlock numbers split by class (AskAH 0.21.0, AskQuest 0.10.0, AskPvP 0.8.0). No warrior weight changed; checked 108 warrior tooltip cases old vs new, same scores.
  Under 58: Timesaver Forever warlock weights (Dec 1): SP 1, Shadow 1, hit 1.2 and crit 0.5 per rating, wand DPS 2 (0.3 from 30, Drain Life), Int 0.4, Spi 0.3, Sta 0.3, MP5 1. Fire share is a judgment.
  58+: WoWSims Forever b13a5478e (Dec 30), own runs, 2000 iterations, pre-raid gear, level 63 boss. AFFLICTION hit .73 crit .76 haste .34 Int .36; DEMONOLOGY hit 1.35 crit .71 haste 1.06 Int .41; DESTRUCTION fire .66 shadow .34 hit 1.02 crit .70 haste 1.08 Int .32. Stamina 0.15 is a judgment (sim says 0). Hit counts 0.05 past 17% (12% from gear for Affliction).
  PvP warlock: no sim or published numbers; follows the guides' stat order only.
  WATCH for warlock too from now on: Affliction/Drain Life/Wrack/pet hotfixes and the January class changes.
  Fixed for warriors: the "Hypothetical ... comparison" tooltip line always said +100%; it now shows the real difference.

## 2026-12-31 (second entry): warlock level 60 gear, AskAH 0.22.0 / AskQuest 0.11.0
- No weight changed. Shadow and Fire damage from random suffixes ("of Shadow Wrath") is now read from the tooltip text and the game's stat list, for warlocks only. The exact in-game suffix wording is not confirmed yet, so several wordings are accepted.
- Level 60 Affliction list from WoWSims Forever b13a5478e (research/warlock-pve/gear.json). Destruction and Demonology lists to follow.

## 2026-12-31 (third entry): Destruction and Demonology gear, AskAH 0.23.0 / AskQuest 0.12.0
- No weight changed. Tooltip gear list and /aq bis now cover all three warlock specs (research/warlock-pve/gear.json). Left out: Arcanite Dragonling (one-hour cooldown), Lady Maye's Pendant and Elemental Mage Staff (stats unverified).
