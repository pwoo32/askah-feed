-- BiS.lua
-- Protection Warrior best-in-slot list and the fastest run order to get it,
-- for the Guide tab (warriors level 50+). Items you already have (worn, in
-- bags or bank) are ticked and dropped from the run plan.
--
-- Sources (read 2026-12-10):
--   LootGuard Forever Prot Warrior BiS (updated 2026-12-07, patch 1.60.1)
--     https://www.lootguard.de/en/forever/bis/warrior/protection
--   timesaver.gg Forever Prot pre-raid BiS (updated 2026-12-09)
--     https://timesaver.gg/tools/wow-forever/bis/warrior/protection
--   wowbis.app Forever Prot (verified 2026-12-07)
-- Every drop source below was checked against ForeverDungeonJournal's own
-- Forever loot tables (Data/Dungeons.lua), which differ from Classic in places
-- (Stoneform Shoulders drop from Kirtonos, Ribsteel Footguards from Urok).
-- Barrow Deeps and Hyjal Summit opened 2026-12-09; no site has their loot yet.
local _, ns = ...

local B = {}
ns.BiS = B

-- { slot, itemID, name, reqLevel, source }
B.PRERAID = {
  { "Head", 16731, "Helm of Valor", 57, "Scholomance: Darkmaster Gandling" },
  { "Neck", 13141, "Tooth of Gnarr", 58, "UBRS: General Drakkisath" },
  { "Shoulder", 13955, "Stoneform Shoulders", 56, "Scholomance: Kirtonos the Herald" },
  { "Back", 18495, "Redoubt Cloak", 58, "Dire Maul North: Gordok Tribute" },
  { "Chest", 16730, "Breastplate of Valor", 58, "UBRS: General Drakkisath" },
  { "Wrist", 13400, "Vambraces of the Sadist", 54, "Stratholme Live: Timmy the Cruel" },
  { "Hands", 13162, "Reiver Claws", 56, "LBRS: Overlord Wyrmthalak" },
  { "Waist", 13502, "Handcrafted Mastersmith Girdle", 58, "UBRS: Goraluk Anvilcrack" },
  { "Legs", 16732, "Legplates of Valor", 56, "Stratholme Undead: Baron Rivendare" },
  { "Feet", 13259, "Ribsteel Footguards", 56, "LBRS: Urok Doomhowl" },
  { "Ring", 11669, "Naglering", 54, "BRD: Golem Lord Argelmach" },
  { "Ring", 18500, "Tarnished Elven Ring", 56, "Dire Maul North: Gordok Tribute" },
  { "Trinket", 11810, "Force of Will", 55, "BRD: General Angerforge" },
  { "Trinket", 13164, "Heart of the Scale", 56, "LBRS: Overlord Wyrmthalak" },
  { "Main hand", 12940, "Dal'Rend's Sacred Charge", 58, "UBRS: Warchief Rend Blackhand" },
  { "Shield", 12602, "Draconian Deflector", 58, "UBRS: General Drakkisath" },
  { "Ranged", 13380, "Willey's Portable Howitzer", 56, "Stratholme Live: Cannon Master Willey" },
}

-- Level 60 raids (LootGuard). Barrow Deeps / Hyjal: loot not published yet.
B.RAID = {
  { "Head", 16963, "Helm of Wrath", "Onyxia's Lair" },
  { "Neck", 18205, "Eskhandar's Collar", "Onyxia's Lair" },
  { "Ring", 18813, "Ring of Binding", "Onyxia's Lair" },
  { "Main hand", 17075, "Vis'kag the Bloodletter", "Onyxia's Lair" },
}

-- Runs in the order that gives the most upgrades per run at each level.
-- extra = good pieces from the same bosses that aren't BiS but help on the way.
B.RUNS = {
  { "Scholomance", 56, { 13955, 16731 }, "Kirtonos also drops Boots of Valor (4th Valor piece). Deathbone plate drops from the inner bosses." , { 16734 } },
  { "Lower Blackrock Spire", 56, { 13162, 13164, 13259 }, "Do Maxwell's Mission (Voone's Vice Grips) and get the UBRS key (Seal of Ascension) here." },
  { "Stratholme Live", 54, { 13400, 13380 }, "Timmy is in the square; Willey at the end." },
  { "Stratholme Undead", 56, { 16732 }, "Baron run. Ramstein drops Gauntlets of Valor (you have them)." },
  { "Blackrock Depths", 55, { 11810, 11669 }, "Angerforge in the Arena wing; Argelmach for Naglering." },
  { "Dire Maul North tribute", 58, { 18495, 18500 }, "Tribute run (keep the guards alive); one chest, random pieces. Codex of Defense quest in the library." },
  { "Upper Blackrock Spire", 58, { 13141, 16730, 12602, 13502, 12940 }, "Drakkisath drops 3 of these. Rend also drops Spaulders of Valor. Turn in General Drakkisath's Demise for Mark of Tyranny.", { 16733 } },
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

local byID = {}
for _, x in ipairs(B.PRERAID) do byID[x[2]] = x end

function B.AddEntries(Add, lvl, class)
  if class ~= "WARRIOR" or lvl < 50 then return end
  local T = "Prot BiS"
  local GREEN, GREY, YELLOW = "|cff33ff33", "|cff999999", "|cffffd200"

  -- Next runs: the ones with BiS you still need, at your level first.
  local plan, shown = {}, 0
  for _, r in ipairs(B.RUNS) do
    local need = {}
    for _, id in ipairs(r[3]) do
      local x = byID[id]
      if x and not Have(id) then
        need[#need + 1] = (x[4] > lvl and GREY or "") .. x[3] .. " (" .. x[1]:lower() .. (x[4] > lvl and (", " .. x[4]) or "") .. ")" .. (x[4] > lvl and "|r" or "")
      end
    end
    for _, id in ipairs(r[5] or {}) do
      if not Have(id) then need[#need + 1] = GREY .. "also " .. (id == 16734 and "Boots of Valor" or "Spaulders of Valor") .. "|r" end
    end
    if #need > 0 and shown < 4 then
      shown = shown + 1
      local when = r[2] > lvl and (GREY .. (" at %d"):format(r[2]) .. "|r") or ""
      plan[#plan + 1] = ("%d. %s%s%s|r: %s\n   %s%s|r"):format(shown, YELLOW, r[1], when, table.concat(need, ", "), GREY, r[4])
    end
  end
  if #plan > 0 then
    Add(T, "Fastest route (next runs)", table.concat(plan, "\n"), "bis gear best in slot route dungeon upgrade prot tank")
  else
    Add(T, "Fastest route", GREEN .. "You have every pre-raid BiS piece.|r Next: Onyxia, Barrow Deeps, Hyjal.", "bis gear")
  end

  -- Slot list (search "bis" to see it)
  local list = {}
  for _, x in ipairs(B.PRERAID) do
    local have = Have(x[2])
    list[#list + 1] = ("%s%s: %s|r %s(%s%s)|r"):format(have and GREEN or "", x[1], x[3], GREY, x[5],
      (x[4] > lvl and not have) and (", level " .. x[4]) or "")
  end
  Add(T, "Pre-raid BiS by slot", table.concat(list, "\n"), "bis gear best in slot list prot tank preraid", true)

  local raid = {}
  for _, x in ipairs(B.RAID) do raid[#raid + 1] = ("%s: %s %s(%s)|r"):format(x[1], x[3], GREY, x[4]) end
  raid[#raid + 1] = GREY .. "Barrow Deeps and Hyjal Summit loot isn't published yet (opened Dec 9).|r"
  Add(T, "Raid BiS (60)", table.concat(raid, "\n"), "bis raid onyxia barrow deeps hyjal", true)
end
