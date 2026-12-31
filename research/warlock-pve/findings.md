# Warlock level 60 PvE: specs, stats and gear (WoW: Forever)

Read and simulated 2026-12-31. For an Alliance Gnome. Machine-readable gear lists: `gear.json` in this folder.

## How the gear was ranked
WoWSims Forever (github.com/wowsims/forever, commit b13a5478e, Dec 30), Gnome, the sim's own build and rotation for each spec.
Every caster item an Alliance warlock can wear and get now was swapped in, one slot at a time, starting from the sim's preset and
repeating until no swap helped. Items tied to closed raids (Zul'Gurub, Molten Core, Blackwing Lair, Ahn'Qiraj, Naxxramas) are left out.
- `raid` lists: level 63 boss, 3 minutes, the sim's raid buffs and consumables.
- `dungeon` list: level 61 boss, 1 minute, Intellect and Fortitude only, no consumables. My assumption, not a measured setup.
- Differences under about 1.5 DPS are ties (sim noise is about 0.5 DPS each way for Affliction, about 1 for the other specs).
- One-handers use the +30 Spell Power enchant (2504), staves the +65 one (7662). The sim's own one-hand preset uses Enchant Weapon -
  Revelation, whose proc rate the sim marks as not fully modelled; it scored about 23 DPS lower.

## What is confirmed on Forever
- Item stats come from the sim's Forever client data. Where Blizzard's item API (AskAH `BlizzData.lua`, build 1.60.1.70399) also has the
  item, the fields I compared match, except weapon spell power, which the API row leaves out, and Lady Maye's Pendant (14558), where the
  API row shows Spirit where the sim has Spell Power. Treat 14558 as unverified.
- Every dungeon boss and raid boss source was compared with the ForeverDungeonJournal addon; `boss_or_quest_in_journal_addon` says
  true where the journal lists it, and null where it does not cover the item (crafts, vendors, world drops).
- `on_philips_ah` means the item ID appears in the AskAH feed. It does not say which random suffix was for sale.

## Best spec
- Raids: Affliction. Logs: forevermeta.gg (Dec 30) 1,018 DPS against Demonology 902 and Destruction 835; conquestcapped.com (Dec 25) and
  kami-labs.fr (Dec 21) agree. The sim puts Affliction and Demonology level, so the gap is in play, not in the numbers. Read through page
  summaries, and I did not open Warcraft Logs itself.
- Dungeons: no clear winner. One published sim (conquestcapped, Dec 25) has all three within about 3% on five targets. I found no logs.
- Open raids since Dec 9: Barrow Deeps (10), Hyjal Summit (20), Onyxia's Lair (40).

## Talents
- Affliction raid 35/11/5: `25500020135201351-0050203001-05` (Warcraft Tavern, Icy Veins, Timesaver agree)
- Affliction dungeon SM/Ruin 30/0/21: `2550001013520105--0550205103` (Warcraft Tavern, Wowhead, Timesaver). Not simulated here: the sim has
  no rotation for it. The dungeon gear list uses the 35/11/5 build.
- Demonology 2/31/18: `011-0305003201220301351-0050055003` (Fire), `011-0005003231220301351-0550005003` (Shadow, the sim's build)
- Destruction 18/0/33: `2550002013--0050355103101351`. Sources disagree: Warcraft Tavern and Wowhead use 14/4/33.

## Hit
- Level 63 raid boss: 17% spell hit never misses (six guides, and the sim). 5/5 Suppression covers 5%, so 12% from gear and buffs.
- About 10 hit rating is 1% (sim and expcarry.com).
- In the dungeon run Suppression alone reached the level 61 cap, so gear hit added nothing there.

## Enchants worth having now
Arcanum of Focus (head, legs) +8, Necklace - Spell Power +6, Bracer - Greater Spellpower +16, Mystic Rugged Armor Kit (chest, hands, feet) +6,
2H Weapon - Spellblasting +65, Weapon - Spell Power +30. Gloves - Shadow Power (+20) comes from Ahn'Qiraj, which is not open, although two guides list it.

## Results by list (`gear.json` keys)
| Key | Sim preset DPS | Best set found |
|---|---|---|
| aff_wrack_raid_pre | 965 | 1,000 |
| aff_wrack_raid_raid | 1,113 | 1,112 (preset unchanged) |
| aff_wrack_dungeon_pre | 747 | 812 |
| destro_raid_pre | 900 | 964 |
| destro_raid_raid | 1,038 | 1,070 |
| demo_shadow_brand_raid_pre | 938 | 972 |
| demo_shadow_brand_raid_raid | 1,108 | 1,118 |

- Coverage: the first Affliction pre-raid pass simulated every eligible item. The other lists simulated a shortlist per slot, picked by a
  stat score, plus set pieces, procs and all trinkets; the Destruction and Demonology shortlists were shorter and had fewer iterations.
- Tier 1 (Demonheart) set bonuses: I tested every 2 and 4 piece combination in each raid set. None beat the listed sets; head plus chest
  ties for Demonology. Guides that put Tier 1 first for Destruction and Demonology disagree with this.
- Demonology was simulated as Shadow Brand only, not Fire Brand.
- Pre-raid Destruction and Demonology sets start from an honor-rank staff (Premier Grand Marshal's Stave 272850), marked `pvp`.
  Without it use Ironbark Staff, or Sageblade plus Therazane's Touch (Destruction) or Book of the Dead (Demonology).
- Arcanite Dragonling (16022) has a one-hour cooldown and the sim uses it every fight. Do not recommend it as an everyday trinket.
- Elemental Mage Staff (944): sim and Blizzard API disagree on its stats. Treat as unverified.
- Tier 1 token boss sources come from the sim data only; the journal addon lists the set but the check did not cover the boss.
- Published lists from 15 sites, with ranks: `published-lists.md`. Scripts: `tools/`.
