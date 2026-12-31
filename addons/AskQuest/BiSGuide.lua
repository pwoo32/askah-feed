-- AskQuest: Protection Warrior pre-raid BiS, step by step (WoW: Forever, Alliance).
-- Shown in the Road to 60 window, like the AV guide: /aq bis
-- Every item says where it comes from (boss, dungeon wing, drop chance, quest and
-- giver, vendor and price, recipe and mats) and whether it is BoE, so you can buy
-- it on the auction house instead. Steps tick themselves when the item is in your
-- bags, bank or equipped (a Valor piece also counts once you hold its Heroism upgrade).
--
-- Sources, checked 2026-12-13:
--   Wowhead Forever Prot BiS (updated Nov 29, patch 1.60.1), TheForeverEra Prot
--   pre-raid list (Dec 10; drop chances are Classic data), Method Horn of Ve'han
--   guide, warcraft.wiki.gg (Battlegear of Valor, Forever blacksmithing plans),
--   Wowhead Classic item/quest pages, Metaforge recipe pages, Wowhead's dungeon
--   entrance guide, and Forever's own QuestieDB data already in AskQuest (quest
--   givers, coordinates, Tier 0.5 chain). Drop chances are Classic figures: Forever
--   has not published its own, so treat them as estimates.
local _, ns = ...
if not ns.Route or not ns.Route.Register then return end

local function QD(id)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return C_QuestLog.IsQuestFlaggedCompleted(id) and true or false end
  return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(id) and true or false
end
local function Lvl() return UnitLevel("player") or 0 end

-- Valor piece -> the Tier 0.5 hand-in quest that takes it. Once that quest is
-- done (tank or melee reward picked), the Valor piece counts as collected.
local HANDIN = { [16735] = 84154, [16736] = 84170, [16737] = 84170, [16734] = 84186,
                 [16732] = 84186, [16733] = 84186, [16731] = 84202, [16730] = 84202 }
local UPGRADE = HANDIN

local function Count(id)
  local f = (C_Item and C_Item.GetItemCount) or GetItemCount
  if not f then return 0 end
  local ok, n = pcall(f, id, true)
  return (ok and n) or 0
end
local function Has(id)
  if Count(id) > 0 then return true end
  if IsEquippedItem then
    local ok, v = pcall(IsEquippedItem, id)
    if ok and v then return true end
  end
  if HANDIN[id] then return QD(HANDIN[id]) end
  return false
end
local function HasAny(...)
  for i = 1, select("#", ...) do if Has(select(i, ...)) then return true end end
  return false
end
local function Reals() return Count(226404) end

-- Map IDs (same as the rest of AskQuest)
local IF, EPL, WPL, BS, STV, HYJAL, ALTERAC, TANARIS, WSPRING =
  1455, 1423, 1422, 1428, 1434, 2482, 1416, 1446, 1452

local BRM = "Blackrock Mountain: the north edge of Burning Steppes (or the south end of Searing Gorge). Inside the mountain, BRD's door is at 38.9, 18.1 and LBRS/UBRS at 80.3, 40.5 on the Blackrock Mountain map."
local STRAT_UD = "Stratholme service gate (Undead side): north Eastern Plaguelands, east of the main gate where Anthion Harmon stands (26.1, 11.3). Forever redrew Eastern Plaguelands, so no Classic coordinates are given."
local DM = "Dire Maul, in the middle of Feralas (fly to Feathermoon Stronghold). East = Warpwood Quarter, West = Capital Gardens, North = Gordok Commons."

-- The final pre-raid set, slot by slot. { slot, item id, name, where it comes from, check }
local SLOTS = {
  { "Head", 226869, "Faceguard of Heroism", "Tier 0.5, last hand-in (Saving the Best for Last)" },
  { "Neck", 0, "Horn of Ve'han", "Mount Hyjal quest Work Well Done", function() return QD(93848) end },
  { "Shoulder", 226867, "Pauldrons of Heroism", "Tier 0.5 (Anthion's Parting Words)" },
  { "Back", 272415, "Stalwart Cloak", "75 Undermine Reals, Pix Xizzix" },
  { "Chest", 226872, "Chestguard of Heroism", "Tier 0.5, last hand-in" },
  { "Wrist", 226865, "Wristguards of Heroism", "Tier 0.5 (An Earnest Proposition)" },
  { "Hands", 226870, "Handguards of Heroism", "Tier 0.5 (Just Compensation)" },
  { "Waist", 272403, "Valiant's Waistguard", "100 Undermine Reals, Pix Xizzix" },
  { "Legs", 12935, "Warmaster Legguards", "Rend Blackhand, UBRS (19.8%)" },
  { "Feet", 226871, "Sabatons of Heroism", "Tier 0.5 (Anthion's Parting Words)" },
  { "Ring", 272408, "Cutthroat's Signet", "75 Undermine Reals, Pix Xizzix" },
  { "Ring", 19325, "Don Julio's Band", "Stormpike Exalted (/aq av)" },
  { "Trinket", 272437, "Adaptive Combat Assistant", "125 Undermine Reals, Pix Xizzix" },
  { "Trinket", 18466, "Royal Seal of Eldre'Thalas", "Codex of Defense quest, Dire Maul" },
  { "Main hand", 279261, "Greenhammer", "Blacksmithing 300 craft" },
  { "Shield", 19321, "The Immovable Object", "Stormpike Exalted (/aq av)" },
  { "Ranged", 18738, "Carapace Spine Crossbow", "Nerub'enkan, Stratholme (20%)" },
}
local function SlotDone(s) if s[5] then return s[5]() end return Has(s[2]) end

local function SlotWalk()
  local w = {}
  for _, s in ipairs(SLOTS) do
    w[#w + 1] = { s[1] .. ": " .. s[3] .. "  -  " .. s[4] .. ".", "g", {}, nil, function() return SlotDone(s) end }
  end
  return w
end

local PHASES = {
  { title = "Know the plan", sub = "read once", lvl = "", lead = "Your pre-raid BiS list as a Protection Warrior, then where each piece comes from in the order you'll get them. Every item line ticks itself when the item is in your bags, bank or equipped.", steps = {
    { id = "bis_list", tag = "BIS", info = true, title = "Your pre-raid BiS list (17 slots)", text = "This is the set the newest Forever lists agree on most (Wowhead Forever Nov 29, TheForeverEra Dec 10, Method). Eight slots are the Tier 0.5 Heroism set (tank version) and four come from Undermine Reals, so the two things to start early are collecting the 8 Valor pieces and saving Reals. Each line ticks when you own the item.", where = "Nothing to travel to: this is the overview.", why = "Knowing the whole list lets you pick dungeon runs that help several slots at once.", check = function() for _, s in ipairs(SLOTS) do if not SlotDone(s) then return false end end return true end, walk = SlotWalk() },
    { id = "bis_reals", tag = "VENDOR", title = "Booty Bay: Show Me the Money! (start saving Reals)", text = "From level 55, accept Show Me the Money! from Pix Xizzix in Booty Bay before you loot your first Tarnished Undermine Real. Eligible dungeon bosses level 52+ drop a Real once per boss per day (Wowhead, Nov 26); last bosses can drop 3, mini-bosses none. You need 375 Reals for all four pieces: Stalwart Cloak 75, Cutthroat's Signet 75, Valiant's Waistguard 100, Adaptive Combat Assistant 125. All four need level 60 to wear.", q = { 83934 }, at = { STV, 28.5, 75.9, "Pix Xizzix" }, pickup = true, warn = "Commenters say only Reals looted after you take the quest count. Take it before your next dungeon run.", why = "Four of your 17 BiS slots come from this one vendor, and Reals only drop once per boss per day, so every day you start late costs you Reals.", walk = { { "Talk to Pix Xizzix in Booty Bay and accept: Show Me the Money!", "a", { 83934 }, { STV, 28.5, 75.9, "Pix Xizzix" }, nil }, { "Loot a Tarnished Undermine Real from any level 52+ dungeon boss.", "d", { 83934 }, nil, nil }, { "Go back to Pix Xizzix and turn in: Show Me the Money!", "t", { 83934 }, { STV, 28.5, 75.9, "Pix Xizzix" }, nil } } },
  } },

  { title = "Blackrock Depths and Lower Spire", lvl = "55-57", lead = "Your first neck upgrades, two Valor pieces you can also buy, and the proc mace. Run these as tank from the group finder while you level.", steps = {
    { id = "bis_verek", tag = "DROP", title = "Verek's Collar (neck, BRD)", text = "Verek is a rare spawn in Blackrock Depths: not every run has him. Item 11755, requires level 51. Drop chance about 12% (Classic data). Binds on pickup.", where = BRM, why = "Your first good tank neck: Stamina and Defense, usable at 51. It holds the slot until Horn of Ve'han at 60.", check = function() return HasAny(11755, 13177) or QD(93848) end, walk = { { "Enter Blackrock Depths (Blackrock Mountain, BRD door at 38.9, 18.1 inside the mountain).", "g", {}, nil, nil }, { "Kill Verek if he is up and loot Verek's Collar (about 12%).", "g", {}, nil, function() return Has(11755) end } } },
    { id = "bis_ironfoe", tag = "DROP", title = "Ironfoe (main hand, BRD Emperor)", text = "Emperor Dagran Thaurissan, the last boss of BRD. Item 11684, requires 55, binds on pickup, unique. Proc: 2 extra attacks. Drop chance is very low: Classic estimates run from under 1% to about 2%. Don't farm only for this: Greenhammer is the planned main hand.", where = BRM, warn = "Forever changed some weapon procs (Iceblade Hacker's no longer triggers from Sunder Armor, Dec 8 hotfix). Ironfoe's proc has not been re-tested on Forever by any source we found.", why = "The best dungeon-drop tank mace for threat, and the Emperor kill also counts for Real drops and the Onyxia chain.", check = function() return HasAny(11684, 279261) end, walk = { { "Kill Emperor Dagran Thaurissan in BRD's Imperial Seat and roll on Ironfoe if it drops.", "g", {}, nil, function() return Has(11684) end } } },
    { id = "bis_voone", tag = "DROP", title = "Talisman of Evasion (neck, LBRS)", text = "War Master Voone, the Smolderthorn troll boss in Lower Blackrock Spire. Item 13177, requires 55. Drop chance about 20% (Classic data). Binds on pickup.", where = BRM, why = "A dodge neck that beats Verek's Collar for avoidance; keep whichever your tooltip scores higher until Horn of Ve'han.", check = function() return HasAny(13177) or QD(93848) end, walk = { { "Enter Lower Blackrock Spire (80.3, 40.5 on the Blackrock Mountain map).", "g", {}, nil, nil }, { "Kill War Master Voone and loot Talisman of Evasion (about 20%).", "g", {}, nil, function() return Has(13177) end } } },
    { id = "bis_vbracers", tag = "BOE", title = "Bracers of Valor (Valor 1 of 8): buy or LBRS", text = "Item 16735, requires 52. Binds when EQUIPPED, so you can buy it on the auction house. It drops from Quartermaster Zigris in Lower Blackrock Spire and rarely from Blackrock Spire trash. Most players buy it: check AskAH's tooltip for the price. Deliana turns it into Wristguards of Heroism.", where = BRM, why = "Every Tier 0.5 hand-in needs its Valor pieces. This one starts the chain (An Earnest Proposition).", check = function() return Has(16735) end, walk = { { "Search the auction house for Bracers of Valor; buy if the price is fair.", "g", {}, nil, function() return Has(16735) end }, { "Or: kill Quartermaster Zigris in LBRS and hope for it.", "g", {}, nil, function() return Has(16735) end } } },
    { id = "bis_vbelt", tag = "BOE", title = "Belt of Valor (Valor 2 of 8): buy or farm", text = "Item 16736, requires 53. Binds when equipped: buy it on the AH. Drops from Patchwork Horrors in Stratholme (Undead side) and, per a Classic comment, about 20% from Highlord Omokk in LBRS. Deliana turns it (with the Gauntlets) into Waistguard of Heroism.", where = BRM, why = "Needed for the Just Compensation hand-in. Buying it saves several runs.", check = function() return Has(16736) end, walk = { { "Search the auction house for Belt of Valor.", "g", {}, nil, function() return Has(16736) end }, { "Or: kill Highlord Omokk (LBRS first boss) and Patchwork Horrors in Stratholme.", "g", {}, nil, function() return Has(16736) end } } },
  } },

  { title = "Scholomance", lvl = "56-58", lead = "Two Valor pieces. Scholomance is on Caer Darrow, the island in the lake of Western Plaguelands. It's also one of the best Real farms.", steps = {
    { id = "bis_vboots", tag = "DROP", title = "Boots of Valor (Valor 3 of 8): Kirtonos", text = "Kirtonos the Herald in Scholomance. You summon him by placing the Blood of Innocents in the brazier on the porch; the Blood comes from Eva Sarkhoff's quest Kirtonos the Herald (the 'Kirtonos summon' step in Dungeon keys lists every quest). Item 16734, requires 54, binds on pickup. Drop chance: Classic commenters estimate about 10-11%.", at = { WPL, 70.0, 75.0, "Scholomance, Caer Darrow (Classic coords)" }, why = "Becomes Sabatons of Heroism, your BiS feet.", check = function() return Has(16734) end, walk = { { "Go to Scholomance on Caer Darrow.", "g", {}, { WPL, 70.0, 75.0, "Scholomance, Caer Darrow (Classic coords)" }, nil }, { "Have Kirtonos the Herald (Eva Sarkhoff) in your log, then place the Blood of Innocents in the brazier on the porch to summon him.", "g", { 5384 }, nil, nil }, { "Kill Kirtonos the Herald and loot Boots of Valor.", "g", {}, nil, function() return Has(16734) end } } },
    { id = "bis_vhelm", tag = "DROP", title = "Helm of Valor (Valor 4 of 8): Gandling", text = "Darkmaster Gandling, the last boss of Scholomance (he appears after the six side-room bosses die). Item 16731, requires 57, binds on pickup. Drop chance about 7% by a Classic estimate. Gandling also drops Vigorsteel Vambraces (14.3%), a stopgap wrist.", at = { WPL, 70.0, 75.0, "Scholomance, Caer Darrow (Classic coords)" }, why = "Becomes Faceguard of Heroism, your BiS head. It is one of the last two Valor pieces you hand in.", check = function() return Has(16731) end, walk = { { "Clear the six side rooms (Alexei Barov, Lady Illucia Barov, Instructor Malicia, Doctor Theolen Krastinov, Lorekeeper Polkelt, The Ravenian).", "g", {}, nil, nil }, { "Kill Darkmaster Gandling and loot Helm of Valor.", "g", {}, nil, function() return Has(16731) end } } },
    { id = "bis_kormok", tag = "DROP", title = "Band of the Steadfast Hero (ring stopgap): Kormok", text = "Kormok is summoned in Scholomance's Ravenian room with the Brazier of Beckoning or Invocation you get from Bodley in the Tier 0.5 chain. Item 22331, requires 57. Drop chance about 20% (Classic data). Binds on pickup.", at = { WPL, 70.0, 75.0, "Scholomance, Caer Darrow (Classic coords)" }, why = "A solid tank ring until Cutthroat's Signet and Don Julio's Band.", check = function() return HasAny(22331) or (Has(272408) and Has(19325)) end, walk = { { "Have a Brazier of Beckoning or Invocation from the Tier 0.5 chain (Bodley).", "g", {}, nil, nil }, { "Use it in the Ravenian's room, kill Kormok, loot Band of the Steadfast Hero.", "g", {}, nil, function() return Has(22331) end } } },
  } },

  { title = "Stratholme", lvl = "56-58", lead = "Two Valor pieces and your crossbow. Undead side (service gate) has the Baron, Ramstein and Nerub'enkan; Live side (main gate) has Willey.", steps = {
    { id = "bis_vlegs", tag = "DROP", title = "Legplates of Valor (Valor 5 of 8): Baron Rivendare", text = "Baron Rivendare, last boss of Stratholme's Undead side. Enter by the service gate (needs the Key to the City, or a group member with it). Item 16732, requires 56, binds on pickup. Drop chance about 11% by Classic estimates. Do one run with the 45-minute timer when Dead Man's Plea (Tier 0.5) is in your log.", where = STRAT_UD, why = "Becomes Legguards of Heroism, and the Baron run is also a Tier 0.5 step.", check = function() return Has(16732) end, walk = { { "Go to Stratholme's service gate (north Eastern Plaguelands, east of the main gate, behind a portcullis).", "g", {}, nil, nil }, { "Kill the three ziggurat bosses, Ramstein, then Baron Rivendare; loot Legplates of Valor.", "g", {}, nil, function() return Has(16732) end } } },
    { id = "bis_vgloves", tag = "BOE", title = "Gauntlets of Valor (Valor 6 of 8): Ramstein or AH", text = "Ramstein the Gorger, the abomination boss before the Baron. Item 16737, requires 54, binds when EQUIPPED, so you can also buy it on the AH. Ramstein also drops Band of Flesh (14.7%).", where = STRAT_UD, why = "Needed with the Belt for Just Compensation (Handguards + Waistguard of Heroism).", check = function() return Has(16737) end, walk = { { "Search the auction house for Gauntlets of Valor.", "g", {}, nil, function() return Has(16737) end }, { "Or: kill Ramstein the Gorger (Undead side) and loot it.", "g", {}, nil, function() return Has(16737) end } } },
    { id = "bis_xbow", tag = "DROP", title = "Carapace Spine Crossbow (ranged): Nerub'enkan", text = "Nerub'enkan, the boss inside one of the three Undead-side ziggurats. Item 18738, requires 55. Drop chance about 20% (Classic data). Binds on pickup. Alternatives: Satyr's Bow (Zevrim, Dire Maul East; Wowhead Forever's pick) and Willey's Portable Howitzer (Cannon Master Willey, Live side, 20%).", where = STRAT_UD, why = "Stamina on a ranged slot, and a bow or crossbow to pull with.", check = function() return HasAny(18738, 18323) end, walk = { { "Kill Nerub'enkan in his ziggurat and loot Carapace Spine Crossbow.", "g", {}, nil, function() return HasAny(18738, 18323) end } } },
    { id = "bis_jarien", tag = "DROP", title = "Legplates of Vigilance (legs option): Jarien and Sothos", text = "Jarien and Sothos are summoned on the Live side with the Brazier from the Tier 0.5 chain (you summon them anyway for the Left Piece of Lord Valthalak's Amulet). Item 22328. Drop chance about 20% (Classic data). Binds on pickup.", at = { EPL, 26.1, 11.3, "Stratholme main gate (by Anthion Harmon)" }, why = "A tank legs option if Warmaster Legguards won't drop. Only worth it while you're already doing the summon.", check = function() return HasAny(22328, 12935) end, walk = { { "During the Tier 0.5 chain, summon Jarien and Sothos with the Brazier (Live side, Crusaders' Square) and loot.", "g", {}, nil, function() return HasAny(22328, 12935) end } } },
  } },

  { title = "Upper Blackrock Spire", lvl = "58", lead = "The last two Valor pieces, your BiS legs and a shield option. UBRS is a 10-player dungeon: someone in the group needs the Seal of Ascension (see /aq 60).", steps = {
    { id = "bis_rend", tag = "DROP", title = "Warmaster Legguards + Spaulders of Valor (Valor 7 of 8): Rend", text = "Warchief Rend Blackhand (ride in after the Gyth event in the arena). Warmaster Legguards: item 12935, requires 58, about 19.8% (Classic data via TheForeverEra). Spaulders of Valor: item 16733, requires 55, about 19.8% by the same source. Both bind on pickup. Spaulders become Pauldrons of Heroism.", where = BRM, why = "Two BiS-path items from one boss: your BiS legs and the Valor shoulders.", check = function() return Has(12935) and Has(16733) end, walk = { { "Enter UBRS (Seal of Ascension) and start the arena event by clicking the banner.", "g", {}, nil, nil }, { "Kill Gyth and Warchief Rend Blackhand; loot Spaulders of Valor.", "g", {}, nil, function() return Has(16733) end }, { "Loot Warmaster Legguards (Rend).", "g", {}, nil, function() return Has(12935) end } } },
    { id = "bis_goraluk", tag = "DROP", title = "Handcrafted Mastersmith Leggings (legs option): Goraluk", text = "Goraluk Anvilcrack, the blacksmith in Upper Blackrock Spire. Item 13498. Binds on pickup. Wowhead Forever lists these as its BiS legs; TheForeverEra and this guide prefer Warmaster Legguards for Defense. Compare the tooltips.", where = BRM, why = "A legs option on the way to Rend, no extra run needed.", check = function() return HasAny(13498, 12935) end, walk = { { "Kill Goraluk Anvilcrack and loot Handcrafted Mastersmith Leggings if they drop.", "g", {}, nil, function() return HasAny(13498, 12935) end } } },
    { id = "bis_drakk", tag = "DROP", title = "Breastplate of Valor (Valor 8 of 8) + Draconian Deflector: Drakkisath", text = "General Drakkisath, the last boss of UBRS (pull his two Chromatic Elite Guards apart). Breastplate of Valor: item 16730, requires 58, binds on pickup; Classic commenters report about 7%. Draconian Deflector (item 12602) is a good shield until The Immovable Object.", where = BRM, why = "The last Valor piece: it becomes Chestguard of Heroism with the Helm at the final hand-in.", check = function() return Has(16730) end, walk = { { "Kill General Drakkisath and loot Breastplate of Valor.", "g", {}, nil, function() return Has(16730) end }, { "Optional: take Draconian Deflector if it drops and you have no better shield.", "g", {}, nil, function() return HasAny(12602, 19321) end } } },
    { id = "bis_chromatic", tag = "QUEST", title = "Option: Breastplate of the Chromatic Flight", text = "Wowhead Forever's chest pick, but very slow: the Chromatic Carapace drops from Gyth at about 1% (binds on pickup). Turn in 1 Chromatic Carapace, 10 Brilliant Chromatic Scales (UBRS dragonkin), 10 Blood of Heroes (pools in the Plaguelands) and 10 Frayed Abomination Stitchings (Stratholme) to Jeziba. Item 12895.", q = { 5166 }, why = "Only if the Carapace drops for you. Otherwise Chestguard of Heroism is the plan.", check = function() return HasAny(12895, 226872) end, walk = { { "Loot a Chromatic Carapace from Gyth (about 1%).", "g", {}, nil, function() return Count(12871) > 0 or HasAny(12895) end }, { "Turn in Breastplate of the Chromatic Flight to Jeziba with all the materials.", "t", { 5166 }, nil, nil } } },
  } },

  { title = "Dire Maul", lvl = "58-60", lead = "Your second trinket, a cloak option and the bow option. " .. DM, steps = {
    { id = "bis_seal", tag = "QUEST", title = "Royal Seal of Eldre'Thalas (trinket): Codex of Defense", text = "The Codex of Defense (item 18357) drops at random from Pusillin and other elites in Dire Maul, and you can also buy it on the AH. It starts the quest Codex of Defense (level 60): bring it to Lorekeeper Kildrath in the Athenaeum of Dire Maul West, reachable from Dire Maul North through the shortcut door (Crescent Key, 300 Lockpicking, or a Powerful Seaforium Charge). Reward: Royal Seal of Eldre'Thalas (item 18466), plus Shen'dralar reputation.", q = { 7499 }, where = DM, why = "BiS trinket on every Forever list: Defense and an on-use armor buff.", check = function() return Has(18466) end, walk = { { "Get a Codex of Defense: loot it in Dire Maul or buy it on the auction house.", "g", {}, nil, function() return Count(18357) > 0 or Has(18466) or QD(7499) end }, { "Right-click the Codex to start the quest.", "a", { 7499 }, nil, nil }, { "Go to Lorekeeper Kildrath in the Athenaeum (Dire Maul West) and turn in: Codex of Defense.", "t", { 7499 }, nil, nil } } },
    { id = "bis_tribute", tag = "DROP", title = "Redoubt Cloak (back option): Gordok Tribute", text = "Do a tribute run in Dire Maul North: kill King Gordok without killing the guard bosses (Guard Mol'dar, Stomper Kreeg, Guard Fengus, Guard Slip'kik, Captain Kromcrush), then open the Gordok Tribute chest. Redoubt Cloak (item 18495) is in the chest about 24.8% of the time (Classic data).", where = DM, why = "A tank cloak until you have 75 Reals for Stalwart Cloak.", check = function() return HasAny(18495, 272415) end, walk = { { "Do a Dire Maul North tribute run and open the Gordok Tribute.", "g", {}, nil, function() return HasAny(18495, 272415) end } } },
    { id = "bis_satyr", tag = "DROP", title = "Satyr's Bow (ranged option): Zevrim", text = "Zevrim Thornhoof in Dire Maul East (the satyr at the bottom of the ramp). Item 18323. Binds on pickup. Wowhead Forever's ranged pick; the crossbow from Stratholme is just as good for a tank.", where = DM, why = "Only if the crossbow hasn't dropped.", check = function() return HasAny(18323, 18738) end, walk = { { "Kill Zevrim Thornhoof in Dire Maul East and loot Satyr's Bow.", "g", {}, nil, function() return HasAny(18323, 18738) end } } },
  } },

  { title = "Tier 0.5: Valor into Heroism", lvl = "58", lead = "Deliana in Ironforge (43.6, 52.7) trades your Valor pieces for the Heroism set. Pick the TANK version at every hand-in. The full chain with every errand is in /aq 60 (Tier 0.5 steps); these four steps are the hand-ins.", steps = {
    { id = "bis_t1", tag = "T05", title = "Wristguards of Heroism (hand-in 1)", text = "An Earnest Proposition: 15 Winterspring Blood Samples (Shardtooth bears around Winterspring 69, 48), 20 gold and Bracers of Valor to Deliana. Choose Wristguards of Heroism (tank).", q = { 84154 }, at = { IF, 43.6, 52.7, "Deliana" }, why = "Your BiS wrist, and it unlocks the rest of the chain.", check = function() return Has(226865) end, walk = { { "Have Bracers of Valor.", "g", {}, nil, function() return Has(16735) end }, { "Collect 15 Winterspring Blood Samples from Shardtooth bears.", "d", { 84154 }, { WSPRING, 69, 48, "Shardtooth bears" }, nil }, { "Go to Deliana and turn in: An Earnest Proposition. Pick Wristguards of Heroism.", "t", { 84154 }, { IF, 43.6, 52.7, "Deliana" }, function() return Has(226865) end } } },
    { id = "bis_t2", tag = "T05", title = "Handguards + Waistguard of Heroism (hand-in 2)", text = "After Mux's errands in Gadgetzan (Ectoplasmic Distiller, ectoplasm, power source, Fel Elemental Rod), Just Compensation takes Belt of Valor + Gauntlets of Valor. Choose the tank versions. Waistguard of Heroism holds the waist until you can buy Valiant's Waistguard.", q = { 8922, 8921, 8924, 8925, 8928, 8977, 84170 }, at = { IF, 43.6, 52.7, "Deliana" }, why = "Your BiS hands, plus a waist that beats every dungeon belt.", check = function() return Has(226870) end, walk = { { "Have Belt of Valor and Gauntlets of Valor.", "g", {}, nil, function() return Has(16736) and Has(16737) end }, { "Do Mux Manascrambler's errands in Gadgetzan (open /aq 60 for each one).", "g", { 8928 }, { TANARIS, 52.5, 27.2, "Mux Manascrambler" }, nil }, { "Go to Deliana and turn in: Just Compensation. Pick the tank Handguards and Waistguard.", "t", { 84170 }, { IF, 43.6, 52.7, "Deliana" }, function() return Has(226870) end } } },
    { id = "bis_t3", tag = "T05", title = "Pauldrons, Legguards + Sabatons of Heroism (hand-in 3)", text = "Anthion Harmon outside Stratholme's main gate (use Mux's Ghost Revealer to see him), the 45-minute Baron run to save Ysida, Falrin's errands in Dire Maul, The Challenge in BRD, then Anthion's Parting Words takes Boots + Legplates + Spaulders of Valor. Choose the tank versions.", q = { 8929, 8945, 8946, 8947, 8948, 8949, 8950, 9015, 84186 }, at = { EPL, 26.1, 11.3, "Anthion Harmon" }, why = "Three BiS slots in one hand-in: shoulders, feet, and a legs option.", check = function() return Has(226867) and Has(226871) end, walk = { { "Have Boots, Legplates and Spaulders of Valor.", "g", {}, nil, function() return Has(16734) and Has(16732) and Has(16733) end }, { "Do Anthion's chain (Stratholme timed Baron, Dire Maul, BRD arena). /aq 60 has every step.", "g", { 9015 }, { EPL, 26.1, 11.3, "Anthion Harmon" }, nil }, { "Go to Deliana and turn in: Anthion's Parting Words. Pick the tank pieces.", "t", { 84186 }, { IF, 43.6, 52.7, "Deliana" }, function() return Has(226867) end } } },
    { id = "bis_t4", tag = "T05", title = "Faceguard + Chestguard of Heroism (hand-in 4)", text = "Bodley in Blackrock Mountain (Ghost Revealer again): the amulet pieces, Bloodkelp from Alcaz Island, Lord Valthalak in UBRS, then Saving the Best for Last takes Helm + Breastplate of Valor. Choose Faceguard and Chestguard (tank; the Breastplate trades Defense for threat).", q = { 8960, 8961, 8962, 8966, 8970, 8985, 8990, 8994, 8995, 8996, 8997, 84202 }, where = "Bodley, Blackrock Mountain (needs the Extra-Dimensional Ghost Revealer)", warn = "Wowhead Forever says the Three Kings of Flame part is no longer required; a commenter says it still is. Forever's quest data still lists it. Check your quest log before farming the three bosses.", why = "Your BiS head and chest, and the end of the chain.", check = function() return Has(226869) and Has(226872) end, walk = { { "Have Helm of Valor and Breastplate of Valor.", "g", {}, nil, function() return Has(16731) and Has(16730) end }, { "Do Bodley's chain through Lord Valthalak (/aq 60 has every step).", "g", { 8997 }, nil, nil }, { "Go to Deliana and turn in: Saving the Best for Last. Pick Faceguard and Chestguard.", "t", { 84202 }, { IF, 43.6, 52.7, "Deliana" }, function() return Has(226869) end } } },
  } },

  { title = "At level 60: Reals, Hyjal and Alterac Valley", lvl = "60", lead = "The last seven slots. Most are bought, so they only need currency, reputation or one quest chain.", steps = {
    { id = "bis_cloak", tag = "VENDOR", title = "Stalwart Cloak: 75 Reals", text = "Pix Xizzix in Booty Bay sells Stalwart Cloak (item 272415) for 75 Tarnished Undermine Reals. Requires level 60.", at = { STV, 28.5, 75.9, "Pix Xizzix" }, why = "BiS cloak on every list.", check = function() return Has(272415) end, walk = { { "Have 75 Tarnished Undermine Reals.", "g", {}, nil, function() return Reals() >= 75 or Has(272415) end }, { "Buy Stalwart Cloak from Pix Xizzix.", "g", {}, { STV, 28.5, 75.9, "Pix Xizzix" }, function() return Has(272415) end } } },
    { id = "bis_ring1", tag = "VENDOR", title = "Cutthroat's Signet: 75 Reals", text = "Pix Xizzix, 75 Reals (item 272408), requires 60. Ring of Awareness from the same vendor (75 Reals, +9 Defense) is the more defensive choice if you're short on Defense.", at = { STV, 28.5, 75.9, "Pix Xizzix" }, why = "BiS ring for threat and hit.", check = function() return Has(272408) end, walk = { { "Have 75 Tarnished Undermine Reals.", "g", {}, nil, function() return Reals() >= 75 or Has(272408) end }, { "Buy Cutthroat's Signet from Pix Xizzix.", "g", {}, { STV, 28.5, 75.9, "Pix Xizzix" }, function() return Has(272408) end } } },
    { id = "bis_belt", tag = "VENDOR", title = "Valiant's Waistguard: 100 Reals", text = "Pix Xizzix, 100 Reals (item 272403), requires 60. Until then, Waistguard of Heroism from Tier 0.5.", at = { STV, 28.5, 75.9, "Pix Xizzix" }, why = "BiS waist on Wowhead Forever and two of three other lists.", check = function() return Has(272403) end, walk = { { "Have 100 Tarnished Undermine Reals.", "g", {}, nil, function() return Reals() >= 100 or Has(272403) end }, { "Buy Valiant's Waistguard from Pix Xizzix.", "g", {}, { STV, 28.5, 75.9, "Pix Xizzix" }, function() return Has(272403) end } } },
    { id = "bis_aca", tag = "VENDOR", title = "Adaptive Combat Assistant: 125 Reals", text = "Pix Xizzix, 125 Reals (item 272437), requires 60. The most expensive Reals item: buy it last unless your trinket slot is empty.", at = { STV, 28.5, 75.9, "Pix Xizzix" }, why = "BiS trinket on every Forever list.", check = function() return Has(272437) end, walk = { { "Have 125 Tarnished Undermine Reals.", "g", {}, nil, function() return Reals() >= 125 or Has(272437) end }, { "Buy Adaptive Combat Assistant from Pix Xizzix.", "g", {}, { STV, 28.5, 75.9, "Pix Xizzix" }, function() return Has(272437) end } } },
    { id = "bis_horn", tag = "QUEST", title = "Horn of Ve'han (neck): Work Well Done", text = "End of the Mount Hyjal Wild Gods chain. Velician (36.6, 78.6) starts it; Ketharas, the four Wild Gods, then Tiala Whitemane at the Summit of Eternity gives the Staff of the Mountain, Paying Back the Pact and Ve'han's Fall (elite: bring 2-3 people). Work Well Done goes back to Ketharas, where you pick Horn of Ve'han (Stamina, Defense, hit). Road to 60's Hyjal steps cover every quest.", q = { 92833, 93848 }, at = { HYJAL, 73.3, 81.9, "Ketharas" }, why = "BiS neck on every Forever list, and the chain is great XP on the way to 60.", check = function() return QD(93848) end, walk = { { "Finish Ve'han's Fall with Tiala Whitemane at the Summit of Eternity.", "d", { 92833 }, { HYJAL, 68.8, 50.6, "Tiala Whitemane" }, nil }, { "Go to Ketharas and turn in: Work Well Done. Pick Horn of Ve'han.", "t", { 93848 }, { HYJAL, 73.3, 81.9, "Ketharas" }, nil } } },
    { id = "bis_av", tag = "REP", title = "The Immovable Object + Don Julio's Band: Stormpike Exalted", text = "Thanthaldis Snowgleam at the Alterac Valley entrance sells both at Exalted with Stormpike Guard: The Immovable Object (item 19321, about 80g) and Don Julio's Band (item 19325, about 76g). /aq av is the fastest route to Exalted.", at = { ALTERAC, 39.5, 81.7, "Thanthaldis Snowgleam" }, why = "BiS shield and second ring. The shield is the biggest single upgrade for a tank.", check = function() return Has(19321) and Has(19325) end, walk = { { "Reach Stormpike Exalted (open /aq av).", "g", {}, nil, function() return HasAny(19321, 19325) end }, { "Buy The Immovable Object.", "g", {}, { ALTERAC, 39.5, 81.7, "Thanthaldis Snowgleam" }, function() return Has(19321) end }, { "Buy Don Julio's Band.", "g", {}, { ALTERAC, 39.5, 81.7, "Thanthaldis Snowgleam" }, function() return Has(19325) end } } },
  } },

  { title = "Crafted and AH options", sub = "any time", lead = "Blacksmithing items and BoE pieces you can buy. If you're not a blacksmith, buy the materials and ask one to craft it, or check the AH for the BoE ones.", steps = {
    { id = "bis_green", tag = "CRAFT", title = "Greenhammer (main hand): Blacksmithing 300", text = "Plans: Greenhammer (binds on pickup). Materials: 16 Heavy Thorium Bar, 1 Legionite Bar, 2 Malleable Essence of Nature. Item 279261, requires 60. The Swing Timer phase-1 sim picks it as the balanced tank main hand.", warn = "No public database shows where the plans come from yet (warcraft.wiki.gg lists the source as unknown, Dec 13). Ask in trade or check the blacksmithing vendors in Ironforge and Gadgetzan.", where = "Blacksmith (you or a crafter)", why = "Main-hand pick for threat with tank stats; Ironfoe is the drop alternative.", check = function() return Has(279261) end, walk = { { "Find Plans: Greenhammer (source not public yet).", "g", {}, nil, function() return Has(279261) end }, { "Gather 16 Heavy Thorium Bar, 1 Legionite Bar, 2 Malleable Essence of Nature and craft it.", "g", {}, nil, function() return Has(279261) end } } },
    { id = "bis_sentinel", tag = "CRAFT", title = "Sentinel's Gloves / Waistguard: Blacksmithing 250", text = "New Forever plate crafts, requires level 50: Sentinel's Gloves (item 250552, +16 Stamina, +11 Defense) and Sentinel's Waistguard (item 250572, +14 Stamina, +10 Defense). Plans from a blacksmithing vendor (warcraft.wiki.gg). Waistguard materials per Metaforge: 24 Thorium Bar, 4 Solid Grinding Stone, 6 Sandpaper, 6 Sulfuric Acid, 10 Purple Lotus.", warn = "The exact plans vendor isn't named in any source we found. If the crafted pieces are BoE, the AH is faster.", where = "Blacksmith (you or a crafter), or the AH", why = "Cheap stopgaps for hands and waist from level 50 until Tier 0.5.", check = function() return HasAny(250552, 226870) and HasAny(250572, 226866, 272403) end, walk = { { "Sentinel's Gloves (or Handguards of Heroism).", "g", {}, nil, function() return HasAny(250552, 226870) end }, { "Sentinel's Waistguard (or a better waist).", "g", {}, nil, function() return HasAny(250572, 226866, 272403) end } } },
    { id = "bis_lionheart", tag = "BOE", title = "Lionheart Helm (head, threat option): buy on the AH", text = "Blacksmithing craft, binds when equipped (item 12640, requires 56): +18 Strength, +2% crit, +2% hit, but no Stamina. Classic materials: 80 Thorium Bar, 12 Arcanite Bar, 40 Wicked Claw, 10 Blue Sapphire, 4 Azerothian Diamond. Wowhead Forever lists it as BiS head for threat; for survival, Faceguard of Heroism is better.", why = "Only if threat is your problem and healers are comfortable.", check = function() return HasAny(12640, 226869) end, walk = { { "Search the AH for Lionheart Helm, or Faceguard of Heroism covers the slot.", "g", {}, nil, function() return HasAny(12640, 226869) end } } },
    { id = "bis_furbolg", tag = "BOE", title = "Furbolg Berserker's Boots (feet option): Blackmaw Hold or AH", text = "Wowhead Forever's BiS feet: a BoE drop from trash in Blackmaw Hold (Forever's new dungeon) with a low drop rate (item 287033). Because it's BoE, the AH is the realistic way to get it.", warn = "We couldn't find the drop rate or Blackmaw Hold's entrance coordinates in any source yet.", why = "An alternative to Sabatons of Heroism if you see it cheap on the AH.", check = function() return HasAny(287033, 226871) end, walk = { { "Search the AH for Furbolg Berserker's Boots, or Sabatons of Heroism cover the slot.", "g", {}, nil, function() return HasAny(287033, 226871) end } } },
  } },
}

-- ---------------------------------------------------------------------------
-- Every quest behind a BiS piece, step by step. The lines come from Road to 60
-- (Route.lua, built from Forever's QuestieDB): each chain is the target quest plus
-- all its prerequisites (Forever's pany/pall data), in Road to 60's order, with the
-- unrelated quests of each hub filtered out. So the giver, coordinates, objective
-- and turn-in on every line are the same Forever data /aq 60 uses.
local R = ns.Route
local RQ = R.QI or {}
local ROUTE = {}
for _, p in ipairs(R.PHASES or {}) do for _, s in ipairs(p.steps or {}) do ROUTE[s.id] = s end end

local function Chain(...)
  local seen = {}
  local function go(q)
    if seen[q] then return end
    seen[q] = true
    local qi = RQ[q]
    if not qi then return end
    for _, x in ipairs(qi.pall or {}) do go(x) end
    if qi.pany and qi.pany[1] then go(qi.pany[1]) end
  end
  for i = 1, select("#", ...) do go(select(i, ...)) end
  return seen
end

-- A Road to 60 step cut down to the quests in `set` (nil = keep everything).
local function Borrow(rid, set, o)
  local s = ROUTE[rid]
  if not s then return nil end
  o = o or {}
  local walk, q = {}, {}
  for _, w in ipairs(o.pre or {}) do walk[#walk + 1] = w end
  for _, w in ipairs(s.walk or {}) do
    local ids = {}
    for _, id in ipairs(w[3] or {}) do if not set or set[id] then ids[#ids + 1] = id end end
    if not set or #ids > 0 then walk[#walk + 1] = { w[1], w[2], ids, w[4], w[5] } end
  end
  for _, w in ipairs(o.post or {}) do walk[#walk + 1] = w end
  for _, id in ipairs(s.q or {}) do if not set or set[id] then q[#q + 1] = id end end
  if #walk == 0 and #q == 0 then return nil end
  return { id = "bis_" .. rid, tag = o.tag or "QUEST", title = o.title or s.title, text = o.text or s.text, q = q,
           at = o.at or s.at, where = o.where or s.where, why = o.why or s.why, warn = o.warn or s.warn,
           walk = walk, check = o.check }
end

local function Steps(list)
  local out = {}
  for _, s in ipairs(list) do if s then out[#out + 1] = s end end
  return out
end

local SCHOLO = Chain(5505)
local SEAL = Chain(4743)
local T05 = Chain(84202)
local HORN = Chain(93848)

local function ValorDone(...) for i = 1, select("#", ...) do if not Has(select(i, ...)) then return false end end return true end

local KEYS = { title = "Dungeon keys: the quests that open UBRS and Scholomance", lvl = "55-58", lead = "Three Valor pieces and your BiS legs are behind locked doors. Someone in your group needs each key; doing it yourself means you never wait for one. These are the same Forever quest steps as /aq 60.", steps = Steps({
  { id = "bis_k_scholo0", tag = "KEY", title = "Scholomance key 0: Clear the Way, All Along the Watchtowers", text = "Commander Ashlam Valorfist at Chillwind Camp, Western Plaguelands (42.7, 84.0) gives both. All Along the Watchtowers unlocks the key chain.", q = { 5092, 5097 }, at = { WPL, 42.7, 84.0, "Commander Ashlam Valorfist" }, why = "Forever's quest data lists All Along the Watchtowers as the first step of the Scholomance key.", walk = { { "Talk to Commander Ashlam Valorfist and accept: Clear the Way.", "a", { 5092 }, { WPL, 42.7, 84.0, "Commander Ashlam Valorfist" }, nil }, { "Clear the Way: kill 10 Skeletal Flayers and 10 Slavering Ghouls in Sorrow Hill.", "d", { 5092 }, { WPL, 38, 56, "Sorrow Hill" }, nil }, { "Go to Commander Ashlam Valorfist and turn in: Clear the Way.", "t", { 5092 }, { WPL, 42.7, 84.0, "Commander Ashlam Valorfist" }, nil }, { "Talk to Commander Ashlam Valorfist and accept: All Along the Watchtowers.", "a", { 5097 }, { WPL, 42.7, 84.0, "Commander Ashlam Valorfist" }, nil }, { "All Along the Watchtowers: stand in each tower doorway in Andorhal with the Beacon Torch: Tower One (40, 72), Tower Two (42, 66), Tower Three (44, 63), Tower Four (47, 71).", "d", { 5097 }, { WPL, 40, 72, "Andorhal Tower One" }, nil }, { "Go to Commander Ashlam Valorfist and turn in: All Along the Watchtowers.", "t", { 5097 }, { WPL, 42.7, 84.0, "Commander Ashlam Valorfist" }, nil } } },
  Borrow("sc1", SCHOLO, { tag = "KEY", title = "Scholomance key 1: Scholomance, Skeletal Fragments" }),
  Borrow("sc2", SCHOLO, { tag = "KEY", title = "Scholomance key 2: Mold Rhymes With..., Fire Plume Forged" }),
  Borrow("sc3", SCHOLO, { tag = "KEY", title = "Scholomance key 3: Araj's Scarab, The Key to Scholomance" }),
  Borrow("sc5", Chain(5384), { tag = "KEY", title = "Kirtonos summon: Eva Sarkhoff's chain (Blood of Innocents)", text = "Boots of Valor drop from Kirtonos the Herald, who only appears when you place the Blood of Innocents in the brazier on Scholomance's porch. Eva Sarkhoff on Caer Darrow (70.2, 73.7) gives the chain: Doctor Theolen Krastinov, Krastinov's Bag of Horrors, then Kirtonos the Herald.", why = "No Blood of Innocents, no Kirtonos, no Boots of Valor (Sabatons of Heroism)." }),
  Borrow("brs1", SEAL, { tag = "KEY", title = "UBRS key 1: Seal of Ascension (three LBRS gems)" }),
  Borrow("brs4", SEAL, { tag = "KEY", title = "UBRS key 2: Seal of Ascension (Emberstrife)" }),
  { id = "bis_k_strat", tag = "KEY", title = "Stratholme service gate: Key to the City", text = "Not a quest. The Key to the City drops from Magistrate Barthilas on the Live side of Stratholme. Anyone in the group with it opens the service gate for the Undead side (Baron, Ramstein, Nerub'enkan).", where = STRAT_UD, why = "Without it you enter through the Live side and walk all the way round.", check = function() return Count(12382) > 0 end, walk = { { "Kill Magistrate Barthilas (Stratholme Live side) and loot the Key to the City.", "g", {}, nil, function() return Count(12382) > 0 end } } },
  { id = "bis_k_dm", tag = "KEY", title = "Dire Maul: the Crescent Key", text = "Not a quest. Pusillin in Dire Maul East runs from you through the wing; catch and kill him for the Crescent Key. It opens Dire Maul West and North, which you need for the Codex of Defense turn-in and the tribute run.", where = DM, why = "Codex of Defense is turned in inside Dire Maul West.", check = function() return Count(18249) > 0 end, walk = { { "Talk to Pusillin in Dire Maul East, chase him to the end of the wing and kill him; loot the Crescent Key.", "g", {}, nil, function() return Count(18249) > 0 end } } },
}) }

local T05PHASE = { title = "Tier 0.5: every quest, Valor into Heroism", lvl = "58", lead = "Deliana in Ironforge (43.6, 52.7) trades your Valor pieces for the Heroism set, tank version. Every quest of the chain is below in order, with giver, objective and turn-in. Pick the TANK reward at each hand-in.", steps = Steps({
  Borrow("t05a", T05, { tag = "T05", title = "Tier 0.5 part 1: Deliana and Mux -> Wristguards, Handguards, Waistguard", why = "Bracers of Valor become Wristguards of Heroism; Belt + Gauntlets of Valor become Handguards and Waistguard.", check = function() return Has(226865) and Has(226870) end,
    pre = { { "Have Bracers of Valor, Belt of Valor and Gauntlets of Valor (all three are BoE: the AH works).", "g", {}, nil, function() return ValorDone(16735, 16736, 16737) end } } }),
  Borrow("t05b", T05, { tag = "T05", title = "Tier 0.5 part 2: Anthion and the 45-minute Baron -> Pauldrons, Legguards, Sabatons", why = "Boots, Legplates and Spaulders of Valor become the Heroism shoulders, legs and feet.", check = function() return Has(226867) and Has(226871) end,
    pre = { { "Have Boots of Valor, Legplates of Valor and Spaulders of Valor.", "g", {}, nil, function() return ValorDone(16734, 16732, 16733) end } } }),
  Borrow("t05c", T05, { tag = "T05", title = "Tier 0.5 part 3: Bodley and Lord Valthalak -> Faceguard, Chestguard", why = "Helm and Breastplate of Valor become Faceguard and Chestguard of Heroism: the end of the chain.", check = function() return Has(226869) and Has(226872) end,
    warn = "Wowhead Forever says the Three Kings of Flame part is no longer required; a commenter says it still is. Forever's quest data still lists it. Check your quest log before farming the three bosses.",
    pre = { { "Have Helm of Valor and Breastplate of Valor.", "g", {}, nil, function() return ValorDone(16731, 16730) end } } }),
}) }

local HORNPHASE = { title = "Horn of Ve'han: every quest of the Hyjal chain", lvl = "56-60", lead = "Your BiS neck is the reward of Work Well Done at the end of Mount Hyjal's Wild Gods story. These are only the quests that lead to it (Forever's prerequisite data), in order. Other Hyjal quests are in /aq 60.", steps = Steps({
  Borrow("hy5", HORN, { title = "Horn 1: The Dying God (Velician)", text = "Velician in Mount Hyjal starts the Wild Gods story that ends in Work Well Done.", why = "First quest of the Horn of Ve'han chain." }),
  Borrow("hy5b", HORN, { title = "Horn 2: Curious Crow, Ketharas and Moonglade", text = "The Curious Crow and Ketharas send you to Moonglade and back. Ends with The Pact and The Capricious Corvid, then Heading Up the Mountain to the Wild God Jereman.", why = "These unlock the four Wild Gods." }),
  Borrow("hy6", HORN, { title = "Horn 3: Wild Gods in the Cradle of Tranquility", text = "Jereman sends you to Marrosis (Stolen Life) and Renalard (Ashes of the Legion Ascent).", why = "Stolen Life and Ashes of the Legion Ascent are both needed for The Staff of the Mountain." }),
  Borrow("hy7", HORN, { title = "Horn 4: Skylord Omnuron, A Bit of the Sky", text = "At the Shrine of Aviana: Taking to New Heights, then A Bit of the Sky.", why = "The third piece Ketharas needs before he gives The Staff of the Mountain." }),
  Borrow("hy9", HORN, { tag = "QUEST", title = "Horn 5: Summit of Eternity, Ve'han's Fall, Work Well Done", text = "The Staff of the Mountain from Ketharas, then Tiala Whitemane at the Summit of Eternity: Paying Back the Pact, Ve'han's Fall (elite: bring 2-3 people), and Work Well Done back to Ketharas. Pick Horn of Ve'han.", why = "The reward choice includes Horn of Ve'han, BiS neck on every Forever list.", check = function() return QD(93848) end }),
}) }

local QUESTSPHASE = { title = "Other BiS quests", lvl = "55-60", lead = "The remaining quest rewards, with every step.", steps = Steps({
  Borrow("dm2", Chain(7499), { title = "Codex of Defense -> Royal Seal of Eldre'Thalas", text = "The Codex of Defense drops at random in Dire Maul (or buy it on the AH; it binds when equipped). Right-click it, then bring it to Lorekeeper Kildrath in the Athenaeum, Dire Maul West (you need the Crescent Key, 300 Lockpicking or a Seaforium Charge to get in).", where = DM, why = "BiS trinket.", check = function() return Has(18466) end }),
  { id = "bis_q_av", tag = "REP", title = "Alterac Valley: every Stormpike quest (/aq av)", text = "The Immovable Object and Don Julio's Band need Stormpike Exalted. Every AV quest (Proving Grounds, the insignia ranks, Remember Alterac Valley!, Concerted Efforts...) is step by step in /aq av, with coordinates and ticks.", where = "Type /aq av", why = "Quests are the fastest early Stormpike rep.", check = function() return Has(19321) and Has(19325) end, walk = { { "Type /aq av and follow it to Exalted.", "g", {}, nil, function() return Has(19321) and Has(19325) end } } },
}) }

-- Put the chains in the guide: keys after the overview, the full Tier 0.5 chain in
-- place of the four hand-in summaries, the Horn chain and other quests before the
-- level-60 shopping, and drop the short Horn step there.
do
  local out = {}
  for _, ph in ipairs(PHASES) do
    if ph.title:find("^Tier 0.5") then
      if #T05PHASE.steps > 0 then out[#out + 1] = T05PHASE else out[#out + 1] = ph end
    elseif ph.title:find("^At level 60") then
      if #HORNPHASE.steps > 0 then
        out[#out + 1] = HORNPHASE
        local keep = {}
        for _, s in ipairs(ph.steps) do if s.id ~= "bis_horn" then keep[#keep + 1] = s end end
        ph.steps = keep
      end
      if #QUESTSPHASE.steps > 0 then out[#out + 1] = QUESTSPHASE end
      out[#out + 1] = ph
    else
      out[#out + 1] = ph
      if ph.title == "Know the plan" and #KEYS.steps > 0 then out[#out + 1] = KEYS end
    end
  end
  PHASES = out
end

local function Header()
  local have = 0
  for _, s in ipairs(SLOTS) do if SlotDone(s) then have = have + 1 end end
  local valor = 0
  for v in pairs(UPGRADE) do if Has(v) then valor = valor + 1 end end
  local text = ("Pre-raid BiS: %d of %d slots   -   Valor/Heroism %d of 8   -   %d Undermine Reals (375 buys all four)"):format(
    have, #SLOTS, valor, Reals())
  if have == #SLOTS then text = "|cff33ff99Pre-raid BiS complete|r   -   next: raid gear" end
  return 0, #SLOTS, have, text, { 0.40, 0.70, 1.00 }
end

ns.Route.Register({
  key = "bis",
  class = "WARRIOR",
  title = "Prot Warrior BiS: where to get every piece",
  foot = "Drop chances are Classic data (Forever hasn't published its own). Items tick when they're in your bags, bank or equipped.  Right-click a step to tick it by hand.",
  phases = PHASES,
  -- The two Chillwind quests that open the Scholomance key aren't in /aq 60's data, so the
  -- quest list gets their giver here (Commander Ashlam Valorfist, Chillwind Camp).
  qi = {
    [5092] = { name = "Clear the Way", what = "Kill 10 Skeletal Flayers and 10 Slavering Ghouls in Sorrow Hill.",
      givers = { { 10838, "Commander Ashlam Valorfist", WPL, 42.7, 84.0 } }, enders = { { 10838, "Commander Ashlam Valorfist", WPL, 42.7, 84.0 } },
      pany = {}, pall = {}, pnames = {} },
    [5097] = { name = "All Along the Watchtowers", what = "Stand in each of the four tower doorways in Andorhal with the Beacon Torch.",
      givers = { { 10838, "Commander Ashlam Valorfist", WPL, 42.7, 84.0 } }, enders = { { 10838, "Commander Ashlam Valorfist", WPL, 42.7, 84.0 } },
      pany = {}, pall = {}, pnames = {} },
  },
  header = Header,
})

ns.BiSGuide = { SLOTS = SLOTS, Has = Has }
