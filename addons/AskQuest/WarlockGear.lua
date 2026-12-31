-- WarlockGear.lua
-- Level 60 warlock gear (Affliction first, then Destruction and Demonology), WoW: Forever, Alliance. /aq bis on a warlock, or the Guides button.
-- Only warlocks see it. Generated Dec 31 2026 from research/warlock-pve/gear.json: every caster item an Alliance
-- warlock can get now, swapped slot by slot in WoWSims Forever (commit b13a5478e, Dec 30). Boss sources were compared
-- with the ForeverDungeonJournal addon. Lines marked "In Classic" are Classic knowledge, not confirmed on Forever.
local _, ns = ...
if not ns.Route or not ns.Route.Register then return end

local function QD(id)
  return C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(id) and true or false
end
-- What you own: worn, bags, bank. A minus number means the item only counts with "of Shadow Wrath" in its
-- name; those aren't seen in the bank, because the game only gives a count there.
local own, ownAt = {}, -1
local function Scan()
  local now = GetTime and GetTime() or 0
  if now == ownAt then return end
  own, ownAt = {}, now
  local function add(l)
    local id = l and tonumber(l:match("item:(%d+)"))
    if not id then return end
    own[id] = true
    if l:find("of Shadow Wrath", 1, true) then own[-id] = true end
  end
  for slot = 1, 18 do add(GetInventoryItemLink and GetInventoryItemLink("player", slot)) end
  local slots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local link = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  if slots and link then
    for bag = 0, 4 do for i = 1, slots(bag) or 0 do add(link(bag, i)) end end
  end
end
local function Has(id)
  if own[id] then return true end
  local count = (C_Item and C_Item.GetItemCount) or GetItemCount
  if id < 0 or not count then return false end
  local ok, n = pcall(count, id, true)
  return ok and (n or 0) > 0
end
-- True when you have the item, or as many better ones as the slot takes (two for rings and trinkets).
local function Own(id, need, ...)
  Scan()
  if Has(id) then return true end
  local n = 0
  for i = 1, select("#", ...) do
    if Has((select(i, ...))) then n = n + 1; if n >= need then return true end end
  end
  return false
end

local PHASES = {
  { title = "Know the plan", sub = "read once", lvl = "", lead = "The set to aim for before raids, then where each piece comes from. A line ticks when you own the item or something better for that slot.", steps = {
    { id = "wlg_list", tag = "BIS", title = "Affliction before raids, slot by slot", text = "Ranked by simulating Affliction (35/11/5) on Forever item data (WoWSims Forever, Dec 30) against a raid boss. Differences under about 2 DPS out of 1,000 are ties, so take whichever you get first.", check = true,
      walk = {
        { "Head: Spellweaver's Turban (as good: Master's Hat of Shadow Wrath, Eternal Crown of Shadow Wrath).", "g", {}, nil, function() return Own(22267, 1, 278280, 278615, 279484, -10250, -14332) end },
        { "Neck: Dark Advisor's Pendant (as good: Orb of the Darkmoon).", "g", {}, nil, function() return Own(18691, 1, 278495, 278546, 19426) end },
        { "Shoulder: Demonheart Spaulders.", "g", {}, nil, function() return Own(273942, 1, 278946, 280882, 278441) end },
        { "Back: Arcanoweave Cloak (as good: Fel Cape).", "g", {}, nil, function() return Own(272411, 1, 278539, 17078, 278917, 279269) end },
        { "Chest: Robe of the Void.", "g", {}, nil, function() return Own(14153, 1) end },
        { "Wrist: Dryad's Wrist Bindings.", "g", {}, nil, function() return Own(19595, 1) end },
        { "Hands: Felcloth Gloves (as good: Gloves of Spell Mastery).", "g", {}, nil, function() return Own(18407, 1, 278971, 278413, 278923, 14146) end },
        { "Waist: Belt of the Archmage.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: Leggings of Torment (as good: High Councillor's Pants of Shadow Wrath, Master's Leggings of Shadow Wrath).", "g", {}, nil, function() return Own(22342, 1, 279495, 278970, 278389, 278934, 278520, -10141, -10252) end },
        { "Feet: Master's Boots of Shadow Wrath (as good: High Councillor's Boots of Shadow Wrath).", "g", {}, nil, function() return Own(-10247, 1, 278463, -10137) end },
        { "Ring 1: Emperor's Seal of Shadow Wrath.", "g", {}, nil, function() return Own(-11934, 2, 275982, 278981, 275977, 278395) end },
        { "Ring 2: Runed Ring of Shadow Wrath.", "g", {}, nil, function() return Own(-862, 2, 275982, 278981, 275977, 278395) end },
        { "Trinket 1: Royal Seal of Eldre'Thalas.", "g", {}, nil, function() return Own(18467, 2) end },
        { "Trinket 2: Weakness Analyzer.", "g", {}, nil, function() return Own(272438, 2) end },
        { "Weapon: Ironbark Staff.", "g", {}, nil, function() return Own(20069, 1, 278229, 228166) end },
        { "Wand: Skul's Ghastly Touch (as good: Lunar Wand of Shadow Wrath, Bonecreeper Stylus).", "g", {}, nil, function() return Own(13396, 1, 278226, -15283, 13938) end } } },
    { id = "wlg_stats", tag = "BIS", title = "What makes an item good for you", text = "Shadow damage counts fully for your spells, the same as spell power. \"of Shadow Wrath\" on a green or blue is the best random suffix for you: high-level greens with it tie the best dungeon drops for head, legs, feet, ring and wand, so check the auction house first.", info = true,
      walk = {
        { "Raid boss: 17% spell hit never misses. Suppression gives 5%, so you want 12% from gear and buffs. About 10 hit rating is 1%.", "d" },
        { "Dungeons: Suppression alone covers the bosses, so gear hit adds nothing there. For short dungeon fights a Hat of Shadow Wrath beats the Turban by 6 DPS and Fel Cape beats Arcanoweave Cloak by 3.", "d" },
        { "No Arathi Basin reputation? Sageblade with Book of the Dead is 4 DPS behind Ironbark Staff and 10 ahead of Headmaster's Charge.", "d" },
        { "Skip Arcanite Dragonling. Sims rank it high because they use it every fight, but its cooldown is one hour.", "d" } } },
    { id = "wlg_ench", tag = "CRAFT", title = "Enchants to buy", text = "These are the ones you can get now.", info = true,
      walk = {
        { "Weapon: Spell Power (+30) on a one-hander, Spellblasting (+65) on a staff.", "d" },
        { "Bracer: Greater Spellpower (+16).  Necklace: Spell Power (+6).", "d" },
        { "Head and legs: Arcanum of Focus (+8 each).", "d" },
        { "Chest, hands and feet: Mystic Rugged Armor Kit (+6 each).", "d" },
        { "Gloves: Shadow Power (+20) is on some lists, but it comes from Ahn'Qiraj, which isn't open yet.", "d" } } },
  } },
  { title = "Buy or craft", sub = "any time", lvl = "", lead = "The fastest upgrades: no dungeon needed. Search AskAH for the price first.", steps = {
    { id = "wlg_green", tag = "BOE", title = "\"of Shadow Wrath\" items: auction house", text = "World drops that bind when equipped. The name must end in \"of Shadow Wrath\"; the same item with another suffix does not count.", why = "These tie the best dungeon drop for head, legs, feet, ring and wand.", check = true,
      walk = {
        { "Master's Hat of Shadow Wrath (Head): tied with the best.", "g", {}, nil, function() return Own(-10250, 1, 278280, 278615, 279484) end },
        { "Eternal Crown of Shadow Wrath (Head): tied with the best.", "g", {}, nil, function() return Own(-14332, 1, 278280, 278615, 279484) end },
        { "Master's Mantle of Shadow Wrath (Shoulder): 4 DPS behind the best.", "g", {}, nil, function() return Own(-10253, 1, 278946, 280882, 278441, 273942, 19050) end },
        { "Eternal Spaulders of Shadow Wrath (Shoulder): 4 DPS behind the best.", "g", {}, nil, function() return Own(-14335, 1, 278946, 280882, 278441, 273942, 19050) end },
        { "Master's Cloak of Shadow Wrath (Back): 4 DPS behind the best.", "g", {}, nil, function() return Own(-10249, 1, 278539, 17078, 278917, 272411, 279269) end },
        { "Adventurer's Cape of Shadow Wrath (Back): 4 DPS behind the best.", "g", {}, nil, function() return Own(-10258, 1, 278539, 17078, 278917, 272411, 279269) end },
        { "High Councillor's Bracers of Shadow Wrath (Wrist): 4 DPS behind the best.", "g", {}, nil, function() return Own(-10136, 1, 19595) end },
        { "Master's Bracers of Shadow Wrath (Wrist): 4 DPS behind the best.", "g", {}, nil, function() return Own(-10248, 1, 19595) end },
        { "Master's Gloves of Shadow Wrath (Hands): 2 DPS behind the best.", "g", {}, nil, function() return Own(-10251, 1, 278971, 278413, 278923, 14146, 18407) end },
        { "Eternal Gloves of Shadow Wrath (Hands): 2 DPS behind the best.", "g", {}, nil, function() return Own(-14333, 1, 278971, 278413, 278923, 14146, 18407) end },
        { "High Councillor's Pants of Shadow Wrath (Legs): tied with the best.", "g", {}, nil, function() return Own(-10141, 1, 279495, 278970, 278389, 278934, 278520) end },
        { "Master's Leggings of Shadow Wrath (Legs): tied with the best.", "g", {}, nil, function() return Own(-10252, 1, 279495, 278970, 278389, 278934, 278520) end },
        { "Master's Boots of Shadow Wrath (Feet): best.", "g", {}, nil, function() return Own(-10247, 1, 278463) end },
        { "High Councillor's Boots of Shadow Wrath (Feet): tied with the best.", "g", {}, nil, function() return Own(-10137, 1, 278463) end },
        { "Runed Ring of Shadow Wrath (Ring): best.", "g", {}, nil, function() return Own(-862, 2, 275982, 278981, 275977, 278395) end },
        { "Hand of Edward the Odd (One-hand): 10 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(2243, 1, 278229, 228166, 20069, 272850, 278221, 278209, 272856, 22383, 20070) end },
        { "Lunar Wand of Shadow Wrath (Wand): tied with the best.", "g", {}, nil, function() return Own(-15283, 1, 278226) end } } },
    { id = "wlg_craft", tag = "CRAFT", title = "Crafted pieces", text = "Most bind when equipped, so buy them or have a crafter make them.", check = true,
      walk = {
        { "Tailoring: Demonheart Spaulders (Shoulder): best.", "g", {}, nil, function() return Own(273942, 1, 278946, 280882, 278441) end },
        { "Tailoring: Mantle of the Timbermaw (Shoulder): 2 DPS behind the best.", "g", {}, nil, function() return Own(19050, 1, 278946, 280882, 278441, 273942) end },
        { "Tailoring: Fel Cape (Back): tied with the best.", "g", {}, nil, function() return Own(279269, 1, 278539, 17078, 278917) end },
        { "Tailoring: Robe of the Void (Chest): best. Binds to the maker, so only if you are the tailor.", "g", {}, nil, function() return Own(14153, 1) end },
        { "Tailoring: Robe of Winter Night (Chest): 4 DPS behind the best.", "g", {}, nil, function() return Own(14136, 1, 14153) end },
        { "Tailoring: Gloves of Spell Mastery (Hands): best.", "g", {}, nil, function() return Own(14146, 1, 278971, 278413, 278923) end },
        { "Tailoring: Felcloth Gloves (Hands): best.", "g", {}, nil, function() return Own(18407, 1, 278971, 278413, 278923) end },
        { "Tailoring: Belt of the Archmage (Waist): best.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Blacksmithing: Sageblade (One-hand): best one-hander, 4 DPS behind the best staff with Book of the Dead.", "g", {}, nil, function() return Own(22383, 1, 278229, 228166, 20069, 278221, 278209, 272856) end },
        { "Enchanting: Brilliant Wand (Wand): 2 DPS behind the best. Binds to the maker, so only if you are the enchanter.", "g", {}, nil, function() return Own(249385, 1, 278226, 13396) end } } },
  } },
  { title = "Dungeons", sub = "55-60", lvl = "", lead = "Bosses checked against the in-game dungeon journal data for Forever. Exact drop chances are not published.", steps = {
    { id = "wlg_brd", tag = "DROP", title = "Blackrock Depths", text = "The Emperor's ring has a random suffix, so you may need several runs for \"of Shadow Wrath\".", where = "Blackrock Mountain, between Burning Steppes and Searing Gorge", check = true,
      walk = {
        { "Golem Lord Argelmach: Omnicast Boots (Feet): 4 DPS behind the best.", "g", {}, nil, function() return Own(11822, 1, 278463, -10247, -10137) end },
        { "Emperor Dagran Thaurissan: Emperor's Seal of Shadow Wrath (Ring): best.", "g", {}, nil, function() return Own(-11934, 2, 275982, 278981, 275977, 278395) end } } },
    { id = "wlg_brs", tag = "DROP", title = "Blackrock Spire (lower and upper)", text = "Upper Blackrock Spire has your best head and legs.", where = "Blackrock Mountain, between Burning Steppes and Searing Gorge", warn = "In Classic, Lord Valthalak must be summoned at the end of the Tier 0.5 quests and Jed Runewatcher is a rare spawn. Not confirmed for Forever.", check = true,
      walk = {
        { "General Drakkisath: Spellweaver's Turban (Head): best.", "g", {}, nil, function() return Own(22267, 1, 278280, 278615, 279484) end },
        { "Lord Valthalak: Leggings of Torment (Legs): best.", "g", {}, nil, function() return Own(22342, 1, 279495, 278970, 278389, 278934, 278520) end },
        { "Highlord Omokk: Skyshroud Leggings (Legs): 5 DPS behind the best.", "g", {}, nil, function() return Own(13170, 1, 279495, 278970, 278389, 278934, 278520, 22342, -10141, -10252) end },
        { "Quest General Drakkisath's Demise: Eye of the Beast (Trinket): tied with the best.", "g", {}, nil, function() return Own(13968, 2) end },
        { "Jed Runewatcher: Briarwood Reed (Trinket): 2 DPS behind the best.", "g", {}, nil, function() return Own(12930, 2, 18467, 272438) end } } },
    { id = "wlg_scholo", tag = "DROP", title = "Scholomance", text = "Best neck, plus the best dungeon staff.", at = { 1422, 70.0, 75.0, "Scholomance, Caer Darrow (Classic coords)" }, check = true,
      walk = {
        { "Vectus: Dark Advisor's Pendant (Neck): best.", "g", {}, nil, function() return Own(18691, 1, 278495, 278546) end },
        { "Darkmaster Gandling: Don Mauricio's Band of Domination (Ring): 2 DPS behind the best.", "g", {}, nil, function() return Own(22433, 2, 275982, 278981, 275977, 278395, -862, -11934) end },
        { "Darkmaster Gandling: Headmaster's Charge (Staff): 14 DPS behind the best.", "g", {}, nil, function() return Own(13937, 1, 278229, 228166, 20069, 272850) end },
        { "Darkmaster Gandling: Bonecreeper Stylus (Wand): tied with the best.", "g", {}, nil, function() return Own(13938, 1, 278226) end },
        { "Death Knight Darkreaver: Oblivion's Touch (Wand): 2 DPS behind the best.", "g", {}, nil, function() return Own(18761, 1, 278226, 13396) end } } },
    { id = "wlg_strat", tag = "DROP", title = "Stratholme", text = "Best wand and best off-hand.", at = { 1423, 26.1, 11.3, "Stratholme main gate" }, warn = "In Classic, Skul is a rare spawn on the Live side. Not confirmed for Forever.", check = true,
      walk = {
        { "Cannon Master Willey: Nacreous Shell Necklace (Neck): 3 DPS behind the best.", "g", {}, nil, function() return Own(22403, 1, 278495, 278546, 18691, 19426) end },
        { "Archivist Galford: Archivist Cape of Shadow Wrath (Back): 3 DPS behind the best.", "g", {}, nil, function() return Own(-13386, 1, 278539, 17078, 278917, 272411, 279269) end },
        { "The Unforgiven: Tearfall Bracers of Shadow Wrath (Wrist): 3 DPS behind the best.", "g", {}, nil, function() return Own(-13409, 1, 19595) end },
        { "Balnazzar: Book of the Dead (Off-hand): best off-hand.", "g", {}, nil, function() return Own(13353, 1, 278229, 228166, 20069, 17067) end },
        { "Skul: Skul's Ghastly Touch (Wand): best.", "g", {}, nil, function() return Own(13396, 1, 278226) end } } },
    { id = "wlg_seal", tag = "QUEST", title = "Dire Maul: Royal Seal of Eldre'Thalas", text = "Loot the warlock book in Dire Maul, then take the quest Harnessing Shadows (level 54) to the library in Dire Maul West.", where = "Dire Maul, in the middle of Feralas", check = true,
      walk = {
        { "Get the book that starts Harnessing Shadows (search the auction house for it too).", "g", {}, nil, function() return QD(7502) or Own(18467, 1) end },
        { "Turn in Harnessing Shadows at the library in Dire Maul West.", "t", { 7502 } },
        { "Royal Seal of Eldre'Thalas (Trinket): best.", "g", {}, nil, function() return Own(18467, 2) end } } },
    { id = "wlg_dm", tag = "DROP", title = "Dire Maul drops", text = "Only worth it while you are there for the Seal.", where = "Dire Maul, in the middle of Feralas", check = true,
      walk = {
        { "Quest Falrin's Vendetta: Beads of Ogre Mojo (Neck): 5 DPS behind the best.", "g", {}, nil, function() return Own(22149, 1, 278495, 278546, 18691, 19426) end } } },
  } },
  { title = "Vendors, reputation and quests", sub = "60", lvl = "", lead = "Pieces you can plan for, because no drop luck is involved.", steps = {
    { id = "wlg_pix", tag = "VENDOR", title = "Booty Bay: Undermine Reals", text = "Pix Xizzix sells these. Take Show Me the Money! from Pix at 55, before you loot your first Real. Buy the trinket first.", at = { 1434, 28.5, 75.9, "Pix Xizzix" }, check = true,
      walk = {
        { "75 Reals: Arcanoweave Cloak (Back): best.", "g", {}, nil, function() return Own(272411, 1, 278539, 17078, 278917) end },
        { "75 Reals: Channeler's Ring (Ring): 2 DPS behind the best.", "g", {}, nil, function() return Own(272406, 2, 275982, 278981, 275977, 278395, -862, -11934) end },
        { "125 Reals: Weakness Analyzer (Trinket): best.", "g", {}, nil, function() return Own(272438, 2) end } } },
    { id = "wlg_rep", tag = "REP", title = "Battleground reputation", text = "Ironbark Staff is the best weapon before raids. It comes from Samuel Hawke in Arathi Highlands at Exalted with The League of Arathor (Arathi Basin). The bracers come from Illiyana Moonblaze in Ashenvale (Warsong Gulch).", check = true,
      walk = {
        { "League of Arathor Exalted: Ironbark Staff (Staff): best.", "g", {}, nil, function() return Own(20069, 1, 278229, 228166) end },
        { "League of Arathor Exalted: Sageclaw (One-hand): 8 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(20070, 1, 278229, 228166, 20069, 272850, 278221, 278209, 272856, 22383) end },
        { "Silverwing Sentinels: Dryad's Wrist Bindings (Wrist): best. Sold at Exalted, per guides.", "g", {}, nil, function() return Own(19595, 1) end },
        { "Silverwing Sentinels: Dryad's Wrist Bindings (Wrist): 2 DPS behind the best. Lower version; the rank it needs is not confirmed.", "g", {}, nil, function() return Own(19596, 1, 19595) end },
        { "Alterac Valley vendor: Tome of Shadow Force (Off-hand): 13 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(19309, 1, 278229, 228166, 20069, 272850, 17067, 13353) end },
        { "Alterac Valley vendor: Therazane's Touch (Off-hand): 15 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(19315, 1, 278229, 228166, 20069, 272850, 13937, 17067, 13353, 19309) end } } },
    { id = "wlg_quests", tag = "QUEST", title = "Quest rewards", text = "One-time quests that fill a slot until something better drops.", check = true,
      walk = {
        { "Quest 1200 Tickets (Darkmoon Faire): Orb of the Darkmoon (Neck): tied with the best.", "g", {}, nil, function() return Own(19426, 1, 278495, 278546) end },
        { "Quest Celebrating Good Times (Stormwind City): Onyxia Tooth Pendant (Neck): 4 DPS behind the best.", "g", {}, nil, function() return Own(18404, 1, 278495, 278546, 18691, 19426) end },
        { "Quest Armaments of War (Silithus): Sandworm Skin Gloves (Hands): 4 DPS behind the best.", "g", {}, nil, function() return Own(20716, 1, 278971, 278413, 278923, 14146, 18407) end },
        { "Quest Celebrating Good Times (Stormwind City): Dragonslayer's Signet (Ring): 2 DPS behind the best.", "g", {}, nil, function() return Own(18403, 2, 275982, 278981, 275977, 278395, -862, -11934) end },
        { "Quest Saving Sharpbeak (The Hinterlands): Cleansed Vilebranch Icon (Trinket): 4 DPS behind the best.", "g", {}, nil, function() return Own(270276, 2, 18467, 272438, 13968) end } } },
  } },
  { title = "Raids", sub = "60", lvl = "", lead = "Affliction is the top warlock raid spec in the current logs. Molten Core and later raids are not open, so nothing from them is listed.", steps = {
    { id = "wlg_rlist", tag = "BIS", title = "Affliction in raids, slot by slot", text = "The best set from the raids that are open now: about 1,110 DPS in the sim, against 1,000 for the pre-raid set.", check = true,
      walk = {
        { "Head: Tempestwing Circlet.", "g", {}, nil, function() return Own(278280, 1) end },
        { "Neck: King's Covenant.", "g", {}, nil, function() return Own(278495, 1) end },
        { "Shoulder: Deepburn Mantle.", "g", {}, nil, function() return Own(278946, 1) end },
        { "Back: Astral Veil.", "g", {}, nil, function() return Own(278539, 1) end },
        { "Chest: Robe of the Void (as good: Robe of Withered Boughs).", "g", {}, nil, function() return Own(14153, 1, 278236) end },
        { "Wrist: Dryad's Wrist Bindings (as good: Bracers of the Unmade King).", "g", {}, nil, function() return Own(19595, 1, 280208) end },
        { "Hands: Gloves of Distant Self.", "g", {}, nil, function() return Own(278971, 1) end },
        { "Waist: Belt of the Archmage.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: Leggings of Overwhelming Power.", "g", {}, nil, function() return Own(279495, 1) end },
        { "Feet: Shriekstep Slippers.", "g", {}, nil, function() return Own(278463, 1) end },
        { "Ring 1: Warden's Signet of Brilliance.", "g", {}, nil, function() return Own(275982, 2) end },
        { "Ring 2: Signet of Darkhallow.", "g", {}, nil, function() return Own(278981, 2) end },
        { "Trinket 1: Royal Seal of Eldre'Thalas.", "g", {}, nil, function() return Own(18467, 2) end },
        { "Trinket 2: Weakness Analyzer.", "g", {}, nil, function() return Own(272438, 2) end },
        { "Weapon: Soulrip Staff.", "g", {}, nil, function() return Own(278229, 1) end },
        { "Wand: Wand of Forgotten Wails.", "g", {}, nil, function() return Own(278226, 1) end } } },
    { id = "wlg_ony", tag = "RAID", title = "Onyxia's Lair (40 players)", text = "You need the Drakefire Amulet quests done to enter.", check = true,
      walk = {
        { "Onyxia: Sapphiron Drape (Back): 3 DPS behind the best.", "g", {}, nil, function() return Own(17078, 1, 278539) end },
        { "Onyxia: Key to the Kingdom (Staff): 8 DPS behind the best.", "g", {}, nil, function() return Own(228166, 1, 278229) end },
        { "Onyxia: Ancient Cornerstone Grimoire (Off-hand): 11 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(17067, 1, 278229, 228166) end } } },
    { id = "wlg_hyjal", tag = "RAID", title = "Hyjal Summit (20 players)", text = "Other guides call The Wild King \"Valdrus Blackthorne\" and Time-Lost Battalion \"Vaelorian\". They are the same fights.", check = true,
      walk = {
        { "Sylvestris Dusksong: Tempestwing Circlet (Head): best.", "g", {}, nil, function() return Own(278280, 1) end },
        { "Ancient of Decay: Shawl of the Seventh Vision (Head): 3 DPS behind the best.", "g", {}, nil, function() return Own(279484, 1, 278280) end },
        { "Ancient of Decay: Hood of Twisted Renewal (Head): 6 DPS behind the best.", "g", {}, nil, function() return Own(278247, 1, 278280, 278615, 279484) end },
        { "Ancient of Decay: Decayer's Drape (Back): 4 DPS behind the best.", "g", {}, nil, function() return Own(278270, 1, 278539) end },
        { "Ancient of Decay: Robe of Withered Boughs (Chest): tied with the best.", "g", {}, nil, function() return Own(278236, 1) end },
        { "The Wild King: King's Covenant (Neck): best.", "g", {}, nil, function() return Own(278495, 1) end },
        { "The Wild King: Demonheart Robes (Chest): 7 DPS behind the best.", "g", {}, nil, function() return Own(280883, 1, 14153, 278236, 14136) end },
        { "The Wild King: Bracers of the Unmade King (Wrist): tied with the best.", "g", {}, nil, function() return Own(280208, 1) end },
        { "Kathris the Haunted: Demonheart Spaulders (Shoulder): 7 DPS behind the best.", "g", {}, nil, function() return Own(280882, 1, 278946) end },
        { "Kathris the Haunted: Shriekstep Slippers (Feet): best.", "g", {}, nil, function() return Own(278463, 1) end },
        { "Kathris the Haunted: Soulrip Staff (Staff): best.", "g", {}, nil, function() return Own(278229, 1) end },
        { "Nythus the Dreambound: Dreamless Sky Epaulets (Shoulder): 8 DPS behind the best.", "g", {}, nil, function() return Own(278441, 1, 278946) end },
        { "Nythus the Dreambound: Band of the Bound Wyrm (Ring): 4 DPS behind the best.", "g", {}, nil, function() return Own(278395, 2, 275982, 278981) end },
        { "Time-Lost Battalion: Astral Veil (Back): best.", "g", {}, nil, function() return Own(278539, 1) end },
        { "Bandalar, Summit Guardian: Moonwake Bands (Wrist): 2 DPS behind the best.", "g", {}, nil, function() return Own(278210, 1, 19595) end },
        { "Bandalar, Summit Guardian: Bandalar's Grasp (One-hand): 13 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(278209, 1, 278229, 228166, 278671, 20069, 278221) end },
        { "Old Gloomlurker: Mirewoven Mitts (Hands): 7 DPS behind the best.", "g", {}, nil, function() return Own(278413, 1, 278971) end },
        { "Old Gloomlurker: Wand of Forgotten Wails (Wand): best.", "g", {}, nil, function() return Own(278226, 1) end },
        { "Anara Chillwind: Prism of Duality (Trinket): 5 DPS behind the best.", "g", {}, nil, function() return Own(278304, 2, 18467, 272438, 12930) end },
        { "Anara Chillwind: Eventide Blade (One-hand): 11 DPS behind the best staff as a pair.", "g", {}, nil, function() return Own(278221, 1, 278229, 228166) end } } },
    { id = "wlg_bdeeps", tag = "RAID", title = "The Barrow Deeps (10 players)", text = "The legs here are one of the two biggest raid upgrades. The other is the boots from Hyjal Summit.", check = true,
      walk = {
        { "Chillhowl: Crown of the Hollow Queen (Head): 2 DPS behind the best.", "g", {}, nil, function() return Own(278615, 1, 278280) end },
        { "Umbrinoth: Deepburn Mantle (Shoulder): best.", "g", {}, nil, function() return Own(278946, 1) end },
        { "Umbrinoth: Drape of the Black March (Back): 3 DPS behind the best.", "g", {}, nil, function() return Own(278917, 1, 278539) end },
        { "Del'lynar Songwood (Del'lynar's Effects): Gloves of Distant Self (Hands): best.", "g", {}, nil, function() return Own(278971, 1) end },
        { "Del'lynar Songwood (Del'lynar's Effects): Parallax (Staff): 13 DPS behind the best.", "g", {}, nil, function() return Own(278671, 1, 278229, 228166) end },
        { "Well of Sorrow: Leggings of Overwhelming Power (Legs): best.", "g", {}, nil, function() return Own(279495, 1) end },
        { "Well of Sorrow: Sorrow's Reflection (Wand): 3 DPS behind the best.", "g", {}, nil, function() return Own(278667, 1, 278226) end },
        { "Sonya Darkhallow (Cache of the Warden): Signet of Darkhallow (Ring): best.", "g", {}, nil, function() return Own(278981, 2) end } } },
    { id = "wlg_watch", tag = "REP", title = "The Watchers reputation", text = "Both rings come from reputation with The Watchers.", check = true,
      walk = {
        { "The Watchers Exalted: Warden's Signet of Brilliance (Ring): best.", "g", {}, nil, function() return Own(275982, 2) end },
        { "The Watchers Revered: Watcher's Signet of Brilliance (Ring): 3 DPS behind the best.", "g", {}, nil, function() return Own(275977, 2, 275982, 278981) end } } },
  } },
  { title = "Destruction sets", sub = "60", lvl = "", lead = "Affliction does more damage in current raid logs, so use this if you prefer to play Destruction. Guides disagree on 18/0/33 or 14/4/33.", steps = {
    { id = "wlg_destr_pre", tag = "BIS", title = "Destruction before raids, slot by slot", text = "Build: 18/0/33. Simulated at 964 DPS with the honor staff. No Arathi Basin reputation? Use Sageblade with Therazane's Touch (Alterac Valley vendor), about 9 DPS behind Ironbark Staff.", check = true,
      walk = {
        { "Head: Spellweaver's Turban, General Drakkisath (Blackrock Spire).", "g", {}, nil, function() return Own(22267, 1, 278615, 280887) end },
        { "Neck: Nacreous Shell Necklace, Cannon Master Willey (Stratholme). As good: Orb of the Darkmoon, quest 1200 Tickets (Darkmoon Faire); Onyxia Tooth Pendant, quest Celebrating Good Times (Stormwind City).", "g", {}, nil, function() return Own(22403, 1, 278495, 278546, 19426, 18404) end },
        { "Shoulder: Demonheart Spaulders, crafted, Tailoring.", "g", {}, nil, function() return Own(273942, 1, 278946, 280882, 278441) end },
        { "Back: Arcanoweave Cloak, sold by Pix Xizzix (Stranglethorn Vale); 75 Reals.", "g", {}, nil, function() return Own(272411, 1, 278270, 278539) end },
        { "Chest: Robe of the Void, crafted, Tailoring; binds to the maker.", "g", {}, nil, function() return Own(14153, 1, 278236, 278541, 280883) end },
        { "Wrist: Dryad's Wrist Bindings, Illiyana Moonblaze (Ashenvale), Silverwing Sentinels Exalted, per guides. As good: the lower version, Illiyana Moonblaze (Ashenvale), Silverwing Sentinels (rank not confirmed).", "g", {}, nil, function() return Own(19595, 1, 280208, 279047, 19596) end },
        { "Hands: Gloves of Spell Mastery, crafted, Tailoring.", "g", {}, nil, function() return Own(14146, 1, 278971, 280888, 278923) end },
        { "Waist: Belt of the Archmage, crafted, Tailoring.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: Skyshroud Leggings, Highlord Omokk (Blackrock Spire). As good: Deathmist Leggings, Tier 0.5 quest chain (Deliana, Ironforge).", "g", {}, nil, function() return Own(13170, 1, 278520, 278389, 278934, 280886, 22752, 226910) end },
        { "Feet: Omnicast Boots, Golem Lord Argelmach (Blackrock Depths). As good: Master's Boots of Magic, world drop, auction house.", "g", {}, nil, function() return Own(11822, 1, 278501, 278976, 278455, 280889, 278463, 17562) end },
        { "Ring 1: Channeler's Ring, sold by Pix Xizzix (Stranglethorn Vale); 75 Reals.", "g", {}, nil, function() return Own(272406, 2, 275982, 278981, 275977) end },
        { "Ring 2: Songstone of Ironforge, quest The Princess's Surprise (Blackrock Depths).", "g", {}, nil, function() return Own(12543, 2, 275982, 278981, 275977) end },
        { "Trinket 1: Eye of the Beast, quest General Drakkisath's Demise (Blackrock Spire).", "g", {}, nil, function() return Own(13968, 2) end },
        { "Trinket 2: Weakness Analyzer, sold by Pix Xizzix (Stranglethorn Vale); 125 Reals.", "g", {}, nil, function() return Own(272438, 2, 13968) end },
        { "Weapon: Ironbark Staff, The League of Arathor Exalted; sold by Samuel Hawke (Arathi Highlands). The honor staff Premier Grand Marshal's Stave is 15 DPS better.", "g", {}, nil, function() return Own(20069, 1, 228166, 278229, 278671, 272850) end },
        { "Wand: Bonecreeper Stylus, Darkmaster Gandling (Scholomance). As good: Oblivion's Touch, Death Knight Darkreaver (Scholomance); Brilliant Wand, crafted, Enchanting; binds to the maker.", "g", {}, nil, function() return Own(13938, 1, 278226, 18761, 249385, 22408, 275837) end } } },
    { id = "wlg_destr_raid", tag = "BIS", title = "Destruction in raids, slot by slot", text = "Simulated at 1,070 DPS. The Tier 1 Demonheart set did not beat these pieces in the sim, although some guides put it first.", check = true,
      walk = {
        { "Head: Crown of the Hollow Queen, Chillhowl (The Barrow Deeps).", "g", {}, nil, function() return Own(278615, 1) end },
        { "Neck: King's Covenant, The Wild King (Hyjal Summit).", "g", {}, nil, function() return Own(278495, 1) end },
        { "Shoulder: Deepburn Mantle, Umbrinoth (The Barrow Deeps).", "g", {}, nil, function() return Own(278946, 1) end },
        { "Back: Decayer's Drape, Ancient of Decay (Hyjal Summit).", "g", {}, nil, function() return Own(278270, 1) end },
        { "Chest: Robe of Withered Boughs, Ancient of Decay (Hyjal Summit).", "g", {}, nil, function() return Own(278236, 1) end },
        { "Wrist: Bracers of the Unmade King, The Wild King (Hyjal Summit). As good: Black Court Bindings, Onyxia (Onyxia's Lair); Dryad's Wrist Bindings, Illiyana Moonblaze (Ashenvale), Silverwing Sentinels Exalted, per guides.", "g", {}, nil, function() return Own(280208, 1, 279047, 19595) end },
        { "Hands: Gloves of Distant Self, Del'lynar Songwood (The Barrow Deeps).", "g", {}, nil, function() return Own(278971, 1) end },
        { "Waist: Belt of the Archmage, crafted, Tailoring.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: Wildweave Pants, Tracker Stillwind (Hyjal Summit). As good: Moonscribe Trousers, Time-Lost Battalion (Hyjal Summit); Dreadspun Legwraps, Khalith the Dreadspinner (The Barrow Deeps).", "g", {}, nil, function() return Own(278389, 1, 278520, 278934) end },
        { "Feet: Blackthorne Boots, Elder Minderel (Hyjal Summit).", "g", {}, nil, function() return Own(278501, 1) end },
        { "Ring 1: Warden's Signet of Brilliance, The Watchers Exalted.", "g", {}, nil, function() return Own(275982, 2) end },
        { "Ring 2: Signet of Darkhallow, Sonya Darkhallow (The Barrow Deeps).", "g", {}, nil, function() return Own(278981, 2) end },
        { "Trinket 1: Royal Seal of Eldre'Thalas, quest Harnessing Shadows (Dire Maul).", "g", {}, nil, function() return Own(18467, 2) end },
        { "Trinket 2: Weakness Analyzer, sold by Pix Xizzix (Stranglethorn Vale); 125 Reals.", "g", {}, nil, function() return Own(272438, 2) end },
        { "Weapon: Key to the Kingdom, Onyxia (Onyxia's Lair). As good: Soulrip Staff, Kathris the Haunted (Hyjal Summit).", "g", {}, nil, function() return Own(228166, 1, 278229) end },
        { "Wand: Wand of Forgotten Wails, Old Gloomlurker (Hyjal Summit).", "g", {}, nil, function() return Own(278226, 1) end } } },
  } },
  { title = "Demonology sets", sub = "60", lvl = "", lead = "Demonology ties Affliction in the sim but is behind it in current raid logs. Tested as a Shadow build only, not Fire.", steps = {
    { id = "wlg_demo__pre", tag = "BIS", title = "Demonology before raids, slot by slot", text = "Build: 2/31/18. Simulated at 972 DPS with the honor staff. Sageblade with Book of the Dead (Balnazzar, Stratholme) is as good as Ironbark Staff.", check = true,
      walk = {
        { "Head: Spellweaver's Turban, General Drakkisath (Blackrock Spire).", "g", {}, nil, function() return Own(22267, 1, 278615, 280887, 278280, 279484, 278247) end },
        { "Neck: Nacreous Shell Necklace, Cannon Master Willey (Stratholme). As good: Onyxia Tooth Pendant, quest Celebrating Good Times (Stormwind City).", "g", {}, nil, function() return Own(22403, 1, 278495, 278546, 18404) end },
        { "Shoulder: Demonheart Spaulders, crafted, Tailoring.", "g", {}, nil, function() return Own(273942, 1, 278946, 278441, 280882) end },
        { "Back: Arcanoweave Cloak, sold by Pix Xizzix (Stranglethorn Vale); 75 Reals.", "g", {}, nil, function() return Own(272411, 1, 278270, 278539) end },
        { "Chest: Robe of the Void, crafted, Tailoring; binds to the maker.", "g", {}, nil, function() return Own(14153, 1, 278236, 280883) end },
        { "Wrist: Dryad's Wrist Bindings, Illiyana Moonblaze (Ashenvale), Silverwing Sentinels Exalted, per guides.", "g", {}, nil, function() return Own(19595, 1, 278210, 280208) end },
        { "Hands: Gloves of Spell Mastery, crafted, Tailoring.", "g", {}, nil, function() return Own(14146, 1, 278971, 278413) end },
        { "Waist: Belt of the Archmage, crafted, Tailoring.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: High Councillor's Pants of Shadow Wrath, world drop, auction house. As good: Master's Leggings of Shadow Wrath, world drop, auction house; Leggings of Torment, Lord Valthalak (Blackrock Spire).", "g", {}, nil, function() return Own(-10141, 1, 279495, 278934, 278389, 278520, 280886, -10252, 22342, 226910) end },
        { "Feet: Master's Boots of Shadow Wrath, world drop, auction house. As good: High Councillor's Boots of Shadow Wrath, world drop, auction house.", "g", {}, nil, function() return Own(-10247, 1, 278463, 278455, 278976, 280889, -10137) end },
        { "Ring 1: Channeler's Ring, sold by Pix Xizzix (Stranglethorn Vale); 75 Reals.", "g", {}, nil, function() return Own(272406, 2, 278395, 278981, 275982, 275977) end },
        { "Ring 2: Rune Band of Wizardry, Lord Valthalak (Blackrock Spire).", "g", {}, nil, function() return Own(22339, 2, 278395, 278981, 275982, 275977) end },
        { "Trinket 1: Weakness Analyzer, sold by Pix Xizzix (Stranglethorn Vale); 125 Reals.", "g", {}, nil, function() return Own(272438, 2, 13968) end },
        { "Trinket 2: Eye of the Beast, quest General Drakkisath's Demise (Blackrock Spire).", "g", {}, nil, function() return Own(13968, 2) end },
        { "Weapon: Ironbark Staff, The League of Arathor Exalted; sold by Samuel Hawke (Arathi Highlands). The honor staff Premier Grand Marshal's Stave is 2 DPS better.", "g", {}, nil, function() return Own(20069, 1, 278229, 278671, 228166, 272850) end },
        { "Wand: Skul's Ghastly Touch, Skul (Stratholme). As good: Bonecreeper Stylus, Darkmaster Gandling (Scholomance); Oblivion's Touch, Death Knight Darkreaver (Scholomance).", "g", {}, nil, function() return Own(13396, 1, 278226, 278667, 13938, 13938, 18761, 249385, -15283, 22408) end } } },
    { id = "wlg_demo__raid", tag = "BIS", title = "Demonology in raids, slot by slot", text = "Simulated at 1,118 DPS. The Tier 1 Demonheart set did not beat these pieces in the sim, although some guides put it first.", check = true,
      walk = {
        { "Head: Crown of the Hollow Queen, Chillhowl (The Barrow Deeps).", "g", {}, nil, function() return Own(278615, 1) end },
        { "Neck: King's Covenant, The Wild King (Hyjal Summit).", "g", {}, nil, function() return Own(278495, 1) end },
        { "Shoulder: Deepburn Mantle, Umbrinoth (The Barrow Deeps).", "g", {}, nil, function() return Own(278946, 1) end },
        { "Back: Decayer's Drape, Ancient of Decay (Hyjal Summit).", "g", {}, nil, function() return Own(278270, 1) end },
        { "Chest: Robe of Withered Boughs, Ancient of Decay (Hyjal Summit).", "g", {}, nil, function() return Own(278236, 1) end },
        { "Wrist: Moonwake Bands, Bandalar, Summit Guardian (Hyjal Summit).", "g", {}, nil, function() return Own(278210, 1) end },
        { "Hands: Gloves of Distant Self, Del'lynar Songwood (The Barrow Deeps).", "g", {}, nil, function() return Own(278971, 1) end },
        { "Waist: Belt of the Archmage, crafted, Tailoring.", "g", {}, nil, function() return Own(18405, 1) end },
        { "Legs: Leggings of Overwhelming Power, Well of Sorrow (The Barrow Deeps).", "g", {}, nil, function() return Own(279495, 1) end },
        { "Feet: Shriekstep Slippers, Kathris the Haunted (Hyjal Summit).", "g", {}, nil, function() return Own(278463, 1) end },
        { "Ring 1: Signet of Darkhallow, Sonya Darkhallow (The Barrow Deeps).", "g", {}, nil, function() return Own(278981, 2) end },
        { "Ring 2: Band of the Bound Wyrm, Nythus the Dreambound (Hyjal Summit).", "g", {}, nil, function() return Own(278395, 2) end },
        { "Trinket 1: Prism of Duality, Anara Chillwind (Hyjal Summit).", "g", {}, nil, function() return Own(278304, 2) end },
        { "Trinket 2: Weakness Analyzer, sold by Pix Xizzix (Stranglethorn Vale); 125 Reals.", "g", {}, nil, function() return Own(272438, 2) end },
        { "Weapon: Soulrip Staff, Kathris the Haunted (Hyjal Summit).", "g", {}, nil, function() return Own(278229, 1) end },
        { "Wand: Wand of Forgotten Wails, Old Gloomlurker (Hyjal Summit).", "g", {}, nil, function() return Own(278226, 1) end } } },
  } },
}

local list = PHASES[1].steps[1].walk
-- A step is done when every line in it is.
for _, ph in ipairs(PHASES) do
  for _, s in ipairs(ph.steps) do
    if s.check then
      local walk = s.walk
      s.check = function()
        for _, w in ipairs(walk) do if w[5] and not w[5]() then return false end end
        return true
      end
    end
  end
end

local function Header()
  local have = 0
  for _, w in ipairs(list) do if w[5]() then have = have + 1 end end
  local reals = ((C_Item and C_Item.GetItemCount) or GetItemCount or function() return 0 end)(226404, true) or 0
  return 0, #list, have, ("Affliction pre-raid set: %d of %d slots   -   %d Undermine Reals (200 buys the cloak and the trinket)"):format(have, #list, reals), { 0.53, 0.53, 0.93 }
end

ns.Route.Register({
  key = "wlbis",
  class = "WARLOCK",
  title = "Warlock level 60 gear",
  foot = "Ranked with WoWSims Forever, Dec 30 2026. Under about 2 DPS is a tie. Right-click a step to tick it by hand.  /aq bis",
  phases = PHASES,
  qi = {
    [7502] = { name = "Harnessing Shadows", req = 54, lvl = 60, xp = 6600, why = "Rewards Royal Seal of Eldre'Thalas.", what = "Return the book to its rightful owners.",
      givers = { { 0, "the warlock book from Dire Maul" } }, enders = { { 0, "The library in Dire Maul West", 0, 0, 0 } }, pany = {}, pall = {}, pnames = {} },
  },
  header = Header,
})
