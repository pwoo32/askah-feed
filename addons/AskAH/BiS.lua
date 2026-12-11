-- BiS.lua
-- Protection Warrior best-in-slot list and the fastest way to get it, for the
-- Guide tab (warriors level 50+). Items you already have (worn, in bags or
-- bank) are ticked and dropped from the plan.
--
-- In WoW: Forever the Tier 0.5 chain (Deliana, Ironforge, level 58) trades the
-- 8 Battlegear of Valor pieces for a TANK version of Heroism (you pick tank or
-- melee at each hand-in). Those pieces beat every dungeon drop in their slot,
-- so the route is: collect all 8 Valor pieces, then upgrade them.
--
-- Sources (read 2026-12-10; the slot picks are the consensus, see B.PRERAID):
--   ForeverDungeonJournal Systems/Tier05Chain.lua (steps, items, tank versions)
--   outof.games/forever items 226865-226872 (tank Heroism stats)
--   LootGuard Forever Prot Warrior BiS (updated 2026-12-07)
--     https://www.lootguard.de/en/forever/bis/warrior/protection
--   timesaver.gg Forever Prot pre-raid BiS (updated 2026-12-09)
--   wowbis.app Forever Prot (verified 2026-12-07; lists Heroism for 55-60)
--   wowtbc.gg/warcraftforever Prot BiS, Method (2026-11-30), ConquestCapped (2026-12-08),
--   RankedBoost (2026-11-28); Undermine Reals: Method, Mobalytics, ConquestCapped
-- Drop sources checked against ForeverDungeonJournal Data/Dungeons.lua.
-- Barrow Deeps and Hyjal Summit opened 2026-12-09; no site has their loot yet.
local _, ns = ...

local B = {}
ns.BiS = B

-- Valor (Tier 0) pieces: the currency for Tier 0.5.
-- { itemID, name, reqLevel, source, step }
B.VALOR = {
  { 16735, "Bracers of Valor", 52, "BoE (AH) / LBRS & UBRS trash", 1 },
  { 16736, "Belt of Valor", 53, "BoE (AH) / Stratholme trash", 2 },
  { 16737, "Gauntlets of Valor", 54, "BoE (AH) / Stratholme: Ramstein", 2 },
  { 16734, "Boots of Valor", 54, "Scholomance: Kirtonos the Herald", 3 },
  { 16732, "Legplates of Valor", 56, "Stratholme Undead: Baron Rivendare", 3 },
  { 16733, "Spaulders of Valor", 55, "UBRS: Warchief Rend Blackhand", 3 },
  { 16731, "Helm of Valor", 57, "Scholomance: Darkmaster Gandling", 4 },
  { 16730, "Breastplate of Valor", 58, "UBRS: General Drakkisath", 4 },
}

-- Consensus of 7 Forever lists (read 2026-12-10): wowtbc.gg, Method (Nov 30),
-- ConquestCapped (Dec 8), LootGuard (Dec 7), timesaver.gg (Dec 9),
-- wowbis.app (Dec 7), RankedBoost (Nov 28, crafted-heavy). "n/3" = how many of
-- the three newest full lists (wowtbc, Method, ConquestCapped) pick it.
-- { slot, itemID, name, reqLevel, source, alternatives }
B.PRERAID = {
  { "Head", 226869, "Faceguard of Heroism", 58, "Tier 0.5 step 4 (Helm of Valor). 2/3", "Lionheart Helm (Method), Enchanted Thorium Helm (BS)" },
  { "Neck", 275736, "Horn of Ve'han", 60, "Quest: Work Well Done (Mount Hyjal). 3/3", "Tooth of Gnarr (UBRS), Medallion of Grand Marshal Morris (BoE)" },
  { "Shoulder", 226867, "Pauldrons of Heroism", 58, "Tier 0.5 step 3 (Spaulders of Valor). 2/3", "Stockade Pauldrons (BoE)" },
  { "Back", 272415, "Stalwart Cloak", 60, "Pix Xizzix, Booty Bay: 75 Undermine Reals. 3/3", "Redoubt Cloak (DM North tribute)" },
  { "Chest", 226872, "Chestguard of Heroism", 58, "Tier 0.5 step 4 (Breastplate of Valor). Lists split: wowtbc and Method take the melee Breastplate of Heroism (more threat), ConquestCapped the tank Chestguard (+9 Def)", "Deathbone Chestplate (Scholo)" },
  { "Wrist", 226865, "Wristguards of Heroism", 58, "Tier 0.5 step 1 (Bracers of Valor). 3/3", "Sentinel's Wristguards (BS)" },
  { "Hands", 226870, "Handguards of Heroism", 58, "Tier 0.5 step 2 (Gauntlets of Valor). 2/3", "Deathbone Gauntlets (Scholo)" },
  { "Waist", 272403, "Valiant's Waistguard", 60, "Pix Xizzix: 100 Undermine Reals. 2/3", "Waistguard of Heroism (T0.5 step 2, ConquestCapped's pick)" },
  { "Legs", 13498, "Handcrafted Mastersmith Leggings", 58, "UBRS: Goraluk Anvilcrack. 2/3", "Legguards of Heroism (T0.5 step 3, ConquestCapped's pick)" },
  { "Feet", 226871, "Sabatons of Heroism", 58, "Tier 0.5 step 3 (Boots of Valor). 3/3", "Deathbone Sabatons (Scholo)" },
  { "Ring", 272408, "Cutthroat's Signet", 60, "Pix Xizzix: 75 Undermine Reals. 2/3", "Ring of Awareness (75 Reals, +9 Def, ConquestCapped)" },
  { "Ring", 19325, "Don Julio's Band", 60, "Alterac Valley, Exalted. 2/3", "Band of the Steadfast Hero (Scholo: Kormok), Naglering" },
  { "Trinket", 272437, "Adaptive Combat Assistant", 60, "Pix Xizzix: 125 Undermine Reals. 3/3", "Defender's Grip Stabilizer (125 Reals), Force of Will" },
  { "Trinket", 18466, "Royal Seal of Eldre'Thalas", 58, "Quest: Codex of Defense (DM North library). 3/3", "Mark of Tyranny (UBRS quest), Force of Will" },
  { "Main hand", 11684, "Ironfoe", 55, "BRD: Emperor Dagran Thaurissan (Method)", "Persuader (BS, wowtbc), Felstriker (UBRS Rend, ConquestCapped), Dal'Rend's Sacred Charge" },
  { "Shield", 19321, "The Immovable Object", 60, "Alterac Valley, Exalted. 2/3", "Draconian Deflector (UBRS Drakkisath, ConquestCapped's pick)" },
  { "Ranged", 18323, "Satyr's Bow", 57, "DM East: Zevrim Thornhoof (wowtbc)", "Carapace Spine Crossbow (Strat UD), Gorewood Bow (EPL quest)" },
}

-- Undermine Reals: dropped by level 55+ dungeon bosses once per boss per day,
-- only after you take "Show Me the Money!" from Pix Xizzix (Booty Bay, 28.4 75.8).
-- Gear needs level 60. Sources: Method (Dec 1), Mobalytics (Nov 30), ConquestCapped.
B.REAL_ID = 226404
B.REALS = { { 272415, 75 }, { 272403, 100 }, { 272408, 75 }, { 272437, 125 } }

-- Level 60 raids (LootGuard). Barrow Deeps / Hyjal: loot not published yet.
B.RAID = {
  { "Head", 16963, "Helm of Wrath", "Onyxia's Lair" },
  { "Neck", 18205, "Eskhandar's Collar", "Onyxia's Lair" },
  { "Ring", 18813, "Ring of Binding", "Onyxia's Lair" },
  { "Main hand", 17075, "Vis'kag the Bloodletter", "Onyxia's Lair" },
}

-- Runs in order: Valor pieces first (they become Heroism; every chain step
-- needs them), then the rest. Every 55+ boss also drops Undermine Reals.
-- { name, level, { item ids (Valor or BiS) }, note }
B.RUNS = {
  { "Stratholme Undead", 56, { 16732 }, "Baron. ~8 Reals/hr. Tier 0.5 step 3 needs a 45-minute Baron run later." },
  { "Scholomance", 56, { 16734, 16731 }, "Kirtonos (Boots of Valor), Gandling (Helm of Valor, 57). Best Reals: ~11/hr." },
  { "Upper Blackrock Spire", 58, { 16733, 16730, 13498 }, "Rend: Spaulders of Valor. Drakkisath: Breastplate of Valor. Goraluk: Mastersmith Leggings. Needs the key from LBRS." },
  { "Blackrock Depths", 56, { 11684 }, "Emperor: Ironfoe. For Tier 0.5 later: Lord Incendius and Theldren (Ring of Law)." },
  { "Dire Maul East + North", 58, { 18323, 18466 }, "Zevrim: Satyr's Bow. North: Codex of Defense quest in the library (Royal Seal)." },
}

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

-- The Heroism piece each Valor piece turns into (having it = that Valor is done).
local UPGRADE = { [16735] = 226865, [16736] = 226866, [16737] = 226870, [16734] = 226871,
                  [16732] = 226868, [16733] = 226867, [16731] = 226869, [16730] = 226872 }
local function Done(id) return Have(id) or (UPGRADE[id] ~= nil and Have(UPGRADE[id])) end
B.Done = Done

function B.AddEntries(Add, lvl, class)
  if class ~= "WARRIOR" or lvl < 50 then return end
  local T = "Prot BiS"
  local GREEN, GREY, YELLOW = "|cff33ff33", "|cff999999", "|cffffd200"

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
      "Take \"Show Me the Money!\" from Pix Xizzix in Booty Bay first: bosses of level 55+ dungeons only drop Reals after that, once per boss per day. Save them now; the gear needs level 60.\n" ..
      table.concat(rl, ", ") .. "\n" .. GREY .. "Best: Scholomance and Stratholme Live (~11/hr), LBRS/UBRS (~9/hr).|r",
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

  local raid = {}
  for _, x in ipairs(B.RAID) do raid[#raid + 1] = ("%s: %s %s(%s)|r"):format(x[1], x[3], GREY, x[4]) end
  raid[#raid + 1] = GREY .. "Barrow Deeps and Hyjal Summit loot isn't published yet (opened Dec 9).|r"
  Add(T, "Raid BiS (60)", table.concat(raid, "\n"), "bis raid onyxia barrow deeps hyjal", true)
end
