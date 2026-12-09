-- Forever.lua
-- WoW: Forever hotfixes that change whether a quest is worth doing, where
-- Blizzard's API and QuestieDB's traces haven't caught up yet. Sources:
-- Blizzard's WoW: Forever hotfix notes (Nov 5 - Dec 4, 2026; checked Dec 6).
-- Fields: xp / kind / req override the data; hide drops the quest;
-- special = a reward that isn't an item (adds `bonus` to the score);
-- note = shown in the reward panel.
local _, ns = ...
local XP, REQ, KIND, NAME = 5, 4, 9, 1

local RIDING = { special = "Journeyman Riding (60% mount skill)", bonus = 8,
  note = "Hotfix Nov 25: also teaches Journeyman Riding" }

ns.foreverNotes = {
  -- Nov 16: the repeatable Water Pouch Bounty no longer gives experience
  [1707] = { xp = 0, note = "Hotfix Nov 16: no longer gives XP" },
  [1878] = { xp = 0, note = "Hotfix Nov 16: no longer gives XP" },
  -- Nov 17: Agamaggan's Blood is done in the elite area outside Razorfen Downs
  [93604] = { kind = 1, note = "Hotfix Nov 17: no longer a dungeon quest (elite area outside Razorfen Downs)" },
  -- Nov 17: The Battle for Alterac Valley quests need level 58
  [7141] = { req = 58, note = "Hotfix Nov 17: needs level 58" },
  [7142] = { req = 58, note = "Hotfix Nov 17: needs level 58" },
  -- Nov 25: these class mount quests also teach Journeyman Riding
  [97185] = RIDING, -- Justice and Retribution (Forsaken Paladin)
  [7647] = RIDING,  -- Judgment and Redemption (Dwarf/Human Paladin)
  [7631] = RIDING,  -- Dreadsteed of Xoroth (Warlock)
  -- Nov 9: Summon Felsteed grants riding skill
  [3631] = { special = "riding skill + Felsteed", bonus = 6, note = "Hotfix Nov 9: grants riding skill" },
  [4487] = { special = "riding skill + Felsteed", bonus = 6, note = "Hotfix Nov 9: grants riding skill" },
  [4488] = { special = "riding skill + Felsteed", bonus = 6, note = "Hotfix Nov 9: grants riding skill" },
  [4489] = { special = "riding skill + Felsteed", bonus = 6, note = "Hotfix Nov 9: grants riding skill" },
  [4490] = { special = "riding skill + Felsteed", bonus = 6, note = "Hotfix Nov 9: grants riding skill" },
  -- Nov 23: these Wetlands quests now give Ironforge reputation / rewards
  [299] = { note = "Hotfix Nov 23: now gives Ironforge reputation" },
  [98310] = { note = "Hotfix Nov 23: now gives Ironforge reputation" }, -- Gleaning Our Future
  [98313] = { note = "Hotfix Nov 23: now has a reward" },
  -- Halt the Hail (Everlook, Forever-new): Hailspite is an elite giant; Questie tags it Elite
  [97490] = { kind = 1, note = "Elite: Hailspite is an elite giant, bring a friend below 58" },
  -- Nov 25: the repeatable Cenarion Circle turn-in is intentionally unavailable
  [8319] = { hide = true },
}

local WEEKLY = { note = "Weekly (Pix Xizzix, Booty Bay): resets on the weekly reset" }

function ns.ForeverNote(id)
  local n = ns.foreverNotes[id]
  if n then return n end
  local q = ns.quests[id]
  if q and type(q[NAME]) == "string" and q[NAME]:find("^In Demand %- ") then return WEEKLY end
end

for id, n in pairs(ns.foreverNotes) do
  local q = ns.quests[id]
  if q then
    if n.hide then ns.quests[id] = nil
    else
      if n.xp then q[XP] = n.xp end
      if n.req then q[REQ] = n.req end
      if n.kind then q[KIND] = n.kind end
    end
  end
end
