-- Knowledge.lua (the gold and leveling guide; was the Q&A list)
-- The Guide tab: only gold routes and leveling guides, picked for your
-- character (level, class, professions).
--
-- Sources (read Nov 2026):
--   Warcraft Tavern WoW Forever guides (zones, dungeons, XP, all 9 class leveling guides)
--     https://www.warcrafttavern.com/forever/guides/leveling/
--     https://www.warcrafttavern.com/forever/guides/dungeons/
--     https://www.warcrafttavern.com/forever/guides/<class>-leveling/
--   Skycoach and MeinMMO WoW Forever gold guides (Nov 2026)
--   Warcraft Tavern Classic gold guide (farm spots; Classic values, so marked)
--   Wowhead / wow-professions Forever profession guides (the steps in Guides.lua)
-- Icy Veins and Mobalytics Forever pages could not be read.
local _, ns = ...

local R = {}
ns.Routes = R

local function Lvl()
  local l = UnitLevel and UnitLevel("player")
  if l and l > 0 then return l end
  local s = ns.Data and ns.Data.Char().stats
  return (s and s.level) or 1
end

local function Class()
  local _, c = UnitClass("player")
  return c or "UNKNOWN"
end

---------------------------------------------------------------------------
-- Leveling zones and dungeons (Alliance; Warcraft Tavern Forever)
---------------------------------------------------------------------------
R.ZONES = {
  { 1, 10, "Elwynn Forest, Dun Morogh, Teldrassil" },
  { 10, 20, "Westfall, Loch Modan, Darkshore (10); Redridge Mountains (15); Ashenvale (18)" },
  { 20, 30, "Wetlands, Duskwood, Hillsbrad Foothills (20); Thousand Needles (25)" },
  { 30, 35, "Arathi Highlands, Alterac Mountains, Stranglethorn Vale, Desolace" },
  { 35, 40, "Riverglades (new), Dustwallow Marsh, Badlands, Swamp of Sorrows, Feralas" },
  { 40, 45, "Shen'dralas (new), Tanaris, The Hinterlands (40); Searing Gorge (43)" },
  { 45, 50, "Azshara, Felwood, Blasted Lands (45); Un'Goro Crater (48)" },
  { 50, 55, "Burning Steppes, Western Plaguelands (50); Winterspring, Eastern Plaguelands (53)" },
  { 55, 61, "Silithus, Deadwind Pass (55); Mount Hyjal (60, new)" },
}

-- { min, max, name, where, new }
R.DUNGEONS = {
  { 13, 20, "Hall of Thanes", "Ironforge", true },
  { 17, 26, "Deadmines", "Westfall" },
  { 15, 24, "Wailing Caverns", "The Barrens" },
  { 20, 30, "Shadowfang Keep", "Silverpine Forest" },
  { 24, 32, "Blackfathom Deeps", "Ashenvale" },
  { 24, 32, "The Stockade", "Stormwind" },
  { 26, 33, "Excavation Site: Wetlands", "Wetlands", true },
  { 28, 35, "City of Dalaran", "Alterac Mountains (key from Southshore)", true },
  { 29, 38, "Gnomeregan", "Dun Morogh" },
  { 29, 38, "Razorfen Kraul", "The Barrens" },
  { 30, 38, "Scarlet Graveyard", "Tirisfal Glades" },
  { 33, 41, "Scarlet Library", "Tirisfal Glades" },
  { 35, 42, "The Drowned City", "Stranglethorn Vale", true },
  { 36, 44, "Scarlet Armory", "Tirisfal Glades" },
  { 37, 46, "Razorfen Downs", "The Barrens" },
  { 38, 46, "Scarlet Cathedral", "Tirisfal Glades" },
  { 40, 47, "Krol'Dok Stronghold", "Riverglades (key at 40)", true },
  { 41, 51, "Uldaman", "Badlands" },
  { 44, 54, "Zul'Farrak", "Tanaris" },
  { 46, 55, "Maraudon", "Desolace" },
  { 48, 55, "Alcaz Prison", "Dustwallow Marsh", true },
  { 50, 60, "Sunken Temple", "Swamp of Sorrows" },
  { 52, 60, "Blackrock Depths", "Blackrock Mountain" },
  { 54, 60, "Dire Maul East", "Feralas" },
  { 55, 60, "Lower Blackrock Spire", "Blackrock Mountain" },
  { 55, 60, "Blackmaw Hold", "Azshara", true },
  { 56, 60, "Dire Maul West / North", "Feralas" },
  { 58, 60, "Shaper's Terrace", "Un'Goro Crater", true },
  { 58, 60, "Stratholme, Scholomance", "Plaguelands" },
  { 59, 60, "Upper Blackrock Spire", "Blackrock Mountain" },
}

R.XP_TIPS = [=[Stack the Forever XP buffs: Cozy Sleeping Bag (up to 3 Well-Rested stacks, +1% each; chain starts at Burned-Out Remains, Westfall 37,50), Well Fed from Cooking food (+5% kill XP), and a Leatherworking Camp Tent (rested-style buff).
Quests more than 5 levels below you lose 10-20% XP per extra level, so skip gray quests.
Rested XP doubles kill XP only. A much higher-level group member cuts your XP, so dungeon boosting is weaker than in Classic.
Step-by-step quest routing: the RestedXP Guide and Questie addons support Forever.]=]

---------------------------------------------------------------------------
-- Class leveling guides (Warcraft Tavern Forever unless noted)
-- quests: { level, "text" }
---------------------------------------------------------------------------
local WT = "https://www.warcrafttavern.com/forever/guides/"
R.CLASSES = {
  WARRIOR = {
    url = WT .. "warrior-leveling/",
    spec = [=[All three trees level well. Arms is the classic choice; Protection is "incredibly strong now" for AoE pulls; Fury takes more damage.]=],
    talents = {
      { 10, 30, "Prot (Maxroll build): 10-14 Shield Specialization 5/5, 15-17 Improved Revenge 3/3, 18-19 Improved Thunder Clap 2/3, 20-21 Master of Defense 2/2, 22 Improved Thunder Clap 3/3, 23 Last Stand, 24 Improved Bloodrage 1/2, 25 Vanguard, 26 Improved Bloodrage 2/2, 27-29 Anticipation 3/5, 30 Concussion Blow." },
      { 31, 60, "Prot (Maxroll build): 31-33 Focused Rage 3/3, 34 Anticipation 4/5, 35-39 Bastion 5/5, 40 Shield Slam, 41-43 Improved Rend, 44-48 Deflection, 49-53 Cruelty, 54-55 Improved Charge, 56-60 Unbridled Wrath. Doing mostly dungeons: swap Improved Bloodrage/Anticipation points for Defiance 3/3." },
    },
    rotation = [=[Prot AoE: Charge in Defensive Stance (Vanguard), Thunder Clap, Demoralizing Shout, Shield Block + Revenge while tab-targeting, Cleave above 50-60 rage, Victory Rush under 90% HP. Eureka!, grenades and mouseover Taunt for big pulls.
Arms: Battle Shout, Charge, Overpower when lit, Mortal Strike, Rend if it will live, Spearing Strike on Giants/Dragonkin, Slam (Improved Slam), Heroic Strike with spare rage.
Fury: Bloodthirst, Whirlwind, Overpower, Heroic Strike.]=],
    tips = [=[Leveling stats (Prot): Stamina > Strength > weapon DPS > Hit > avoidance; ignore Defense until 58. Upgrade weapons often, keep Well Fed, and use cooldowns to pull bigger groups.]=],
    quests = {
      { 10, "Defensive Stance, Taunt, Sunder Armor (class trainer quest)" },
      { 20, "Brutal Hauberk or Fire Hardened Hauberk (Furen Longbeard, Stormwind, from 28)" },
      { 30, "The Affray (Fray Island, Barrens): Berserker Stance and Intercept" },
      { 30, "Whirlwind weapon chain: The Windwatcher -> Bath'rah (Alterac 80,67) -> Cyclonian (needs 8 Liferoot, 30 Bloodscalp Tusks, elemental charms from Arathi; lvl 40 elite)" },
    },
  },
  PALADIN = {
    url = WT .. "paladin-leveling/",
    spec = [=[Retribution is usually best early. From 30: Retribution, Protection, or Shockadin (Holy/Ret). The site's builds cover the level 30 beta; check the page for 60 builds.]=],
    talents = { { 1, 60, "26-point Ret, Prot or Shockadin build by 30 (35 without Legacy). Dual spec at 40." } },
    rotation = [=[Early: Seal of Righteousness, Judgement on approach, Holy Strike (from 6), then Judgement and Holy Strike on cooldown.
Ret: Seal of Command before pulls (two-hander, 20+). Prot: Seal of Fury, Judgement, Consecration, Holy Strike.]=],
    tips = [=[Retribution Aura for most leveling. Divine Protection / Blessing of Protection to save a pull. Buy new water about every 10 levels.]=],
    quests = {
      { 12, "The Tome of Divinity: Redemption" },
      { 20, "Bastion of Stormwind / Sense Undead, Verigan's Fist, Moonsilver Blade" },
    },
  },
  HUNTER = {
    url = WT .. "hunter-leveling/",
    spec = [=[Beast Mastery. Avoid Lone Wolf while leveling. Marksmanship and Survival are alternatives.]=],
    talents = { { 10, 60, "Beast Mastery toward Bestial Wrath first, then Marksmanship for Pathfinding and Efficiency." } },
    rotation = [=[Aspect of the Hawk, send pet, Auto Shot, Serpent Sting, Arcane Shot, Aimed Shot, Bestial Wrath, Rapid Fire. Wing Clip / Concussive Shot / Frost Trap if the pet loses aggro.
1-10: Aspect of the Monkey, Serpent Sting, Arcane Shot, Raptor Strike in melee.]=],
    tips = [=[Stats: Agility > Attack Power > Crit > Intellect. Mend Pet at 12. Aspect of the Cheetah dazes you when hit.]=],
    quests = { { 10, "Taming the Beast (pet)" } },
  },
  ROGUE = {
    url = WT .. "rogue-leveling/",
    spec = [=[Combat is the easiest (any weapon type, more energy). Assassination (Mutilate) and Subtlety (Ambush or Bleed) also work.]=],
    talents = { { 10, 60, "Subtlety (Ambush): 10 Opportunity, Master of Deception, Setup; 15 Improved Ambush, Dirty Deeds; 20 Premeditation, Serrated Blades, Initiative; 25 Ghostly Strike; 30 Preparation, Hemorrhage; 35 Boot Knife; 40 Thousand Cuts." } },
    rotation = [=[Combat: Stealth + Cheap Shot, Sinister Strike, Shank, Blade Flurry, Slice and Dice, Expose Armor, Eviscerate at 3-5 CP, Adrenaline Rush. Kick/Gouge, Vanish to escape.]=],
    tips = [=[Stats: Crit, Agility, AP, Strength, Stamina. Stealth openers slow leveling unless you play Ambush.]=],
    quests = { { 20, "Poisons: Mathias and the Defias, Klaven's Tower, The Touch of Zanzil (also unlocks Thistle Tea)" } },
  },
  PRIEST = {
    url = WT .. "priest-leveling/",
    spec = [=[Smite + wand early. At 30 pick Discipline (wand/Penance), Shadow, or Holy for dungeons.]=],
    talents = { { 20, 60, "Shadow: 20 Mind Flay, 25 Vampiric Embrace, 30 Silence, 40 Shadowform. Discipline: Penance after 30, Power Infusion at 40." } },
    rotation = [=[Disc: Power Word: Shield, Smite to pull, Shadow Word: Pain, Penance (30+), wand.
Shadow: Mind Blast on cooldown, SW:P, Devouring Plague (20+), Mind Flay.]=],
    tips = [=[Spirit first. Psychic Scream can pull more mobs. Dual spec at 40.]=],
    quests = {
      { 10, "Racial spell quest" },
      { 15, "Wailing Caverns: Sizzle Stick" },
      { 18, "Blackfathom Deeps: Gravestone Scepter" },
      { 20, "Racial spell quest" },
    },
  },
  SHAMAN = {
    url = WT .. "shaman-leveling/",
    spec = [=[Enhancement (melee) is the cleanest. Elemental works but runs low on mana. Restoration only for groups.]=],
    talents = { { 10, 60, "Enhancement to Stormstrike at 25. Elemental gets Lava Burst at 30. Dual spec at 40." } },
    rotation = [=[Lightning Shield + Windfury Weapon, Searing Totem + Strength of Earth, Lightning Bolt to pull, Flame Shock, Stormstrike on cooldown, Earth Shock filler, spend Maelstrom at 5.]=],
    tips = [=[Mana matters for every spec. Ghost Wolf at 20. Earth Shock interrupts.]=],
    quests = {
      { 4, "Stoneskin Totem" }, { 6, "Earthbind Totem" }, { 10, "Flame Shock / Searing Totem (Fire)" },
      { 20, "Call of Water (Water totem), Healing Stream" }, { 30, "Call of Air (Air totem)" },
    },
  },
  MAGE = {
    url = WT .. "mage-leveling/",
    spec = [=[Frost, with 7 early points in Arcane for Missile Barrage. Ice Lance has an 8 sec cooldown in Forever.]=],
    talents = { { 10, 60, "Arcane to Missile Barrage, then Frost: 20 Ice Lance, 25 Shatter/Ice Block, 30 Cold Snap/Fingers of Frost, 35 Winter's Chill, 40 Ice Barrier." } },
    rotation = [=[Frostbolt; Ice Lance on frozen targets or Fingers of Frost; Arcane Missiles on Missile Barrage. Frost Nova then Ice Lance. AoE: Frost Nova into Flamestrike.]=],
    tips = [=[Conjured food and water are free. AoE grinding was toned down in Forever.]=],
    quests = {
      { 10, "Speak with Belann / Mirror Lake / Mage-tastic Gizmonitor" },
      { 15, "Report to Jennea, Investigate the Blue Recluse, Manaweave Robe" },
      { 26, "High Sorcerer Andromath, Ur's Treatise on Shadow Magic, Astral Knot Garment" },
    },
  },
  -- Rewritten Dec 31 2026 from the project's warlock research (Warcraft Tavern, Wowhead,
  -- ConquestCapped, Method, Mobalytics, Blizzard hotfix posts, QuestieDB). Talent order is
  -- ConquestCapped's; Wrack needs 30 Affliction points, so 40 is the earliest.
  WARLOCK = {
    url = WT .. "warlock-leveling/",
    spec = [=[Affliction the whole way, no respec. At 60 the same spec raids and does battlegrounds (35/11/5). A Soul Link build (21/30/0) is the second spec for duels and world PvP.]=],
    talents = {
      { 10, 30, "10-14 Improved Corruption 5/5, 15-18 Suppression 4/5, 19-20 Improved Life Tap 2/2, 21-22 Improved Bane of Agony 2/2, 23-25 Improved Drains 3/3, 26-28 Fel Concentration 3/3, 29 Amplify Curse, 30 Siphon Life." },
      { 31, 60, "31-33 Soul Siphon 3/3, 34 Nightfall 1/2, 35-39 Shadow Mastery 5/5, 40 Wrack, 41-45 Demonic Embrace 5/5, 46-48 Fel Vitality 3/3, 49-50 Demonic Aegis 2/2, 51 Demonic Sacrifice, 52 Nightfall 2/2, 53-55 Pandemic 3/3, 56-60 Malevolence 5/5." },
    },
    rotation = [=[1-9: Immolate, Corruption (4), Bane of Agony (8), then wand.
10-29: demon in first, Corruption, Bane of Agony, wand. Immolate only on tough mobs.
30-39: Corruption, Bane of Agony, Siphon Life on long fights, Drain Life.
40+: same three, then Wrack when health and mana are high, else Drain Life.
Two mobs: damage spells and Fear on the first, demon and wand on the second. Life Tap while walking.]=],
    tips = [=[Gear: Spell Power or Shadow damage, wand damage until 30, Intellect, Spirit, Stamina. Voidwalker 10-19, Succubus or Incubus from 20. Drain Life beats the wand from 30. Step by step: /aq warlock]=],
    quests = {
      { 1, "Beginnings (Imp): Alamar Grimm, Anvilmar" },
      { 10, "The Slaughtered Lamb (Voidwalker): Lago Blackwrench, Ironforge 47.6, 9.3" },
      { 20, "Devourer of Souls (Succubus or Incubus): Gakin the Darkbinder, Stormwind 39.2, 85.2" },
      { 25, "The Orb of Soran'ruk (staff): Doan Karhan, Barrens 49.3, 57.2" },
      { 30, "Seeking Strahad (Felhunter): Gakin the Darkbinder" },
      { 35, "Knowledge of the Orb of Orahil (staff): Briarthorn, Ironforge 50.4, 5.7" },
      { 40, "Summon Felsteed (free mount): Briarthorn, or Demisette Cloyce in Stormwind" },
      { 50, "An Imp's Request (staff): Demisette Cloyce, Stormwind 39.2, 85.0" },
    },
  },
  DRUID = {
    url = WT .. "druid-leveling/",
    spec = [=[Feral cat. Balance (Multi-DoT or Eclipse) also works; Restoration is not for leveling.]=],
    talents = { { 10, 60, "Feral: Predatory Discipline (25), Leader of the Pack (30), Shifting Power (40)." } },
    rotation = [=[Cat: Thorns, Faerie Fire, Shifting Power under 50 energy, Rip at 4-5 CP, Ferocious Bite at 4-5 CP with 70+ energy, Rake, Claw (Shred from behind).
Bear: Faerie Fire, Lacerate, Demoralizing Roar, Swipe/Maul.]=],
    tips = [=[Prowl, Sprint and Travel Form save lots of time. Innervate and Barkskin often.]=],
    quests = {
      { 10, "Bear Form, Teleport: Moonglade" }, { 14, "Cure Poison" }, { 16, "Aquatic Form" }, { 20, "Cat Form" },
    },
  },
}

---------------------------------------------------------------------------
-- Gold routes by level. Spots marked (Classic) are from the Classic guides;
-- check they still work in Forever.
---------------------------------------------------------------------------
R.GOLD = {
  { 1, 20, {
    "Skin everything and sell stacks of 20 leather/hides; MeinMMO calls Skinning the best gold start in Forever.",
    "Loot and sell all cloth (Linen, Wool) in stacks; never vendor Rough/Coarse Stone.",
    "Fishing: Oily Blackmouth in Darkshore (skill 55) sells to alchemists (Classic).",
    "Buy bags early and keep a bank alt at the AH.",
  } },
  { 20, 30, {
    "Medium Leather: raptors at Whelgar's Excavation Site, Wetlands, 27+ (Classic).",
    "Firefin Snapper: Wetlands coast, Fishing 130 (Classic).",
    "Thousand Needles harpies: Vibrant Plumes sell for ~13-14s each.",
    "Incendicite Ore (Thelgen Rock, Wetlands): sell in stacks of 6 for the Dun Morogh quest.",
    "Copper/Tin bars and Coarse Stone always sell to new blacksmiths and engineers.",
  } },
  { 30, 40, {
    "Heavy Leather: Swamp of Sorrows, 37+ (Classic). Arathi and STV beasts on the way.",
    "Stonescale Eel: Stranglethorn coast, Fishing 205 (Classic); sells for Stonescale Oil.",
    "Riverglades and The Drowned City drop Forever-only BoEs. Don't equip unbound blues/epics you'll sell.",
    "Save ~100g for Apprentice Riding at 40 (Skycoach).",
  } },
  { 40, 50, {
    "Badlands earth elementals: Elemental Earth, Deepstone Salt (Classic).",
    "Tanaris / Feralas / Hinterlands beasts for Thick Leather; Mithril and Truesilver in Badlands and Hinterlands.",
    "Waylaid Crates (Forever): fill them with the asked-for mats and turn in at Three Corners (Redridge) for Merchant's Favor and Commerce Authority rep. See \"Commerce Authority\" in this guide.",
  } },
  { 50, 60, {
    "Felwood Jadefire Satyrs: Felcloth, Demonic Runes, Runecloth (Classic).",
    "Winterfall furbolgs (Winterspring): Runecloth, E'ko, Juju (Classic).",
    "Rugged Leather in Eastern Plaguelands, 56+ (Classic). Thorium in Un'Goro, Plaguelands, Winterspring.",
    "Tyr's Hand (EPL) Scarlet mobs: silver and Runecloth (Classic).",
  } },
  { 60, 61, {
    "Dire Maul East: Satyrs for Felcloth and Demonic Runes, plus herbs inside (Skycoach).",
    "Quest XP turns into gold at 60, so finish leftover quests.",
    "Herbs: Black Lotus, Plaguebloom, Gromsblood; Black Lotus is crowded.",
    "Save 1,000g for Journeyman Riding (fast mount).",
  } },
}

R.GOLD_ALWAYS = {
  "Flip: buy well under the usual price and relist; Skycoach puts margins at 20-40%. Only flip items you've watched for days, and count the 5% cut.",
  "Sell in the evening and around raid nights; buy late at night or midweek when supply is high.",
  "Forever demand: sharpening stones, grenades for non-engineers, and Cooking buff food (XP bonus).",
}

-- Azeroth Commerce Authority (Alliance; Horde: Durotar Supply and Logistics).
-- Checked Dec 9 2026 against the Dec 8 hotfixes (news.blizzard.com, WoW:
-- Forever Hotfixes - December 8, 2026): writs are one-time now (175/225/300
-- rep), and two new one-time quests follow "Shipping Label".
R.COMMERCE_ROUTE = {
  "1. Stormwind AH: 5 Waylaid Crate: Earthly Expert Herbs (~9s) + 10 Goldthorn each; writs + items for Draught of Water Breathing, Crafted Solid Shot, Red Whelp Gloves (~4g). Right-click a crate to stock it.",
  "2. Wetlands first: hand all 3 writs to Kixxle (map pin). Writs done now count for Special Deliveries later.",
  "3. Three Corners, Redridge (Marcy Baker): 1 crate = Shipping Label (2,000 rep, 50 Favor).",
  "4. You're Hired!: 3 more crates = 3,000 rep, 25 Favor (Friendly).",
  "5. Special Deliveries: completes from the 3 writs = 4,000 rep, 30 Favor. 9,000 + writ rep = Honored.",
  "6. 5th crate for Favor (15) = 180. Nina Surefire: Recipe: Elixir of the Whale (Honored, 180 Favor, Alchemy 275).",
  "Cunning needs 180 more Favor (~12 Goldthorn crates, ~12g). Worth it only while Whale sells above ~3g.",
}

-- Gathering skill routes (Classic zones; mining from your notes)
R.GATHER = {
  Mining = {
    { 1, 105, "Smelt AH Copper Ore (1-65), Tin (65-75), Bronze (75-105) in town. Train Journeyman at 65." },
    { 105, 125, "Tin and Silver: Wetlands, Redridge. Thelgen Rock incendicite veins respawn fast." },
    { 125, 175, "Iron and Gold: Arathi, Stranglethorn, Riverglades. Train Expert at 125." },
    { 175, 245, "Mithril and Truesilver: Badlands, Hinterlands. Artisan at 200 (Ironforge)." },
    { 245, 300, "Thorium: Un'Goro, Plaguelands, Winterspring." },
  },
  Skinning = {
    { 1, 75, "Starting zones and Westfall/Loch Modan beasts." },
    { 75, 150, "Wetlands, Redridge, Hillsbrad (Medium Leather at 125+)." },
    { 150, 225, "Arathi, Stranglethorn, Swamp of Sorrows, Dustwallow (Heavy Leather)." },
    { 225, 300, "Un'Goro, Felwood, Plaguelands, Winterspring beasts (Rugged; Devilsaur in Un'Goro)." },
  },
  Herbalism = {
    { 1, 70, "Peacebloom, Silverleaf, Earthroot in starting zones." },
    { 70, 115, "Mageroyal, Briarthorn: Westfall, Redridge, Darkshore." },
    { 115, 170, "Bruiseweed, Wild Steelbloom, Kingsblood: Wetlands, Hillsbrad." },
    { 170, 230, "Liferoot, Fadeleaf, Goldthorn, Khadgar's Whisker: Arathi, Stranglethorn, Hinterlands." },
    { 230, 300, "Sungrass, Gromsblood, Dreamfoil, Mountain Silversage: Feralas, Felwood, Un'Goro, Winterspring." },
  },
  Fishing = {
    { 1, 75, "Any starting-zone water." },
    { 75, 150, "Westfall, Loch Modan, Wetlands. Buy Expert Fishing (Old Man Heming's book, Booty Bay) at 125." },
    { 150, 225, "Arathi, Stranglethorn, Desolace, Dustwallow." },
    { 225, 300, "Tanaris, Feralas, Azshara with a +Fishing pole or lure. Artisan from Nat Pagle (Dustwallow)." },
  },
}

---------------------------------------------------------------------------
-- Build the tab
---------------------------------------------------------------------------
local function InRange(lvl, a, b) return lvl >= a and lvl < b end

-- Returns a list of { topic, q, a, keywords, more } entries for this
-- character, in the order they should show. Entries marked more are left out
-- of the window until you search (they still answer /askah <words>).
local function NextTalents(text, lvl, n)
  local picks = {}
  for raw in text:gmatch("[^,]+") do
    local part = strtrim(raw)
    local from = tonumber(part:match("(%d+)"))
    if from and from >= lvl and #picks < n then picks[#picks + 1] = part end
  end
  return table.concat(picks, ", ")
end

function R.Entries()
  local out = {}
  local function Add(topic, q, a, kw, more) out[#out + 1] = { topic = topic, q = q, a = a, keywords = kw or "", more = more } end
  local lvl = Lvl()
  local class = Class()

  -- 1. Professions (ProfTips.lua): next step, cooldowns, what to sell
  if ns.ProfTips then
    local ok, err = pcall(ns.ProfTips.AddEntries, Add)
    if not ok then Add("Professions", "Error", tostring(err), "profession") end
  end

  -- 2. Gold: your bracket only
  for _, b in ipairs(R.GOLD) do
    if InRange(lvl, b[1], b[2]) then
      local t = {}
      for i = 1, math.min(#b[3], 4) do t[#t + 1] = "- " .. b[3][i] end
      Add("Gold", ("Level %d-%d"):format(b[1], math.min(b[2], 60)), table.concat(t, "\n"), "gold farm money")
    elseif lvl < b[1] then
      Add("Gold", ("Level %d-%d"):format(b[1], math.min(b[2], 60)), "- " .. table.concat(b[3], "\n- "), "gold farm money", true)
    end
  end
  Add("Gold", "Auction house", "- " .. table.concat(R.GOLD_ALWAYS, "\n- "), "gold ah flip sell", true)

  -- 2b. Commerce Authority / Durotar Supply rep (Forever)
  if lvl >= 10 then
    local fname = UnitFactionGroup("player") == "Horde" and "Durotar Supply and Logistics" or "Azeroth Commerce Authority"
    local cur = ""
    pcall(function()
      local r = ns.Data and ns.Data.Char and ns.Data.Char().reps
      if ns.Data and ns.Data.SnapshotQuests then pcall(ns.Data.SnapshotQuests); r = ns.Data.Char().reps end
      local x = r and r[fname]
      if x then
        cur = ("You: %s %d / %d. "):format(_G["FACTION_STANDING_LABEL" .. (x[1] or 0)] or "?", x[2] or 0, x[3] or 0)
      end
      if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
        local ci = C_CurrencyInfo.GetCurrencyInfo(3402)
        if ci and ci.quantity then cur = cur .. ("Merchant's Favor: %d."):format(ci.quantity) end
      end
    end)
    local route = table.concat(R.COMMERCE_ROUTE, "\n")
    if UnitFactionGroup("player") == "Horde" then
      route = route:gsub("Three Corners, Redridge %(Marcy Baker%)", "Durotar Supply camp, Barrens near Crossroads")
    end
    Add("Commerce Authority", "Fastest route to Honored", (cur ~= "" and cur .. "\n" or "") .. route,
      "commerce authority durotar supply rep reputation honored writ crate favor whale cunning", lvl < 35)
  end

  -- 2c. Prot warrior BiS and the fastest run order (BiS.lua)
  if ns.BiS then
    local ok, err = pcall(ns.BiS.AddEntries, Add, lvl, class)
    if not ok then Add("Prot BiS", "Error", tostring(err), "bis") end
  end

  -- 3. Leveling
  if lvl < 60 then
    local levT = ("Leveling (%d)"):format(lvl)
    for _, b in ipairs(R.ZONES) do
      if InRange(lvl, b[1], b[2]) then Add(levT, "Zones", b[3], "zone quest where") end
    end
    local d = {}
    for _, x in ipairs(R.DUNGEONS) do
      if lvl >= x[1] - 2 and lvl <= x[2] then
        d[#d + 1] = ("%s %d-%d%s"):format(x[3], x[1], x[2], x[5] and " |cff33ff99new|r" or "")
      end
    end
    if #d > 0 then Add(levT, "Dungeons", table.concat(d, " · "), "dungeon instance") end
    Add(levT, "XP tips", R.XP_TIPS, "xp rested buff", true)
  end

  local c = R.CLASSES[class]
  if c then
    local cn = (UnitClass("player")) or class
    local cT = cn
    for _, t in ipairs(c.talents) do
      if lvl <= t[2] then
        local nxt = NextTalents(t[3], lvl, 3)
        if nxt ~= "" then Add(cT, "Next talents", nxt, "talent build order") end
        Add(cT, "Talent build", t[3], "talent build order", true)
      end
    end
    local q = {}
    for _, x in ipairs(c.quests) do
      if x[1] <= lvl + 2 and x[1] >= lvl - 8 then q[#q + 1] = ("%d %s"):format(x[1], x[2]) end
    end
    if #q > 0 then Add(cT, "Class quests", table.concat(q, "\n"), "class quest") end
    Add(cT, "Spec", c.spec, "spec build", true)
    Add(cT, "Rotation", c.rotation, "rotation abilities", true)
    Add(cT, "Tips", c.tips .. "\n" .. ((ns.Style and ns.Style.MUTED) or "|cffeedc9c") .. "" .. c.url .. "|r", "tips", true)
  end

  return out
end

-- Item names load in the background; redraw the guide once they arrive.
local ev = CreateFrame("Frame")
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
ev:SetScript("OnEvent", function()
  if ev.pending or not ns.RefreshWindow then return end
  ev.pending = true
  C_Timer.After(0.5, function() ev.pending = nil; ns.RefreshWindow() end)
end)
