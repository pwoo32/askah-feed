-- WarlockGuide.lua
-- Warlock 1-60 for an Alliance gnome, WoW: Forever. Opens with /aq warlock or the Guides button.
-- Only warlocks see it. Sources (Dec 31 2026): quest list, givers, levels and XP from QuestieDB Forever
-- (AskQuest's QuestData); route, talents and spells from Warcraft Tavern, Wowhead, ConquestCapped, Method and
-- Mobalytics; Blizzard hotfix posts Nov 10 to Dec 18. Item spots marked "Not confirmed" come from guides only.
local _, ns = ...
if not ns.Route or not ns.Route.Register then return end

local QI = {
  [3115] = { name = "Tainted Memorandum", req = 1, lvl = 1, xp = 40, why = "", what = "Read the Tainted Memorandum and speak to Alamar Grimm inside Anvilmar above Coldridge Valley.", givers = { { 9001390, "Sten Stoutarm", 1426, 29.9, 71.2 } }, enders = { { 9000036, "Alamar Grimm", 1426, 28.6, 66.1 } }, pany = {  }, pall = {}, pnames = {  } },
  [1599] = { name = "Beginnings", req = 1, lvl = 4, xp = 355, why = "", what = "Bring 3 Feather Charms to Alamar Grimm in Anvilmar.", givers = { { 9000036, "Alamar Grimm", 1426, 28.6, 66.1 } }, enders = { { 9000036, "Alamar Grimm", 1426, 28.6, 66.1 } }, pany = { 3115 }, pall = {}, pnames = { [3115] = "Tainted Memorandum" } },
  [96391] = { name = "Underground Map", req = 9, lvl = 15, xp = 1050, why = "", what = "Deliver the Dark Iron Map to Earthseer Farsen in Dun Morogh.", givers = { { 0, "Dark Iron Map (drop)" } }, enders = { { 9000416, "Earthseer Farsen", 1426, 64.9, 58.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [96392] = { name = "Farsen's Watch", req = 9, lvl = 13, xp = 680, why = "", what = "Speak with Earthseer Farsen and ask him to lend you his far sight to observe the Dark Iron threat.", givers = { { 9000416, "Earthseer Farsen", 1426, 64.9, 58.5 } }, enders = { { 9000416, "Earthseer Farsen", 1426, 64.9, 58.5 } }, pany = { 96391 }, pall = {}, pnames = { [96391] = "Underground Map" } },
  [1715] = { name = "The Slaughtered Lamb", req = 10, lvl = 10, xp = 420, why = "", what = "Report to Gakin the Darkbinder in the Mage Quarter of Stormwind.", givers = { { 9000867, "Lago Blackwrench", 1455, 47.6, 9.3 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = {  }, pall = {}, pnames = {  } },
  [1688] = { name = "Surena Caledon", req = 10, lvl = 10, xp = 630, why = "", what = "Retrieve Surena's Choker for Gakin the Darkbinder in Stormwind.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = {  }, pall = {}, pnames = {  } },
  [1689] = { name = "The Binding", req = 10, lvl = 10, xp = 630, why = "", what = "Using the Bloodstone Choker, summon and subdue a voidwalker, then return the Bloodstone Choker to Gakin the Darkbinder in Stormwind.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = { 1688 }, pall = {}, pnames = { [1688] = "Surena Caledon" } },
  [1716] = { name = "Devourer of Souls", req = 20, lvl = 20, xp = 780, why = "", what = "Speak with Takar the Seer in the Barrens.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9001414, "Takar the Seer", 1413, 49.3, 57.1 } }, pany = {  }, pall = {}, pnames = {  } },
  [1738] = { name = "Heartswood", req = 20, lvl = 20, xp = 1550, why = "", what = "Retrieve the Heartswood from Ashenvale and bring it to Gakin the Darkbinder in the Mage Quarter of Stormwind.", givers = { { 9001414, "Takar the Seer", 1413, 49.3, 57.1 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = { 1716 }, pall = {}, pnames = { [1716] = "Devourer of Souls" } },
  [65602] = { name = "What Is Love?", req = 15, lvl = 20, xp = 1550, why = "", what = "Retrieve the Wooden Figurine and bring it to Gakin the Darkbinder in the Mage Quarter of Stormwind.", givers = { { 9001414, "Takar the Seer", 1413, 49.3, 57.1 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = { 1716 }, pall = {}, pnames = { [1716] = "Devourer of Souls" } },
  [65603] = { name = "The Binding", req = 15, lvl = 20, xp = 1150, why = "", what = "Using the Wooden Figurine, summon and subdue an incubus, then return the Wooden Figurine to Gakin the Darkbinder in the Slaughtered Lamb.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = { 65602 }, pall = {}, pnames = { [65602] = "What Is Love?" } },
  [1739] = { name = "The Binding", req = 20, lvl = 20, xp = 1150, why = "", what = "Using the Heartswood Core, summon and subdue a succubus, then return the Heartswood Core to Gakin the Darkbinder in the Slaughtered Lamb.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, pany = { 1738 }, pall = {}, pnames = { [1738] = "Heartswood" } },
  [1740] = { name = "The Orb of Soran'ruk", req = 20, lvl = 25, xp = 2550, why = "", what = "Find 3 Soran'ruk Fragments and 1 Large Soran'ruk Fragment and return them to Doan Karhan in the Barrens.", givers = { { 9000381, "Doan Karhan", 1413, 49.3, 57.2 } }, enders = { { 9000381, "Doan Karhan", 1413, 49.3, 57.2 } }, pany = {  }, pall = {}, pnames = {  } },
  [1798] = { name = "Seeking Strahad", req = 30, lvl = 30, xp = 610, why = "", what = "Speak with Strahad Farsan in the Barrens.", givers = { { 9000526, "Gakin the Darkbinder", 1453, 39.2, 85.2 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [1758] = { name = "Tome of the Cabal", req = 30, lvl = 30, xp = 610, why = "", what = "Speak with Krom Stoutarm in Ironforge.", givers = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, enders = { { 9000853, "Krom Stoutarm", 1455, 74.2, 9.4 } }, pany = { 1798 }, pall = {}, pnames = { [1798] = "Seeking Strahad" } },
  [1802] = { name = "Tome of the Cabal", req = 30, lvl = 30, xp = 2450, why = "", what = "Retrieve the Moldy Tome and Tattered Manuscript for Krom Stoutarm in Ironforge.", givers = { { 9000853, "Krom Stoutarm", 1455, 74.2, 9.4 } }, enders = { { 9000853, "Krom Stoutarm", 1455, 74.2, 9.4 } }, pany = { 1758 }, pall = {}, pnames = { [1758] = "Tome of the Cabal" } },
  [1804] = { name = "Tome of the Cabal", req = 30, lvl = 30, xp = 2450, why = "", what = "Bring the Reconstructed Tome and 3 Rods of Channeling to Strahad Farsan in Ratchet.", givers = { { 9000853, "Krom Stoutarm", 1455, 74.2, 9.4 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = { 1802 }, pall = {}, pnames = { [1802] = "Tome of the Cabal" } },
  [1795] = { name = "The Binding", req = 30, lvl = 30, xp = 2450, why = "", what = "Using the Tome of the Cabal, summon and subdue a felhunter, then return the Tome of the Cabal to Strahad Farsan in Ratchet.", givers = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = { 1804 }, pall = {}, pnames = { [1804] = "Tome of the Cabal" } },
  [4965] = { name = "Knowledge of the Orb of Orahil", req = 35, lvl = 35, xp = 1350, why = "", what = "Speak to Menara Voidrender in the Barrens.", givers = { { 9000191, "Briarthorn", 1455, 50.4, 5.7 } }, enders = { { 9001010, "Menara Voidrender", 1413, 62.5, 35.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [1799] = { name = "Fragments of the Orb of Orahil", req = 35, lvl = 40, xp = 3150, why = "", what = "Speak to Menara's acolytes inside the tower above Ratchet and choose one of their paths to follow. Afterwards, bring an Infernal Orb to Tabetha in Dustwallow Marsh.", givers = { { 9001010, "Menara Voidrender", 1413, 62.5, 35.5 } }, enders = { { 9001407, "Tabetha", 1445, 46.1, 57.1 } }, pany = { 4965 }, pall = {}, pnames = { [4965] = "Knowledge of the Orb of Orahil" } },
  [4961] = { name = "Cleansing of the Orb of Orahil", req = 35, lvl = 40, xp = 2350, why = "", what = "Kill the Demon of the Orb, then speak with Tabetha.", givers = { { 9001407, "Tabetha", 1445, 46.1, 57.1 } }, enders = { { 9001407, "Tabetha", 1445, 46.1, 57.1 } }, pany = { 1799 }, pall = {}, pnames = { [1799] = "Fragments of the Orb of Orahil" } },
  [4487] = { name = "Summon Felsteed", req = 40, lvl = 40, xp = 315, why = "", what = "Speak to Strahad Farsan in Ratchet.", givers = { { 9000191, "Briarthorn", 1455, 50.4, 5.7 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [4488] = { name = "Summon Felsteed", req = 40, lvl = 40, xp = 315, why = "", what = "Speak to Strahad Farsan in Ratchet.", givers = { { 9000364, "Demisette Cloyce", 1453, 39.2, 85.0 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [4490] = { name = "Summon Felsteed", req = 40, lvl = 40, xp = 315, why = "", what = "Speak to Strahad Farsan in Ratchet to learn the ability to summon a Felsteed.", givers = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, enders = { { 9001395, "Strahad Farsan", 1413, 62.6, 35.5 } }, pany = {  }, pall = {}, pnames = {  } },
  [8419] = { name = "An Imp's Request", req = 50, lvl = 52, xp = 3800, why = "", what = "Bring a piece of felcloth to Impsy in Felwood.", givers = { { 9000364, "Demisette Cloyce", 1453, 39.2, 85.0 } }, enders = { { 9000703, "Impsy", 1448, 41.4, 45.0 } }, pany = {  }, pall = {}, pnames = {  } },
  [8421] = { name = "The Wrong Stuff", req = 50, lvl = 52, xp = 5100, why = "", what = "Bring 10 Rotting Wood and 4 Bloodvenom Essence to Impsy in Felwood.", givers = { { 9000703, "Impsy", 1448, 41.4, 45.0 } }, enders = { { 9000703, "Impsy", 1448, 41.4, 45.0 } }, pany = { 8419 }, pall = {}, pnames = { [8419] = "An Imp's Request" } },
  [8422] = { name = "Trolls of a Feather", req = 50, lvl = 52, xp = 6350, why = "", what = "Bring a total of 6 Voodoo Feathers from the trolls in sunken temple.", givers = { { 9000703, "Impsy", 1448, 41.4, 45.0 } }, enders = { { 9000703, "Impsy", 1448, 41.4, 45.0 } }, pany = { 8421 }, pall = {}, pnames = { [8421] = "The Wrong Stuff" } },
}
-- ---------------------------------------------------------------------------
-- Steps
local DM, IF, SW, BAR, ASH, WET, DUS, FEL, ELW = 1426, 1455, 1453, 1413, 1440, 1437, 1445, 1448, 1429
local function L(n) return function() return (UnitLevel("player") or 1) >= n end end
local function Wand() return GetInventoryItemLink("player", 18) ~= nil end
local function Own(id) return function()
  local n = (C_Item and C_Item.GetItemCount or GetItemCount)
  return n and (n(id, true) or 0) > 0
end end

local PHASES = {
  { title = "Coldridge Valley and Dun Morogh", lvl = "1-9", lead = "Get the Imp, then a wand at 5.", steps = {
    { id = "wl_imp1", tag = "QUEST", title = "Take your class letter to Alamar Grimm", q = { 3115 }, at = { DM, 29.9, 71.2, "Sten Stoutarm" },
      why = "Alamar Grimm is your trainer and gives the quest that teaches Summon Imp.",
      text = "Sten Stoutarm gives the Tainted Memorandum. Alamar Grimm is inside Anvilmar.",
      walk = { { "Take Tainted Memorandum from Sten Stoutarm.", "a", { 3115 }, { DM, 29.9, 71.2, "Sten Stoutarm" } },
               { "Turn it in to Alamar Grimm, inside Anvilmar.", "t", { 3115 }, { DM, 28.7, 66.1, "Alamar Grimm" } } } },
    { id = "wl_imp2", tag = "QUEST", title = "Beginnings: learn Summon Imp", q = { 1599 }, at = { DM, 28.7, 66.1, "Alamar Grimm" },
      why = "The Imp attacks from a distance the whole fight and costs no health.",
      text = "Collect 3 Feather Charms from Frostmane Novices in the troll cave. Keep the Imp attacking for the rest of the starting zone.",
      walk = { { "Take Beginnings from Alamar Grimm.", "a", { 1599 }, { DM, 28.7, 66.1, "Alamar Grimm" } },
               { "3 Feather Charms from Frostmane Novices, in the cave.", "d", { 1599 }, { DM, 29, 83, "Frostmane Novices" } },
               { "Turn in and summon the Imp.", "t", { 1599 }, { DM, 28.7, 66.1, "Alamar Grimm" } } } },
    { id = "wl_fight1", tag = "XP", title = "How to fight, 1-9", info = true, check = L(10),
      text = "Send the Imp, then Immolate, Corruption (from 4), Bane of Agony (from 8), then wand until it dies.\nLife Tap (from 6) while you walk to the next mob.\nTrain: Immolate 1, Corruption 4, Life Tap and Shadow Bolt rank 2 at 6, Bane of Agony and Fear at 8." },
    { id = "wl_wand1", tag = "CRAFT", title = "Level 5: Lesser Magic Wand", gain = "11.3 wand damage a second", check = function() return Wand() or L(13)() end,
      where = "Auction House, Ironforge (enchanters make it)",
      why = "Your wand does more damage than any spell you can keep casting, and it costs no mana.",
      text = "Buy a Lesser Magic Wand (needs level 5) and put it on. Hover it: the tooltip shows today's price and whether it is an upgrade." },
    { id = "wl_dm", tag = "XP", title = "Quest through Dun Morogh to 10", check = L(10), where = "Kharanos and the rest of Dun Morogh",
      text = "Do every green and yellow quest on the way. Log out in an inn: rested XP doubles kill XP." },
    { id = "wl_map", tag = "QUEST", title = "Level 9: Dark Iron Map (Deepblaze wand)", q = { 96391, 96392 }, at = { DM, 64.9, 58.5, "Earthseer Farsen" },
      why = "The chain ends in a choice of rewards that includes the wand Deepblaze, about 18 damage a second.",
      text = "Dark Iron Spies (about 76, 61) drop the Dark Iron Map. It starts the quest that leads to Hall of Thanes, the new dungeon under Ironforge. The last part, Old Ironforge Incursion, turns in to King Magni.",
      warn = "guides disagree on Deepblaze's required level (9 or 13) and only one gives its damage. Check the tooltip before you pick it.",
      walk = { { "Loot the Dark Iron Map from Dark Iron Spies.", "g", nil, { DM, 76, 61, "Dark Iron Spies" } },
               { "Bring it to Earthseer Farsen.", "t", { 96391 }, { DM, 64.9, 58.5, "Earthseer Farsen" } },
               { "Farsen's Watch: talk to Farsen again.", "t", { 96392 }, { DM, 64.9, 58.5, "Earthseer Farsen" } } } },
  } },
  { title = "Voidwalker, Hall of Thanes, Deadmines", lvl = "10-19", lead = "The Voidwalker tanks for you until 20.", steps = {
    { id = "wl_void", tag = "QUEST", title = "Level 10: Voidwalker", q = { 1715, 1688, 1689 }, at = { IF, 47.6, 9.3, "Lago Blackwrench" },
      why = "The Voidwalker holds the mob, so you take far fewer hits. Outdoor mobs hit 20% harder since December 1.",
      text = "Train Drain Soul first: every Voidwalker summon costs a Soul Shard.",
      warn = "other enemies may stand with Surena in the Elwynn house. Go in with full health.",
      walk = { { "Train at 10: Drain Soul, Create Healthstone.", "g", nil, nil, L(11) },
               { "Take The Slaughtered Lamb from Lago Blackwrench, Ironforge.", "a", { 1715 }, { IF, 47.6, 9.3, "Lago Blackwrench" } },
               { "Tram to Stormwind. Gakin the Darkbinder is under the Slaughtered Lamb inn, Mage Quarter.", "t", { 1715 }, { SW, 39.2, 85.2, "Gakin the Darkbinder" } },
               { "Kill Surena Caledon for her choker, Elwynn Forest.", "d", { 1688 }, { ELW, 71, 81, "Surena Caledon" } },
               { "Give the choker to Gakin.", "t", { 1688 }, { SW, 39.2, 85.2, "Gakin the Darkbinder" } },
               { "The Binding: use the Bloodstone Choker on the circle under the inn, kill the Voidwalker, talk to Gakin.", "t", { 1689 }, { SW, 39.2, 85.2, "Gakin the Darkbinder" } } } },
    { id = "wl_fight2", tag = "XP", title = "How to fight, 10-29", info = true, check = L(30),
      text = "Demon in first, then Corruption, Bane of Agony, and wand until it dies. Immolate only on tough mobs.\nTwo mobs: put your damage spells on the first and Fear it. Demon and wand on the second. Don't Shadow Bolt or Immolate a feared mob, because it breaks the Fear.\nKeep 3 or more Soul Shards, and make a Healthstone." },
    { id = "wl_wand2", tag = "CRAFT", title = "Level 13: Greater Magic Wand", gain = "17.5 wand damage a second", check = function() return Own(11288)() or L(26)() end,
      where = "Auction House", text = "Buy a Greater Magic Wand (needs level 13). Skip it if you already have Deepblaze.\nDon't pay a lot for a rare wand at these levels: you replace it at 26 and Drain Life takes over at 30." },
    { id = "wl_1020", tag = "XP", title = "Zones 10-20", check = L(20), where = "Loch Modan 10-15, then Westfall or Darkshore 15-20",
      text = "Run Hall of Thanes once (13-18) and Deadmines once (18-21), each with every quest for it in your log.\nTalents: Improved Corruption 10-14, Suppression 15-18, Improved Life Tap 19-20.\nTrain: Health Funnel 12, Corruption rank 2 and Drain Life 14, Life Tap rank 2 at 16, Bane of Agony rank 2 at 18." },
  } },
  { title = "Succubus or Incubus, and the staff", lvl = "20-29", lead = "Swap the Voidwalker for a damage demon.", steps = {
    { id = "wl_succ1", tag = "QUEST", title = "Level 20: take the demon quests", q = { 1716 }, at = { SW, 39.2, 85.2, "Gakin the Darkbinder" },
      text = "Takar the Seer stands in Horde land in the Barrens. Walk in from Ratchet and stay off the roads.\nTake all of these while you are there: Heartswood, What Is Love? and The Orb of Soran'ruk (from Doan Karhan, beside him).",
      walk = { { "Take Devourer of Souls from Gakin, Stormwind.", "a", { 1716 }, { SW, 39.2, 85.2, "Gakin the Darkbinder" } },
               { "Talk to Takar the Seer, the Barrens.", "t", { 1716 }, { BAR, 49.3, 57.1, "Takar the Seer" } },
               { "Take The Orb of Soran'ruk from Doan Karhan.", "a", { 1740 }, { BAR, 49.3, 57.2, "Doan Karhan" } } } },
    { id = "wl_succ2", tag = "QUEST", title = "Bind the Succubus or the Incubus",
      check = function() local D = ns.IsDone; return D and (D(1739) or D(65603)) end,
      why = "Either one is your damage demon from 20 to 40. They do the same job, so one is enough.",
      text = "Succubus: get the Heartswood in Ashenvale, then The Binding at Gakin.\nIncubus: the Wooden Figurine is upstairs in a house in Ashenvale. Take the Unlit Torch, light it at a campfire and burn the Archaeologist's Cart so the guards leave. The torch lasts about 5 minutes.\nSummon your Voidwalker before you start The Binding.",
      warn = "item spots in Ashenvale come from guides, not from game data.",
      walk = { { "Take Heartswood (Succubus) or What Is Love? (Incubus) from Takar.", "a", { 1738 }, { BAR, 49.3, 57.1, "Takar the Seer" } },
               { "Heartswood: click the roots.", "g", nil, { ASH, 31.5, 31.5, "Heartswood" } },
               { "Or the Wooden Figurine, upstairs in the house.", "g", nil, { ASH, 26, 22, "Wooden Figurine" } },
               { "Back to Gakin for The Binding: kill the demon in the circle.", "g", nil, { SW, 39.2, 85.2, "Gakin the Darkbinder" } } } },
    { id = "wl_soranruk", tag = "QUEST", title = "Level 25: Staff of Soran'ruk", q = { 1740 }, at = { BAR, 49.3, 57.2, "Doan Karhan" }, gain = "+34 Shadow and Fire damage",
      why = "+34 Shadow and Fire damage and 14 Stamina is a big jump for a damage-over-time warlock. Keep it until the staff at 35.",
      text = "3 Soran'ruk Fragments drop from Twilight Acolytes in Blackfathom Deeps. The Large Soran'ruk Fragment drops from Shadowfang Darksouls in Shadowfang Keep.\nBlackfathom Villainy (Lord Kelris, turn in at Darnassus) also gives a good wand choice, Gravestone Scepter.",
      warn = "Shadowfang Keep is a long walk for Alliance. Look for a group before you travel." },
    { id = "wl_wand3", tag = "CRAFT", title = "Level 26: Lesser Mystic Wand (optional)", gain = "25.4 wand damage a second", info = true, check = L(30),
      where = "Auction House", text = "Only worth it if it's cheap or you skipped Blackfathom Villainy. From 30 Drain Life replaces the wand." },
    { id = "wl_2030", tag = "XP", title = "Zones 20-30", check = L(30), where = "Duskwood, Wetlands, Ashenvale, Redridge",
      text = "Most quest XP for you at 26-30: Wetlands, then Ashenvale, then Duskwood.\nDungeons once each with their quests: Stockade 24-26, Blackfathom Deeps 24-27, Excavation Site 27-30.\nTalents: Improved Bane of Agony 21-22, Improved Drains 23-25, Fel Concentration 26-28, Amplify Curse 29.\nTrain: Demon Armor 20, Drain Life rank 2 at 22, Corruption 24, Life Tap 26, Bane of Agony 28." },
  } },
  { title = "Drain Life takes over", lvl = "30-39", lead = "Stop wanding. Drain Life does more damage and heals you.", steps = {
    { id = "wl_fight3", tag = "XP", title = "How to fight, 30-39", info = true, check = L(40),
      text = "Corruption, Bane of Agony, Siphon Life on mobs that live long, then Drain Life until it dies.\nIf your health is full, Life Tap first: Drain Life gives the health back.\nAt 30 Drain Life does about 31 a second with Improved Drains, against 29 for the best wand, and it heals." },
    { id = "wl_felhunter", tag = "QUEST", title = "Level 30: Felhunter (optional)", q = { 1798, 1758, 1802, 1804, 1795 }, at = { SW, 39.2, 85.2, "Gakin the Darkbinder" },
      why = "About 8,600 XP in total, and the Felhunter is your best demon against casters in PvP.",
      text = "Not needed for leveling. Do each part when you pass through the zone.",
      warn = "the Moldy Tome and Tattered Manuscript spots come from guides.",
      walk = { { "Take Seeking Strahad from Gakin, Stormwind.", "a", { 1798 }, { SW, 39.2, 85.2, "Gakin the Darkbinder" } },
               { "Strahad Farsan, in the tower above Ratchet.", "t", { 1798 }, { BAR, 62.6, 35.5, "Strahad Farsan" } },
               { "Krom Stoutarm, Ironforge.", "t", { 1758 }, { IF, 74.2, 9.4, "Krom Stoutarm" } },
               { "Moldy Tome: Hillsbrad Foothills.", "g", nil, { 1424, 27.7, 72.8, "Moldy Tome" } },
               { "Tattered Manuscript: Thousand Needles.", "g", nil, { 1441, 43.4, 32.7, "Tattered Manuscript" } },
               { "Both back to Krom.", "t", { 1802 }, { IF, 74.2, 9.4, "Krom Stoutarm" } },
               { "3 Rods of Channeling from Dragonmaw casters, Wetlands.", "d", { 1804 }, { WET, 50, 46, "Dragonmaw casters" } },
               { "Bring them to Strahad.", "t", { 1804 }, { BAR, 62.6, 35.5, "Strahad Farsan" } },
               { "The Binding: beat the Felhunter in the tower.", "t", { 1795 }, { BAR, 62.6, 35.5, "Strahad Farsan" } } } },
    { id = "wl_orahil", tag = "QUEST", title = "Level 35: Staff of Dar'Orahil", q = { 4965, 1799, 4961 }, at = { IF, 50.4, 5.7, "Briarthorn" }, gain = "+39 Shadow damage",
      why = "+39 Shadow damage and 1% hit. It fits Affliction. The other choice, Noh'Orahil, has Fire damage.",
      text = "Menara Voidrender is in the tower above Ratchet. After Tabetha (Dustwallow Marsh) cleans the orb, Menara's acolytes offer two paths with different staffs.",
      warn = "I couldn't confirm which acolyte leads to Dar'Orahil. Read the reward before you take the last quest: you want +39 Shadow.",
      walk = { { "Take Knowledge of the Orb of Orahil from Briarthorn, Ironforge.", "a", { 4965 }, { IF, 50.4, 5.7, "Briarthorn" } },
               { "Menara Voidrender, tower above Ratchet.", "t", { 4965 }, { BAR, 62.5, 35.5, "Menara Voidrender" } },
               { "Infernal Orb from Burning Blade Summoners, Desolace.", "d", { 1799 }, { 1443, 80, 77, "Burning Blade Summoners" } },
               { "Bring it to Tabetha, Dustwallow Marsh.", "t", { 1799 }, { DUS, 46.1, 57.1, "Tabetha" } },
               { "Kill the Demon of the Orb.", "t", { 4961 }, { DUS, 46.1, 57.1, "Tabetha" } },
               { "Back to Menara for the last part. Pick the Shadow staff.", "g", nil, { BAR, 62.5, 35.5, "Menara Voidrender" }, Own(15106) } } },
    { id = "wl_3040", tag = "XP", title = "Zones 30-40", check = L(40), where = "Desolace and Stranglethorn 30-35, Riverglades from 36",
      text = "Riverglades has the most quest XP open to you at 36-40, about 121,000.\nDungeons once each: Gnomeregan and Dalaran 30-34, Drowned City 38-40.\nTalents: Siphon Life 30, Soul Siphon 31-33, Nightfall 34, Shadow Mastery 35-39.\nTrain: Drain Life rank 3 at 30 and rank 4 at 38, Corruption 34, Create Spellstone and Life Tap 36, Siphon Life 38." },
  } },
  { title = "Wrack and the free mount", lvl = "40-49", lead = "Two big upgrades at 40.", steps = {
    { id = "wl_mount", tag = "QUEST", title = "Level 40: Felsteed", at = { IF, 50.4, 5.7, "Briarthorn" },
      check = function() local D = ns.IsDone; return D and D(4490) end,
      why = "Your own mount, with nothing to collect.",
      text = "Briarthorn (Ironforge) or Demisette Cloyce (Stormwind) sends you to Strahad above Ratchet, who teaches it on the spot.",
      warn = "it should include Apprentice Riding. If it doesn't, Ursula Deline in Stormwind trains it free (Blizzard, December 18).",
      walk = { { "Take Summon Felsteed from Briarthorn, Ironforge.", "a", { 4487 }, { IF, 50.4, 5.7, "Briarthorn" } },
               { "Or from Demisette Cloyce, Stormwind.", "a", { 4488 }, { SW, 39.2, 85, "Demisette Cloyce" } },
               { "Talk to Strahad Farsan and learn the Felsteed.", "t", { 4490 }, { BAR, 62.6, 35.5, "Strahad Farsan" } } } },
    { id = "wl_wrack", tag = "XP", title = "Level 40: take Wrack", info = true, check = L(60),
      text = "Wrack is a 6 second channel. While it runs, Corruption, Bane of Agony and Siphon Life tick twice as fast.\nFight, 40-60: put up all three, then Wrack if health and mana are high. Otherwise Drain Life.\nWrack needs 30 points in Affliction, so 40 is the earliest you can have it, and only if every point so far went there." },
    { id = "wl_4050", tag = "XP", title = "Zones 40-50", check = L(50), where = "Riverglades 41-45, then Feralas, Searing Gorge and Tanaris",
      text = "Dungeons once each: Krol'dok 41-44, Uldaman 43-46, Zul'Farrak 46-48, Maraudon 48-50.\nTalents: Demonic Embrace 41-45, Fel Vitality 46-48, Demonic Aegis 49-50.\nTrain: Howl of Terror 40, Death Coil 42, Corruption 44, Drain Life rank 5 and Life Tap 46, Soul Fire, Bane of Agony and Siphon Life 48.\nDual spec opens at 40 at the class trainer. You don't need it to level." },
  } },
  { title = "Last ten levels", lvl = "50-60", lead = "Same rotation, better zones.", steps = {
    { id = "wl_harvester", tag = "QUEST", title = "Level 50: Soul Harvester staff", q = { 8419, 8421, 8422 }, at = { SW, 39.2, 85, "Demisette Cloyce" },
      why = "Four quests worth about 19,000 XP and a warlock staff.",
      text = "Buy 1 Felcloth before you go: Impsy wants it. The last part needs one Sunken Temple run (level 51-53).",
      walk = { { "Take An Imp's Request from Demisette Cloyce, Stormwind.", "a", { 8419 }, { SW, 39.2, 85, "Demisette Cloyce" } },
               { "Bring 1 Felcloth to Impsy, Felwood.", "t", { 8419 }, { FEL, 41.4, 45, "Impsy" } },
               { "10 Rotting Wood from Withered Protectors and Irontree mobs.", "d", { 8421 }, { FEL, 52, 25, "Irontree Woods" } },
               { "4 Bloodvenom Essence from Tainted Oozes.", "d", { 8421 }, { FEL, 43, 48, "Tainted Oozes" } },
               { "Both to Impsy.", "t", { 8421 }, { FEL, 41.4, 45, "Impsy" } },
               { "Trolls of a Feather: 6 Voodoo Feathers from the trolls in Sunken Temple.", "t", { 8422 }, { FEL, 41.4, 45, "Impsy" } } } },
    { id = "wl_5060", tag = "XP", title = "Zones 50-60", check = L(60), where = "Un'Goro and Felwood 51-55, Mount Hyjal 56-60",
      text = "Mount Hyjal has about 470,000 quest XP at 56-60, more than any other zone.\nDungeons once each: Alcaz 50-53, Sunken Temple 51-53, Blackrock Depths 53-56.\nTalents: Demonic Sacrifice 51, Nightfall 52, Pandemic 53-55, Malevolence 56-60.\nTrain: Demon Armor 50, Drain Life and Corruption 54, Life Tap 56, Bane of Agony and Siphon Life 58." },
    { id = "wl_60", tag = "PVP", title = "At 60: one build for raids and battlegrounds", check = L(60), info = true,
      text = "Affliction 35/11/5: Improved Life Tap 2, Suppression 5, Improved Corruption 5, Improved Bane of Agony 2, Amplify Curse 1, Pandemic 3, Malevolence 5, Nightfall 2, Siphon Life 1, Soul Siphon 3, Shadow Mastery 5, Wrack 1; Demonic Embrace 5, Demonic Aegis 2, Fel Vitality 3, Demonic Sacrifice 1; Improved Shadow Bolt 5.\nSecond spec: Soul Link 21/30/0 for duels and world PvP. Type /pvp for how to play both." },
  } },
}

-- Talent order, one point per level from 10 (ConquestCapped; gates checked).
local TALENTS = { { 14, "Improved Corruption" }, { 18, "Suppression" }, { 20, "Improved Life Tap" }, { 22, "Improved Bane of Agony" },
  { 25, "Improved Drains" }, { 28, "Fel Concentration" }, { 29, "Amplify Curse" }, { 30, "Siphon Life" }, { 33, "Soul Siphon" },
  { 34, "Nightfall" }, { 39, "Shadow Mastery" }, { 40, "Wrack" }, { 45, "Demonic Embrace" }, { 48, "Fel Vitality" },
  { 50, "Demonic Aegis" }, { 51, "Demonic Sacrifice" }, { 52, "Nightfall" }, { 55, "Pandemic" }, { 60, "Malevolence" } }
-- First ranks and the ranks worth a trip to the trainer.
local TRAIN = { { 4, "Corruption" }, { 6, "Life Tap" }, { 8, "Bane of Agony, Fear" }, { 10, "Drain Soul, Create Healthstone" }, { 12, "Health Funnel" },
  { 14, "Corruption, Drain Life" }, { 16, "Life Tap" }, { 18, "Bane of Agony" }, { 20, "Demon Armor" }, { 22, "Drain Life" }, { 24, "Corruption" },
  { 26, "Life Tap" }, { 28, "Bane of Agony" }, { 30, "Drain Life, Demon Armor" }, { 34, "Corruption" }, { 36, "Life Tap, Create Spellstone" }, { 38, "Drain Life, Siphon Life" },
  { 40, "Demon Armor, Howl of Terror" }, { 42, "Death Coil" }, { 44, "Corruption" }, { 46, "Drain Life, Life Tap" }, { 48, "Siphon Life, Soul Fire" },
  { 50, "Demon Armor" }, { 54, "Drain Life, Corruption" }, { 56, "Life Tap" }, { 58, "Siphon Life, Bane of Agony" } }

local function Header()
  local lvl = UnitLevel("player") or 1
  local xp, max = UnitXP("player") or 0, UnitXPMax("player") or 1
  if lvl >= 60 then return 0, 1, 1, "|cff5fd068Level 60|r", { 0.53, 0.53, 0.93 } end
  local tal, tr
  for _, t in ipairs(TALENTS) do if t[1] > lvl then tal = t[2] .. " at " .. math.max(lvl + 1, 10) break end end
  for _, t in ipairs(TRAIN) do if t[1] > lvl then tr = t[2] .. " at " .. t[1] break end end
  return 0, max, xp, ("Level %d   -   next talent: %s   -   next training: %s"):format(lvl, tal or "none", tr or "none"), { 0.53, 0.53, 0.93 }
end

ns.Route.Register({
  key = "warlock",
  class = "WARLOCK",
  title = "Warlock 1 to 60 (Affliction)",
  foot = "Quests, givers and XP from Forever's quest data; route and talents from five Forever guides (Dec 2026).  /aq warlock",
  phases = PHASES,
  qi = QI,
  header = Header,
})
