-- BiS.lua
-- Protection Warrior best-in-slot list and the fastest way to get it, for the
-- Guide tab (warriors level 50+). Items you already have (worn, in bags or
-- bank) are ticked and dropped from the plan.
--
-- In WoW: Forever the Tier 0.5 chain (Deliana, Ironforge, level 58) trades the
-- Battlegear of Valor pieces for a TANK version of Heroism (you pick tank or
-- melee at each hand-in). Valor pieces are chain inputs and useful interim
-- gear; exact slot value depends on the current Forever item data and your set.
--
-- Sources (read 2026-12-11; separate client-seen data from classic-derived
-- acquisition claims in docs/Prot-Warrior-BiS.md):
--   TheForeverEra Prot pre-raid BiS, client build 1.60.1.71346 (Dec 9)
--     https://theforeverera.com/en/bis/warrior/protection/pre-raid/
--   WoWhead Forever Protection Warrior BiS (balanced/defensive/offensive sets,
--     threat effects and raid uncertainty):
--     https://www.wowhead.com/forever/guide/classes/warrior/protection/bis-gear
--   Method (Nov 30; pre-raid section still marked WIP):
--     https://www.method.gg/wow-forever/class-guides/protection-warrior/bis-gear-and-stats
--   METAMMO live client item score, build 1.60.1.71346 (Dec 9; some sources
--     unknown, so used for candidate discovery, not as a route):
--     https://metammo.com/wow-forever/bis/protection-warrior
--   ForeverDungeonJournal Systems/Tier05Chain.lua for Warrior quest steps;
--   current addon AskQuest Route.lua for its detailed step-by-step sequence.
-- 2026-12-13: PRERAID rewritten with exact sources (boss, wing, Classic drop
--   chance, quest giver and coordinates, vendor price, recipe mats, BoE) after
--   re-reading Wowhead Forever (Nov 29), TheForeverEra (Dec 10), Method's Horn
--   of Ve'han guide, warcraft.wiki.gg and Forever's QuestieDB data. Fixed the
--   crossbow ID (18738, was 13359). Band of Resolution dropped: its Argent Dawn
--   quest is not in Forever's quest data. The step-by-step version is AskQuest's
--   BiSGuide.lua (/aq bis).
-- Drop rates/quests marked Classic-derived by source sites are not Forever
-- confirmation. Never infer Barrow Deeps/Hyjal drops from Classic lists.
local _, ns = ...

local B = {}
ns.BiS = B

-- Valor (Tier 0) pieces: the currency for Tier 0.5.
-- { itemID, name, reqLevel, source, step }
B.VALOR = {
  { 16735, "Bracers of Valor", 52, "BoE (AH) / LBRS & UBRS trash (Classic-derived source; verify in game)", 1 },
  { 16736, "Belt of Valor", 53, "BoE (AH) / Stratholme trash (Classic-derived source; verify in game)", 2 },
  { 16737, "Gauntlets of Valor", 54, "BoE (AH) / Stratholme: Ramstein (Classic-derived source; verify in game)", 2 },
  { 16734, "Boots of Valor", 54, "Scholomance: Kirtonos (Classic-derived source; verify in game)", 3 },
  { 16732, "Legplates of Valor", 56, "Stratholme Undead: Baron Rivendare (Classic-derived source; verify in game)", 3 },
  { 16733, "Spaulders of Valor", 55, "UBRS: Rend (Classic-derived source; verify in game)", 3 },
  { 16731, "Helm of Valor", 57, "Scholomance: Darkmaster Gandling (Classic-derived source; verify in game)", 4 },
  { 16730, "Breastplate of Valor", 58, "UBRS: General Drakkisath (Classic-derived source; verify in game)", 4 },
}

-- Practical targets, not one mathematically universal BiS set. Progression
-- choices prefer tank stats and obtainable sources; see the companion doc for
-- alternatives, item-effect caveats, faction/level gates, and uncertainty.
-- { slot, itemID, name, reqLevel, source, alternatives }
B.PRERAID = {
  { "Head", 226869, "Faceguard of Heroism", 0, "Tier 0.5 hand-in 4: Saving the Best for Last, Deliana, Ironforge (43.6, 52.7); needs Helm of Valor (Gandling, Scholomance) + Breastplate of Valor (Drakkisath, UBRS); chain needs level 58", "Lionheart Helm (12640; BoE Blacksmithing craft, buy on the AH; threat, no stamina)" },
  { "Neck", 0, "Horn of Ve'han", 60, "Mount Hyjal quest Work Well Done (Tiala Whitemane, Summit of Eternity 68.8, 50.6 -> Ketharas 73.3, 81.9)", "Verek's Collar (11755; Verek, BRD, about 12%); Talisman of Evasion (13177; War Master Voone, LBRS, about 20%)" },
  { "Shoulder", 226867, "Pauldrons of Heroism", 0, "Tier 0.5 hand-in 3: Anthion's Parting Words; needs Spaulders of Valor (Rend, UBRS, about 19.8%)", "Spaulders of Valor (16733) until upgraded" },
  { "Back", 272415, "Stalwart Cloak", 60, "Pix Xizzix, Booty Bay (28.5, 75.9): 75 Undermine Reals", "Redoubt Cloak (18495; Gordok Tribute chest, Dire Maul North tribute run, about 24.8%)" },
  { "Chest", 226872, "Chestguard of Heroism", 0, "Tier 0.5 hand-in 4: Saving the Best for Last; needs Breastplate of Valor (Drakkisath, UBRS, about 7%)", "Breastplate of the Chromatic Flight (12895; quest to Jeziba, Chromatic Carapace from Gyth about 1%)" },
  { "Wrist", 226865, "Wristguards of Heroism", 0, "Tier 0.5 hand-in 1: An Earnest Proposition (15 Winterspring Blood Samples, 20g, Bracers of Valor)", "Bracers of Valor (16735; BoE, buy on the AH or Quartermaster Zigris, LBRS)" },
  { "Hands", 226870, "Handguards of Heroism", 0, "Tier 0.5 hand-in 2: Just Compensation; needs Belt + Gauntlets of Valor (both BoE)", "Sentinel's Gloves (250552; Blacksmithing 250, req. 50); Gauntlets of Valor (16737; BoE, Ramstein, Stratholme)" },
  { "Waist", 272403, "Valiant's Waistguard", 60, "Pix Xizzix, Booty Bay: 100 Undermine Reals", "Waistguard of Heroism (226866; Tier 0.5 hand-in 2); Sentinel's Waistguard (250572; Blacksmithing 250)" },
  { "Legs", 12935, "Warmaster Legguards", 58, "Warchief Rend Blackhand, Upper Blackrock Spire, about 19.8% (Classic data)", "Handcrafted Mastersmith Leggings (13498; Goraluk Anvilcrack, UBRS); Legguards of Heroism (226868; Tier 0.5); Legplates of Vigilance (22328; Jarien, Stratholme, about 20%)" },
  { "Feet", 226871, "Sabatons of Heroism", 0, "Tier 0.5 hand-in 3: Anthion's Parting Words; needs Boots of Valor (Kirtonos, Scholomance)", "Furbolg Berserker's Boots (287033; BoE, Blackmaw Hold trash, buy on the AH)" },
  { "Ring", 272408, "Cutthroat's Signet", 60, "Pix Xizzix, Booty Bay: 75 Undermine Reals", "Band of the Steadfast Hero (22331; Kormok, Scholomance, summoned with the Tier 0.5 brazier, about 20%)" },
  { "Ring", 19325, "Don Julio's Band", 60, "Thanthaldis Snowgleam, AV entrance (Alterac Mountains 39.5, 81.7): Stormpike Exalted, about 76g", "Band of Flesh (13373; Ramstein, Stratholme, about 14.7%)" },
  { "Trinket", 18466, "Royal Seal of Eldre'Thalas", 58, "Quest Codex of Defense: the Codex (18357, BoE, drops in Dire Maul or buy on the AH) to Lorekeeper Kildrath, Dire Maul West", "A defensive on-use trinket you own" },
  { "Trinket", 272437, "Adaptive Combat Assistant", 60, "Pix Xizzix, Booty Bay: 125 Undermine Reals", "A survival trinket when incoming damage is the problem" },
  { "Main hand", 279261, "Greenhammer", 60, "Blacksmithing 300: 16 Heavy Thorium Bar, 1 Legionite Bar, 2 Malleable Essence of Nature (plans source not public yet)", "Ironfoe (11684; Emperor Dagran Thaurissan, BRD, under 1-2%)" },
  { "Shield", 19321, "The Immovable Object", 60, "Thanthaldis Snowgleam, AV entrance: Stormpike Exalted, about 80g", "Draconian Deflector (12602; General Drakkisath, UBRS); Evergreen Shield (279262; Blacksmithing 300)" },
  { "Ranged", 18738, "Carapace Spine Crossbow", 55, "Nerub'enkan, Stratholme Undead side, about 20% (Classic data)", "Satyr's Bow (18323; Zevrim Thornhoof, Dire Maul East); Willey's Portable Howitzer (13380; Cannon Master Willey, Stratholme Live, about 20%)" },
}

-- Undermine Reals: eligible dungeon bosses level 52+ drop them once daily.
-- The level-55 quest must be active when a new Real is looted. (Wowhead, Nov 26)
B.REAL_ID = 226404
B.REALS = { { 272415, 75 }, { 272403, 100 }, { 272408, 75 }, { 272437, 125 } }

-- Observed Forever raid candidates (Dec 11), not a ranked or complete set.
B.RAID = {
  { "Head", 0, "Warrior helm token", "Onyxia; observed Forever loot" },
  { "Neck", 18205, "Eskhandar's Collar", "Onyxia; observed Forever loot" },
  { "Ring", 18813, "Ring of Binding", "Onyxia; observed Forever loot" },
  { "Main hand", 17075, "Vis'kag the Bloodletter", "Onyxia; observed Forever loot" },
  { "Chest", 0, "Ironoak Breastplate; Dynastic Breastplate", "Hyjal: Bandalar / Ancient of Decay; observed Forever loot" },
  { "Waist", 0, "Rootbound Girdle", "Ancient of Decay, Hyjal; observed Forever loot" },
  { "Legs", 0, "Legguards of the Last Stand", "Time-Lost Battalion, Hyjal; observed Forever loot" },
  { "Shoulder", 0, "Pauldrons of Zin-Azshari; Drake Root Pauldrons", "Time-Lost Battalion / Nythus, Hyjal; observed Forever loot" },
  { "Head / feet", 0, "Helm of the Empty Vessel; Monolith Sabatons", "Gharalis, Hyjal; observed Forever loot" },
  { "Shield", 0, "Crystalline Rampart; Barrow Bastion", "Barrow Deeps; observed Forever loot" },
}

-- Runs in order: Valor pieces first (they become Heroism; every chain step
-- needs them), then the rest. Eligible level-52+ dungeon bosses may drop Reals.
-- { name, level, { item ids (Valor or BiS) }, note }
B.RUNS = {
  { "Blackrock Depths", 55, { 11755, 11684 }, "Level-55 route: compare Verek's Collar (Forever item stats; Classic-derived drop source) with your current neck. Ironfoe from Emperor is a long-term proc target, not mandatory; source is Classic-derived, not server-confirmed." },
  { "Lower Blackrock Spire", 55, { 13177 }, "War Master Voone: Talisman of Evasion (requires 55; Forever stats seen, drop source Classic-derived). Also work toward the UBRS key quest chain." },
  { "Scholomance", 56, { 16734, 16731 }, "Kirtonos (Valor boots), Gandling (Valor helm; 57 req). Kormok is a ring candidate at 57. Respect group/wing readiness." },
  { "Stratholme", 56, { 16732, 16737, 18738 }, "Baron: Valor legs; Ramstein: Valor gloves and ring candidate; Nerub'enkan: ranged crossbow. Complete the timed Baron step only when its quest is active." },
  { "Upper Blackrock Spire", 58, { 16733, 16730, 12935, 13498 }, "Rend: Valor spaulders and Warmaster Legguards. Drakkisath: Valor chest and Draconian Deflector. Goraluk: Mastersmith Leggings. Requires key; plan for the group." },
  { "Dire Maul East + North", 58, { 18323, 18466 }, "East: Zevrim's Satyr's Bow; North: Codex of Defense quest for Royal Seal. These are separate wings/objectives." },
  { "Tier 0.5 Warrior chain", 58, { 226865, 226866, 226867, 226868, 226869, 226870, 226871, 226872 }, "The Heroism items themselves have no level requirement; chain quests require level 58. Follow the active AskQuest guide and choose tank rewards for survival. ConquestCapped and Forever quest tables keep Three Kings (8961), with Executor Asharell in Burning Steppes; a Wowhead guide conflicts, so verify the live quest objective. Gather only active-step materials." },
}

-- Common Fury PvP target profile: 17/34/0, dual-wield, without Piercing Howl.
-- Top-player gear is a useful target set, not a single mandatory loadout.
-- Forever item presence/stat data is distinguished from Classic-derived drops.
B.FURY_PVP_DW = {
  spec = "fury-pvp",
  label = "Fury PvP 17/34/0 dual wield",
  slots = {
    { slot = "Head", items = {
      { id = 12640, name = "Lionheart Helm", kind = "target", source = "Blacksmithing craft; current Forever item data", note = "Expensive; compare stamina-heavy PvP helm if you need survivability." },
    } },
    { slot = "Neck", items = {
      { id = 15411, name = "Mark of Fordring", kind = "target", source = "In Dreams quest reward; item/source route is Classic-derived" },
    } },
    { slot = "Shoulder", items = {
      { id = 272637, name = "Premier Mortarplate Shoulders", kind = "target", source = "Forever item 272637 is current-client data; acquisition route needs in-game confirmation" },
      { id = 12610, name = "Runic Plate Shoulders", kind = "alternative", source = "Classic-derived dungeon/craft data; verify availability" },
    } },
    { slot = "Back", items = {
      { id = 272414, name = "Howler's Furs", kind = "target", source = "Forever item 272414; acquisition route needs in-game confirmation" },
    } },
    { slot = "Chest", items = {
      { id = 252484, name = "Timbermaw Tunic", kind = "target", source = "Forever item 252484; reputation/craft route needs in-game confirmation" },
      { id = 16730, name = "Breastplate of Valor", kind = "step", source = "Stratholme/UBRS source is Classic-derived; interim plate" },
    } },
    { slot = "Wrist", items = {
      { id = 12936, name = "Battleborn Armbraces", kind = "target", source = "Classic-derived source; verify in-game" },
    } },
    { slot = "Hands", items = {
      { id = 15063, name = "Devilsaur Gauntlets", kind = "target", source = "Leatherworking craft; classic-derived recipe, verify current recipe/materials" },
      { id = 250552, name = "Sentinel's Gloves", kind = "alternative", source = "New Forever Blacksmithing craft; req. 50, recipe access needs in-game confirmation" },
    } },
    { slot = "Waist", items = {
      { id = 272403, name = "Valiant's Waistguard", kind = "target", source = "Undermine Reals vendor; 100 Reals, level 60 item" },
      { id = 250572, name = "Sentinel's Waistguard", kind = "alternative", source = "New Forever Blacksmithing craft; req. 50, recipe access needs in-game confirmation" },
    } },
    { slot = "Legs", items = {
      { id = 15062, name = "Devilsaur Leggings", kind = "target", source = "Leatherworking craft; classic-derived recipe, verify current recipe/materials" },
    } },
    { slot = "Feet", items = {
      { id = 226857, name = "Battleboots of Heroism", kind = "target", source = "Warrior Tier 0.5 chain; chain requires level 58; Forever item stats confirmed" },
    } },
    { slot = "Ring", items = {
      { id = 19325, name = "Don Julio's Band", kind = "target", source = "Stormpike Guard Exalted; verify current vendor reward" },
      { id = 272408, name = "Cutthroat's Signet", kind = "target", source = "Undermine Reals vendor; 75 Reals, level 60 item" },
    } },
    { slot = "Main hand", items = {
      { id = 12940, name = "Dal'Rend's Sacred Charge", kind = "target", source = "Upper Blackrock Spire; drop source/rate is Classic-derived" },
      { id = 11684, name = "Ironfoe", kind = "alternative", source = "Blackrock Depths Emperor; source/proc behavior not Forever-verified" },
      { id = 17705, name = "Thrash Blade", kind = "step", source = "Quest reward; source/route is Classic-derived, good earlier comparison target" },
    } },
    { slot = "Off hand", items = {
      { id = 12939, name = "Dal'Rend's Tribal Guardian", kind = "target", source = "Upper Blackrock Spire; drop source/rate is Classic-derived" },
      { id = 17705, name = "Thrash Blade", kind = "alternative", source = "Quest reward; source/route is Classic-derived; use only if it beats current off-hand" },
    } },
    { slot = "Trinket", items = {
      { id = 13965, name = "Blackhand's Breadth", kind = "target", source = "Upper Blackrock Spire quest reward; classic-derived route, verify current" },
      { id = 22321, name = "Heart of Wyrmthalak", kind = "target", source = "Lower Blackrock Spire boss; drop source/rate is Classic-derived" },
    } },
    { slot = "Ranged", items = {
      { id = 19107, name = "Bloodseeker", kind = "target", source = "Alterac Valley reputation reward; verify rank/vendor gate in-game" },
    } },
  },
}

-- Shared lookup for tooltip annotations. Preserve Prot slot names and expose
-- named alternatives with explicit item IDs; prose-only alternatives cannot
-- be reliably tagged and are intentionally omitted.
local function normalizeSpec(spec)
  spec = tostring(spec or ""):lower():gsub("_", "-")
  if spec == "prot" or spec == "protection" or spec == "prot-bis" then return "prot" end
  if spec == "fury-pvp" or spec == "fury" then return "fury-pvp" end
  return spec
end

local TOOLTIP_TARGETS = {}
local function indexTarget(id, spec, kind, name, slot, source, suffix)
  if id and id > 0 then
    TOOLTIP_TARGETS[spec] = TOOLTIP_TARGETS[spec] or {}
    TOOLTIP_TARGETS[spec][id] = { kind = kind, name = name, slot = slot, source = source, suffix = suffix }
  end
end
for _, x in ipairs(B.PRERAID) do
  indexTarget(x[2], "prot", "target", x[3], x[1], x[5])
  for name, id in (x[6] or ""):gmatch("([%w'%- ]+)%s*%((%d+)[^)]*%)") do
    indexTarget(tonumber(id), "prot", "alternative", name:gsub("^%s+", ""):gsub("%s+$", ""), x[1], x[5])
  end
end
for _, x in ipairs(B.FURY_PVP_DW.slots) do
  for _, item in ipairs(x.items) do
    indexTarget(item.id, "fury-pvp", item.kind, item.name, x.slot, item.source)
  end
end
B.IndexTarget = indexTarget -- WarlockGear.lua adds the warlock list
function B.TooltipTarget(itemID, spec)
  local bySpec = TOOLTIP_TARGETS[normalizeSpec(spec)]
  return bySpec and bySpec[tonumber(itemID)] or nil
end

-- Tier 0.5 chain (Forever): what each hand-in takes. Step 0 = errands between.
B.T05 = {
  { 1, "Bracers of Valor + 15 Winterspring Blood Samples (beasts in Winterspring) + 20g -> Deliana, Ironforge. Pick the tank Wristguards." },
  { 0, "Mux, Gadgetzan: Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash (Burning Steppes), 40g; 12 each Scorched/Frozen/Stable Ectoplasm (Silithus, Winterspring, E. Plaguelands); Magma Lord Bokk's core; Fel Elemental Rod (40g, Vi'el, Winterspring)." },
  { 2, "Belt + Gauntlets of Valor -> Deliana: Immoveable Gloves and Belt box." },
  { 3, "Anthion outside Stratholme (Ghost Revealer); 45-minute Baron run for Ysida. Boots + Legplates + Spaulders of Valor -> Immoveable Boots, Legs and Shoulders box." },
  { 0, "Anthion: 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hides; Theldren (BRD Ring of Law). Bodley (Blackrock Mountain): Incendius, Emberseer, Asharell drops + Hallowed Brazier (Argent Dawn Honored); a relic; a summon; 20 Bloodkelp; 40 Blackrock Bracers + Flask of Supreme Power; Lord Valthalak in UBRS." },
  { 4, "Helm + Breastplate of Valor -> Deliana: Immoveable Helm and Chestpiece box." },
}

local function Have(id)
  if id == 0 then -- Horn of Ve'han: no item ID in our data; the quest that gives it is the check
    local q = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    return q and q(93848) and true or false
  end
  local f = (C_Item and C_Item.GetItemCount) or GetItemCount
  local ok, n = pcall(f, id, true)
  if ok and n and n > 0 then return true end
  for slot = 1, 19 do
    local l = GetInventoryItemLink and GetInventoryItemLink("player", slot)
    if l and tonumber(l:match("item:(%d+)")) == id then return true end
  end
  return false
end
B.Have = Have

local info = {}
for _, x in ipairs(B.PRERAID) do info[x[2]] = { name = x[3], req = x[4], slot = x[1]:lower() } end
for _, v in ipairs(B.VALOR) do info[v[1]] = { name = v[2], req = v[3], slot = "Valor for Tier 0.5" } end
info[13177] = { name = "Talisman of Evasion", req = 55, slot = "neck" }
info[11684] = { name = "Ironfoe", req = 55, slot = "main hand" }

-- The Heroism piece each Valor piece turns into (having it = that Valor is done).
local UPGRADE = { [16735] = 226865, [16736] = 226866, [16737] = 226870, [16734] = 226871,
                  [16732] = 226868, [16733] = 226867, [16731] = 226869, [16730] = 226872 }
local function Done(id) return Have(id) or (UPGRADE[id] ~= nil and Have(UPGRADE[id])) end
B.Done = Done

function B.AddEntries(Add, lvl, class)
  if class ~= "WARRIOR" or lvl < 50 then return end
  local T = "Prot BiS"
  local GREEN, GREY, YELLOW = "|cff33ff33", "|cff999999", "|cffffd200"

  Add(T, "Step-by-step: where to get every piece (/aq bis)",
    "Type /aq bis (or pick Prot BiS in the Full guide). It opens a window like the Alterac Valley guide: each piece with its boss and dungeon wing, drop chance, quest giver and coordinates, vendor and price, recipe and materials, and whether it's BoE so you can buy it on the AH. Steps tick themselves when the item is in your bags, bank or equipped. Needs AskQuest 0.9.11.",
    "bis guide step by step where to get drop chance boe ah aq bis", true)

  -- Next runs: the ones with pieces you still need.
  local plan, shown = {}, 0
  for _, r in ipairs(B.RUNS) do
    local need = {}
    for _, id in ipairs(r[3]) do
      local x = info[id]
      if x and not Done(id) then
        local later = x.req > lvl
        need[#need + 1] = (later and GREY or "") .. x.name .. " (" .. x.slot .. (later and (", " .. x.req) or "") .. ")" .. (later and "|r" or "")
      end
    end
    if #need > 0 and shown < 4 then
      shown = shown + 1
      local when = r[2] > lvl and (GREY .. (" at %d"):format(r[2]) .. "|r") or ""
      plan[#plan + 1] = ("%d. %s%s|r%s: %s\n   %s%s|r"):format(shown, YELLOW, r[1], when, table.concat(need, ", "), GREY, r[4])
    end
  end
  if #plan > 0 then
    Add(T, "Fastest route (next runs)", table.concat(plan, "\n"), "bis gear best in slot route dungeon upgrade prot tank")
  end

  -- A level-aware starting plan: this is deliberately separate from level-60
  -- BiS so the level requirement is obvious to the owner while gearing now.
  if lvl >= 50 and lvl < 60 then
    Add(T, ("Start here at level %d"):format(lvl),
      "1. Keep a one-hand weapon and shield equipped for dungeon tanking. Upgrade the weakest slot first; don't chase one rare proc weapon while your health/armor is low.\n" ..
      "2. At level 55, accept Show Me the Money! from Pix Xizzix in Booty Bay (28.4, 75.8) before looting a new Real. Wowhead says eligible dungeon bosses level 52+ can drop Reals once per boss/day; the quest-level gate is separate.\n" ..
      "3. At 55, compare Verek's Collar (BRD; item 11755, requires 51) and Talisman of Evasion (Voone, LBRS; item 13177, requires 55) with your current neck. Their Forever stats are documented, but those drop sources/rates are Classic-derived and not server-confirmed.\n" ..
      "4. At 56-58, combine Scholomance, Stratholme and UBRS runs: they supply Valor pieces for Warrior Tier 0.5 and direct upgrades. Choose a run that helps more than one slot.\n" ..
      "5. Start Tier 0.5 when eligible (level 58 in the current guide); follow the step-by-step AskQuest chain. Pick the tank Heroism option at each relevant hand-in unless you deliberately want the melee threat trade.\n" ..
      "6. At 60, compare Reals gear, AV rewards and the Mount Hyjal quest reward to your actual set before spending time or currency.",
      "prot warrior level 55 tank start route level 56 57 58 gearing", true)
  end

  Add(T, "Tank stats and the 440 question",
    "Use a set for the job: enough health and armor to survive first, then reliable mitigation, then threat where it doesn't make you too fragile. Stamina above 20 now gives 15 health per point in Forever; Defense adds avoidance/block and reduces crit chance. Expertise to 6.5% dodge soft cap and hit toward the commonly used 8% target are threat/consistency goals, not reasons to wear unsafe gear.\n" ..
    "440 Defense is the conventional level-63 boss crit-immunity target, not a universal gear order. Defense still adds avoidance/block beyond 440. WoWhead's Forever tank guide says raid damage was not yet established and discusses Shield Block pushing crits off the attack table while its charges remain. Recent players disagree on the practical requirement in newly opened raids. Build defensively, keep Shield Block active, then adjust with your raid lead and healers after seeing the encounter.",
    "prot tank stamina defense 440 hit expertise crit shield block threat", true)

  -- Valor -> Heroism progress
  local have, list = 0, {}
  for _, v in ipairs(B.VALOR) do
    local ok = Done(v[1])
    if ok then have = have + 1 end
    list[#list + 1] = (ok and GREEN or "") .. v[2] .. (ok and "|r" or (GREY .. " (" .. v[4] .. ")|r"))
  end
  local t05 = {}
  for _, s in ipairs(B.T05) do t05[#t05 + 1] = (s[1] > 0 and ("Step %d: "):format(s[1]) or "   then: ") .. s[2] end
  Add(T, ("Tier 0.5: %d of 8 Valor pieces"):format(have),
    "Valor pieces become tank Heroism at Deliana, Ironforge (level 58).\n" .. table.concat(list, ", ") ..
    "\n" .. GREY .. table.concat(t05, "\n") .. "|r",
    "tier 0.5 heroism valor deliana anthion bodley quest chain t0.5", lvl < 56)

  -- Undermine Reals (Pix Xizzix, Booty Bay)
  if lvl >= 55 then
    local f = (C_Item and C_Item.GetItemCount) or GetItemCount
    local ok, reals = pcall(f, B.REAL_ID, true)
    reals = (ok and reals) or 0
    local need, rl = 0, {}
    for _, r in ipairs(B.REALS) do
      local x = info[r[1]]
      local got = Have(r[1])
      if not got then need = need + r[2] end
      rl[#rl + 1] = (got and GREEN or "") .. ("%s (%d)"):format(x and x.name or r[1], r[2]) .. (got and "|r" or "")
    end
    Add(T, ("Undermine Reals: %d of %d"):format(reals, need),
      "Wowhead's Forever guide (Nov 26) says eligible dungeon bosses level 52+ drop Reals once per boss per day (last bosses may drop 3; mini-bosses do not). Show Me the Money! is a separate level-55 quest: accept it before looting a new Real. The listed tank gear requires level 60.\n" ..
      table.concat(rl, ", "),
      "undermine real reals pix xizzix booty bay currency vendor tarnished", false)
  end

  -- Slot list (search "bis" to see it)
  local slots = {}
  for _, x in ipairs(B.PRERAID) do
    local got = Have(x[2])
    slots[#slots + 1] = ("%s%s: %s|r %s(%s%s)%s|r"):format(got and GREEN or "", x[1], x[3], GREY, x[5],
      (x[4] > lvl and not got) and (", level " .. x[4]) or "", x[6] and ("\n      or: " .. x[6]) or "")
  end
  Add(T, "Pre-raid BiS by slot", table.concat(slots, "\n"), "bis gear best in slot list prot tank preraid", true)

  Add(T, "How to choose each slot",
    "Tank-oriented targets: Faceguard, Pauldrons, Chestguard, Wristguards, Handguards, Waistguard, Legguards and Sabatons of Heroism from the Warrior Tier 0.5 chain. Collect Valor first; the exact required Valor pieces appear in the chain step. For chest, the Heroism Chestguard is the defensive pick; Breastplate of Heroism is a deliberate threat trade.\n" ..
    "Direct dungeon candidates: Verek's Collar (BRD, req. 51), Talisman of Evasion (LBRS, req. 55), Band of the Steadfast Hero (Scholomance, req. 57), Warmaster Legguards (UBRS, req. 58), Royal Seal of Eldre'Thalas (Codex of Defense, DM North), and Draconian Deflector (UBRS). Drop sources based on Classic data need an in-game confirmation.\n" ..
    "Level 60: Stalwart Cloak, Cutthroat's Signet, Valiant's Waistguard and Adaptive Combat Assistant from Pix Xizzix (375 Reals in all); The Immovable Object and Don Julio's Band at Stormpike Exalted; Horn of Ve'han from Work Well Done in Mount Hyjal. Band of Resolution is left out: its Argent Dawn quest is not in Forever's quest data. Don't use the Horde-only Mark of Tyranny quest as an Alliance recommendation.",
    "prot bis heroism tier 0.5 shield cloak ring neck legs dungeon item sources", true)

  local raid = {}
  for _, x in ipairs(B.RAID) do raid[#raid + 1] = ("%s: %s %s(%s)|r"):format(x[1], x[3], GREY, x[4]) end
  raid[#raid + 1] = GREY .. "These are observed raid-loot candidates, not a ranked or complete tank BiS set. WoWForeverRaid reports sampled live drops through Dec 11 across Hyjal; Barrow coverage is partial, with final prison bosses lacking observations. Check current item effects and assigned role before treating any as an upgrade.|r"
  Add(T, "Raid BiS (60)", table.concat(raid, "\n"), "bis raid onyxia barrow deeps hyjal", true)

  -- Separate damage PvP profile. This is gear guidance for the popular DW
  -- build, not a change to the Protection plan above.
  local F = "Fury PvP"
  local furyLines = {}
  for _, slot in ipairs(B.FURY_PVP_DW.slots) do
    local targets = {}
    for _, item in ipairs(slot.items) do
      targets[#targets + 1] = (item.kind == "target" and YELLOW or GREY) .. item.name .. "|r" ..
        (item.kind ~= "target" and (" [" .. item.kind .. "]") or "")
    end
    furyLines[#furyLines + 1] = slot.slot .. ": " .. table.concat(targets, " / ")
  end
  Add(F, "17/34/0 dual-wield PvP gear targets", table.concat(furyLines, "\n") ..
    "\nThese are practical targets inferred from current top-player gear samples, not a proven 17/34-only BiS ranking. Several acquisition routes are Classic-derived; confirm drops, recipes and rank gates in game. Current Forever item data and route confidence are documented in the companion guide.",
    "fury warrior pvp gear bis 17 34 0 dual wield targets", true)
  Add(F, "Fury PvP gearing route",
    "Build: 17/34/0 dual wield, without Piercing Howl. At level 58, don't wait for a complete level-60 set: use your strongest two one-handers, keep enough stamina for battleground survival, and replace weak slots as they come.\n" ..
    "1. Start the reliable craft/reputation tracks: Lionheart Helm (Blacksmith), Devilsaur set (Leatherworking), and Stormpike rewards. Check the live recipe, materials and faction/rank gates before spending gold.\n" ..
    "2. Target the Dal'Rend pair from UBRS when the group is ready; it is a set-based dual-wield target seen on current Fury ladders, but the loot route/rate is Classic-derived. Ironfoe is a proc alternative, not a guaranteed upgrade: compare its observed Forever proc behavior and your actual weapon pair.\n" ..
    "3. Use current-client Forever alternatives as stepping stones: Sentinel's Gloves/Waistguard are level-50 crafts; Heroism boots require starting the level-58 T0.5 chain. At 60, Valiant's Waistguard and Cutthroat's Signet cost 100 and 75 Undermine Reals; accept Show Me the Money! before looting new Reals.\n" ..
    "4. For PvP trinkets, use Blackhand's Breadth plus a second damage or survival trinket that you actually own; the sampled Heart of Wyrmthalak is not a mandatory pick. Alliance can use its own PvP insignia; don't follow Horde-only reward instructions.\n" ..
    "Top-player samples combine specs and gear situations. Use target labels as a shopping/upgrade shortlist, not as an automatic slot-score result. Forever item-seen evidence does not confirm the Classic-derived drop/quest routes.",
    "fury warrior pvp route level 58 gearing dual wield dal rend 17 34 0", true)
end
