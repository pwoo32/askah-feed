-- Route.lua
-- "Road to 60": a step-by-step 56-60 route for an Alliance Protection Warrior on
-- WoW: Forever, with every dungeon quest, chain starter, key and attunement on the
-- BiS route, plus the Tier 0.5 chain and the raids that opened on Dec 9, 2026.
-- Steps tick themselves from your completed-quest list (same as the quest chart).
-- /aq 60 (or /aq route) opens it, /aq next prints the next step and pins it.
--
-- Rebuilt 2026-12-10 against Questie's Forever database v1.1.12 (Dec 9): quest names,
-- required levels, givers, prerequisites, Forever's blacklist and unreleased phases. Every
-- quest's prerequisites come earlier in the route. XP from AskQuest's Forever quest data.
-- Talking to a giver who doesn't offer an expected quest is flagged (/aqcheck). Also: Wowhead Forever quest pages,
-- bald.gg and ConquestCapped attunement guides (Dec 9 / Dec 2), timesaver.gg
-- Onyxia (Dec 9) and Mount Hyjal (Dec 9) guides, tkgaming Barrow Deeps (Dec 10),
-- leprestore Hyjal guide (Nov 26), metabot.gg XP table (client 1.60.1),
-- Mobalytics dungeon XP news (Nov 8 hotfix). Same content as the
-- "Road to 60" guide doc. Steps marked warn= are not confirmed by any source.
local _, ns = ...
local R = {}
ns.Route = R
-- Several guides share this window: Road to 60 (R.PHASES/R.QI) and others added with R.Register (AVGuide.lua).
R.GUIDES = {}
local G -- the guide on show
local allQI

local MAPS = { [1434] = "Stranglethorn Vale", [1453] = "Stormwind", [1455] = "Ironforge", [1428] = "Burning Steppes",
  [1452] = "Winterspring", [2482] = "Mount Hyjal", [1422] = "Western Plaguelands", [1423] = "Eastern Plaguelands",
  [1446] = "Tanaris", [1449] = "Un'Goro Crater", [1444] = "Feralas", [1445] = "Dustwallow Marsh", [1447] = "Azshara",
  [1416] = "Alterac Mountains", [1459] = "Alterac Valley", [1426] = "Dun Morogh", [1451] = "Silithus", [1443] = "Desolace", [1450] = "Moonglade" }

local XP_TO_NEXT = { [56] = 187900, [57] = 195000, [58] = 202300, [59] = 209800 }

R.PHASES = {
  { title = "Before you leave town", lvl = "56", lead = "Ten minutes of pickups so every later run turns in quests. Do these on your way, in this order.", steps = {
    { id = "if1", tag = "XP", title = "Ironforge: King Magni", text = "Take The Fate of the Kingdom. It sends you to Princess Moira in Blackrock Depths (next phase).", q = { 4362 }, at = { 1455, 39.1, 56.2, "King Magni Bronzebeard" }, why = "Moira's chain is 17,700 XP for two BRD kills you do anyway, and Magni is the only place to start it.", pickup = true, walk = { { "Talk to King Magni Bronzebeard (Ironforge 39, 56) and accept: The Fate of the Kingdom.", "a", { 4362 } } } },
    { id = "bs1", tag = "XP", title = "Burning Steppes, Flame Crest (65, 23)", text = "Tinkee Steamboil: Felnok Steelspring (starts the chain to Egg Freezing, Egg Collection and Dawn's Gambit). Kibler: Kibler's Exotic Pets and En-Ay-Es-Tee-Why. Ragged John: Mother's Milk. Mother's Milk and En-Ay-Es-Tee-Why are LBRS; Kibler's Exotic Pets (worg pup) is UBRS.", q = { 4808, 4729, 4862, 4866 }, at = { 1428, 65.2, 24.0, "Tinkee Steamboil" }, why = "Flame Crest hands out three LBRS/UBRS quests; picking them up now means your first Spire runs pay out.", pickup = true, walk = { { "Talk to Kibler (Burning Steppes 66, 22) and accept: Kibler's Exotic Pets, En-Ay-Es-Tee-Why.", "a", { 4729, 4862 } }, { "Talk to Ragged John (Burning Steppes 65, 24) and accept: Mother's Milk.", "a", { 4866 } } } },
    { id = "bs2", tag = "XP", title = "Burning Steppes, Morgan's Vigil (85, 69)", text = "Oralius: The Good Stuff (20 Dark Iron Fanny Packs from BRD Dark Irons). Helendis Riverhorn: Put Her Down (kill Halycon in Upper Blackrock Spire, level 55+).", q = { 4286, 4701 }, at = { 1428, 84.6, 68.7, "Oralius" }, why = "Two quick pickups for dungeons you will run anyway (The Good Stuff is nearly done: you carry 18 of the 20 Fanny Packs).", pickup = true, walk = { { "Talk to Oralius (Burning Steppes 85, 69) and accept: The Good Stuff.", "a", { 4286 } }, { "Talk to Helendis Riverhorn (Burning Steppes 86, 69) and accept: Put Her Down.", "a", { 4701 } } } },
    { id = "tank", tag = "XP", title = "Queue as tank while you quest", text = "Forever's group finder lists BRD, LBRS and the 55-60 dungeons. Tanks get groups fast: queue for BRD now and keep questing until it pops. Dungeon quest XP is about double Classic in Forever, but dungeon kill XP is 60% of Classic (Nov 8 hotfix), so run dungeons for their quests, not for mob grinding. Each dungeon can be entered 5 times per hour (Nov 20).", why = "As a tank you skip the queue; dungeon quests give big XP in Forever while kill XP was cut to 60%." },
  } },
  { title = "Blackrock Depths: finish the Onyxia and Moira chains", lvl = "56", lead = "One or two BRD runs. These turn-ins are worth about 45,000 XP and move the Onyxia attunement to Stormwind.", steps = {
    { id = "brd1", tag = "ATTUNE", title = "A Shred of Hope (Onyxia step 6)", text = "Kill General Angerforge and Golem Lord Argelmach for Marshal Windsor's Lost Information, then return to Windsor's cell in the Detention Block.", q = { 4282 }, why = "Onyxia attunement step 6. You already hold both halves of Windsor's information, so this is just the turn-in at his cell.", walk = { { "Talk to Marshal Windsor (inside Blackrock Depths) and accept: A Shred of Hope.", "a", { 4282 } }, { "A Shred of Hope: Return Marshal Windsor's Lost Information.  Where: get Marshal Windsor's Lost Information from General Angerforge (inside Blackrock Depths); get Marshal Windsor's Lost Information from Golem Lord Argelmach (inside Blackrock Depths).", "d", { 4282 } }, { "Go to Marshal Windsor (inside Blackrock Depths) and turn in: A Shred of Hope.", "t", { 4282 } } } },
    { id = "brd2", tag = "ATTUNE", title = "Jail Break! (Onyxia step 7)", text = "Escort Windsor out of the prison; he must survive. Turn in at Marshal Maxwell, Morgan's Vigil, Burning Steppes (84.7, 69.0).", q = { 4322 }, at = { 1428, 84.7, 69.0, "Marshal Maxwell" }, why = "Onyxia attunement step 7, and it is the only way to get Stormwind Rendezvous (the next step).", walk = { { "Talk to Marshal Windsor (inside Blackrock Depths) and accept: Jail Break!.", "a", { 4322 } }, { "Jail Break!: Help Marshal Windsor get his gear back and free his friends. Return to Marshal Maxwell if you succeed.  Where: Jail Break! (inside Blackrock Depths).", "d", { 4322 } }, { "Go to Marshal Maxwell (Burning Steppes 85, 69) and turn in: Jail Break!.", "t", { 4322 } } } },
    { id = "brd3", tag = "XP", title = "Moira: The Fate of the Kingdom, The Princess's Surprise", text = "Kill Emperor Dagran Thaurissan, do NOT kill Princess Moira, talk to her, then turn in at King Magni (Ironforge 39.1, 56.2). 17,700 XP total.", q = { 4362, 4363 }, at = { 1455, 39.1, 56.2, "King Magni Bronzebeard" }, why = "17,700 XP plus the Ironfoe chance from the same boss kill.", walk = { { "The Fate of the Kingdom: Return to Blackrock Depths and rescue Princess Moira Bronzebeard from the evil clutches of Emperor Dagran Thaurissan.  Where: kill Emperor Dagran Thaurissan (inside Blackrock Depths).", "d", { 4362 } }, { "Go to Princess Moira Bronzebeard (inside Blackrock Depths) and turn in: The Fate of the Kingdom.", "t", { 4362 } }, { "Talk to Princess Moira Bronzebeard (inside Blackrock Depths) and accept: The Princess's Surprise.", "a", { 4363 } }, { "The Princess's Surprise: Return to Ironforge and speak with King Magni Bronzebeard.", "d", { 4363 } }, { "Go to King Magni Bronzebeard (Ironforge 39, 56) and turn in: The Princess's Surprise.", "t", { 4363 } } } },
    { id = "brd4", tag = "BIS", title = "Ironfoe", text = "Ironfoe drops from Emperor Dagran Thaurissan (the main-hand pick in Method's list). Kill him every run you have the Moira quest.", why = "Ironfoe is the best main-hand you can get before raids (Method and Wowhead Prot lists)." },
    { id = "brd5", tag = "XP", title = "The Good Stuff and The Love Potion (optional)", text = "Fanny Packs drop from BRD Dark Irons. The Love Potion (Mistress Nagmara, Grim Guzzler) also needs 4 Gromsblood, 10 Giant Silver Veins (Azshara cliff giants) and her vial filled at Golakka crater in Un'Goro (~31, 50): only worth it if you pass those places anyway.", q = { 4286, 4201 }, why = "Cheap XP if you are already in BRD: The Good Stuff needs only 2 more Fanny Packs.", walk = { { "Talk to Mistress Nagmara (inside Blackrock Depths) and accept: The Love Potion.", "a", { 4201 } }, { "The Good Stuff: Travel to Blackrock Depths and recover 20 Dark Iron Fanny Packs. Return to Oralius when you have completed this task. You assume that the Dark Iron dwarves inside Blackrock Depths carry these 'fanny pack' contraptions.  Where: get Dark Iron Fanny Pack from Anvilrage Overseer (inside Blackrock Depths) or Anvilrage Warden (inside Blackrock Depths) or Anvilrage Guardsman (inside Blackrock Depths).", "d", { 4286 } }, { "The Love Potion: Bring 4 Gromsblood, 10 Giant Silver Veins and Nagmara's Filled Vial to Mistress Nagmara in Blackrock Depths.  Where: get Gromsblood from Razorlash or Gromsblood objects; get Giant Silver Vein from Cliff Breaker (Azshara 59, 80) or Cliff Thunderer (Azshara 57, 76) or Cliff Walker (Azshara 59, 69); get Nagmara's Filled Vial from Golakka Crater objects (Un'Goro Crater 32, 50).", "d", { 4201 } }, { "Go to Oralius (Burning Steppes 85, 69) and turn in: The Good Stuff.", "t", { 4286 } }, { "Go to Mistress Nagmara (inside Blackrock Depths) and turn in: The Love Potion.", "t", { 4201 } } } },
    { id = "brd6", tag = "RAID", title = "Attunement to the Core (optional, Molten Core is not open)", text = "Lothos Riftwaker at the Molten Core portal in Blackrock Mountain gives it; grab the Core Fragment near the portal room in BRD. Molten Core was not among the raids that opened on Dec 9, so this is only for later.", q = { 7848 }, where = "Lothos Riftwaker, Blackrock Mountain (by the Molten Core portal)", warn = "Molten Core is not open in Forever yet (Questie lists the quest in an unreleased phase); no date announced.", why = "Only matters once Molten Core opens; skip unless you are next to Lothos anyway." },
  } },
  { title = "Stormwind: Onyxia steps 8-10", lvl = "56-57", lead = "About 17,000 XP and the Onyxia chain moves to Winterspring, which is on the way to Mount Hyjal.", steps = {
    { id = "sw2", tag = "ATTUNE", title = "Stormwind Rendezvous", text = "Marshal Maxwell gives it after Jail Break!. Meet Squire Rowe at the Stormwind gates and wait for Reginald Windsor.", q = { 6402 }, at = { 1428, 84.7, 69.0, "Marshal Maxwell" }, why = "Onyxia step 8: unlocks the Stormwind event.", walk = { { "Talk to Marshal Maxwell (Burning Steppes 85, 69) and accept: Stormwind Rendezvous.", "a", { 6402 } }, { "Stormwind Rendezvous: Travel to Stormwind City and venture to the city gates. Speak with Squire Rowe so that he may let Marshal Windsor know that you have arrived.", "d", { 6402 } }, { "Go to Reginald Windsor (Stormwind 74, 91) and turn in: Stormwind Rendezvous.", "t", { 6402 } } } },
    { id = "sw3", tag = "ATTUNE", title = "The Great Masquerade", text = "Follow Windsor to the keep and keep him alive. Guards kill the dragonkin, so you can do it solo. Turn in at Highlord Bolvar (80.2, 38.4). 9,950 XP.", q = { 6403 }, at = { 1453, 80.2, 38.4, "Highlord Bolvar Fordragon" }, why = "Onyxia step 9 and 9,950 XP for a walk through Stormwind.", walk = { { "Talk to Reginald Windsor (Stormwind 74, 91) and accept: The Great Masquerade.", "a", { 6403 } }, { "The Great Masquerade: Follow Reginald Windsor through Stormwind. Protect him from harm!  Where: Reginald's March (Stormwind 80, 39).", "d", { 6403 } }, { "Go to Highlord Bolvar Fordragon (Stormwind 80, 38) and turn in: The Great Masquerade.", "t", { 6403 } } } },
    { id = "sw4", tag = "ATTUNE", title = "The Dragon's Eye", text = "Bolvar sends you to Haleh in Winterspring: Mazthoril cave (54.6, 51.2), take the blue rune up to her ledge.", q = { 6501 }, at = { 1452, 54.6, 51.2, "Haleh" }, why = "Onyxia step 10: sends you to Haleh, who is on the way to Hyjal.", walk = { { "Talk to Highlord Bolvar Fordragon (Stormwind 80, 38) and accept: The Dragon's Eye.", "a", { 6501 } } } },
  } },
  { title = "Winterspring: Everlook stop on the way to Hyjal", lvl = "57", lead = "Everlook (61, 38) is the gateway to Mount Hyjal (ride south through Darkwhisper Gorge). Only the quick, on-the-way quests.", steps = {
    { id = "ws1", tag = "ATTUNE", title = "Haleh: Drakefire Amulet (Onyxia step 11)", text = "Turn in The Dragon's Eye and take Drakefire Amulet. It completes in UBRS when you bring her the Blood of the Black Dragon Champion from General Drakkisath.", q = { 6501, 6502 }, at = { 1452, 54.6, 51.2, "Haleh" }, why = "Onyxia step 11: the Drakefire Amulet quest itself. Without it you can't enter Onyxia's Lair.", walk = { { "The Dragon's Eye: You must search the world for a being capable of restoring the power to the Fragment of the Dragon's Eye. The only information you possess about such a being is that they exist.", "d", { 6501 } }, { "Go to Haleh (Winterspring 55, 51) and turn in: The Dragon's Eye.", "t", { 6501 } }, { "Talk to Haleh (Winterspring 55, 51) and accept: Drakefire Amulet.", "a", { 6502 } } } },
    { id = "ws2", tag = "XP", title = "Felnok Steelspring: Chillwind Horns", text = "Turn in Felnok Steelspring, take Chillwind Horns (horns from Chillwind Chimaeras around Everlook), then Return to Tinkee.", q = { 4808, 4809, 4810 }, at = { 1452, 61.6, 38.6, "Felnok Steelspring" }, why = "Felnok Steelspring is the start of the chain that ends in Dawn's Gambit (Scholomance).", walk = { { "Talk to Felnok Steelspring (Winterspring 62, 39) and accept: Chillwind Horns.", "a", { 4809 } }, { "Chillwind Horns: Bring 8 Uncracked Chillwind Horns to Felnok Steelspring.  Where: get Uncracked Chillwind Horn from Fledgling Chillwind (Winterspring 45, 42) or Chillwind Chimaera (Winterspring 66, 46) or Chillwind Ravager (Winterspring 59, 22).", "d", { 4809 } }, { "Go to Felnok Steelspring (Winterspring 62, 39) and turn in: Chillwind Horns.", "t", { 4809 } }, { "Talk to Felnok Steelspring (Winterspring 62, 39) and accept: Return to Tinkee.", "a", { 4810 } } } },
    { id = "ws3", tag = "XP", title = "Everlook pickups", text = "Umi (60.9, 37.6): Are We There, Yeti?. Evie Whirlbrew (60.8, 37.8): Shroud of the Winter Wilds. Nami's Crate Expectations and Innkeeper Vizzie's Unfrozen Deliveries are NOT offered yet: they unlock from Hyjal quests, and the route picks them up there.", q = { 3783, 92859 }, at = { 1452, 60.9, 37.6, "Umi Rumplesnicker" }, warn = "What Shroud of the Winter Wilds does was not described by any guide checked.", why = "Two Everlook quests that finish in Winterspring/Hyjal while you pass through.", pickup = true, walk = { { "Talk to Umi Rumplesnicker (Winterspring 61, 38) and accept: Are We There, Yeti?.", "a", { 3783 } }, { "Talk to Evie Whirlbrew (Winterspring 61, 38) and accept: Shroud of the Winter Wilds.", "a", { 92859 } }, { "Are We There, Yeti?: Collect 10 Thick Yeti Furs for Umi Rumplesnicker in Everlook.  Where: get Thick Yeti Fur from Rogue Ice Thistle (Winterspring 45, 39) or Ice Thistle Yeti (Winterspring 66, 41).", "d", { 3783 } }, { "Shroud of the Winter Wilds: Bring 5 Winterspring Chimaera Fur and 5 Winterspring Owl Feathers to Evie Whirlbrew.  Where: get Chillwind Chimaera Fur from Fledgling Chillwind (Winterspring 45, 42) or Chillwind Chimaera (Winterspring 66, 46) or Chillwind Ravager (Winterspring 59, 22); get Winterspring Owl Feather from Winterspring Owl or Winterspring Screecher (Winterspring 60, 54).", "d", { 92859 } }, { "Go to Umi Rumplesnicker (Winterspring 61, 38) and turn in: Are We There, Yeti?.", "t", { 3783 } }, { "Go to Evie Whirlbrew (Winterspring 61, 38) and turn in: Shroud of the Winter Wilds.", "t", { 92859 } } } },
  } },
  { title = "Mount Hyjal", lvl = "56-59", lead = "Hyjal is Forever's 55-60 zone and the fastest XP you have: about 120 quests you haven't done, worth about 450,000 XP (you need about 795,000 for 56 to 60). Enter from Everlook through Darkwhisper Gorge (stay on the road, elite Frostmaul giants), learn the Tainted Foothills flight point, then loop the zone in this order. Barkskin furbolgs start Hostile: don't attack them. When you hit 58, you can break off to Blackrock Spire and finish the last hubs between dungeon queues.", steps = {
    { id = "hy1", tag = "XP", title = "Tainted Foothills: Ketharas's cave (73.3, 81.9)", text = "Starts the Wild Gods story that ends in Work Well Done (Horn of Ve'han, BiS neck). Quintus Wainworth (79.9, 70.7) is nearby.", q = { 94479, 96796, 95568, 93747, 95569, 93759, 95611, 90487, 96833 }, at = { 2482, 73.3, 81.9, "Ketharas" }, why = "Hyjal is where most of your 56-60 XP comes from, and Ketharas starts the Wild Gods story that ends in Horn of Ve'han (BiS neck).", walk = { { "Click Loose Cog (Mount Hyjal 75, 77) to start: One Person's Trash.", "a", { 94479 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: Seeds for a New Season, Hope for Hatchlings.", "a", { 95568, 95569 } }, { "Talk to Quintus Wainworth (Mount Hyjal 80, 71) and accept: Venom Maws.", "a", { 96833 } }, { "One Person's Trash: Search the Tainted Foothills for someone interested in the metallic piece you found.", "d", { 94479 } }, { "Seeds for a New Season: Collect 10 Untainted Seeds for Ketharas.  Where: get Untainted Seed from a creature or Untainted Flower objects (Mount Hyjal 78, 73) or Untainted Flower objects (Mount Hyjal 82, 71).", "d", { 95568 } }, { "Hope for Hatchlings: Rescue 12 Hyjal Owl Eggs and bring them to Ketharas.  Where: get Hyjal Owl Egg from Hyjal Owl Egg objects.", "d", { 95569 } }, { "Venom Maws: Pass on the warning of the aggressive chimaera known as Ghansurok to others on the mountain.", "d", { 96833 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: One Person's Trash, Seeds for a New Season, Hope for Hatchlings, Venom Maws.", "t", { 94479, 95568, 95569, 96833 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: Woods Workshop, Violence Into Verdure, The Bounty of Nature.", "a", { 96796, 93747, 93759 } }, { "Woods Workshop: Bring the Spare Part to the tinker known as Kaylaena in lower Hyjal.", "d", { 96796 } }, { "Violence Into Verdure: Plant the Enchanted Seeds near the Ruined Ballista, the Ruined Catapult, and the Ruined Flying Machine.", "d", { 93747 } }, { "The Bounty of Nature: Collect 2 Hyjal Venison Cuts from untainted Hyjal Stags and 6 Scarlet Dart Tubers for the hermit's stew.  Where: get Hyjal Venison Cut from Hyjal Stag or Predatory Hyjal Stag (Mount Hyjal 35, 42); get Scarlet Dart Tuber from Scarlet Dart Tuber objects (Mount Hyjal 68, 74).", "d", { 93759 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Woods Workshop.", "t", { 96796 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: Violence Into Verdure, The Bounty of Nature.", "t", { 93747, 93759 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: Rites of Respect.", "a", { 95611 } }, { "Rites of Respect: Bury the remains at Ketharas' shrine.  Where: Remains buried (Mount Hyjal 67, 84).", "d", { 95611 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: Rites of Respect.", "t", { 95611 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: Ancient Allies.", "a", { 90487 } }, { "Ancient Allies: Travel west from the hermit's cave to find an outpost of ancients and dryads on the lower slopes of Mount Hyjal.", "d", { 90487 } }, { "Go to Fraxinus (Mount Hyjal 53, 84) and turn in: Ancient Allies.", "t", { 90487 } } } },
    { id = "hy2", tag = "XP", title = "Tainted Foothills: Bluebell camp (54, 84)", text = "Fraxinus, Hyacinth and Thylaen. Bluebell flight point is next to them (55.0, 82.8).", q = { 91754, 91755, 91770, 95766, 92959, 91923 }, at = { 2482, 54.1, 84.4, "Hyacinth" }, why = "Short loop next to the Bluebell flight point.", walk = { { "Talk to Hyacinth (Mount Hyjal 54, 84) and accept: Rub Some Dirt In It, Leaves to Ligatures.", "a", { 91754, 91755 } }, { "Talk to Thylaen (Mount Hyjal 55, 85) and accept: Celastrus the Bitter.", "a", { 91923 } }, { "Rub Some Dirt In It: Collect 6 samples of Untainted Soil from around the foothills of Mount Hyjal.  Where: get Untainted Soil from Untainted Soil objects.", "d", { 91754 } }, { "Leaves to Ligatures: Collect 12 Verdant Leaves from Tainted Shrubbery in the foothills of Mount Hyjal.  Where: get Verdant Leaves from Tainted Shrubbery.", "d", { 91755 } }, { "Celastrus the Bitter: Find and destroy Celastrus the Bitter, and return to Thylaen with its broken frond.  Where: get Broken Frond of Celastrus from Celastrus the Bitter (Mount Hyjal 66, 72).", "d", { 91923 } }, { "Go to Hyacinth (Mount Hyjal 54, 84) and turn in: Rub Some Dirt In It, Leaves to Ligatures.", "t", { 91754, 91755 } }, { "Go to Thylaen (Mount Hyjal 55, 85) and turn in: Celastrus the Bitter.", "t", { 91923 } }, { "Talk to Hyacinth (Mount Hyjal 54, 84) and accept: Bark Bite.", "a", { 91770 } }, { "Bark Bite: Apply the poultice to Fraxinus.  Where: kill Fraxinus (around Mount Hyjal 53, 84).", "d", { 91770 } }, { "Go to Fraxinus (Mount Hyjal 53, 84) and turn in: Bark Bite.", "t", { 91770 } }, { "Talk to Fraxinus (Mount Hyjal 53, 84) and accept: Fine Feathered Friend, The Dying Ancients.", "a", { 95766, 92959 } }, { "Fine Feathered Friend: Find the strange bird in the corrupted lands on the southwest slope.", "d", { 95766 } }, { "The Dying Ancients: Hunt down and destroy the corrupted ancient Sunderbark, then plant a seed in his remains.  Where: Seed planted in Sunderbark's remains (Mount Hyjal 63, 74).", "d", { 92959 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: Fine Feathered Friend.", "t", { 95766 } }, { "Go to Fraxinus (Mount Hyjal 53, 84) and turn in: The Dying Ancients.", "t", { 92959 } } } },
    { id = "hy3", tag = "XP", title = "Felblood Scar: Felflick (48.6, 73.5) and the Curious Crow (48.3, 85.7)", text = "A Revenge Now Bitter is the best single quest here (7,750 XP). Heading Up the Mountain starts the Crow Effigy line.", q = { 95317, 95320, 95318, 95319, 95379, 95378, 96435, 96255, 96322, 95380, 96262, 95316, 91881 }, at = { 2482, 48.6, 73.5, "Felflick" }, why = "The densest hub in the zone.", walk = { { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: Notation, Notation, Notation, A Curious Question.", "a", { 95317, 95320 } }, { "Notation, Notation, Notation: Find 12 Fel Ash Experimentation Notes.  Where: get Fel Ash Experimentation Notes from Ashen Acolyte (Mount Hyjal 49, 70).", "d", { 95317 } }, { "A Curious Question: Find the imprisoned demon.", "d", { 95320 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: Notation, Notation, Notation.", "t", { 95317 } }, { "Go to Felflick (Mount Hyjal 49, 74) and turn in: A Curious Question.", "t", { 95320 } }, { "Talk to Felflick (Mount Hyjal 49, 74) and accept: Taste of Ash.", "a", { 95318 } }, { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: A Prolific Source, Prickly Pinecones.", "a", { 95380, 96262 } }, { "Taste of Ash: Slay 12 Ashen Acolytes.  Where: kill Ashen Acolyte (around Mount Hyjal 49, 70).", "d", { 95318 } }, { "A Prolific Source: Gather 8 Fel-Slime Ooze.  Where: get Fel-Slime Ooze from Noxious Slime (Mount Hyjal 71, 78) or a creature.", "d", { 95380 } }, { "Prickly Pinecones: Collect 10 Prickly Pinecones under healthy trees.  Where: get Prickly Pinecone from Prickly Pinecone objects (Mount Hyjal 48, 87).", "d", { 96262 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: A Prolific Source, Prickly Pinecones.", "t", { 95380, 96262 } }, { "Go to Felflick (Mount Hyjal 49, 74) and turn in: Taste of Ash.", "t", { 95318 } }, { "Talk to Felflick (Mount Hyjal 49, 74) and accept: Crystalline Collection.", "a", { 95319 } }, { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: The Experimental Method.", "a", { 95316 } }, { "Crystalline Collection: Gather 8 Fel-Slime Crystals and 1 Pristine Fel-Slime Crystal.  Where: get Fel-Slime Crystal from Crystallized Fel-Slime objects (Mount Hyjal 44, 80); get Pristine Fel-Slime Crystal from Pristine Crystallized Fel-Slime objects (Mount Hyjal 48, 83).", "d", { 95319 } }, { "The Experimental Method: Use the pinecones to destroy the Ashen Reign workstations.", "d", { 95316 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: The Experimental Method.", "t", { 95316 } }, { "Go to Felflick (Mount Hyjal 49, 74) and turn in: Crystalline Collection.", "t", { 95319 } }, { "Talk to Felflick (Mount Hyjal 49, 74) and accept: A Revenge So Sweet, The Hydra's Head.", "a", { 95379, 95378 } }, { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: The Western Post.", "a", { 91881 } }, { "A Revenge So Sweet: Slay Brashann Grimdark and search his body for his soulstone.  Where: kill Brashann Grimdark (around Mount Hyjal 49, 70).", "d", { 95379 } }, { "The Hydra's Head: Retrieve the bones of Frezzlie Popwhiz, Tyaeha Darkoath and Dazka Shadowsleep.  Where: get Bones of Tyaeha Darkoath from Tyaeha Darkoath (Mount Hyjal 46, 69); get Bones of Dazka Shadowsleep from Dazka Shadowsleep (Mount Hyjal 45, 69); get Bones of Frezzlie Popwhiz from Frezzlie Popwhiz (Mount Hyjal 43, 72).", "d", { 95378 } }, { "The Western Post: Meet Sefira Everbright at the outpost.", "d", { 91881 } }, { "Go to Sefira Everbright (Mount Hyjal 16, 55) and turn in: The Western Post.", "t", { 91881 } }, { "Go to Felflick (Mount Hyjal 49, 74) and turn in: A Revenge So Sweet, The Hydra's Head.", "t", { 95379, 95378 } }, { "Talk to Felflick (Mount Hyjal 49, 74) and accept: A Fitting End.", "a", { 96435 } }, { "A Fitting End: Throw the warlock bones onto the bone pile near the slime pools.  Where: click Bone Pile (around Mount Hyjal 41, 80).", "d", { 96435 } }, { "Turn in A Fitting End at Bone Pile.", "t", { 96435 } }, { "Click Bone Pile (Mount Hyjal 41, 80) to start: Amalgamated Marrow.", "a", { 96255 } }, { "Amalgamated Marrow: Slay the Awakened Fel Ash Slime.  Where: kill Awakened Fel Ash Slime (around Mount Hyjal 41, 80).", "d", { 96255 } }, { "Go to Felflick (Mount Hyjal 49, 74) and turn in: Amalgamated Marrow.", "t", { 96255 } }, { "Talk to Felflick (Mount Hyjal 49, 74) and accept: A Revenge Now Bitter.", "a", { 96322 } }, { "A Revenge Now Bitter: Speak to Felflick.  Where: talk to Felflick (around Mount Hyjal 49, 74).", "d", { 96322 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: A Revenge Now Bitter.", "t", { 96322 } } } },
    { id = "hy4", tag = "XP", title = "Malorne's Retreat and Barkskin Burrow (21, 79)", text = "Fenwick Togglespring (25.3, 75.9) first, then the furbolg elders. Quartermaster Dala Fairmaw (21.0, 78.6) sells for Deadwood Tribal Beads.", q = { 92702, 92064, 96559, 93383, 93828, 93830, 93834, 93833, 96666, 93952, 92111, 93831, 91697, 93825, 93826, 94504, 93827 }, at = { 2482, 21.1, 80.2, "Osi Mistpaw" }, also = "Givers away from this spot: Contents Under Pressure (Personal Survival Pack, Mount Hyjal 25.5, 74.6); Balance Through Strength (Brerufa, Mount Hyjal 20.6, 71.7); Of Friend and Fur (Brerufa, Mount Hyjal 20.6, 71.7).", why = "The furbolg quests build Deadwood standing for the quartermaster.", walk = { { "Talk to Fenwick Togglespring (Mount Hyjal 25, 76) and accept: Branch Out.", "a", { 92702 } }, { "Talk to Fennar Mossmane (Mount Hyjal 20, 78) and accept: Herbs of the Hollow, Water of Hyjal.", "a", { 93828, 93830 } }, { "Talk to Dala Fairmaw (Mount Hyjal 21, 79) and accept: Burrow Beetles.", "a", { 93834 } }, { "Talk to Elder Pinespeaker (Mount Hyjal 22, 79) and accept: Wicked Wisdom, Burrow Bonding.", "a", { 93833, 96666 } }, { "Talk to Brerufa (Mount Hyjal 21, 72) and accept: Balance Through Strength.", "a", { 93952 } }, { "Branch Out: Locate a sturdy branch capable of reaching Fenwick Togglespring.  Where: get Sturdy Tree Branch from Sturdy Tree Branch objects (Mount Hyjal 25, 78).", "d", { 92702 } }, { "Herbs of the Hollow: Collect 10 Dried Hanging Herbs from around Barkskin Burrow and return them to Fennar Mossmane.", "d", { 93828 } }, { "Water of Hyjal: Fill a waterskin provided by Fennar Mossmane at the pond outside of the Deadwood Furbolg den.  Where: get Filled Hyjal Waterskin (the quest text above says how).", "d", { 93830 } }, { "Burrow Beetles: Gather 10 Burrow Beetle Bits for Dala Fairmaw.  Where: get Burrow Beetle Bits from Burrow Beetle (Mount Hyjal 21, 78).", "d", { 93834 } }, { "Wicked Wisdom: Bring 5 owl bodies to Elder Pinespeaker in Barkskin Burrow in Hyjal.  Where: get Intact Owl Body from Hyjal Owl (Winterspring 50, 83).", "d", { 93833 } }, { "Burrow Bonding: Raise your reputation with the Barkskin Burrow to Friendly.", "d", { 96666 } }, { "Balance Through Strength: Defeat 9 Deadwood Den Guardians and return to Brerufa.  Where: kill Deadwood Den Guardian (around Mount Hyjal 38, 68).", "d", { 93952 } }, { "Go to Fennar Mossmane (Mount Hyjal 20, 78) and turn in: Herbs of the Hollow, Water of Hyjal.", "t", { 93828, 93830 } }, { "Go to Brerufa (Mount Hyjal 21, 72) and turn in: Balance Through Strength.", "t", { 93952 } }, { "Go to Dala Fairmaw (Mount Hyjal 21, 79) and turn in: Burrow Beetles.", "t", { 93834 } }, { "Go to Elder Pinespeaker (Mount Hyjal 22, 79) and turn in: Wicked Wisdom, Burrow Bonding.", "t", { 93833, 96666 } }, { "Go to Fenwick Togglespring (Mount Hyjal 25, 76) and turn in: Branch Out.", "t", { 92702 } }, { "Talk to Fenwick Togglespring (Mount Hyjal 25, 76) and accept: Tree Free.", "a", { 92064 } }, { "Talk to Brerufa (Mount Hyjal 21, 72) and accept: Of Friend and Fur.", "a", { 92111 } }, { "Tree Free: Break the tree branch to free Fenwick Togglespring.  Where: kill Tree Branch (around Mount Hyjal 25, 76).", "d", { 92064 } }, { "Of Friend and Fur: Enter Barkskin Burrow and find the furbolg they call Osi.", "d", { 92111 } }, { "Go to Osi Mistpaw (Mount Hyjal 21, 80) and turn in: Of Friend and Fur.", "t", { 92111 } }, { "Go to Fenwick Togglespring (Mount Hyjal 25, 76) and turn in: Tree Free.", "t", { 92064 } }, { "Talk to Fenwick Togglespring (Mount Hyjal 25, 76) and accept: Supply Drop.", "a", { 96559 } }, { "Talk to Osi Mistpaw (Mount Hyjal 21, 80) and accept: Sweetpaw Jam.", "a", { 93831 } }, { "Talk to Elder Mistpaw (Mount Hyjal 22, 79) and accept: Barkskin Beginnings.", "a", { 94504 } }, { "Supply Drop: Locate Fenwick Togglespring's Pilot Survival Kit.", "d", { 96559 } }, { "Sweetpaw Jam: Gather 30 Bear Berries from Hyjal and return to Osi Mistpaw.  Where: get Bear Berries from Bear Berries objects.", "d", { 93831 } }, { "Barkskin Beginnings: Raise your reputation with the Barkskin Burrow to Neutral.", "d", { 94504 } }, { "Go to Osi Mistpaw (Mount Hyjal 21, 80) and turn in: Sweetpaw Jam.", "t", { 93831 } }, { "Go to Elder Mistpaw (Mount Hyjal 22, 79) and turn in: Barkskin Beginnings.", "t", { 94504 } }, { "Go to Personal Survival Pack (Mount Hyjal 25, 75) and turn in: Supply Drop.", "t", { 96559 } }, { "Talk to Personal Survival Pack (Mount Hyjal 25, 75) and accept: Contents Under Pressure.", "a", { 93383 } }, { "Talk to Osi Mistpaw (Mount Hyjal 21, 80) and accept: Meet the Elders.", "a", { 91697 } }, { "Contents Under Pressure: Wait until you can safely open the Personal Survival Pack.  Where: Personal Survival Pack safely discharged (Mount Hyjal 26, 74).", "d", { 93383 } }, { "Meet the Elders: Find and speak with Elder Mistpaw and Elder Pinespeaker within Barkskin Burrow.  Where: talk to Elder Pinespeaker (around Mount Hyjal 22, 79); talk to Elder Mistpaw (around Mount Hyjal 22, 79).", "d", { 91697 } }, { "Go to Elder Mistpaw (Mount Hyjal 22, 79) and turn in: Meet the Elders.", "t", { 91697 } }, { "Go to Personal Survival Pack (Mount Hyjal 25, 75) and turn in: Contents Under Pressure.", "t", { 93383 } }, { "Talk to Suma Mossmane (Mount Hyjal 21, 80) and accept: Barkbound Blessings.", "a", { 93825 } }, { "Talk to Elder Mistpaw (Mount Hyjal 22, 79) and accept: Deal Dread to Deadwood.", "a", { 93826 } }, { "Talk to Thobon Sapclaw (Mount Hyjal 19, 79) and accept: Windswept Wards.", "a", { 93827 } }, { "Barkbound Blessings: Gather 12 clumps of Moonveil Moss and return to Suma Mossmane.  Where: get Moonveil Moss from Moonveil Moss objects.", "d", { 93825 } }, { "Deal Dread to Deadwood: Defeat 8 Deadwood Totemics and 8 Deadwood Fel-Tenders and return to Elder Pinespeaker.  Where: kill Deadwood Totemic (around Mount Hyjal 33, 70); kill Deadwood Fel-Tender (around Mount Hyjal 33, 68).", "d", { 93826 } }, { "Windswept Wards: Collect 16 Enchanted Harpy Amulet and return to Thobon Sapclaw.  Where: get Enchanted Harpy Amulet from Wormwing Harpy (Mount Hyjal 48, 56) or Wormwing Windwitch or Wormwing Ambusher.", "d", { 93827 } }, { "Go to Thobon Sapclaw (Mount Hyjal 19, 79) and turn in: Windswept Wards.", "t", { 93827 } }, { "Go to Suma Mossmane (Mount Hyjal 21, 80) and turn in: Barkbound Blessings.", "t", { 93825 } }, { "Go to Elder Pinespeaker (Mount Hyjal 22, 79) and turn in: Deal Dread to Deadwood.", "t", { 93826 } } } },
    { id = "hy5", tag = "XP", title = "Mourning's Rest and Elderwild (15, 54)", text = "Sefira Everbright is the Alliance survivor camp. Eluneth (18.8, 62.0) gives Eyes of the Watchers: The Watchers are the reputation behind the Barrow Deeps brooch. Velician (36.7, 78.3) gives The Dying God, a step toward Work Well Done.", q = { 92449, 90750, 92591, 91688, 95218, 94832, 96077, 92433, 95027, 92100, 96550, 93510, 90865, 90702, 96321 }, at = { 2482, 15.7, 54.7, "Sefira Everbright" }, also = "Givers away from this spot: Anywhere But Here (Veteran of the Third War, Mount Hyjal 20.4, 59.3); Wake Memories (Veteran of the Third War, Mount Hyjal 8.8, 46.5).", why = "Eyes of the Watchers starts the reputation the Barrow Deeps last wing needs, and The Dying God continues the Horn of Ve'han chain.", walk = { { "Talk to Sefira Everbright (Mount Hyjal 16, 55) and accept: Blight No More, Final Death.", "a", { 92449, 92591 } }, { "Talk to Hnaz Blunderflame (Mount Hyjal 16, 50) and accept: Now We're Cooking, Feathers in Flight.", "a", { 92433, 95027 } }, { "Talk to Veteran of the Third War (Mount Hyjal 20, 59) and accept: Anywhere But Here.", "a", { 92100 } }, { "Talk to Eluneth (Mount Hyjal 19, 62) and accept: Eyes of the Watchers.", "a", { 90865 } }, { "Click Unmarked Grave (Mount Hyjal 22, 49) to start: Disturbed Grave.", "a", { 90702 } }, { "Talk to Velician (Mount Hyjal 37, 78) and accept: The Dying God.", "a", { 96321 } }, { "Blight No More: Eliminate 3 Forgotten Soldiers and 12 Fleshflay Raveners.  Where: kill Forgotten Soldier (around Mount Hyjal 24, 53); kill Fleshflay Ravener.", "d", { 92449 } }, { "Final Death: Use the Survivor's Torch on the Bone Pile, then collect the Reanimator's Amulet.  Where: get Reanimator's Amulet from Scourge Reanimator (Mount Hyjal 27, 55).", "d", { 92591 } }, { "Now We're Cooking: Bring 6 Savory Stag Sliders to Hnaz Blunderflame in Elderwild.  Where: get Savory Stag Sliders (the quest text above says how).", "d", { 92433 } }, { "Feathers in Flight: Head south into the valley and collect owl feathers from their nests.  Where: get Hyjal Owl Feather from Hyjal Owl (Winterspring 50, 83) or Tainted Hyjal Owl or Hyjal Owl Nest objects (Mount Hyjal 33, 80).", "d", { 95027 } }, { "Anywhere But Here: Find the Veteran of the Third War's scabbard near Elderwild.", "d", { 92100 } }, { "Eyes of the Watchers: Retrieve 8 Watcher's Eyes for Eluneth.  Where: get Watcher's Eye from Eternal Sentry (Mount Hyjal 23, 46).", "d", { 90865 } }, { "Disturbed Grave: Search the area for the grave's missing contents.  Where: get Ring of the Fallen Soldier from Fleshflay Ravener or Fleshflayer Ravener (Mount Hyjal 27, 51).", "d", { 90702 } }, { "The Dying God: Find someone on Mount Hyjal who may be interested in the Faintly Glowing Staff.", "d", { 96321 } }, { "Go to Hnaz Blunderflame (Mount Hyjal 16, 50) and turn in: Now We're Cooking, Feathers in Flight.", "t", { 92433, 95027 } }, { "Go to Sefira Everbright (Mount Hyjal 16, 55) and turn in: Blight No More, Final Death, Disturbed Grave.", "t", { 92449, 92591, 90702 } }, { "Go to Eluneth (Mount Hyjal 19, 62) and turn in: Eyes of the Watchers.", "t", { 90865 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: The Dying God.", "t", { 96321 } }, { "Turn in Anywhere But Here at Embroidered Scabbard.", "t", { 92100 } }, { "Talk to Sefira Everbright (Mount Hyjal 16, 55) and accept: More Work?, To the Summit of Eternity.", "a", { 90750, 91688 } }, { "Click Embroidered Scabbard (Mount Hyjal 9, 46) to start: Battle Recall.", "a", { 96550 } }, { "More Work?: Speak with the peasant to let him know the job's done.", "d", { 90750 } }, { "To the Summit of Eternity: Travel to the Summit of Eternity and speak with the druids about the survivor village.", "d", { 91688 } }, { "Battle Recall: Use the Embroidered Scabbard to speak with the war veteran and hear his story at the overlook in Elderwild.  Where: War Veteran's story told (Mount Hyjal 9, 47).", "d", { 96550 } }, { "Go to Daythor Brellan (Mount Hyjal 16, 52) and turn in: More Work?.", "t", { 90750 } }, { "Go to Thisalee Crow (Mount Hyjal 69, 50) and turn in: To the Summit of Eternity.", "t", { 91688 } }, { "Go to Veteran of the Third War (Mount Hyjal 9, 46) and turn in: Battle Recall.", "t", { 96550 } }, { "Talk to Daythor Brellan (Mount Hyjal 16, 52) and accept: More of the Same.", "a", { 95218 } }, { "Talk to Veteran of the Third War (Mount Hyjal 9, 46) and accept: Wake Memories.", "a", { 93510 } }, { "More of the Same: Speak with Sefira Everbright.", "d", { 95218 } }, { "Wake Memories: Find the anchor on Lake Everstill the War Veteran remembers from childhood.  Where: Tobin's spot on Lake Everstill visited.", "d", { 93510 } }, { "Go to Sefira Everbright (Mount Hyjal 16, 55) and turn in: More of the Same.", "t", { 95218 } }, { "Turn in Wake Memories at Weathered Anchor.", "t", { 93510 } }, { "Talk to Sefira Everbright (Mount Hyjal 16, 55) and accept: Belle's Ring.", "a", { 94832 } }, { "Belle's Ring: Show the ring to Daythor Brellan.", "d", { 94832 } }, { "Go to Daythor Brellan (Mount Hyjal 16, 52) and turn in: Belle's Ring.", "t", { 94832 } }, { "Talk to Daythor Brellan (Mount Hyjal 16, 52) and accept: Belle's Ring.", "a", { 96077 } }, { "Belle's Ring: Deliver the ring to Michelle Belle at the Lion's Pride Inn in Elwynn Forest.", "d", { 96077 } }, { "Go to Michelle Belle and turn in: Belle's Ring.", "t", { 96077 } } }, dropped = { 92101 } },
    { id = "hy5b", tag = "XP", title = "Wild Gods chain: Curious Crow, Ketharas, Moonglade", text = "After The Dying God (Velician) the chain loops: the Curious Crow (48.3, 85.7) gives An Oldstone But An Old Friend, Ketharas (73.3, 81.9) gives Aid from Moonglade, then in Moonglade Dendrite Starblaze (56.2, 30.6) and Orokai (41.5, 43.6) give The Ancient, Orokai, Stolen Power and The Pact. Back at Ketharas: The Capricious Corvid and Taking to New Heights, then the Crow's Heading Up the Mountain. This chain leads to Work Well Done (Horn of Ve'han). Use the Moonglade portal/flight path rather than riding.", q = { 96131, 92612, 96209, 95006, 93773, 96930, 92171, 96931 }, at = { 2482, 48.3, 85.7, "Curious Crow" }, why = "Low XP by itself, but every later Wild Gods quest (and Work Well Done, the BiS neck) is locked behind it.", walk = { { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: An Oldstone But An Old Friend.", "a", { 96131 } }, { "An Oldstone But An Old Friend: Take the Faintly Glowing Branch to Ketharas.", "d", { 96131 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: An Oldstone But An Old Friend.", "t", { 96131 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: Aid from Moonglade.", "a", { 92612 } }, { "Aid from Moonglade: Travel to Nighthaven, in Moonglade, and ask Dendrite Starblaze for assistance on Ketharas' behalf.", "d", { 92612 } }, { "Go to Dendrite Starblaze (Moonglade 56, 31) and turn in: Aid from Moonglade.", "t", { 92612 } }, { "Talk to Dendrite Starblaze (Moonglade 56, 31) and accept: The Ancient, Orokai.", "a", { 96209 } }, { "The Ancient, Orokai: Seek out Orokai in Moonglade.", "d", { 96209 } }, { "Go to Orokai (Moonglade 41, 44) and turn in: The Ancient, Orokai.", "t", { 96209 } }, { "Talk to Orokai (Moonglade 41, 44) and accept: Stolen Power.", "a", { 95006 } }, { "Stolen Power: Speak with Orokai when you are ready to see what he learned from the Faintly Glowing Branch.  Where: Events Observed (Moonglade 41, 43).", "d", { 95006 } }, { "Go to Dendrite Starblaze (Moonglade 56, 31) and turn in: Stolen Power.", "t", { 95006 } }, { "Talk to Dendrite Starblaze (Moonglade 56, 31) and accept: The Pact.", "a", { 93773 } }, { "The Pact: Report back Ketharas on Mount Hyjal.", "d", { 93773 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: The Pact.", "t", { 93773 } }, { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: The Capricious Corvid, Taking to New Heights.", "a", { 96930, 92171 } }, { "The Capricious Corvid: Return to the Curious Crow.", "d", { 96930 } }, { "Taking to New Heights: Travel to the Shrine of Aviana on Mount Hyjal and seek out Skylord Omnuron for aid.", "d", { 92171 } }, { "Go to Curious Crow (Mount Hyjal 48, 86) and turn in: The Capricious Corvid.", "t", { 96930 } }, { "Go to Skylord Omnuron (Mount Hyjal 54, 64) and turn in: Taking to New Heights.", "t", { 92171 } }, { "Talk to Curious Crow (Mount Hyjal 48, 86) and accept: Heading Up the Mountain.", "a", { 96931 } }, { "Heading Up the Mountain: Touch the Crow Effigy on the bridge overlooking the Cradle of Tranquility to call the Wild God, Jereman.", "d", { 96931 } }, { "Go to Jereman (Mount Hyjal 41, 45) and turn in: Heading Up the Mountain.", "t", { 96931 } } } },
    { id = "hy6", tag = "XP", title = "Cradle of Tranquility (27-42, 43-58)", text = "Forever's quest data says Ketharas only offers The Staff of the Mountain after you finish Stolen Life (here), A Bit of the Sky (Shrine of Aviana) and Ashes of the Legion Ascent (Renalard): do all three.", q = { 93615, 91698, 91696, 96979, 96991, 96939, 96957, 92317, 96964, 96978, 93617, 96145 }, at = { 2482, 27.1, 50.0, "Marrosis" }, also = "Givers away from this spot: Barkskin Breakout (Barkskin Matriarch, Mount Hyjal 31.5, 58.6); Open Season (Barkskin Matriarch, Mount Hyjal 31.5, 58.6); Sacred Refreshment (Galvinquam Leafsyre, Mount Hyjal 32.9, 54.4); Trail Assist (Galvinquam Leafsyre, Mount Hyjal 32.9, 54.4); The Balance of Life and Death (Jereman, Mount Hyjal 41.1, 45.2); A Clever Creature (Jereman, Mount Hyjal 41.1, 45.2); Violent Venison (Jereman, Mount Hyjal 41.1, 45.2); Prey and Predator (Kala'th, Mount Hyjal 28.7, 43.0); Past Wing and Claw (Lisbael Highfeather, Mount Hyjal 42.1, 52.1).", why = "Stolen Life is one of the three quests that unlock The Staff of the Mountain.", walk = { { "Talk to Shalla'kal (Mount Hyjal 31, 50) and accept: Kits and Cats.", "a", { 93615 } }, { "Talk to Barkskin Matriarch (Mount Hyjal 32, 59) and accept: Barkskin Breakout.", "a", { 91698 } }, { "Talk to Galvinquam Leafsyre (Mount Hyjal 33, 54) and accept: Sacred Refreshment.", "a", { 96979 } }, { "Talk to Jereman (Mount Hyjal 41, 45) and accept: The Balance of Life and Death, A Clever Creature, Violent Venison.", "a", { 96939, 96964, 96978 } }, { "Talk to Lisbael Highfeather (Mount Hyjal 42, 52) and accept: Past Wing and Claw.", "a", { 96145 } }, { "Kits and Cats: Find Shalla'kal's kittens in the wilds of Mount Hyjal.  Where: kill Solstice (around Mount Hyjal 39, 47); kill Whisperfur (around Mount Hyjal 27, 62); kill Brie (around Mount Hyjal 42, 36).", "d", { 93615 } }, { "Barkskin Breakout: Recover a Deadwood Key from a Deadwood Warden and return to the Barkskin Cage.  Where: get Deadwood Key from Deadwood Warden (Mount Hyjal 30, 58).", "d", { 91698 } }, { "Sacred Refreshment: Fill Galvinquam Leafsyre's drinking gourd at the waterfall ahead.  Where: Galvinquam's Drinking Gourd refilled (Mount Hyjal 41, 45).", "d", { 96979 } }, { "The Balance of Life and Death: Speak to the Wild God, Marrosis.", "d", { 96939 } }, { "A Clever Creature: Speak to the Wild God Renalard.", "d", { 96964 } }, { "Violent Venison: Speak to the Wild God, Kala'th.", "d", { 96978 } }, { "Past Wing and Claw: Seek Phoebe Highfeather at the Shrine of Aviana.", "d", { 96145 } }, { "Go to Marrosis (Mount Hyjal 27, 50) and turn in: The Balance of Life and Death.", "t", { 96939 } }, { "Go to Kala'th (Mount Hyjal 29, 43) and turn in: Violent Venison.", "t", { 96978 } }, { "Go to Shalla'kal (Mount Hyjal 31, 50) and turn in: Kits and Cats.", "t", { 93615 } }, { "Go to Barkskin Matriarch (Mount Hyjal 32, 59) and turn in: Barkskin Breakout.", "t", { 91698 } }, { "Go to Galvinquam Leafsyre (Mount Hyjal 33, 54) and turn in: Sacred Refreshment.", "t", { 96979 } }, { "Go to Phoebe Highfeather (Mount Hyjal 54, 64) and turn in: Past Wing and Claw.", "t", { 96145 } }, { "Go to Renalard (Mount Hyjal 60, 49) and turn in: A Clever Creature.", "t", { 96964 } }, { "Talk to Barkskin Matriarch (Mount Hyjal 32, 59) and accept: Open Season.", "a", { 91696 } }, { "Talk to Galvinquam Leafsyre (Mount Hyjal 33, 54) and accept: Trail Assist.", "a", { 96991 } }, { "Talk to Marrosis (Mount Hyjal 27, 50) and accept: Bone Sweet Bone, Stolen Life.", "a", { 96957, 92317 } }, { "Talk to Kala'th (Mount Hyjal 29, 43) and accept: Prey and Predator.", "a", { 93617 } }, { "Open Season: Escort the Barkskin Matriarch out of Deadwood Den and return to Barkskin Burrow.", "d", { 91696 } }, { "Trail Assist: Deliver Galvinquam's Belongings to Marn Euhron in the Summit.", "d", { 96991 } }, { "Bone Sweet Bone: Collect 20 Sun-Bleached Bones.  Where: get Sun-Bleached Bone from Sun-Bleached Bonepile objects (Mount Hyjal 24, 52).", "d", { 96957 } }, { "Stolen Life: Acquire a Drop of Stolen Life from the Scourge in the ruins on Mount Hyjal, then return to Ketharas.  Where: get Drop of Stolen Life from Death Wailer or Fleshflay Ravener or Forgotten Soldier (Mount Hyjal 24, 53).", "d", { 92317 } }, { "Prey and Predator: Dissuade stags from acting as predators.  Where: kill Predatory Hyjal Stag (around Mount Hyjal 35, 42).", "d", { 93617 } }, { "Go to Brerufa (Mount Hyjal 21, 72) and turn in: Open Season.", "t", { 91696 } }, { "Go to Marrosis (Mount Hyjal 27, 50) and turn in: Bone Sweet Bone.", "t", { 96957 } }, { "Go to Kala'th (Mount Hyjal 29, 43) and turn in: Prey and Predator.", "t", { 93617 } }, { "Go to Marn Euhorn (Mount Hyjal 68, 47) and turn in: Trail Assist.", "t", { 96991 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: Stolen Life.", "t", { 92317 } } }, dropped = { 93567, 96558 } },
    { id = "hy7", tag = "XP", title = "Shrine of Aviana (54, 64) and Kaylaena (60.1, 61.2)", text = "Kaylaena's line: Premiere Parts first, then Nami (standing next to Kaylaena) offers Crate Expectations; it ends with Drum Up Trouble (8,300 XP).", q = { 91883, 92500, 92147, 96252, 92008, 92009, 92011, 92328, 92329, 92594, 92335, 96971 }, at = { 2482, 54.5, 63.9, "Phoebe Highfeather" }, also = "Givers away from this spot: Ashes of the Legion Ascent (Renalard, Mount Hyjal 60.0, 49.4); To Outfox a Demon (Renalard, Mount Hyjal 60.0, 49.4).", why = "A Bit of the Sky and Ashes of the Legion Ascent are the other two keys to The Staff of the Mountain.", walk = { { "Talk to Skylord Omnuron (Mount Hyjal 54, 64) and accept: Spear of the Skylord, A Bit of the Sky.", "a", { 91883, 92500 } }, { "Talk to Phoebe Highfeather (Mount Hyjal 54, 64) and accept: Highfeather Helper, Tarnished Treasures.", "a", { 92147, 96252 } }, { "Talk to Kaylaena Springwhisper (Mount Hyjal 60, 61) and accept: Premiere Parts, Kindling, Kinda.", "a", { 92008, 92594 } }, { "Talk to Renalard (Mount Hyjal 60, 49) and accept: Ashes of the Legion Ascent, To Outfox a Demon.", "a", { 92335, 96971 } }, { "Spear of the Skylord: Slay Zarrat Wormwing and return Omnuron's Spear.  Where: get Omnuron's Spear from Zarrat Wormwing or a creature.", "d", { 91883 } }, { "A Bit of the Sky: Find the Jewel of the Horizon in the Wormwing harpy nests on Mount Hyjal and bring it to Ketharas.  Where: get The Jewel of the Horizon from The Jewel of the Horizon objects (Mount Hyjal 48, 59).", "d", { 92500 } }, { "Highfeather Helper: Slay 18 Wormwing harpies on Mount Hyjal and bring their feathers to Phoebe Highfeather.  Where: get Wormwing Pinfeather from Wormwing Harpy (Mount Hyjal 48, 56) or Wormwing Windwitch or Wormwing Ambusher.", "d", { 92147 } }, { "Tarnished Treasures: Collect 8 Tarnished Highfeather Bangles from Wormwing Harpy nests.  Where: get Tarnished Highfeather Bangle from Tarnished Highfeather Bangle objects (Mount Hyjal 49, 59).", "d", { 96252 } }, { "Premiere Parts: Retrieve Kaylaena Springbolt's parts order from Nami in Everlook.", "d", { 92008 } }, { "Kindling, Kinda: Destroy 15 Tainted Shrubbery for Kaylaena Springwhisper at the workshop in the Tainted Foothills.  Where: kill Tainted Shrubbery.", "d", { 92594 } }, { "Ashes of the Legion Ascent: Fetch a pinch of Azgalor's Ashes from the ruins of Dae'gun on Mount Hyjal.  Where: get Azgalor's Ashes from Azgalor's Remains objects (Mount Hyjal 49, 34).", "d", { 92335 } }, { "To Outfox a Demon: Collect 8 Abandoned Supplies.  Where: get Abandoned Supplies from Abandoned Supplies objects (Mount Hyjal 54, 37).", "d", { 96971 } }, { "Go to Skylord Omnuron (Mount Hyjal 54, 64) and turn in: Spear of the Skylord.", "t", { 91883 } }, { "Go to Phoebe Highfeather (Mount Hyjal 54, 64) and turn in: Highfeather Helper, Tarnished Treasures.", "t", { 92147, 96252 } }, { "Go to Renalard (Mount Hyjal 60, 49) and turn in: To Outfox a Demon.", "t", { 96971 } }, { "Go to Nami (Mount Hyjal 60, 61) and turn in: Premiere Parts.", "t", { 92008 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Kindling, Kinda.", "t", { 92594 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: A Bit of the Sky, Ashes of the Legion Ascent.", "t", { 92500, 92335 } }, { "Talk to Nami (Mount Hyjal 60, 61) and accept: Crate Expectations.", "a", { 92009 } }, { "Crate Expectations: Gently transport the crate of parts and baubles to Kaylaena Springwhisper in Mount Hyjal.  Where: Shipment delivered to Mount Hyjal before it expires (Mount Hyjal 61, 62).", "d", { 92009 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Crate Expectations.", "t", { 92009 } }, { "Talk to Kaylaena Springwhisper (Mount Hyjal 60, 61) and accept: Rubble Rummage.", "a", { 92011 } }, { "Rubble Rummage: Scavenge the remains of the Horde base and return 5 Frayed Wire, 5 Scrap Metal, and 5 Calcified Excrement to Kaylaena.  Where: get Frayed Wire from Tangle of Wire objects (Mount Hyjal 54, 36); get Calcified Excrement from Calcified Excrement objects (Mount Hyjal 59, 40); get Warped Metal Scrap from Tarnished Shield Dome objects (Mount Hyjal 57, 37) or Rusting Metal Chunk objects (Mount Hyjal 50, 39).", "d", { 92011 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Rubble Rummage.", "t", { 92011 } }, { "Talk to Kaylaena Springwhisper (Mount Hyjal 60, 61) and accept: Siegecraft.", "a", { 92328 } }, { "Siegecraft: Turn the two gears and connect the two battery terminals on both sides of Kaylaena's Glaive Thrower.", "d", { 92328 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Siegecraft.", "t", { 92328 } }, { "Talk to Kaylaena Springwhisper (Mount Hyjal 60, 61) and accept: Drum Up Trouble.", "a", { 92329 } }, { "Drum Up Trouble: Walk to the ridge south of Kaylaena's workshop and find a way to make a loud distracting commotion to draw the chimaera Ghansurok in range to be attacked.  Where: kill Ghansurok (around Mount Hyjal 60, 62).", "d", { 92329 } }, { "Go to Kaylaena Springwhisper (Mount Hyjal 60, 61) and turn in: Drum Up Trouble.", "t", { 92329 } } } },
    { id = "hy8", tag = "XP", title = "Dae'gun (44-49, 32-38)", text = "Punchy Dillas, Witherbeard and Elaena Moonwhisper, Yashiro.", q = { 92015, 92014, 96992, 92593, 96494, 96529, 95793, 92960, 96003, 96025, 96959, 96983 }, at = { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" }, why = "A Shaw Deal here is what makes Shaw offer you a quest.", walk = { { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: Area Denial Skunks.", "a", { 92015 } }, { "Talk to Witherbeard (Mount Hyjal 44, 32) and accept: Stemming the Demon Tide.", "a", { 95793 } }, { "Talk to Elaena Moonwhisper (Mount Hyjal 44, 32) and accept: Siphoned Ephemeral Essence.", "a", { 92960 } }, { "Talk to Yashiro (Mount Hyjal 49, 33) and accept: Blademaster's Bonfires.", "a", { 96959 } }, { "Area Denial Skunks: Make skunks leave the area around Johun's equipment without killing them.  Where: kill Skunk (around Mount Hyjal 43, 36).", "d", { 92015 } }, { "Stemming the Demon Tide: Slay 12 Felguard Sentinels in Dae'gun.  Where: kill Felguard Sentinel (around Mount Hyjal 51, 36).", "d", { 95793 } }, { "Siphoned Ephemeral Essence: Retrieve 6 Ephemeral Essences for Elaena Moonwhisper.  Where: get Ephemeral Essence from Defiling Hound (Mount Hyjal 64, 35).", "d", { 92960 } }, { "Blademaster's Bonfires: Light the two bonfires in Dae'gun and return to Yashiro.", "d", { 96959 } }, { "Go to Witherbeard (Mount Hyjal 44, 32) and turn in: Stemming the Demon Tide.", "t", { 95793 } }, { "Go to Elaena Moonwhisper (Mount Hyjal 44, 32) and turn in: Siphoned Ephemeral Essence.", "t", { 92960 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Area Denial Skunks.", "t", { 92015 } }, { "Go to Yashiro (Mount Hyjal 49, 33) and turn in: Blademaster's Bonfires.", "t", { 96959 } }, { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: Fox Hole.", "a", { 92014 } }, { "Talk to Elaena Moonwhisper (Mount Hyjal 44, 32) and accept: Drawing Down the Malevolent.", "a", { 96003 } }, { "Talk to Yashiro (Mount Hyjal 49, 33) and accept: Yashiro's Windwalk.", "a", { 96983 } }, { "Fox Hole: Return 9 Rustleaf Fox Tails to Johun \"Punchy\" Dillas in Hyjal.  Where: get Rustleaf Fox Tail from Rustleaf Fox.", "d", { 92014 } }, { "Drawing Down the Malevolent: Use the Eye of Endless Influence on Bethra'zel and Mazzogore to siphon their power, then deliver the killing blow.  Where: kill Bethra'zel the Feeble (around Mount Hyjal 58, 33); kill Mazzogore (around Mount Hyjal 50, 39).", "d", { 96003 } }, { "Yashiro's Windwalk: Fight your way through Dae'gun with Yashiro.  Where: kill Doomguard Xarkul (around Mount Hyjal 61, 31).", "d", { 96983 } }, { "Go to Elaena Moonwhisper (Mount Hyjal 44, 32) and turn in: Drawing Down the Malevolent.", "t", { 96003 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Fox Hole.", "t", { 92014 } }, { "Go to Yashiro (Mount Hyjal 49, 33) and turn in: Yashiro's Windwalk.", "t", { 96983 } }, { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: Resupply.", "a", { 96992 } }, { "Talk to Elaena Moonwhisper (Mount Hyjal 44, 32) and accept: As the Crow Flies.", "a", { 96025 } }, { "Resupply: Look through the burned buildings in the Cradle of Tranquility for 6 Metal Brackets and 30 Nails and return to Johun \"Punchy\" Dillas in Hyjal.  Where: get Nail from Pile of Nails objects (Mount Hyjal 34, 48); get Metal Bracket from Bracket objects (Mount Hyjal 34, 43).", "d", { 96992 } }, { "As the Crow Flies: Meet Elaena's friend at the summit in Hyjal.", "d", { 96025 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Resupply.", "t", { 96992 } }, { "Go to Thisalee Crow (Mount Hyjal 69, 50) and turn in: As the Crow Flies.", "t", { 96025 } }, { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: Avalanche of Corruption.", "a", { 92593 } }, { "Avalanche of Corruption: Enter Dae'gun and locate a high vantage point, then report details to Johun.  Where: Dae'gun Horde Tower scouted (Mount Hyjal 54, 33).", "d", { 92593 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Avalanche of Corruption.", "t", { 92593 } }, { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: Gathering Storm.", "a", { 96494 } }, { "Gathering Storm: Find the Blackthorne reinforcement point at the entrance to Hyjal Summit.  Where: Find the entrance to Hyjal Summit (Mount Hyjal 84, 33).", "d", { 96494 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Gathering Storm.", "t", { 96494 } }, { "Talk to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and accept: A Shaw Deal.", "a", { 96529 } } } },
    { id = "hy8b", tag = "XP", title = "Stormwind round trip for Punchy (Shaw)", text = "Punchy Dillas's A Shaw Deal (after Gathering Storm) sends you to Master Mathias Shaw (SI:7, Stormwind 78.3, 70.7). Only then does Shaw offer Unsealing Blackthorne Pact, which you bring back to Punchy in Dae'gun. Shaw has nothing for you before A Shaw Deal. Fold this into your next Stormwind visit (Onyxia or Ridgewell turn-ins) instead of a special trip.", q = { 96529, 96676 }, at = { 1453, 78.3, 70.7, "Master Mathias Shaw" }, why = "Shaw's Unsealing Blackthorne Pact is 8,050 XP, but only after A Shaw Deal. Do it when you are in Stormwind anyway.", walk = { { "A Shaw Deal: Bring the Blackthorne Information to Master Mathias Shaw in Stormwind.", "d", { 96529 } }, { "Go to Master Mathias Shaw (Stormwind 78, 71) and turn in: A Shaw Deal.", "t", { 96529 } }, { "Talk to Master Mathias Shaw (Stormwind 78, 71) and accept: Unsealing Blackthorne Pact.", "a", { 96676 } }, { "Unsealing Blackthorne Pact: Bring the Alliance Equipment to Johun \"Punchy\" Dillas in Hyjal.", "d", { 96676 } }, { "Go to Johun \"Punchy\" Dillas (Mount Hyjal 44, 38) and turn in: Unsealing Blackthorne Pact.", "t", { 96676 } } } },
    { id = "hy9", tag = "BIS", title = "Summit of Eternity (69, 48): finale and Horn of Ve'han", text = "Learn the flight point (Fayran Elthas 68.7, 46.8). Bring The Staff of the Mountain from Ketharas (unlocked after Stolen Life, A Bit of the Sky and Ashes of the Legion Ascent) to Tiala, then her line: Paying Back the Pact, Ve'han's Fall (elite 60: bring 2-3 people), then Work Well Done back at Ketharas. Pick Horn of Ve'han (BiS neck, all 3 lists). Sebelia (70.9, 51.6) gives Mending Communications: Hyjal Postal Satchel (18-slot bag) or Clasp. Maerion (63.3, 25.9) and Blind Vengeance were fixed Nov 25.", q = { 90647, 92169, 92833, 93407, 93127, 93547, 93848, 99670, 92533, 93584, 96303, 93422, 93197, 92017, 92016, 96302, 93444, 96301, 97009, 97010 }, at = { 2482, 68.9, 50.6, "Tiala Whitemane" }, why = "The Horn of Ve'han (BiS neck on every Prot list).", walk = { { "Talk to Ketharas (Mount Hyjal 73, 82) and accept: The Staff of the Mountain.", "a", { 90647 } }, { "Talk to Tiala Whitemane (Mount Hyjal 69, 51) and accept: A Thorn in the Paw.", "a", { 93407 } }, { "Talk to Toron Rockhoof (Mount Hyjal 69, 48) and accept: Twisted Tools.", "a", { 92533 } }, { "Talk to Thisalee Crow (Mount Hyjal 69, 50) and accept: Cult Closure.", "a", { 93584 } }, { "Talk to Rhylin Stonethorn (Mount Hyjal 71, 51) and accept: Blackthorne Blackout.", "a", { 93422 } }, { "Talk to Sebelia (Mount Hyjal 71, 52) and accept: Mending Communications.", "a", { 93197 } }, { "Talk to Marn Euhorn (Mount Hyjal 68, 47) and accept: Cleansing Winds.", "a", { 92017 } }, { "Talk to Maerion Thaelemaches (Mount Hyjal 63, 26) and accept: Maerion's Misery.", "a", { 97009 } }, { "The Staff of the Mountain: Bring the Staff of the Mountain to Tiala Whitemane at the Summit of Eternity.", "d", { 90647 } }, { "A Thorn in the Paw: Find thorn seeds in the forests at the summit of Mount Hyjal and bring them back to Tiala Whitemane.  Where: get Thorn Seed from Thorn Bush objects (Mount Hyjal 74, 41).", "d", { 93407 } }, { "Twisted Tools: Recover a Wicked Ritualist's Kris and a Recoiling Gnarlybark Staff from Blackthorne cultists.  Where: get Wicked Ritualist's Kris from Blackthorne Cultist (Mount Hyjal 72, 40) or Blackthorne Outrunner (Mount Hyjal 71, 35); get Recoiling Gnarlybark Staff from Blackthorne Adept (Mount Hyjal 73, 34) or Blackthorne Priest.", "d", { 92533 } }, { "Cult Closure: Kill 10 Blackthorne Adepts and 10 Wild-branded Cultists.  Where: kill Blackthorne Cultist (around Mount Hyjal 72, 40); kill Blackthorne Adept (around Mount Hyjal 73, 34).", "d", { 93584 } }, { "Blackthorne Blackout: Kill the Blackthorne Courier and confiscate her message.  Where: kill Blackthorne Courier; get Blackthorne Intelligence from Blackthorne Courier.", "d", { 93422 } }, { "Cleansing Winds: Collect 5 Grand Hippogryph Feathers and 3 Oily Chimaera Hair for Marn.  Where: get Grand Hippogryph Feather from Mountain Squallclimber (Mount Hyjal 36, 67); get Oily Chimaera Hair from Wildbreath Chimaerok.", "d", { 92017 } }, { "Maerion's Misery: Bring 12 Felhound Spikes to Maerion Thaelemaches in Dae'gun.  Where: get Felhound Spike from Defiling Hound (Mount Hyjal 64, 35).", "d", { 97009 } }, { "Go to Maerion Thaelemaches (Mount Hyjal 63, 26) and turn in: Maerion's Misery.", "t", { 97009 } }, { "Go to Marn Euhorn (Mount Hyjal 68, 47) and turn in: Cleansing Winds.", "t", { 92017 } }, { "Go to Toron Rockhoof (Mount Hyjal 69, 48) and turn in: Twisted Tools.", "t", { 92533 } }, { "Go to Thisalee Crow (Mount Hyjal 69, 50) and turn in: Cult Closure.", "t", { 93584 } }, { "Go to Tiala Whitemane (Mount Hyjal 69, 51) and turn in: The Staff of the Mountain, A Thorn in the Paw.", "t", { 90647, 93407 } }, { "Go to Rhylin Stonethorn (Mount Hyjal 71, 51) and turn in: Blackthorne Blackout.", "t", { 93422 } }, { "Talk to Tiala Whitemane (Mount Hyjal 69, 51) and accept: Paying Back the Pact, Summit Sentries, A Thorny Solution.", "a", { 92169, 93127, 93547 } }, { "Talk to Thisalee Crow (Mount Hyjal 69, 50) and accept: Memory Mist.", "a", { 96303 } }, { "Talk to Marn Euhorn (Mount Hyjal 68, 47) and accept: Rootwork, Arch Absolution.", "a", { 92016, 96302 } }, { "Talk to Fayran Elthas (Mount Hyjal 69, 47) and accept: Bait the Beast.", "a", { 93444 } }, { "Talk to Maerion Thaelemaches (Mount Hyjal 63, 26) and accept: Blind Vengeance.", "a", { 97010 } }, { "Paying Back the Pact: Use the Staff of the Mountain on 10 members of the Blackthorne Pact on the Summit of Eternity to remove their wards and then kill them.", "d", { 92169 } }, { "Summit Sentries: Reactivate the sentinel stones north, west, and south around the Blackthorne cultists.", "d", { 93127 } }, { "A Thorny Solution: Plant thorn seeds near the inn, the storage tower, and the grouping of trees at the loyalist druid camp.", "d", { 93547 } }, { "Memory Mist: Use the Enchanted Branch to release 5 wisps around Nordrassil.  Where: kill Wisp.", "d", { 96303 } }, { "Rootwork: Enter the Well of Eternity and examine the roots of Nordrassil.  Where: Nordrassil's deep roots examined (Mount Hyjal 74, 36).", "d", { 92016 } }, { "Arch Absolution: Take Marn's incense and allow the smoke to ward the air around Archimonde's remains.  Where: Warding Ritual performed (Mount Hyjal 71, 40).", "d", { 96302 } }, { "Bait the Beast: Kill a Nightsaber Guardian, then bait out and kill Ghansurok using the Nightsaber Guardian haunch on the northern ridge of the summit.  Where: kill Ghansurok (around Mount Hyjal 69, 23); get Venom-dripping Heart from Ghansurok (Mount Hyjal 69, 23).", "d", { 93444 } }, { "Blind Vengeance: Climb to the top of the Horde Mage Tower and throw an Explosive Runeshard to signal for Maerion Thaelemaches to launch his attack on the demons.  Where: Explosive Runeshards detonated (Mount Hyjal 53, 33).", "d", { 97010 } }, { "Go to Maerion Thaelemaches (Mount Hyjal 63, 26) and turn in: Blind Vengeance.", "t", { 97010 } }, { "Go to Marn Euhorn (Mount Hyjal 68, 47) and turn in: Rootwork, Arch Absolution.", "t", { 92016, 96302 } }, { "Go to Fayran Elthas (Mount Hyjal 69, 47) and turn in: Bait the Beast.", "t", { 93444 } }, { "Go to Thisalee Crow (Mount Hyjal 69, 50) and turn in: Memory Mist.", "t", { 96303 } }, { "Go to Tiala Whitemane (Mount Hyjal 69, 51) and turn in: Paying Back the Pact, Summit Sentries, A Thorny Solution.", "t", { 92169, 93127, 93547 } }, { "Talk to Tiala Whitemane (Mount Hyjal 69, 51) and accept: Ve'han's Fall.", "a", { 92833 } }, { "Talk to Marn Euhorn (Mount Hyjal 68, 47) and accept: Power Wash.", "a", { 96301 } }, { "Ve'han's Fall: Use the Staff of the Mountain to strip Ve'han Talongrasp of his stolen power, then destroy him.  Where: kill Ve'han Talongrasp (around Mount Hyjal 76, 34).", "d", { 92833 } }, { "Power Wash: Enter the Well of Eternity and observe its effects on the Venom-dripping Heart.  Where: get Vacant Heart (the quest text above says how); Well of Eternity entered with the chimaera heart (Mount Hyjal 74, 39).", "d", { 96301 } }, { "Go to Marn Euhorn (Mount Hyjal 68, 47) and turn in: Power Wash.", "t", { 96301 } }, { "Go to Tiala Whitemane (Mount Hyjal 69, 51) and turn in: Ve'han's Fall.", "t", { 92833 } }, { "Talk to Tiala Whitemane (Mount Hyjal 69, 51) and accept: Work Well Done, Return to Jereman.", "a", { 93848, 99670 } }, { "Work Well Done: Return to Ketharas and inform him of what occurred at the Summit of Eternity.", "d", { 93848 } }, { "Return to Jereman: Return to Jereman at the Cradle of Tranquility.", "d", { 99670 } }, { "Go to Jereman (Mount Hyjal 41, 45) and turn in: Return to Jereman.", "t", { 99670 } }, { "Go to Ketharas (Mount Hyjal 73, 82) and turn in: Work Well Done.", "t", { 93848 } } } },
    { id = "hy10", tag = "XP", title = "Everlook: Innkeeper Vizzie (after Sebelia)", text = "Sebelia's Mending Communications ends at Innkeeper Vizzie in Everlook (61.4, 38.8); she then offers Unfrozen Deliveries. Do it on your way out of Hyjal.", q = { 93197, 93406 }, at = { 1452, 61.4, 38.8, "Innkeeper Vizzie" }, why = "4,350 XP on your way back through Everlook; Unfrozen Deliveries can't be taken before Mending Communications.", walk = { { "Mending Communications: Take mail parcels from Sebelia at the summit camp on Mount Hyjal to Innkeeper Vizzie in Everlook.", "d", { 93197 } }, { "Go to Innkeeper Vizzie (Winterspring 61, 39) and turn in: Mending Communications.", "t", { 93197 } }, { "Talk to Innkeeper Vizzie (Winterspring 61, 39) and accept: Unfrozen Deliveries.", "a", { 93406 } }, { "Unfrozen Deliveries: Find 4 pieces of Missing Mail in the hills north of Everlook and bring it back to Innkeeper Vizzie.  Where: get Missing Mail from Rogue Ice Thistle (Winterspring 45, 39) or Ice Thistle Yeti (Winterspring 66, 41) or Ice Thistle Matriarch (Winterspring 70, 41).", "d", { 93406 } }, { "Go to Innkeeper Vizzie (Winterspring 61, 39) and turn in: Unfrozen Deliveries.", "t", { 93406 } } } },
  } },
  { title = "Blackrock Spire: UBRS key, Onyxia finish, BiS", lvl = "58", lead = "Lower Blackrock Spire first (5 players), then Upper (10 players in Forever; Blizzard restored UBRS to full difficulty on Nov 17, so bring a full group).", steps = {
    { id = "brs0", tag = "XP", title = "Burning Steppes pickups at 57-58", text = "Tinkee (65.2, 24.0): turn in Return to Tinkee, take Egg Freezing then Egg Collection (UBRS Rookery). Mayara Brightwing (Morgan's Vigil 84.8, 69.1, level 57): Doomrigger's Clasp.", q = { 4810, 4734, 4764 }, at = { 1428, 65.2, 24.0, "Tinkee Steamboil" }, why = "Egg Freezing and Egg Collection are done in the UBRS Rookery on a run you make anyway; Doomrigger's Clasp is a quick one.", pickup = true, walk = { { "Talk to Mayara Brightwing (Burning Steppes 85, 69) and accept: Doomrigger's Clasp.", "a", { 4764 } }, { "Return to Tinkee: Bring Felnok's Package to Tinkee Steamboil in the Burning Steppes.", "d", { 4810 } }, { "Go to Tinkee Steamboil (Burning Steppes 65, 24) and turn in: Return to Tinkee.", "t", { 4810 } }, { "Talk to Tinkee Steamboil (Burning Steppes 65, 24) and accept: Egg Freezing.", "a", { 4734 } } } },
    { id = "brs1", tag = "KEY", title = "LBRS: Seal of Ascension (UBRS key, part 1)", text = "Vaelan, just inside LBRS, gives it (the quest data lists him as the Scarshield Infiltrator, his disguise; talk to him as soon as you enter). Bring the Gemstones of Spirestone (Highlord Omokk), Smolderthorn (War Master Voone) and Bloodaxe (Overlord Wyrmthalak), plus an Unadorned Seal of Ascension (random LBRS trash drop). Gems are not guaranteed.", q = { 4742 }, why = "The UBRS door key. Without a Seal of Ascension in the group, nobody gets into Upper Blackrock Spire.", walk = { { "Talk to Scarshield Infiltrator (inside Blackrock Spire) and accept: Seal of Ascension.", "a", { 4742 } }, { "Seal of Ascension: Find the three gemstones of command: The Gemstone of Smolderthorn, Gemstone of Spirestone, and Gemstone of Bloodaxe. Return them, along with the Unadorned Seal of Ascension, to Vaelan.  Where: get Gemstone of Spirestone from Highlord Omokk (inside Blackrock Spire); get Gemstone of Smolderthorn from War Master Voone (inside Blackrock Spire); get Gemstone of Bloodaxe from Overlord Wyrmthalak (inside Blackrock Spire); get Unadorned Seal of Ascension from Scarshield Grunt or Scarshield Sentry or Scarshield Acolyte (inside Blackrock Spire).", "d", { 4742 } }, { "Go to Scarshield Infiltrator (inside Blackrock Spire) and turn in: Seal of Ascension.", "t", { 4742 } } } },
    { id = "brs2", tag = "XP", title = "LBRS quest sweep", text = "Mother's Milk (let Mother Smolderweb poison you, then reach Ragged John at Flame Crest before it wears off), En-Ay-Es-Tee-Why (spider eggs), Urok Doomhowl (from Warosh inside), Bijou: Bijou's Belongings first, then Message to Maxwell, then Maxwell's Mission (kill Voone, Omokk and Wyrmthalak). General Drakkisath's Command drops from Overlord Wyrmthalak and starts the Drakkisath quests.", q = { 4866, 4862, 4867, 5001, 5002, 5081, 5089 }, why = "All of these finish in one LBRS clear you need anyway for the UBRS key.", walk = { { "Talk to Warosh (inside Blackrock Spire) and accept: Urok Doomhowl.", "a", { 4867 } }, { "Talk to Bijou (inside Blackrock Spire) and accept: Bijou's Belongings.", "a", { 5001 } }, { "Loot General Drakkisath's Command (it drops in the area or the dungeon) and right-click it to start: General Drakkisath's Command.", "a", { 5089 } }, { "Mother's Milk: In the heart of Blackrock Spire you will find Mother Smolderweb. Engage her and get her to poison you. Chances are good that you will have to kill her as well. Return to Ragged John when you are poisoned so that he can 'milk' you.  Where: talk to Ragged John (around Burning Steppes 65, 24).", "d", { 4866 } }, { "En-Ay-Es-Tee-Why: Travel to Blackrock Spire and collect 15 Spire Spider Eggs for Kibler.  Where: get Spire Spider Egg from Spire Spider Egg objects (inside Blackrock Spire).", "d", { 4862 } }, { "Urok Doomhowl: Read Warosh's Scroll. Bring Warosh's Mojo to Warosh.  Where: get Warosh's Mojo from Urok Doomhowl (inside Blackrock Spire).", "d", { 4867 } }, { "Bijou's Belongings: Find Bijou's Belongings and return them to her. Good luck!  Where: get Bijou's Belongings from Bijou's Belongings objects (inside Blackrock Spire).", "d", { 5001 } }, { "General Drakkisath's Command: Take General Drakkisath's Command to Marshal Maxwell in Burning Steppes.", "d", { 5089 } }, { "Go to Ragged John (Burning Steppes 65, 24) and turn in: Mother's Milk.", "t", { 4866 } }, { "Go to Kibler (Burning Steppes 66, 22) and turn in: En-Ay-Es-Tee-Why.", "t", { 4862 } }, { "Go to Marshal Maxwell (Burning Steppes 85, 69) and turn in: General Drakkisath's Command.", "t", { 5089 } }, { "Go to Warosh (inside Blackrock Spire) and turn in: Urok Doomhowl.", "t", { 4867 } }, { "Go to Bijou (inside Blackrock Spire) and turn in: Bijou's Belongings.", "t", { 5001 } }, { "Talk to Bijou (inside Blackrock Spire) and accept: Message to Maxwell.", "a", { 5002 } }, { "Message to Maxwell: Travel to the Burning Steppes and give Bijou's Information to Marshal Maxwell.", "d", { 5002 } }, { "Go to Marshal Maxwell (Burning Steppes 85, 69) and turn in: Message to Maxwell.", "t", { 5002 } }, { "Talk to Marshal Maxwell (Burning Steppes 85, 69) and accept: Maxwell's Mission.", "a", { 5081 } }, { "Maxwell's Mission: Travel to Blackrock Spire and destroy War Master Voone, Highlord Omokk, and Overlord Wyrmthalak. Return to Marshal Maxwell when the job is done.  Where: kill War Master Voone (inside Blackrock Spire); kill Highlord Omokk (inside Blackrock Spire); kill Overlord Wyrmthalak (inside Blackrock Spire).", "d", { 5081 } }, { "Go to Marshal Maxwell (Burning Steppes 85, 69) and turn in: Maxwell's Mission.", "t", { 5081 } } } },
    { id = "brs3", tag = "XP", title = "The Final Tablets (if you have the Mosh'aru chain)", text = "You finished The God Hakkar, so Prospector Ironboot (Tanaris 66.9, 24.0) has The Lost Tablets of Mosh'aru (tablets at Zul'Mashar, northeast Eastern Plaguelands) and then The Final Tablets (LBRS). 15,500 XP if you pass Tanaris for the T0.5 errands anyway.", q = { 5065, 4788 }, at = { 1446, 66.9, 24.0, "Prospector Ironboot" }, why = "You already have The Lost Tablets of Mosh'aru in your log: one stop at Zul'Mashar (Eastern Plaguelands) and one LBRS run.", walk = { { "Talk to Prospector Ironboot (Tanaris 67, 24) and accept: The Lost Tablets of Mosh'aru.", "a", { 5065 } }, { "The Lost Tablets of Mosh'aru: Bring the Third and Fourth Mosh'aru Tablets to Prospector Ironboot in Tanaris.  Where: get Third Mosh'aru Tablet from Third Mosh'aru Tablet objects (Eastern Plaguelands 63, 8); get Fourth Mosh'aru Tablet from Fourth Mosh'aru Tablet objects (Eastern Plaguelands 64, 10).", "d", { 5065 } }, { "Go to Prospector Ironboot (Tanaris 67, 24) and turn in: The Lost Tablets of Mosh'aru.", "t", { 5065 } }, { "Talk to Prospector Ironboot (Tanaris 67, 24) and accept: The Final Tablets.", "a", { 4788 } }, { "The Final Tablets: Bring the Fifth and Sixth Mosh'aru Tablets to Prospector Ironboot in Tanaris.  Where: get Fifth Mosh'aru Tablet from Fifth Mosh'aru Tablet objects (inside Blackrock Spire); get Sixth Mosh'aru Tablet from Sixth Mosh'aru Tablet objects (inside Blackrock Spire).", "d", { 4788 } }, { "Go to Prospector Ironboot (Tanaris 67, 24) and turn in: The Final Tablets.", "t", { 4788 } } } },
    { id = "brs4", tag = "KEY", title = "Seal of Ascension part 2: Emberstrife", text = "Vaelan (Scarshield Infiltrator) gives Vaelan's Gift and the Orb of Draconic Energy. In the Wyrmbog, Dustwallow Marsh (southeast, south of Onyxia's Lair), bring Emberstrife to ~10%, drop the Unforged Seal, mind-control him with the Orb and breathe on the seal. Return to Vaelan. Only one Seal per UBRS group is needed.", q = { 4743 }, where = "Emberstrife, the Wyrmbog, Dustwallow Marsh", warn = "ConquestCapped says the final Seal item is missing from Forever's game data and Blizzard hasn't said if the door still needs it. Get one anyway, or group with someone who has it.", why = "Second half of the UBRS key.", walk = { { "Talk to Scarshield Infiltrator (inside Blackrock Spire) and accept: Seal of Ascension.", "a", { 4743 } }, { "Seal of Ascension: Travel to the Wyrmbog in Dustwallow Marsh. Find the ancient drake, Emberstrife and beat him without mercy until his will is broken.  Where: get Forged Seal of Ascension from Forged Seal of Ascension objects (Dustwallow Marsh 56, 88).", "d", { 4743 } }, { "Go to Scarshield Infiltrator (inside Blackrock Spire) and turn in: Seal of Ascension.", "t", { 4743 } } } },
    { id = "brs5", tag = "ATTUNE", title = "UBRS run: Drakefire Amulet and the Drakkisath quests", text = "Kill General Drakkisath, loot the Blood of the Black Dragon Champion, and turn in Drakefire Amulet at Haleh (Winterspring 54.6, 51.2). Also General Drakkisath's Demise (Maxwell), Egg Freezing / Egg Collection (Rookery), Doomrigger's Clasp, Pip Quickwit, At Your Service! (Pip inside UBRS sends you to Malyfous Darkhammer in Everlook), The Matron Protectorate (Awbee), Put Her Down (Halycon), Kibler's Exotic Pets (worg pup).", q = { 4701, 4729, 6502, 5102, 4734, 4735, 4764, 5047, 5160 }, at = { 1452, 54.6, 51.2, "Haleh" }, also = "Givers away from this spot: Egg Collection (Tinkee Steamboil, Burning Steppes 65.2, 24.0).", why = "Finishes your Onyxia attunement (Drakefire Amulet) and turns in most of your Spire quests.", walk = { { "Talk to Marshal Maxwell (Burning Steppes 85, 69) and accept: General Drakkisath's Demise.", "a", { 5102 } }, { "Talk to Pip Quickwit (inside Blackrock Spire) and accept: Pip Quickwit, At Your Service!.", "a", { 5047 } }, { "Talk to Awbee (inside Blackrock Spire) and accept: The Matron Protectorate.", "a", { 5160 } }, { "Put Her Down: Travel to Blackrock Spire and destroy the source of the worg menace. As you left Helendis, he shouted a name: Halycon. It is what the orcs refer to in regards to the worg.  Where: kill Halycon (inside Blackrock Spire).", "d", { 4701 } }, { "Kibler's Exotic Pets: Travel to Blackrock Spire and find Bloodaxe Worg Pups. Use the cage to carry the ferocious little beasts. Bring back a Caged Worg Pup to Kibler.  Where: get Caged Worg Pup (the quest text above says how).", "d", { 4729 } }, { "Drakefire Amulet: You must retrieve the Blood of the Black Dragon Champion from General Drakkisath. Drakkisath can be found in his throne room behind the Halls of Ascension in Blackrock Spire.  Where: get Blood of the Black Dragon Champion from General Drakkisath (inside Blackrock Spire).", "d", { 6502 } }, { "General Drakkisath's Demise: Travel to Blackrock Spire and destroy General Drakkisath. Return to Marshal Maxwell when the job is done.  Where: kill General Drakkisath (inside Blackrock Spire).", "d", { 5102 } }, { "Egg Freezing: Use the Eggscilloscope Prototype on an egg in the Rookery.  Where: click Rookery Egg (inside Blackrock Spire).", "d", { 4734 } }, { "Doomrigger's Clasp: Bring Doomrigger's Clasp to Mayara Brightwing in the Burning Steppes.  Where: get Doomrigger's Clasp from Doomrigger's Coffer objects (inside Blackrock Spire).", "d", { 4764 } }, { "Pip Quickwit, At Your Service!: Talk to Malyfous Darkhammer in Everlook.", "d", { 5047 } }, { "The Matron Protectorate: Travel to Winterspring and find Haleh. Give her Awbee's scale.", "d", { 5160 } }, { "Go to Tinkee Steamboil (Burning Steppes 65, 24) and turn in: Egg Freezing.", "t", { 4734 } }, { "Go to Kibler (Burning Steppes 66, 22) and turn in: Kibler's Exotic Pets.", "t", { 4729 } }, { "Go to Marshal Maxwell (Burning Steppes 85, 69) and turn in: General Drakkisath's Demise.", "t", { 5102 } }, { "Go to Mayara Brightwing (Burning Steppes 85, 69) and turn in: Doomrigger's Clasp.", "t", { 4764 } }, { "Go to Helendis Riverhorn (Burning Steppes 86, 69) and turn in: Put Her Down.", "t", { 4701 } }, { "Go to Haleh (Winterspring 55, 51) and turn in: Drakefire Amulet, The Matron Protectorate.", "t", { 6502, 5160 } }, { "Go to Malyfous Darkhammer (Winterspring 61, 39) and turn in: Pip Quickwit, At Your Service!.", "t", { 5047 } }, { "Talk to Tinkee Steamboil (Burning Steppes 65, 24) and accept: Egg Collection.", "a", { 4735 } }, { "Egg Collection: Bring 8 Collected Dragon Eggs and the Collectronic Module to Tinkee Steamboil at Flame Crest in the Burning Steppes.  Where: click Rookery Egg (inside Blackrock Spire).", "d", { 4735 } }, { "Go to Tinkee Steamboil (Burning Steppes 65, 24) and turn in: Egg Collection.", "t", { 4735 } } }, dropped = { 5127 } },
    { id = "brs6", tag = "BIS", title = "Blackrock Spire drops", text = "Spaulders of Valor (Warchief Rend), Breastplate of Valor (Drakkisath), Handcrafted Mastersmith Leggings (Goraluk Anvilcrack), Bracers of Valor (LBRS/UBRS trash). Keep every Valor piece: they upgrade to Tier 0.5 Heroism.", why = "The Valor pieces are your pre-raid set and the base for Tier 0.5." },
    { id = "brs7", tag = "XP", title = "After UBRS turn-ins", text = "Delivery to Ridgewell (Count Remington Ridgewell, Stormwind 76.9, 47.8) then back to Mayara. Leonid Barthalomew from Tinkee leads to Betina and Dawn's Gambit (Scholomance).", q = { 4765, 4766, 5522 }, why = "Follow-ups that open the Scholomance quests (Dawn's Gambit).", walk = { { "Talk to Mayara Brightwing (Burning Steppes 85, 69) and accept: Delivery to Ridgewell.", "a", { 4765 } }, { "Talk to Count Remington Ridgewell (Stormwind 77, 48) and accept: Mayara Brightwing.", "a", { 4766 } }, { "Talk to Tinkee Steamboil (Burning Steppes 65, 24) and accept: Leonid Barthalomew.", "a", { 5522 } }, { "Delivery to Ridgewell: Bring Ridgewell's Crate to Remington Ridgewell in Stormwind.", "d", { 4765 } }, { "Mayara Brightwing: Speak with Mayara Brightwing in the Burning Steppes.", "d", { 4766 } }, { "Leonid Barthalomew: Bring the Frozen Eggs to Leonid Barthalomew in the Eastern Plaguelands.", "d", { 5522 } }, { "Go to Mayara Brightwing (Burning Steppes 85, 69) and turn in: Mayara Brightwing.", "t", { 4766 } }, { "Go to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and turn in: Leonid Barthalomew.", "t", { 5522 } }, { "Go to Count Remington Ridgewell (Stormwind 77, 48) and turn in: Delivery to Ridgewell.", "t", { 4765 } } } },
    { id = "brs8", tag = "RAID", title = "Blackhand's Command (optional, BWL not open)", text = "The note drops in UBRS (Scarshield Quartermaster area). It is the Blackwing Lair attunement, but BWL is not open in Forever.", q = { 7761 }, names = { [7761] = "Blackhand's Command" }, warn = "Blackwing Lair is not open in Forever (Questie lists the quest in an unreleased phase); no date announced.", why = "Blackwing Lair attunement for later; not open yet." },
  } },
  { title = "Scholomance and Stratholme", lvl = "58-59", lead = "Pick everything up at Chillwind Camp (WPL 43, 84), Caer Darrow (70, 74) and Light's Hope Chapel (EPL 72, 49), then alternate the two dungeons. Forever redrew the Eastern Plaguelands map, so Light's Hope is at 72, 49 now, not 81, 59 as older guides say.", steps = {
    { id = "sc1", tag = "KEY", title = "Scholomance key: Scholomance and Skeletal Fragments", text = "You already did Clear the Way and All Along the Watchtowers. Commander Ashlam Valorfist (42.7, 84.0) gives Scholomance, then Alchemist Arbington: collect 15 Skeletal Fragments from skeletons in Andorhal and Sorrow Hill.", q = { 5533, 5537 }, at = { 1422, 42.7, 84.0, "Commander Ashlam Valorfist" }, why = "Scholomance needs the Skeleton Key; this is part 1.", walk = { { "Talk to Commander Ashlam Valorfist (Western Plaguelands 43, 84) and accept: Scholomance.", "a", { 5533 } }, { "Scholomance: Speak with Alchemist Arbington at Chillwind Point, Western Plaguelands.", "d", { 5533 } }, { "Go to Alchemist Arbington (Western Plaguelands 43, 84) and turn in: Scholomance.", "t", { 5533 } }, { "Talk to Alchemist Arbington (Western Plaguelands 43, 84) and accept: Skeletal Fragments.", "a", { 5537 } }, { "Skeletal Fragments: Bring 15 Skeletal Fragments to Alchemist Arbington at Chillwind Point, Western Plaguelands.  Where: get Skeletal Fragments from Skeletal Flayer or Skeletal Sorcerer (Western Plaguelands 39, 57) or Skeletal Terror (Western Plaguelands 47, 51).", "d", { 5537 } }, { "Go to Alchemist Arbington (Western Plaguelands 43, 84) and turn in: Skeletal Fragments.", "t", { 5537 } } } },
    { id = "sc2", tag = "KEY", title = "Scholomance key: Mold Rhymes With... and Fire Plume Forged", text = "Krinkle Goodsteel in Gadgetzan (51.5, 28.8) makes the mold (Classic fee was 15g; not confirmed for Forever). Bring 2 Thorium Bars to the lava lake on Fire Plume Ridge, Un'Goro (stand at the edge around 48, 48; climb from the north bridge ~52, 42).", q = { 5538, 5801 }, at = { 1446, 51.5, 28.8, "Krinkle Goodsteel" }, also = "Givers away from this spot: Mold Rhymes With... (Alchemist Arbington, Western Plaguelands 42.7, 83.8).", why = "Key part 2: the mold.", walk = { { "Talk to Alchemist Arbington (Western Plaguelands 43, 84) and accept: Mold Rhymes With....", "a", { 5538 } }, { "Mold Rhymes With...: Bring the Imbued Skeletal Fragments and 15 gold coins to Krinkle Goodsteel in Gadgetzan.", "d", { 5538 } }, { "Go to Krinkle Goodsteel (Tanaris 51, 29) and turn in: Mold Rhymes With....", "t", { 5538 } }, { "Talk to Krinkle Goodsteel (Tanaris 51, 29) and accept: Fire Plume Forged.", "a", { 5801 } }, { "Fire Plume Forged: Take the Skeleton Key Mold and 2 Thorium Bars to the top of Fire Plume Ridge in Un'Goro Crater. Use the Skeleton Key Mold by the lava lake to forge the Unfinished Skeleton Key.  Where: get Unfinished Skeleton Key from Fire Plume Ridge Lava Lake objects (Un'Goro Crater 49, 47).", "d", { 5801 } }, { "Go to Alchemist Arbington (Western Plaguelands 43, 84) and turn in: Fire Plume Forged.", "t", { 5801 } } } },
    { id = "sc3", tag = "KEY", title = "Scholomance key: Araj's Scarab and The Key to Scholomance", text = "Kill Araj the Summoner (level 61 elite, center of Andorhal) for his scarab, then Alchemist Arbington gives the Skeleton Key.", q = { 5803, 5505 }, names = { [5803] = "Araj's Scarab" }, at = { 1422, 42.7, 83.8, "Alchemist Arbington" }, why = "Key part 3, and The Key to Scholomance is 9,950 XP by itself.", walk = { { "Talk to Alchemist Arbington (Western Plaguelands 43, 84) and accept: Araj's Scarab.", "a", { 5803 } }, { "Araj's Scarab: Destroy Araj the Summoner and bring Araj's Scarab to Alchemist Arbington at Chillwind Point, Western Plaguelands.  Where: get Araj's Scarab from Araj's Phylactery objects (Western Plaguelands 45, 69).", "d", { 5803 } }, { "Go to Alchemist Arbington (Western Plaguelands 43, 84) and turn in: Araj's Scarab.", "t", { 5803 } }, { "Talk to Alchemist Arbington (Western Plaguelands 43, 84) and accept: The Key to Scholomance.", "a", { 5505 } }, { "The Key to Scholomance.", "d", { 5505 } }, { "Go to Alchemist Arbington (Western Plaguelands 43, 84) and turn in: The Key to Scholomance.", "t", { 5505 } } } },
    { id = "sc4", tag = "XP", title = "Scholomance quest pickups", text = "Weldon Barov (Chillwind 43.5, 83.7): Barov Family Fortune. Eva Sarkhoff (Caer Darrow 70.2, 73.7): Doctor Theolen Krastinov, then Krastinov's Bag of Horrors, then Kirtonos the Herald. Magistrate Marduke (70.6, 74.1): the Ras Frostwhisper chain (Human, Dying, Menethil's Gift via Light's Hope, Soulbound Keepsake, The Lich).", q = { 5343, 5382 }, at = { 1422, 70.2, 73.7, "Eva Sarkhoff" }, why = "Every Scholomance quest giver is here, including the Ras Frostwhisper line.", pickup = true, walk = { { "Talk to Weldon Barov (Western Plaguelands 43, 84) and accept: Barov Family Fortune.", "a", { 5343 } }, { "Talk to Eva Sarkhoff (Western Plaguelands 70, 74) and accept: Doctor Theolen Krastinov, the Butcher.", "a", { 5382 } } } },
    { id = "lh1", tag = "XP", title = "Light's Hope Chapel pickups (EPL 72, 49)", text = "Betina Bigglezink (71.7, 49.9): Plagued Hatchlings (Scholo), The Flesh Does Not Lie then The Active Agent (Strat), Dawn's Gambit once Leonid sends you. Smokey LaRue (70.9, 48.4): The Great Ezra Grimm (Forever renamed it from The Great Fras Siabi). Leonid (71.9, 48.3): Houses of the Holy. Duke Zverenhoff (71.6, 50.1): The Archivist. Caretaker Alen (69.9, 53.7): The Restless Souls (then Egan at 11.4, 26.6).", q = { 5529, 5212, 5531, 4771, 5214, 5243, 5251, 5281, 5282 }, at = { 1423, 71.7, 49.9, "Betina Bigglezink" }, why = "Most Stratholme and Scholomance quests start from this one camp.", pickup = true, walk = { { "Talk to Betina Bigglezink (Eastern Plaguelands 72, 50) and accept: Plagued Hatchlings, The Flesh Does Not Lie.", "a", { 5529, 5212 } }, { "Talk to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and accept: Betina Bigglezink, Houses of the Holy.", "a", { 5531, 5243 } }, { "Talk to Smokey LaRue (Eastern Plaguelands 71, 48) and accept: The Great Ezra Grimm.", "a", { 5214 } }, { "Talk to Duke Nicholas Zverenhoff (Eastern Plaguelands 72, 50) and accept: The Archivist.", "a", { 5251 } }, { "Talk to Caretaker Alen (Eastern Plaguelands 70, 54) and accept: The Restless Souls.", "a", { 5281 } }, { "Betina Bigglezink: Bring the Frozen Eggs to Betina Bigglezink.", "d", { 5531 } }, { "The Restless Souls: Find Egan. You only know that he was last seen around Stratholme.", "d", { 5281 } }, { "Go to Egan (Eastern Plaguelands 11, 27) and turn in: The Restless Souls.", "t", { 5281 } }, { "Go to Betina Bigglezink (Eastern Plaguelands 72, 50) and turn in: Betina Bigglezink.", "t", { 5531 } }, { "Talk to Betina Bigglezink (Eastern Plaguelands 72, 50) and accept: Dawn's Gambit.", "a", { 4771 } }, { "Talk to Egan (Eastern Plaguelands 11, 27) and accept: The Restless Souls.", "a", { 5282 } } } },
    { id = "lh2", tag = "XP", title = "Of Love and Family", text = "You finished the Tirion chain step before it, so Artist Renfray (WPL 65.8, 75.4, Caer Darrow) has it: get the painting in Stratholme Live, turn in at Tirion Fordring (EPL 5.2, 35.6).", q = { 5848 }, at = { 1422, 65.8, 75.4, "Artist Renfray" }, why = "You already have it in your log; 6,600 XP for a painting you pass in Stratholme Live.", walk = { { "Talk to Artist Renfray (Western Plaguelands 66, 75) and accept: Of Love and Family.", "a", { 5848 } } } },
    { id = "sc5", tag = "BIS", title = "Scholomance runs: Valor drops", text = "Kirtonos (Boots of Valor) needs the Blood of Innocents from inside to summon him. Darkmaster Gandling drops Helm of Valor (level 57). Deathbone gear (Gauntlets, Sabatons) are the backups.", q = { 5529, 4771, 5343, 5344, 5382, 5515, 5384, 5461, 5462, 5463, 5464, 5465, 5466 }, why = "Helm and Boots of Valor drop here; you need Valor pieces for Tier 0.5.", walk = { { "Plagued Hatchlings: Kill 20 Plagued Hatchlings, then return to Betina Bigglezink at the Light's Hope Chapel.  Where: kill Plagued Hatchling (inside Scholomance).", "d", { 5529 } }, { "Dawn's Gambit: Place Dawn's Gambit in the Viewing Room of the Scholomance. Defeat Vectus, then return to Betina Bigglezink.  Where: kill Vectus (inside Scholomance); Place Dawn's Gambit (inside Scholomance).", "d", { 4771 } }, { "Barov Family Fortune: Venture to the Scholomance and recover the Barov family fortune. Four deeds make up this fortune: The Deed to Caer Darrow; The Deed to Brill; The Deed to Tarren Mill; and The Deed to Southshore. Return to Weldon Barov when you have completed this task.  Where: get The Deed to Brill from The Deed to Brill objects (inside Scholomance); get The Deed to Caer Darrow from The Deed to Caer Darrow objects (inside Scholomance); get The Deed to Southshore from The Deed to Southshore objects (inside Scholomance); get The Deed to Tarren Mill from The Deed to Tarren Mill objects (inside Scholomance).", "d", { 5343 } }, { "Doctor Theolen Krastinov, the Butcher: Find Doctor Theolen Krastinov inside the Scholomance. Destroy him, then burn the Remains of Eva Sarkhoff and the Remains of Lucien Sarkhoff. Return to Eva Sarkhoff when the task is complete.  Where: kill Doctor Theolen Krastinov (inside Scholomance); click Remains of Eva Sarkhoff (inside Scholomance); click Remains of Lucien Sarkhoff (inside Scholomance).", "d", { 5382 } }, { "Go to Betina Bigglezink (Eastern Plaguelands 72, 50) and turn in: Plagued Hatchlings, Dawn's Gambit.", "t", { 5529, 4771 } }, { "Go to Weldon Barov (Western Plaguelands 43, 84) and turn in: Barov Family Fortune.", "t", { 5343 } }, { "Go to Eva Sarkhoff (Western Plaguelands 70, 74) and turn in: Doctor Theolen Krastinov, the Butcher.", "t", { 5382 } }, { "Talk to Weldon Barov (Western Plaguelands 43, 84) and accept: The Last Barov.", "a", { 5344 } }, { "Talk to Eva Sarkhoff (Western Plaguelands 70, 74) and accept: Krastinov's Bag of Horrors.", "a", { 5515 } }, { "The Last Barov: Travel to the Bulwark - Horde territory - and assassinate Alexi Barov. Take his head and return to Weldon Barov.  Where: get Head of Alexi Barov from Alexi Barov.", "d", { 5344 } }, { "Krastinov's Bag of Horrors: Locate Jandice Barov in the Scholomance and destroy her. From her corpse recover Krastinov's Bag of Horrors. Return the bag to Eva Sarkhoff.  Where: get Krastinov's Bag of Horrors from Jandice Barov (inside Scholomance).", "d", { 5515 } }, { "Go to Weldon Barov (Western Plaguelands 43, 84) and turn in: The Last Barov.", "t", { 5344 } }, { "Go to Eva Sarkhoff (Western Plaguelands 70, 74) and turn in: Krastinov's Bag of Horrors.", "t", { 5515 } }, { "Talk to Eva Sarkhoff (Western Plaguelands 70, 74) and accept: Kirtonos the Herald.", "a", { 5384 } }, { "Kirtonos the Herald: Return to the Scholomance with the Blood of Innocents. Find the porch and place the Blood of Innocents in the brazier. Kirtonos will come to feast upon your soul.  Where: kill Kirtonos the Herald (inside Scholomance).", "d", { 5384 } }, { "Go to Eva Sarkhoff (Western Plaguelands 70, 74) and turn in: Kirtonos the Herald.", "t", { 5384 } }, { "Talk to Magistrate Marduke (Western Plaguelands 71, 74) and accept: The Human, Ras Frostwhisper.", "a", { 5461 } }, { "The Human, Ras Frostwhisper: Travel to the Arathi Highlands, to the ruins of Stromgarde. Search Stromgarde for a Keepsake of Remembrance. If you find such an item, return with it to Magistrate Marduke.  Where: get Keepsake of Remembrance from Keepsake of Remembrance objects.", "d", { 5461 } }, { "Go to Magistrate Marduke (Western Plaguelands 71, 74) and turn in: The Human, Ras Frostwhisper.", "t", { 5461 } }, { "Talk to Magistrate Marduke (Western Plaguelands 71, 74) and accept: The Dying, Ras Frostwhisper.", "a", { 5462 } }, { "The Dying, Ras Frostwhisper: Travel to Light's Hope in Eastern Plaguelands and seek out Leonid Barthalomew the Revered. Show him the Keepsake of Remembrance and tell him all that you have discovered.", "d", { 5462 } }, { "Go to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and turn in: The Dying, Ras Frostwhisper.", "t", { 5462 } }, { "Talk to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and accept: Menethil's Gift.", "a", { 5463 } }, { "Menethil's Gift: Travel to Stratholme and find Menethil's Gift. Place the Keepsake of Remembrance upon the unholy ground.", "d", { 5463 } }, { "Turn in Menethil's Gift at Menethil's Gift.", "t", { 5463 } }, { "Click Menethil's Gift (inside Stratholme) to start: Menethil's Gift.", "a", { 5464 } }, { "Menethil's Gift: Take the Soulbound Keepsake to Leonid Barthalomew in Eastern Plaguelands.", "d", { 5464 } }, { "Go to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and turn in: Menethil's Gift.", "t", { 5464 } }, { "Talk to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and accept: Soulbound Keepsake.", "a", { 5465 } }, { "Soulbound Keepsake: Return to Magistrate Marduke in Caer Darrow. Show him the Soulbound Keepsake.", "d", { 5465 } }, { "Go to Magistrate Marduke (Western Plaguelands 71, 74) and turn in: Soulbound Keepsake.", "t", { 5465 } }, { "Talk to Magistrate Marduke (Western Plaguelands 71, 74) and accept: The Lich, Ras Frostwhisper.", "a", { 5466 } }, { "The Lich, Ras Frostwhisper: Find Ras Frostwhisper in the Scholomance. When you have found him, use the Soulbound Keepsake on his undead visage. Should you succeed in reverting him to a mortal, strike him down and recover the Human Head of Ras Frostwhisper. Take the head back to Magistrate Marduke.  Where: get Human Head of Ras Frostwhisper from Ras Frostwhisper (inside Scholomance).", "d", { 5466 } }, { "Go to Magistrate Marduke (Western Plaguelands 71, 74) and turn in: The Lich, Ras Frostwhisper.", "t", { 5466 } } } },
    { id = "st1", tag = "BIS", title = "Stratholme Live and Undead: Valor drops", text = "Live: The Great Ezra Grimm (Forever renamed it from The Great Fras Siabi), Houses of the Holy, The Archivist chain, Of Love and Family, Aurius: The Medallion of Faith (loot the medallion from the chest in the Scarlet Bastion, give it to Aurius) then Aurius' Reckoning. Undead: The Flesh Does Not Lie, The Active Agent, The Restless Souls. Ramstein drops Gauntlets of Valor, Baron Rivendare Legplates of Valor; Belt of Valor from trash.", q = { 5214, 5243, 5251, 5262, 5263, 5848, 5122, 5125, 5212, 5213, 5282 }, why = "Gauntlets, Legplates and Belt of Valor drop here.", walk = { { "Talk to Aurius (inside Stratholme) and accept: The Medallion of Faith.", "a", { 5122 } }, { "The Great Ezra Grimm: Find Ezra Grimm's smoke shop in Stratholme and recover a box of Grimm's Premium Tobacco. Return to Smokey LaRue when the job is done.  Where: get Grimm's Premium Tobacco from Ezra Grimm (inside Stratholme).", "d", { 5214 } }, { "Houses of the Holy: Travel to Stratholme, in the north. Search the supply crates that litter the city and recover 5 Stratholme Holy Water. Return to Leonid Barthalomew the Revered when you have collected enough of the blessed fluid.  Where: get Stratholme Holy Water from Supply Crate objects (inside Stratholme) or Stratholme Supply Crate objects (inside Stratholme).", "d", { 5243 } }, { "The Archivist: Travel to Stratholme and find Archivist Galford of the Scarlet Crusade. Destroy him and burn down the Scarlet Archive.  Where: kill Archivist Galford (inside Stratholme); click Scarlet Archive (inside Stratholme).", "d", { 5251 } }, { "Of Love and Family: Travel to Stratholme, in the northern part of the Plaguelands. It is in the Scarlet Bastion that you will find the painting 'Of Love and Family,' hidden behind another painting depicting the twin moons of our world.  Where: get Of Love and Family from Unfinished Painting objects (inside Stratholme).", "d", { 5848 } }, { "The Medallion of Faith.  Where: get Medallion of Faith from Malor's Strongbox objects (inside Stratholme).", "d", { 5122 } }, { "The Flesh Does Not Lie: Recover 10 Plagued Flesh Samples from Stratholme and return them to Betina Bigglezink. You suspect that any creature in Stratholme would have said flesh sample.  Where: get Plagued Flesh Sample from Ravaged Cadaver (inside Stratholme) or Mangled Cadaver (inside Stratholme) or Plague Ghoul (inside Stratholme).", "d", { 5212 } }, { "The Restless Souls: Use Egan's Blaster on the ghostly and spectral citizens of Stratholme. When the restless souls break free from their ghostly shells, use the blaster again - freedom will be theirs!  Where: kill Restless Soul (inside Stratholme).", "d", { 5282 } }, { "Go to Egan (Eastern Plaguelands 11, 27) and turn in: The Restless Souls.", "t", { 5282 } }, { "Go to Tirion Fordring (Eastern Plaguelands 5, 36) and turn in: Of Love and Family.", "t", { 5848 } }, { "Go to Smokey LaRue (Eastern Plaguelands 71, 48) and turn in: The Great Ezra Grimm.", "t", { 5214 } }, { "Go to Leonid Barthalomew the Revered (Eastern Plaguelands 72, 48) and turn in: Houses of the Holy.", "t", { 5243 } }, { "Go to Duke Nicholas Zverenhoff (Eastern Plaguelands 72, 50) and turn in: The Archivist.", "t", { 5251 } }, { "Go to Betina Bigglezink (Eastern Plaguelands 72, 50) and turn in: The Flesh Does Not Lie.", "t", { 5212 } }, { "Go to Aurius (inside Stratholme) and turn in: The Medallion of Faith.", "t", { 5122 } }, { "Loot Head of Balnazzar (it drops in the area or the dungeon) and right-click it to start: The Truth Comes Crashing Down.", "a", { 5262 } }, { "Talk to Aurius (inside Stratholme) and accept: Aurius' Reckoning.", "a", { 5125 } }, { "Talk to Betina Bigglezink (Eastern Plaguelands 72, 50) and accept: The Active Agent.", "a", { 5213 } }, { "The Truth Comes Crashing Down: Take the Head of Balnazzar to Duke Nicholas Zverenhoff in the Eastern Plaguelands.", "d", { 5262 } }, { "Aurius' Reckoning.", "d", { 5125 } }, { "The Active Agent: Travel to Stratholme and search the ziggurats. Find and return new Scourge Data to Betina Bigglezink.  Where: get Scourge Data from Scourge Data objects (inside Stratholme).", "d", { 5213 } }, { "Go to Duke Nicholas Zverenhoff (Eastern Plaguelands 72, 50) and turn in: The Truth Comes Crashing Down.", "t", { 5262 } }, { "Go to Betina Bigglezink (Eastern Plaguelands 72, 50) and turn in: The Active Agent.", "t", { 5213 } }, { "Go to Aurius (inside Stratholme) and turn in: Aurius' Reckoning.", "t", { 5125 } }, { "Talk to Duke Nicholas Zverenhoff (Eastern Plaguelands 72, 50) and accept: Above and Beyond.", "a", { 5263 } }, { "Above and Beyond: Venture to Stratholme and destroy Baron Rivendare. Take his head and return to Duke Nicholas Zverenhoff.  Where: get Head of Baron Rivendare from Baron Rivendare (inside Stratholme).", "d", { 5263 } }, { "Go to Duke Nicholas Zverenhoff (Eastern Plaguelands 72, 50) and turn in: Above and Beyond.", "t", { 5263 } } } },
    { id = "real", tag = "BIS", title = "Booty Bay: Show Me the Money!", text = "Once you loot a Tarnished Undermine Real (level 55+ dungeon bosses), turn it in at Pix Xizzix, Booty Bay (28.5, 75.9). Reals buy 4 BiS pieces at 60 (375 total).", q = { 83934 }, at = { 1434, 28.5, 75.9, "Pix Xizzix" }, warn = "Sources disagree: our quest data says 8,300 XP from level 55; Wowhead commenters say it gives a couple of gold and unlocks nothing, and that only newly looted Reals count.", why = "Undermine Reals buy four level 60 BiS pieces (cloak, belt, ring, trinket).", walk = { { "Talk to Pix Xizzix (Stranglethorn Vale 29, 76) and accept: Show Me the Money!.", "a", { 83934 } }, { "Show Me the Money!: Bring a Tarnished Undermine Real to Pix Xizzix in Booty Bay.  Where: get Tarnished Undermine Real from Darkmaster Gandling (inside Scholomance) or Azuregos (Azshara 53, 80) or Golem Lord Argelmach (inside Blackrock Depths) or Cannonball Stack objects (inside Stratholme) or Cache of the Firelord objects (inside Molten Core).", "d", { 83934 } }, { "Go to Pix Xizzix (Stranglethorn Vale 29, 76) and turn in: Show Me the Money!.", "t", { 83934 } } } },
  } },
  { title = "Dire Maul, Alterac Valley and Tier 0.5", lvl = "58-60", lead = "Dire Maul quests are about 100,000 XP; the Alterac Valley quests about 55,000 (see /aq av); the Tier 0.5 chain about 100,000 and your best gear.", steps = {
    { id = "dm1", tag = "XP", title = "Feathermoon and Feralas pickups", text = "Latronicus Moonspear (30.4, 46.2) gives Lethtendris's Web directly; the Feathermoon Stronghold breadcrumb is optional. Scholar Runethorn (31.7, 43.5): Elven Legends. Azj'Tordin (76.9, 37.4): Pusillin and the Elder Azj'Tordin.", q = { 7488, 7482, 7441 }, at = { 1444, 30.4, 46.2, "Latronicus Moonspear" }, why = "You already have Lethtendris's Web and Elven Legends:  waiting in Dire Maul.", pickup = true, walk = { { "Talk to Latronicus Moonspear (Feralas 30, 46) and accept: Lethtendris's Web.", "a", { 7488 } }, { "Talk to Scholar Runethorn (Feralas 32, 43) and accept: Elven Legends.", "a", { 7482 } }, { "Talk to Azj'Tordin (Feralas 77, 37) and accept: Pusillin and the Elder Azj'Tordin.", "a", { 7441 } } } },
    { id = "dm2", tag = "BIS", title = "Dire Maul East, West, North", text = "East: Pusillin drops the Crescent Key (opens West and North), Lethtendris, Zevrim (Satyr's Bow). North (Gordok): The Gordok Ogre Suit, Free Knot!, Unfinished Gordok Business, tribute run. West: The Madness Within, The Treasure of the Shen'dralar. Codex of Defense (warrior book, random drop in DM) turns in at the library for the Royal Seal of Eldre'Thalas (BiS trinket, level 60 quest).", q = { 7488, 7482, 7441, 5518, 5525, 7703, 7461, 7877, 7499 }, why = "Big quest XP plus the Royal Seal of Eldre'Thalas (BiS trinket) from Codex of Defense.", walk = { { "Talk to Knot Thimblejack and accept: The Gordok Ogre Suit, Free Knot!.", "a", { 5518, 5525 } }, { "Talk to Captain Kromcrush and accept: Unfinished Gordok Business.", "a", { 7703 } }, { "Talk to Shen'dralar Ancient and accept: The Madness Within.", "a", { 7461 } }, { "Loot Codex of Defense (it drops in the area or the dungeon) and right-click it to start: Codex of Defense.", "a", { 7499 } }, { "Lethtendris's Web: Bring Lethtendris' Web to Latronicus Moonspear at the Feathermoon Stronghold in Feralas.  Where: get Lethtendris's Web from Lethtendris.", "d", { 7488 } }, { "Elven Legends: Search Dire Maul for Telmius Dreamseeker. Report back to Scholar Runethorn at Feathermoon with whatever information that you may find.  Where: click Skeletal Remains of Telmius Dreamseeker.", "d", { 7482 } }, { "Pusillin and the Elder Azj'Tordin: Travel to Dire Maul and locate the Imp, Pusillin. Convince Pusillin to give you Azj'Tordin's Book of Incantations through any means necessary.  Where: get Book of Incantations from Pusillin.", "d", { 7441 } }, { "The Gordok Ogre Suit: Bring 4 Bolts of Runecloth, 8 Rugged Leather, 2 Rune Threads, and Ogre Tannin to Knot Thimblejack. He is currently chained inside the Gordok wing of Dire Maul.  Where: get Bolt of Runecloth from object objects; get Rugged Leather (the quest text above says how); get Rune Thread (the quest text above says how); get Ogre Tannin from Ogre Tannin Basket objects or Knot Thimblejack's Cache objects (inside Dire Maul).", "d", { 5518 } }, { "Free Knot!.  Where: get Gordok Shackle Key from Gordok Brute or Gordok Mage-Lord or Gordok Captain.", "d", { 5525 } }, { "Unfinished Gordok Business: Find the Gauntlet of Gordok Might and return it to Captain Kromcrush in Dire Maul.  Where: get Gauntlet of Gordok Might from The Prince's Chest objects.", "d", { 7703 } }, { "The Madness Within: You must destroy the guardians surrounding the 5 Pylons that power the Prison of Immol'thar. Once the Pylons have powered down, the force field surrounding Immol'thar will have dissipated.  Where: kill Immol'thar; kill Prince Tortheldrin.", "d", { 7461 } }, { "Codex of Defense: Return the book to its rightful owners.", "d", { 7499 } }, { "Go to Latronicus Moonspear (Feralas 30, 46) and turn in: Lethtendris's Web.", "t", { 7488 } }, { "Go to Scholar Runethorn (Feralas 32, 43) and turn in: Elven Legends.", "t", { 7482 } }, { "Go to Azj'Tordin (Feralas 77, 37) and turn in: Pusillin and the Elder Azj'Tordin.", "t", { 7441 } }, { "Go to Knot Thimblejack and turn in: The Gordok Ogre Suit, Free Knot!.", "t", { 5518, 5525 } }, { "Go to Captain Kromcrush and turn in: Unfinished Gordok Business.", "t", { 7703 } }, { "Go to Shen'dralar Ancient and turn in: The Madness Within.", "t", { 7461 } }, { "Go to Lorekeeper Kildrath and turn in: Codex of Defense.", "t", { 7499 } }, { "Talk to Shen'dralar Ancient and accept: The Treasure of the Shen'dralar.", "a", { 7877 } }, { "The Treasure of the Shen'dralar: Return to the Athenaeum and find the Treasure of the Shen'dralar. Claim your reward!", "d", { 7877 } }, { "Turn in The Treasure of the Shen'dralar at Treasure of the Shen'dralar.", "t", { 7877 } } } },
    { id = "av", tag = "XP", title = "Alterac Valley quests at 58 (/aq av)", text = "Pick up the Stormpike quests at the AV entrance and in Dun Baldar; each objective quest is 6,600 XP and The Battle of Alterac 9,950. Queue while you do Plaguelands quests. Exalted gets you The Immovable Object and Don Julio's Band (BiS).", why = "Each Alterac Valley quest is 6,600 XP and exalted Stormpike gives two BiS items." },
    { id = "t05a", tag = "BIS", title = "Tier 0.5 part 1: Deliana and Mux (Ironforge 43.6, 52.7; Gadgetzan)", text = "Deliana first offers An Earnest Proposition (Forever's warrior version): 15 Winterspring Blood Samples, 20 gold and a set of Bracers of Valor. Then A Supernatural Device sends you to Mux Manascrambler in Gadgetzan (52.5, 27.2): The Ectoplasmic Distiller, Hunting for Ectoplasm, A Portable Power Source, A Shifty Merchant, then Return to Deliana and Just Compensation (bring a Belt of Valor and Gauntlets of Valor).", q = { 84154, 8922, 8921, 8924, 8925, 8928, 8977, 84170 }, at = { 1455, 43.6, 52.7, "Deliana" }, why = "Tier 0.5 turns your Valor pieces into Heroism: the best pre-raid tank set.", walk = { { "Talk to Deliana (Ironforge 44, 53) and accept: An Earnest Proposition.", "a", { 84154 } }, { "An Earnest Proposition: Acquire 15 Winterspring Blood Samples and 20 gold and bring them along with a set of Bracers of Valor to Deliana in Ironforge.  Where: get Winterspring Blood Sample from Frostsaber Cub (Winterspring 50, 11) or Frostsaber (Winterspring 55, 15) or Frostsaber Stalker; get Bracers of Valor from Scarshield Legionnaire (inside Blackrock Spire) or Firebrand Grunt (inside Blackrock Spire) or Firebrand Legionnaire (inside Blackrock Spire).", "d", { 84154 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: An Earnest Proposition.", "t", { 84154 } }, { "Talk to Deliana (Ironforge 44, 53) and accept: A Supernatural Device.", "a", { 8922 } }, { "A Supernatural Device: Bring the Sealed Blood Container to Mux Manascrambler inside Gadgetzan in Tanaris.", "d", { 8922 } }, { "Go to Mux Manascrambler (Tanaris 52, 27) and turn in: A Supernatural Device.", "t", { 8922 } }, { "Talk to Mux Manascrambler (Tanaris 52, 27) and accept: The Ectoplasmic Distiller.", "a", { 8921 } }, { "The Ectoplasmic Distiller: Return to Mux Manascrambler in Gadgetzan with 1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash and 40 gold.  Where: get Delicate Arcanite Converter (the quest text above says how); get Greater Eternal Essence (the quest text above says how); get Stonescale Oil (the quest text above says how); get Volcanic Ash from Volcanic Ash objects.", "d", { 8921 } }, { "Go to Mux Manascrambler (Tanaris 52, 27) and turn in: The Ectoplasmic Distiller.", "t", { 8921 } }, { "Talk to Mux Manascrambler (Tanaris 52, 27) and accept: Hunting for Ectoplasm.", "a", { 8924 } }, { "Hunting for Ectoplasm: Use the Ectoplasmic Distiller near incorporeal undead to collect 12 Scorched Ectoplasms in Silithus, 12 Frozen Ectoplasms in Winterspring and 12 Stable Ectoplasms in the Eastern Plaguelands. Bring them along with the Ectoplasmic Distiller back to Mux Manascrambler in Gadgetzan.  Where: get Scorched Ectoplasm from Tortured Druid (Silithus 63, 53) or Tortured Sentinel (Silithus 63, 53); get Frozen Ectoplasm from Suffering Highborne (Winterspring 53, 43) or Anguished Highborne (Winterspring 53, 44); get Stable Ectoplasm from Unseen Servant (Eastern Plaguelands 53, 56) or Eyeless Watcher (Eastern Plaguelands 60, 36) or Torn Screamer (Eastern Plaguelands 24, 24).", "d", { 8924 } }, { "Go to Mux Manascrambler (Tanaris 52, 27) and turn in: Hunting for Ectoplasm.", "t", { 8924 } }, { "Talk to Mux Manascrambler (Tanaris 52, 27) and accept: A Portable Power Source.", "a", { 8925 } }, { "A Portable Power Source: Find Magma Lord Bokk in the Burning Steppes, obtain his Magma Core and bring it to Mux Manascrambler in Gadgetzan.  Where: get Magma Core from Magma Lord Bokk (Burning Steppes 35, 58).", "d", { 8925 } }, { "Go to Mux Manascrambler (Tanaris 52, 27) and turn in: A Portable Power Source.", "t", { 8925 } }, { "Talk to Mux Manascrambler (Tanaris 52, 27) and accept: A Shifty Merchant.", "a", { 8928 } }, { "A Shifty Merchant: Search for an imp inside a cave at the entrance of Darkwhisper Gorge in southern Winterspring, purchase a Fel Elemental Rod and return to Mux Manascrambler in Gadgetzan.  Where: get Fel Elemental Rod (the quest text above says how).", "d", { 8928 } }, { "Go to Mux Manascrambler (Tanaris 52, 27) and turn in: A Shifty Merchant.", "t", { 8928 } }, { "Talk to Mux Manascrambler (Tanaris 52, 27) and accept: Return to Deliana.", "a", { 8977 } }, { "Return to Deliana: Bring the Extra-Dimensional Ghost Revealer to Deliana in Ironforge.", "d", { 8977 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: Return to Deliana.", "t", { 8977 } }, { "Talk to Deliana (Ironforge 44, 53) and accept: Just Compensation.", "a", { 84170 } }, { "Just Compensation: Bring a Belt of Valor and a set of Gauntlets of Valor to Deliana in Ironforge.  Where: get Belt of Valor from Smolderthorn Berserker (inside Blackrock Spire) or Patchwork Horror (inside Stratholme) or Bile Spewer (inside Stratholme); get Gauntlets of Valor from Ramstein the Gorger (inside Stratholme).", "d", { 84170 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: Just Compensation.", "t", { 84170 } } } },
    { id = "t05b", tag = "BIS", title = "Tier 0.5 part 2: Anthion and the 45-minute Baron", text = "In Search of Anthion (Anthion Harmon, EPL 26.1, 11.3, outside Stratholme), Dead Man's Plea (kill Baron Rivendare within 45 minutes to save Ysida), Proof of Life, Anthion's Strange Request, then Falrin Treeshaper in Dire Maul (Anthion's Old Friend, Falrin's Vendetta, The Instigator's Enchantment), The Challenge (BRD arena), then Anthion gives Anthion's Parting Words (warrior version): bring Boots, Legplates and Spaulders of Valor to Deliana.", q = { 8929, 8945, 8946, 8947, 8948, 8949, 8950, 9015, 84186 }, at = { 1423, 26.1, 11.3, "Anthion Harmon" }, why = "Tier 0.5 part 2: unlocks the Heroism upgrades for legs and boots.", walk = { { "Talk to Deliana (Ironforge 44, 53) and accept: In Search of Anthion.", "a", { 8929 } }, { "In Search of Anthion: Use the Extra-Dimensional Ghost Revealer at the entrance to Stratholme and speak with the ghost of Anthion Harmon.", "d", { 8929 } }, { "Go to Anthion Harmon (Eastern Plaguelands 26, 11) and turn in: In Search of Anthion.", "t", { 8929 } }, { "Talk to Anthion Harmon (Eastern Plaguelands 26, 11) and accept: Dead Man's Plea.", "a", { 8945 } }, { "Dead Man's Plea: Go into Stratholme and rescue Ysida Harmon from Baron Rivendare.  Where: kill Ysida Harmon (inside Stratholme).", "d", { 8945 } }, { "Go to Ysida Harmon (inside Stratholme) and turn in: Dead Man's Plea.", "t", { 8945 } }, { "Talk to Ysida Harmon (inside Stratholme) and accept: Proof of Life.", "a", { 8946 } }, { "Proof of Life: Bring Ysida's Locket to Anthion Harmon in Eastern Plaguelands.", "d", { 8946 } }, { "Go to Anthion Harmon (Eastern Plaguelands 26, 11) and turn in: Proof of Life.", "t", { 8946 } }, { "Talk to Anthion Harmon (Eastern Plaguelands 26, 11) and accept: Anthion's Strange Request.", "a", { 8947 } }, { "Anthion's Strange Request: Bring 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth and 4 Cured Rugged Hides to Anthion Harmon in the Eastern Plaguelands.  Where: get Dark Iron Bar (the quest text above says how); get Enchanted Leather (the quest text above says how); get Mooncloth (the quest text above says how); get Cured Rugged Hide (the quest text above says how).", "d", { 8947 } }, { "Go to Anthion Harmon (Eastern Plaguelands 26, 11) and turn in: Anthion's Strange Request.", "t", { 8947 } }, { "Talk to Anthion Harmon (Eastern Plaguelands 26, 11) and accept: Anthion's Old Friend.", "a", { 8948 } }, { "Anthion's Old Friend: Take the incomplete Banner of Provocation to Falrin Treeshaper at the library in Dire Maul.", "d", { 8948 } }, { "Go to Falrin Treeshaper and turn in: Anthion's Old Friend.", "t", { 8948 } }, { "Talk to Falrin Treeshaper and accept: Falrin's Vendetta.", "a", { 8949 } }, { "Falrin's Vendetta: Collect 25 Ogre Warbeads from Ogres inside Dire Maul or Blackrock Spire and return to Falrin Treeshaper inside the Athenaeum in Dire Maul.  Where: get Ogre Warbeads from Highlord Omokk (inside Blackrock Spire) or Spirestone Battle Mage (inside Blackrock Spire) or Spirestone Mystic (inside Blackrock Spire).", "d", { 8949 } }, { "Go to Falrin Treeshaper and turn in: Falrin's Vendetta.", "t", { 8949 } }, { "Talk to Falrin Treeshaper and accept: The Instigator's Enchantment.", "a", { 8950 } }, { "The Instigator's Enchantment: Bring the following to Falrin Treeshaper inside Dire Maul: 1 Jeering Spectre's Essence, 4 Dark Runes and 8 Large Brilliant Shards.  Where: get Jeering Spectre's Essence from Eldreth Sorcerer or Eldreth Apparition or Eldreth Spirit; get Dark Rune from Scholomance Necromancer (inside Scholomance) or Lady Illucia Barov (inside Scholomance) or Instructor Malicia (inside Scholomance); get Large Brilliant Shard (the quest text above says how).", "d", { 8950 } }, { "Go to Falrin Treeshaper and turn in: The Instigator's Enchantment.", "t", { 8950 } }, { "Talk to Falrin Treeshaper and accept: The Challenge.", "a", { 9015 } }, { "The Challenge: Travel to the Ring of the Law in Blackrock Depths and place the Banner of Provocation in its center as you are sentenced by High Justice Grimstone. Slay Theldren and his gladiators and return to Anthion Harmon in the Eastern Plaguelands with the first piece of Lord Valthalak's amulet.  Where: kill Theldren (inside Blackrock Depths); get Top Piece of Lord Valthalak's Amulet from Theldren (inside Blackrock Depths).", "d", { 9015 } }, { "Go to Anthion Harmon (Eastern Plaguelands 26, 11) and turn in: The Challenge.", "t", { 9015 } }, { "Talk to Anthion Harmon (Eastern Plaguelands 26, 11) and accept: Anthion's Parting Words.", "a", { 84186 } }, { "Anthion's Parting Words: Return to Deliana in Ironforge with a set of Boots of Valor, Legplates of Valor and Spaulders of Valor.  Where: get Boots of Valor from Kirtonos the Herald (inside Scholomance); get Legplates of Valor from Baron Rivendare (inside Stratholme); get Spaulders of Valor from Warchief Rend Blackhand (inside Blackrock Spire).", "d", { 84186 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: Anthion's Parting Words.", "t", { 84186 } } } },
    { id = "t05c", tag = "BIS", title = "Tier 0.5 part 3: Bodley and Lord Valthalak", text = "Bodley's Unfortunate Fate (Deliana sends you; you need Mux's Extra-Dimensional Ghost Revealer to see Bodley in Blackrock Mountain), Three Kings of Flame (Incendius, Theldren, Pyroguard Emberseer), Components of Importance and the Left Piece (warrior version: UBRS), I See Alcaz Island In Your Future..., More Components of Importance and the Right Piece (warrior version: Dire Maul), Final Preparations, Mea Culpa, Lord Valthalak (summon him in UBRS, full group), Return to Bodley, Back to the Beginning, and Saving the Best for Last at Deliana.", q = { 8960, 8961, 8962, 8966, 8970, 8985, 8990, 8994, 8995, 8996, 8997, 84202 }, where = "Bodley, Blackrock Mountain", why = "Tier 0.5 part 3: Lord Valthalak and the Heroism chest, helm and shoulders.", walk = { { "Talk to Mokvar and accept: Bodley's Unfortunate Fate.", "a", { 8960 } }, { "Bodley's Unfortunate Fate: Travel to Blackrock Mountain and use the Extra-Dimensional Ghost Revealer to find Bodley near Blackrock Spire.", "d", { 8960 } }, { "Go to Bodley and turn in: Bodley's Unfortunate Fate.", "t", { 8960 } }, { "Talk to Bodley and accept: Three Kings of Flame.", "a", { 8961 } }, { "Three Kings of Flame: Gather the Incendicite of Incendius, the Ember of Emberseer and the Ash of Asharell, along with a Hallowed Brazier, and return them to Bodley inside Blackrock Mountain.  Where: get Incendicite of Incendius from Lord Incendius (inside Blackrock Depths); get Ember of Emberseer from Pyroguard Emberseer (inside Blackrock Spire); get Ash of Asharell from Executor Asharell (Burning Steppes 73, 68); get Hallowed Brazier (the quest text above says how).", "d", { 8961 } }, { "Go to Bodley and turn in: Three Kings of Flame.", "t", { 8961 } }, { "Talk to Bodley and accept: Components of Importance.", "a", { 8962 } }, { "Components of Importance: Acquire Druidical Remains and return them to Bodley inside Blackrock Mountain.  Where: get Druidical Remains from Hive'Regal Ambusher (Silithus 61, 85) or Hive'Regal Burrower (Silithus 60, 80) or Hive'Regal Spitfire (Silithus 58, 83).", "d", { 8962 } }, { "Go to Bodley and turn in: Components of Importance.", "t", { 8962 } }, { "Talk to Bodley and accept: The Left Piece of Lord Valthalak's Amulet.", "a", { 8966 } }, { "The Left Piece of Lord Valthalak's Amulet: Use the Brazier of Beckoning to summon forth the spirit of Mor Grayhoof and slay him. Return to Bodley inside Blackrock Mountain with the Left Piece of Lord Valthalak's Amulet and the Brazier of Beckoning.  Where: kill Mor Grayhoof (inside Blackrock Spire); get Left Piece of Lord Valthalak's Amulet from Mor Grayhoof (inside Blackrock Spire) or Isalien or Jarien (inside Stratholme).", "d", { 8966 } }, { "Go to Bodley and turn in: The Left Piece of Lord Valthalak's Amulet.", "t", { 8966 } }, { "Talk to Bodley and accept: I See Alcaz Island In Your Future....", "a", { 8970 } }, { "I See Alcaz Island In Your Future...: Gather 20 Bloodkelp from the Strashaz naga and then return to Bodley inside Blackrock Mountain.  Where: get Bloodkelp from Strashaz Warrior (Dustwallow Marsh 75, 18) or Strashaz Serpent Guard (Dustwallow Marsh 75, 18) or Strashaz Myrmidon (Dustwallow Marsh 77, 18) or Basket of Bloodkelp objects (Dustwallow Marsh 76, 20).", "d", { 8970 } }, { "Go to Bodley and turn in: I See Alcaz Island In Your Future....", "t", { 8970 } }, { "Talk to Bodley and accept: More Components of Importance.", "a", { 8985 } }, { "More Components of Importance: Acquire a Starbreeze Village Relic and return it to Bodley inside Blackrock Mountain.  Where: get Starbreeze Village Relic from Frostmaul Giant (Winterspring 63, 69) or Frostmaul Preserver (Winterspring 62, 69) or Hailspite.", "d", { 8985 } }, { "Go to Bodley and turn in: More Components of Importance.", "t", { 8985 } }, { "Talk to Bodley and accept: The Right Piece of Lord Valthalak's Amulet.", "a", { 8990 } }, { "The Right Piece of Lord Valthalak's Amulet: Use the Brazier of Beckoning to summon forth the spirit of Isalien and slay her. Return to Bodley inside Blackrock Mountain with the recombined Lord Valthalak's Amulet and the Brazier of Beckoning.  Where: kill Isalien; get Lord Valthalak's Amulet (the quest text above says how).", "d", { 8990 } }, { "Go to Bodley and turn in: The Right Piece of Lord Valthalak's Amulet.", "t", { 8990 } }, { "Talk to Bodley and accept: Final Preparations.", "a", { 8994 } }, { "Final Preparations: Gather 40 Blackrock Bracers and acquire a Flask of Supreme Power. Return them to Bodley inside Blackrock Mountain.  Where: get Blackrock Bracer from Scarshield Sentry or Scarshield Acolyte (inside Blackrock Spire) or Scarshield Legionnaire (inside Blackrock Spire); get Flask of Supreme Power (the quest text above says how).", "d", { 8994 } }, { "Go to Bodley and turn in: Final Preparations.", "t", { 8994 } }, { "Talk to Bodley and accept: Mea Culpa, Lord Valthalak.", "a", { 8995 } }, { "Mea Culpa, Lord Valthalak: Use the Brazier of Beckoning to summon Lord Valthalak. Dispatch him, and use Lord Valthalak's Amulet on the corpse. Then, return Lord Valthalak's Amulet to the Spirit of Lord Valthalak.  Where: kill Lord Valthalak (inside Blackrock Spire); get Lord Valthalak's Amulet (the quest text above says how).", "d", { 8995 } }, { "Go to Spirit of Lord Valthalak (inside Blackrock Spire) and turn in: Mea Culpa, Lord Valthalak.", "t", { 8995 } }, { "Talk to Spirit of Lord Valthalak (inside Blackrock Spire) and accept: Return to Bodley.", "a", { 8996 } }, { "Return to Bodley: Return to Bodley inside Blackrock Mountain and give him the Brazier of Beckoning.  Where: get Brazier of Beckoning (the quest text above says how).", "d", { 8996 } }, { "Go to Bodley and turn in: Return to Bodley.", "t", { 8996 } }, { "Talk to Bodley and accept: Back to the Beginning.", "a", { 8997 } }, { "Back to the Beginning: Speak with Deliana at The High Seat in Ironforge.", "d", { 8997 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: Back to the Beginning.", "t", { 8997 } }, { "Talk to Deliana (Ironforge 44, 53) and accept: Saving the Best for Last.", "a", { 84202 } }, { "Saving the Best for Last: Give Deliana your Helm of Valor and Breastplate of Valor.  Where: get Helm of Valor from Darkmaster Gandling (inside Scholomance); get Breastplate of Valor from General Drakkisath (inside Blackrock Spire).", "d", { 84202 } }, { "Go to Deliana (Ironforge 44, 53) and turn in: Saving the Best for Last.", "t", { 84202 } } } },
  } },
  { title = "Level 60: raids and weeklies", lvl = "60", lead = "Three raids opened on Dec 9, 2026: Onyxia's Lair (attunement needed), Hyjal Summit (none) and Barrow Deeps (none to enter; a brooch for the last wing).", steps = {
    { id = "r1", tag = "RAID", title = "Onyxia's Lair", text = "Carry the Drakefire Amulet (bags are enough, it doesn't need to be worn). Each character needs its own; there is no Chipped Drakefire shortcut in Forever. Entrance: Wyrmbog, Dustwallow Marsh. BiS: Helm of Wrath, Eskhandar's Collar, Ring of Binding, Vis'kag.", where = "Wyrmbog, Dustwallow Marsh", why = "Onyxia drops Helm of Wrath (T2 helm) and is a weekly raid you can already enter.", walk = { { "Go to Wyrmbog, Dustwallow Marsh.", "g", {  } } } },
    { id = "r2", tag = "RAID", title = "Barrow Deeps (10 players)", text = "No attunement. The first five bosses each drop a Brooch of the Wardens shard; combine them into a Corrupted Gemstone, which starts Secret of the Barrow Deeps (Thera Duskwhisper, Winterspring). The reforged brooch opens the Vord'anaar Prison wing and needs reputation with The Watchers (Eyes of the Watchers in Hyjal helps). Entrances: Mount Hyjal, Winterspring, Blackmaw Hold.", where = "Mount Hyjal, Winterspring or Blackmaw Hold entrance", warn = "No source states the Watchers standing needed, or whether one brooch covers the whole group.", why = "10-player raid open now; the Watchers brooch opens its last wing.", walk = { { "Go to Mount Hyjal, Winterspring or Blackmaw Hold entrance.", "g", {  } } } },
    { id = "r3", tag = "RAID", title = "Hyjal Summit (20 players)", text = "No attunement. Entrance at the Summit of Eternity near Nordrassil.", why = "20-player raid open now, no attunement." },
    { id = "r4", tag = "XP", title = "Weekly: Samy in Booty Bay", text = "At 60, Samy in Booty Bay has a weekly dungeon quest that takes a Tarnished Undermine Real; players report 20-100 gold.", why = "Weekly gold for Reals you don't need." },
    { id = "r5", tag = "BIS", title = "Spend Undermine Reals (Pix Xizzix)", text = "Stalwart Cloak 75, Valiant's Waistguard 100, Cutthroat's Signet 75, Adaptive Combat Assistant 125 Reals (all level 60). Full list in AskAH's Guide tab (Prot BiS).", why = "The four Real items are BiS until raid gear replaces them." },
  } },
}

-- Per-quest facts from Forever's QuestieDB (v1.1.12, Dec 9): name, required level, quest level,
-- givers {npcId, name, uiMap, x, y} (npcId 0 = item/object), prerequisites any-of / all-of.
R.QI = {
  [3783] = { name = "Are We There, Yeti?", req = 52, lvl = 56, why = "", what = "Collect 10 Thick Yeti Furs for Umi Rumplesnicker in Everlook.", enders = { { 10305, "Umi Rumplesnicker", 1452, 60.9, 37.6 } }, givers = { { 10305, "Umi Rumplesnicker", 1452, 60.9, 37.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4201] = { name = "The Love Potion", req = 50, lvl = 54, why = "You have Nagmara's Vial: fill it at Golakka crater in Un'Goro, plus 4 Gromsblood and 10 Giant Silver Veins.", what = "Bring 4 Gromsblood, 10 Giant Silver Veins and Nagmara's Filled Vial to Mistress Nagmara in Blackrock Depths.", enders = { { 9500, "Mistress Nagmara", 0, 0, 0 } }, givers = { { 9500, "Mistress Nagmara", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4282] = { name = "A Shred of Hope", req = 50, lvl = 58, why = "Onyxia step 6. Your log shows it complete: just talk to Marshal Windsor in the BRD prison. Unlocks Jail Break!.", what = "Return Marshal Windsor's Lost Information.", enders = { { 9023, "Marshal Windsor", 0, 0, 0 } }, givers = { { 9023, "Marshal Windsor", 0, 0, 0 } }, pany = { 4264 }, pall = {  }, pnames = { [4264] = "A Crumpled Up Note" } },
  [4286] = { name = "The Good Stuff", req = 50, lvl = 56, why = "You carry 18 of the 20 Dark Iron Fanny Packs.", what = "Travel to Blackrock Depths and recover 20 Dark Iron Fanny Packs. Return to Oralius when you have completed this task. You assume that the Dark Iron dwarves inside Blackrock Depths carry these 'fanny pack' contraptions.", enders = { { 9177, "Oralius", 1428, 84.6, 68.7 } }, givers = { { 9177, "Oralius", 1428, 84.6, 68.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4322] = { name = "Jail Break!", req = 50, lvl = 58, why = "Onyxia step 7. Unlocks Stormwind Rendezvous.", what = "Help Marshal Windsor get his gear back and free his friends. Return to Marshal Maxwell if you succeed.", enders = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, givers = { { 9023, "Marshal Windsor", 0, 0, 0 } }, pany = { 4282 }, pall = {  }, pnames = { [4282] = "A Shred of Hope" } },
  [4362] = { name = "The Fate of the Kingdom", req = 50, lvl = 59, why = "Starts Moira's chain (Ironfoe from the same boss). Unlocks The Princess's Surprise.", what = "Return to Blackrock Depths and rescue Princess Moira Bronzebeard from the evil clutches of Emperor Dagran Thaurissan.", enders = { { 8929, "Princess Moira Bronzebeard", 0, 0, 0 } }, givers = { { 2784, "King Magni Bronzebeard", 1455, 39.1, 56.2 } }, pany = { 4361 }, pall = {  }, pnames = { [4361] = "The Bearer of Bad News" } },
  [4363] = { name = "The Princess's Surprise", req = 50, lvl = 59, why = "", what = "Return to Ironforge and speak with King Magni Bronzebeard.", enders = { { 2784, "King Magni Bronzebeard", 1455, 39.1, 56.2 } }, givers = { { 8929, "Princess Moira Bronzebeard", 0, 0, 0 } }, pany = { 4362 }, pall = {  }, pnames = { [4362] = "The Fate of the Kingdom" } },
  [4701] = { name = "Put Her Down", req = 55, lvl = 59, why = "", what = "Travel to Blackrock Spire and destroy the source of the worg menace. As you left Helendis, he shouted a name: Halycon. It is what the orcs refer to in regards to the worg.", enders = { { 9562, "Helendis Riverhorn", 1428, 85.8, 69.0 } }, givers = { { 9562, "Helendis Riverhorn", 1428, 85.8, 69.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4729] = { name = "Kibler's Exotic Pets", req = 55, lvl = 59, why = "You already have the Empty Worg Pup Cage: catch the pup in UBRS. Reward is a pet plus XP.", what = "Travel to Blackrock Spire and find Bloodaxe Worg Pups. Use the cage to carry the ferocious little beasts. Bring back a Caged Worg Pup to Kibler.", enders = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, givers = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4734] = { name = "Egg Freezing", req = 57, lvl = 60, why = "Unlocks Egg Collection.", what = "Use the Eggscilloscope Prototype on an egg in the Rookery.", enders = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4810 }, pall = {  }, pnames = { [4810] = "Return to Tinkee" } },
  [4735] = { name = "Egg Collection", req = 57, lvl = 60, why = "Unlocks Leonid Barthalomew.", what = "Bring 8 Collected Dragon Eggs and the Collectronic Module to Tinkee Steamboil at Flame Crest in the Burning Steppes.", enders = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4734 }, pall = {  }, pnames = { [4734] = "Egg Freezing" } },
  [4742] = { name = "Seal of Ascension", req = 57, lvl = 60, why = "UBRS key, part 1. Unlocks Seal of Ascension.", what = "Find the three gemstones of command: The Gemstone of Smolderthorn, Gemstone of Spirestone, and Gemstone of Bloodaxe. Return them, along with the Unadorned Seal of Ascension, to Vaelan.", enders = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, givers = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4743] = { name = "Seal of Ascension", req = 57, lvl = 60, why = "UBRS key, part 2.", what = "Travel to the Wyrmbog in Dustwallow Marsh. Find the ancient drake, Emberstrife and beat him without mercy until his will is broken.", enders = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, givers = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, pany = { 4742 }, pall = {  }, pnames = { [4742] = "Seal of Ascension" } },
  [4764] = { name = "Doomrigger's Clasp", req = 57, lvl = 60, why = "Unlocks Delivery to Ridgewell.", what = "Bring Doomrigger's Clasp to Mayara Brightwing in the Burning Steppes.", enders = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, givers = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4765] = { name = "Delivery to Ridgewell", req = 57, lvl = 60, why = "", what = "Bring Ridgewell's Crate to Remington Ridgewell in Stormwind.", enders = { { 2285, "Count Remington Ridgewell", 1453, 76.9, 47.8 } }, givers = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, pany = { 4764 }, pall = {  }, pnames = { [4764] = "Doomrigger's Clasp" } },
  [4766] = { name = "Mayara Brightwing", req = 57, lvl = 60, why = "", what = "Speak with Mayara Brightwing in the Burning Steppes.", enders = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, givers = { { 2285, "Count Remington Ridgewell", 1453, 76.9, 47.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4771] = { name = "Dawn's Gambit", req = 57, lvl = 60, why = "", what = "Place Dawn's Gambit in the Viewing Room of the Scholomance. Defeat Vectus, then return to Betina Bigglezink.", enders = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = { 5531 }, pall = {  }, pnames = { [5531] = "Betina Bigglezink" } },
  [4788] = { name = "The Final Tablets", req = 40, lvl = 58, why = "", what = "Bring the Fifth and Sixth Mosh'aru Tablets to Prospector Ironboot in Tanaris.", enders = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, givers = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, pany = { 5065 }, pall = {  }, pnames = { [5065] = "The Lost Tablets of Mosh'aru" } },
  [4808] = { name = "Felnok Steelspring", req = 50, lvl = 54, why = "Unlocks Chillwind Horns.", what = "Give Tinkee's Letter to Felnok Steelspring.", enders = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4726 }, pall = {  }, pnames = { [4726] = "Broodling Essence" } },
  [4809] = { name = "Chillwind Horns", req = 50, lvl = 54, why = "Unlocks Return to Tinkee.", what = "Bring 8 Uncracked Chillwind Horns to Felnok Steelspring.", enders = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, givers = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, pany = { 4808 }, pall = {  }, pnames = { [4808] = "Felnok Steelspring" } },
  [4810] = { name = "Return to Tinkee", req = 50, lvl = 54, why = "Unlocks Egg Freezing.", what = "Bring Felnok's Package to Tinkee Steamboil in the Burning Steppes.", enders = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, givers = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, pany = { 4809 }, pall = {  }, pnames = { [4809] = "Chillwind Horns" } },
  [4862] = { name = "En-Ay-Es-Tee-Why", req = 55, lvl = 59, why = "", what = "Travel to Blackrock Spire and collect 15 Spire Spider Eggs for Kibler.", enders = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, givers = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4866] = { name = "Mother's Milk", req = 55, lvl = 60, why = "", what = "In the heart of Blackrock Spire you will find Mother Smolderweb. Engage her and get her to poison you. Chances are good that you will have to kill her as well. Return to Ragged John when you are poisoned so that he can 'milk' you.", enders = { { 9563, "Ragged John", 1428, 65.0, 23.8 } }, givers = { { 9563, "Ragged John", 1428, 65.0, 23.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4867] = { name = "Urok Doomhowl", req = 55, lvl = 60, why = "", what = "Read Warosh's Scroll. Bring Warosh's Mojo to Warosh.", enders = { { 10799, "Warosh", 0, 0, 0 } }, givers = { { 10799, "Warosh", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5001] = { name = "Bijou's Belongings", req = 55, lvl = 59, why = "Unlocks Message to Maxwell.", what = "Find Bijou's Belongings and return them to her. Good luck!", enders = { { 10257, "Bijou", 0, 0, 0 } }, givers = { { 10257, "Bijou", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5002] = { name = "Message to Maxwell", req = 55, lvl = 59, why = "Unlocks Maxwell's Mission.", what = "Travel to the Burning Steppes and give Bijou's Information to Marshal Maxwell.", enders = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, givers = { { 10257, "Bijou", 0, 0, 0 } }, pany = { 5001 }, pall = {  }, pnames = { [5001] = "Bijou's Belongings" } },
  [5047] = { name = "Pip Quickwit, At Your Service!", req = 55, lvl = 60, why = "", what = "Talk to Malyfous Darkhammer in Everlook.", enders = { { 10637, "Malyfous Darkhammer", 1452, 61.0, 38.8 } }, givers = { { 10776, "Pip Quickwit", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5065] = { name = "The Lost Tablets of Mosh'aru", req = 40, lvl = 58, why = "Unlocks The Final Tablets.", what = "Bring the Third and Fourth Mosh'aru Tablets to Prospector Ironboot in Tanaris.", enders = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, givers = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, pany = { 3528 }, pall = {  }, pnames = { [3528] = "The God Hakkar" } },
  [5081] = { name = "Maxwell's Mission", req = 55, lvl = 60, why = "", what = "Travel to Blackrock Spire and destroy War Master Voone, Highlord Omokk, and Overlord Wyrmthalak. Return to Marshal Maxwell when the job is done.", enders = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 5002 }, pall = {  }, pnames = { [5002] = "Message to Maxwell" } },
  [5089] = { name = "General Drakkisath's Command", req = 55, lvl = 60, why = "Unlocks General Drakkisath's Demise.", what = "Take General Drakkisath's Command to Marshal Maxwell in Burning Steppes.", enders = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, givers = { { 0, "item 12780" } }, pany = {  }, pall = {  }, pnames = {  } },
  [5102] = { name = "General Drakkisath's Demise", req = 55, lvl = 60, why = "", what = "Travel to Blackrock Spire and destroy General Drakkisath. Return to Marshal Maxwell when the job is done.", enders = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 5089 }, pall = {  }, pnames = { [5089] = "General Drakkisath's Command" } },
  [5122] = { name = "The Medallion of Faith", req = 55, lvl = 60, why = "Unlocks Aurius' Reckoning.", what = "", enders = { { 10917, "Aurius", 0, 0, 0 } }, givers = { { 10917, "Aurius", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5125] = { name = "Aurius' Reckoning", req = 55, lvl = 60, why = "", what = "", enders = { { 10917, "Aurius", 0, 0, 0 } }, givers = { { 10917, "Aurius", 0, 0, 0 } }, pany = { 5122 }, pall = {  }, pnames = { [5122] = "The Medallion of Faith" } },
  [5160] = { name = "The Matron Protectorate", req = 57, lvl = 60, why = "", what = "Travel to Winterspring and find Haleh. Give her Awbee's scale.", enders = { { 10929, "Haleh", 1452, 54.5, 51.2 } }, givers = { { 10740, "Awbee", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5212] = { name = "The Flesh Does Not Lie", req = 55, lvl = 60, why = "Unlocks The Active Agent.", what = "Recover 10 Plagued Flesh Samples from Stratholme and return them to Betina Bigglezink. You suspect that any creature in Stratholme would have said flesh sample.", enders = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5213] = { name = "The Active Agent", req = 55, lvl = 60, why = "", what = "Travel to Stratholme and search the ziggurats. Find and return new Scourge Data to Betina Bigglezink.", enders = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = { 5212 }, pall = {  }, pnames = { [5212] = "The Flesh Does Not Lie" } },
  [5214] = { name = "The Great Ezra Grimm", req = 55, lvl = 60, why = "", what = "Find Ezra Grimm's smoke shop in Stratholme and recover a box of Grimm's Premium Tobacco. Return to Smokey LaRue when the job is done.", enders = { { 11033, "Smokey LaRue", 1423, 70.9, 48.4 } }, givers = { { 11033, "Smokey LaRue", 1423, 70.9, 48.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5243] = { name = "Houses of the Holy", req = 55, lvl = 60, why = "", what = "Travel to Stratholme, in the north. Search the supply crates that litter the city and recover 5 Stratholme Holy Water. Return to Leonid Barthalomew the Revered when you have collected enough of the blessed fluid.", enders = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5251] = { name = "The Archivist", req = 55, lvl = 60, why = "Unlocks The Truth Comes Crashing Down.", what = "Travel to Stratholme and find Archivist Galford of the Scarlet Crusade. Destroy him and burn down the Scarlet Archive.", enders = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, givers = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5262] = { name = "The Truth Comes Crashing Down", req = 55, lvl = 60, why = "Unlocks Above and Beyond.", what = "Take the Head of Balnazzar to Duke Nicholas Zverenhoff in the Eastern Plaguelands.", enders = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, givers = { { 0, "item 13250" } }, pany = { 5251 }, pall = {  }, pnames = { [5251] = "The Archivist" } },
  [5263] = { name = "Above and Beyond", req = 55, lvl = 60, why = "", what = "Venture to Stratholme and destroy Baron Rivendare. Take his head and return to Duke Nicholas Zverenhoff.", enders = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, givers = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, pany = { 5262 }, pall = {  }, pnames = { [5262] = "The Truth Comes Crashing Down" } },
  [5281] = { name = "The Restless Souls", req = 55, lvl = 60, why = "Unlocks The Restless Souls.", what = "Find Egan. You only know that he was last seen around Stratholme.", enders = { { 11140, "Egan", 1423, 11.4, 26.6 } }, givers = { { 11038, "Caretaker Alen", 1423, 69.9, 53.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5282] = { name = "The Restless Souls", req = 55, lvl = 60, why = "", what = "Use Egan's Blaster on the ghostly and spectral citizens of Stratholme. When the restless souls break free from their ghostly shells, use the blaster again - freedom will be theirs!", enders = { { 11140, "Egan", 1423, 11.4, 26.6 } }, givers = { { 11140, "Egan", 1423, 11.4, 26.6 } }, pany = { 5281 }, pall = {  }, pnames = { [5281] = "The Restless Souls" } },
  [5343] = { name = "Barov Family Fortune", req = 52, lvl = 60, why = "Unlocks The Last Barov.", what = "Venture to the Scholomance and recover the Barov family fortune. Four deeds make up this fortune: The Deed to Caer Darrow; The Deed to Brill; The Deed to Tarren Mill; and The Deed to Southshore. Return to Weldon Barov when you have completed this task.", enders = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, givers = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5344] = { name = "The Last Barov", req = 52, lvl = 60, why = "", what = "Travel to the Bulwark - Horde territory - and assassinate Alexi Barov. Take his head and return to Weldon Barov.", enders = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, givers = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, pany = { 5343 }, pall = {  }, pnames = { [5343] = "Barov Family Fortune" } },
  [5382] = { name = "Doctor Theolen Krastinov, the Butcher", req = 55, lvl = 60, why = "Unlocks Krastinov's Bag of Horrors.", what = "Find Doctor Theolen Krastinov inside the Scholomance. Destroy him, then burn the Remains of Eva Sarkhoff and the Remains of Lucien Sarkhoff. Return to Eva Sarkhoff when the task is complete.", enders = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5384] = { name = "Kirtonos the Herald", req = 55, lvl = 60, why = "Unlocks The Human, Ras Frostwhisper.", what = "Return to the Scholomance with the Blood of Innocents. Find the porch and place the Blood of Innocents in the brazier. Kirtonos will come to feast upon your soul.", enders = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = { 5515 }, pall = {  }, pnames = { [5515] = "Krastinov's Bag of Horrors" } },
  [5461] = { name = "The Human, Ras Frostwhisper", req = 57, lvl = 60, why = "Unlocks The Dying, Ras Frostwhisper.", what = "Travel to the Arathi Highlands, to the ruins of Stromgarde. Search Stromgarde for a Keepsake of Remembrance. If you find such an item, return with it to Magistrate Marduke.", enders = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5384 }, pall = {  }, pnames = { [5384] = "Kirtonos the Herald" } },
  [5462] = { name = "The Dying, Ras Frostwhisper", req = 57, lvl = 60, why = "Unlocks Menethil's Gift.", what = "Travel to Light's Hope in Eastern Plaguelands and seek out Leonid Barthalomew the Revered. Show him the Keepsake of Remembrance and tell him all that you have discovered.", enders = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5461 }, pall = {  }, pnames = { [5461] = "The Human, Ras Frostwhisper" } },
  [5463] = { name = "Menethil's Gift", req = 57, lvl = 60, why = "Unlocks Menethil's Gift.", what = "Travel to Stratholme and find Menethil's Gift. Place the Keepsake of Remembrance upon the unholy ground.", enders = { { 0, "an object" } }, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5462 }, pall = {  }, pnames = { [5462] = "The Dying, Ras Frostwhisper" } },
  [5464] = { name = "Menethil's Gift", req = 57, lvl = 60, why = "Unlocks Soulbound Keepsake.", what = "Take the Soulbound Keepsake to Leonid Barthalomew in Eastern Plaguelands.", enders = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, givers = { { 0, "obj 176631" } }, pany = { 5463 }, pall = {  }, pnames = { [5463] = "Menethil's Gift" } },
  [5465] = { name = "Soulbound Keepsake", req = 57, lvl = 60, why = "Unlocks The Lich, Ras Frostwhisper.", what = "Return to Magistrate Marduke in Caer Darrow. Show him the Soulbound Keepsake.", enders = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5464 }, pall = {  }, pnames = { [5464] = "Menethil's Gift" } },
  [5466] = { name = "The Lich, Ras Frostwhisper", req = 57, lvl = 60, why = "", what = "Find Ras Frostwhisper in the Scholomance. When you have found him, use the Soulbound Keepsake on his undead visage. Should you succeed in reverting him to a mortal, strike him down and recover the Human Head of Ras Frostwhisper. Take the head back to Magistrate Marduke.", enders = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5465 }, pall = {  }, pnames = { [5465] = "Soulbound Keepsake" } },
  [5505] = { name = "The Key to Scholomance", req = 55, lvl = 60, why = "Gives the Skeleton Key that opens Scholomance.", what = "", enders = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5803 }, pall = {  }, pnames = { [5803] = "Araj's Scarab" } },
  [5515] = { name = "Krastinov's Bag of Horrors", req = 55, lvl = 60, why = "Unlocks Kirtonos the Herald.", what = "Locate Jandice Barov in the Scholomance and destroy her. From her corpse recover Krastinov's Bag of Horrors. Return the bag to Eva Sarkhoff.", enders = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = { 5382 }, pall = {  }, pnames = { [5382] = "Doctor Theolen Krastinov, the Butcher" } },
  [5518] = { name = "The Gordok Ogre Suit", req = 56, lvl = 60, why = "", what = "Bring 4 Bolts of Runecloth, 8 Rugged Leather, 2 Rune Threads, and Ogre Tannin to Knot Thimblejack. He is currently chained inside the Gordok wing of Dire Maul.", enders = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, givers = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5522] = { name = "Leonid Barthalomew", req = 57, lvl = 60, why = "Unlocks Betina Bigglezink.", what = "Bring the Frozen Eggs to Leonid Barthalomew in the Eastern Plaguelands.", enders = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4735 }, pall = {  }, pnames = { [4735] = "Egg Collection" } },
  [5525] = { name = "Free Knot!", req = 57, lvl = 60, why = "", what = "", enders = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, givers = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5529] = { name = "Plagued Hatchlings", req = 55, lvl = 58, why = "", what = "Kill 20 Plagued Hatchlings, then return to Betina Bigglezink at the Light's Hope Chapel.", enders = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5531] = { name = "Betina Bigglezink", req = 57, lvl = 60, why = "Unlocks Dawn's Gambit.", what = "Bring the Frozen Eggs to Betina Bigglezink.", enders = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5522 }, pall = {  }, pnames = { [5522] = "Leonid Barthalomew" } },
  [5533] = { name = "Scholomance", req = 55, lvl = 55, why = "Scholomance key chain. Unlocks Skeletal Fragments.", what = "Speak with Alchemist Arbington at Chillwind Point, Western Plaguelands.", enders = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, givers = { { 10838, "Commander Ashlam Valorfist", 1422, 42.7, 84.0 } }, pany = { 5097 }, pall = {  }, pnames = { [5097] = "All Along the Watchtowers" } },
  [5537] = { name = "Skeletal Fragments", req = 55, lvl = 57, why = "Scholomance key chain. Unlocks Mold Rhymes With....", what = "Bring 15 Skeletal Fragments to Alchemist Arbington at Chillwind Point, Western Plaguelands.", enders = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5533 }, pall = {  }, pnames = { [5533] = "Scholomance" } },
  [5538] = { name = "Mold Rhymes With...", req = 55, lvl = 57, why = "Scholomance key chain. Unlocks Fire Plume Forged.", what = "Bring the Imbued Skeletal Fragments and 15 gold coins to Krinkle Goodsteel in Gadgetzan.", enders = { { 5411, "Krinkle Goodsteel", 1446, 51.5, 28.8 } }, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5537 }, pall = {  }, pnames = { [5537] = "Skeletal Fragments" } },
  [5801] = { name = "Fire Plume Forged", req = 55, lvl = 57, why = "Scholomance key chain. Unlocks Araj's Scarab.", what = "Take the Skeleton Key Mold and 2 Thorium Bars to the top of Fire Plume Ridge in Un'Goro Crater. Use the Skeleton Key Mold by the lava lake to forge the Unfinished Skeleton Key.", enders = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, givers = { { 5411, "Krinkle Goodsteel", 1446, 51.5, 28.8 } }, pany = { 5538 }, pall = {  }, pnames = { [5538] = "Mold Rhymes With..." } },
  [5803] = { name = "Araj's Scarab", req = 55, lvl = 60, why = "Scholomance key chain. Unlocks The Key to Scholomance.", what = "Destroy Araj the Summoner and bring Araj's Scarab to Alchemist Arbington at Chillwind Point, Western Plaguelands.", enders = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5801 }, pall = {  }, pnames = { [5801] = "Fire Plume Forged" } },
  [5848] = { name = "Of Love and Family", req = 52, lvl = 60, why = "Already in your log.", what = "Travel to Stratholme, in the northern part of the Plaguelands. It is in the Scarlet Bastion that you will find the painting 'Of Love and Family,' hidden behind another painting depicting the twin moons of our world.", enders = { { 1855, "Tirion Fordring", 1423, 5.2, 35.6 } }, givers = { { 11936, "Artist Renfray", 1422, 65.8, 75.4 } }, pany = { 5846 }, pall = {  }, pnames = { [5846] = "Of Love and Family" } },
  [6402] = { name = "Stormwind Rendezvous", req = 50, lvl = 60, why = "Onyxia step 8. Unlocks The Great Masquerade.", what = "Travel to Stormwind City and venture to the city gates. Speak with Squire Rowe so that he may let Marshal Windsor know that you have arrived.", enders = { { 12580, "Reginald Windsor", 1453, 73.6, 91.0 } }, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 4322 }, pall = {  }, pnames = { [4322] = "Jail Break!" } },
  [6403] = { name = "The Great Masquerade", req = 50, lvl = 60, why = "Onyxia step 9. Unlocks The Dragon's Eye.", what = "Follow Reginald Windsor through Stormwind. Protect him from harm!", enders = { { 1748, "Highlord Bolvar Fordragon", 1453, 80.2, 38.4 } }, givers = { { 12580, "Reginald Windsor", 1453, 73.6, 91.0 } }, pany = { 6402 }, pall = {  }, pnames = { [6402] = "Stormwind Rendezvous" } },
  [6501] = { name = "The Dragon's Eye", req = 50, lvl = 60, why = "Onyxia step 10. Unlocks Drakefire Amulet.", what = "You must search the world for a being capable of restoring the power to the Fragment of the Dragon's Eye. The only information you possess about such a being is that they exist.", enders = { { 10929, "Haleh", 1452, 54.5, 51.2 } }, givers = { { 1748, "Highlord Bolvar Fordragon", 1453, 80.2, 38.4 } }, pany = { 6403, 99435 }, pall = {  }, pnames = { [6403] = "The Great Masquerade", [99435] = "The Great Masquerade" } },
  [6502] = { name = "Drakefire Amulet", req = 50, lvl = 60, why = "Onyxia step 11: the Drakefire Amulet. This is what lets you into Onyxia's Lair.", what = "You must retrieve the Blood of the Black Dragon Champion from General Drakkisath. Drakkisath can be found in his throne room behind the Halls of Ascension in Blackrock Spire.", enders = { { 10929, "Haleh", 1452, 54.5, 51.2 } }, givers = { { 10929, "Haleh", 1452, 54.5, 51.2 } }, pany = { 6501 }, pall = {  }, pnames = { [6501] = "The Dragon's Eye" } },
  [7441] = { name = "Pusillin and the Elder Azj'Tordin", req = 54, lvl = 58, why = "", what = "Travel to Dire Maul and locate the Imp, Pusillin. Convince Pusillin to give you Azj'Tordin's Book of Incantations through any means necessary.", enders = { { 14355, "Azj'Tordin", 1444, 76.9, 37.4 } }, givers = { { 14355, "Azj'Tordin", 1444, 76.9, 37.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7461] = { name = "The Madness Within", req = 56, lvl = 60, why = "Unlocks The Treasure of the Shen'dralar.", what = "You must destroy the guardians surrounding the 5 Pylons that power the Prison of Immol'thar. Once the Pylons have powered down, the force field surrounding Immol'thar will have dissipated.", enders = { { 14358, "Shen'dralar Ancient", 0, 0, 0 } }, givers = { { 14358, "Shen'dralar Ancient", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7482] = { name = "Elven Legends", req = 54, lvl = 60, why = "", what = "Search Dire Maul for Telmius Dreamseeker. Report back to Scholar Runethorn at Feathermoon with whatever information that you may find.", enders = { { 14374, "Scholar Runethorn", 1444, 31.6, 43.5 } }, givers = { { 14374, "Scholar Runethorn", 1444, 31.6, 43.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7488] = { name = "Lethtendris's Web", req = 54, lvl = 57, why = "", what = "Bring Lethtendris' Web to Latronicus Moonspear at the Feathermoon Stronghold in Feralas.", enders = { { 7877, "Latronicus Moonspear", 1444, 30.4, 46.2 } }, givers = { { 7877, "Latronicus Moonspear", 1444, 30.4, 46.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7499] = { name = "Codex of Defense", req = 54, lvl = 60, why = "Codex of Defense: rewards Royal Seal of Eldre'Thalas, BiS trinket.", what = "Return the book to its rightful owners.", enders = { { 14383, "Lorekeeper Kildrath", 0, 0, 0 } }, givers = { { 0, "item 18357" } }, pany = {  }, pall = {  }, pnames = {  } },
  [7703] = { name = "Unfinished Gordok Business", req = 56, lvl = 60, why = "", what = "Find the Gauntlet of Gordok Might and return it to Captain Kromcrush in Dire Maul.", enders = { { 14325, "Captain Kromcrush", 0, 0, 0 } }, givers = { { 14325, "Captain Kromcrush", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7761] = { name = "Blackhand's Command", req = 55, lvl = 60, why = "Blackwing Lair attunement (raid not open).", what = "That is one stupid orc. It would appear as if you need to find this brand and gain the Mark of Drakkisath in order to access the Orb of Command.", enders = { { 0, "an object" } }, givers = { { 0, "item 18987" } }, pany = {  }, pall = {  }, pnames = {  } },
  [7848] = { name = "Attunement to the Core", req = 55, lvl = 60, why = "Molten Core attunement (raid not open).", what = "Venture to the Molten Core entry portal in Blackrock Depths and recover a Core Fragment. Return to Lothos Riftwaker in Blackrock Mountain when you have recovered the Core Fragment.", enders = { { 14387, "Lothos Riftwaker", 1427, 32.1, 94.7 } }, givers = { { 14387, "Lothos Riftwaker", 1427, 32.1, 94.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7877] = { name = "The Treasure of the Shen'dralar", req = 56, lvl = 60, why = "", what = "Return to the Athenaeum and find the Treasure of the Shen'dralar. Claim your reward!", enders = { { 0, "an object" } }, givers = { { 14358, "Shen'dralar Ancient", 0, 0, 0 } }, pany = { 7461 }, pall = {  }, pnames = { [7461] = "The Madness Within" } },
  [8921] = { name = "The Ectoplasmic Distiller", req = 58, lvl = 60, why = "Unlocks Hunting for Ectoplasm.", what = "Return to Mux Manascrambler in Gadgetzan with 1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash and 40 gold.", enders = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8922 }, pall = {  }, pnames = { [8922] = "A Supernatural Device" } },
  [8922] = { name = "A Supernatural Device", req = 58, lvl = 60, why = "Unlocks The Ectoplasmic Distiller.", what = "Bring the Sealed Blood Container to Mux Manascrambler inside Gadgetzan in Tanaris.", enders = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84154 }, pall = {  }, pnames = { [84154] = "An Earnest Proposition" } },
  [8924] = { name = "Hunting for Ectoplasm", req = 58, lvl = 60, why = "Unlocks A Portable Power Source.", what = "Use the Ectoplasmic Distiller near incorporeal undead to collect 12 Scorched Ectoplasms in Silithus, 12 Frozen Ectoplasms in Winterspring and 12 Stable Ectoplasms in the Eastern Plaguelands. Bring them along with the Ectoplasmic Distiller back to Mux Manascrambler in Gadgetzan.", enders = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8921 }, pall = {  }, pnames = { [8921] = "The Ectoplasmic Distiller" } },
  [8925] = { name = "A Portable Power Source", req = 58, lvl = 60, why = "Unlocks A Shifty Merchant.", what = "Find Magma Lord Bokk in the Burning Steppes, obtain his Magma Core and bring it to Mux Manascrambler in Gadgetzan.", enders = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8924 }, pall = {  }, pnames = { [8924] = "Hunting for Ectoplasm" } },
  [8928] = { name = "A Shifty Merchant", req = 58, lvl = 60, why = "Unlocks Return to Deliana.", what = "Search for an imp inside a cave at the entrance of Darkwhisper Gorge in southern Winterspring, purchase a Fel Elemental Rod and return to Mux Manascrambler in Gadgetzan.", enders = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8925 }, pall = {  }, pnames = { [8925] = "A Portable Power Source" } },
  [8929] = { name = "In Search of Anthion", req = 58, lvl = 60, why = "Unlocks Dead Man's Plea.", what = "Use the Extra-Dimensional Ghost Revealer at the entrance to Stratholme and speak with the ghost of Anthion Harmon.", enders = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84170 }, pall = {  }, pnames = { [84170] = "Just Compensation" } },
  [8945] = { name = "Dead Man's Plea", req = 58, lvl = 60, why = "Unlocks Proof of Life.", what = "Go into Stratholme and rescue Ysida Harmon from Baron Rivendare.", enders = { { 16031, "Ysida Harmon", 0, 0, 0 } }, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8929 }, pall = {  }, pnames = { [8929] = "In Search of Anthion" } },
  [8946] = { name = "Proof of Life", req = 58, lvl = 60, why = "Unlocks Anthion's Strange Request.", what = "Bring Ysida's Locket to Anthion Harmon in Eastern Plaguelands.", enders = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, givers = { { 16031, "Ysida Harmon", 0, 0, 0 } }, pany = { 8945 }, pall = {  }, pnames = { [8945] = "Dead Man's Plea" } },
  [8947] = { name = "Anthion's Strange Request", req = 58, lvl = 60, why = "Unlocks Anthion's Old Friend.", what = "Bring 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth and 4 Cured Rugged Hides to Anthion Harmon in the Eastern Plaguelands.", enders = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8946 }, pall = {  }, pnames = { [8946] = "Proof of Life" } },
  [8948] = { name = "Anthion's Old Friend", req = 58, lvl = 60, why = "Unlocks Falrin's Vendetta.", what = "Take the incomplete Banner of Provocation to Falrin Treeshaper at the library in Dire Maul.", enders = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8947 }, pall = {  }, pnames = { [8947] = "Anthion's Strange Request" } },
  [8949] = { name = "Falrin's Vendetta", req = 58, lvl = 60, why = "Unlocks The Instigator's Enchantment.", what = "Collect 25 Ogre Warbeads from Ogres inside Dire Maul or Blackrock Spire and return to Falrin Treeshaper inside the Athenaeum in Dire Maul.", enders = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8948 }, pall = {  }, pnames = { [8948] = "Anthion's Old Friend" } },
  [8950] = { name = "The Instigator's Enchantment", req = 58, lvl = 60, why = "Unlocks The Challenge.", what = "Bring the following to Falrin Treeshaper inside Dire Maul: 1 Jeering Spectre's Essence, 4 Dark Runes and 8 Large Brilliant Shards.", enders = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8949 }, pall = {  }, pnames = { [8949] = "Falrin's Vendetta" } },
  [8960] = { name = "Bodley's Unfortunate Fate", req = 58, lvl = 60, why = "Unlocks Three Kings of Flame.", what = "Travel to Blackrock Mountain and use the Extra-Dimensional Ghost Revealer to find Bodley near Blackrock Spire.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 230317, "Mokvar", 1454, 35.0, 38.3 }, { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84186 }, pall = {  }, pnames = { [84186] = "Anthion's Parting Words" } },
  [8961] = { name = "Three Kings of Flame", req = 58, lvl = 60, why = "Unlocks Components of Importance.", what = "Gather the Incendicite of Incendius, the Ember of Emberseer and the Ash of Asharell, along with a Hallowed Brazier, and return them to Bodley inside Blackrock Mountain.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8960 }, pall = {  }, pnames = { [8960] = "Bodley's Unfortunate Fate" } },
  [8962] = { name = "Components of Importance", req = 58, lvl = 60, why = "Unlocks The Left Piece of Lord Valthalak's Amulet.", what = "Acquire Druidical Remains and return them to Bodley inside Blackrock Mountain.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8961 }, pall = {  }, pnames = { [8961] = "Three Kings of Flame" } },
  [8966] = { name = "The Left Piece of Lord Valthalak's Amulet", req = 58, lvl = 60, why = "Unlocks I See Alcaz Island In Your Future....", what = "Use the Brazier of Beckoning to summon forth the spirit of Mor Grayhoof and slay him. Return to Bodley inside Blackrock Mountain with the Left Piece of Lord Valthalak's Amulet and the Brazier of Beckoning.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8962 }, pall = {  }, pnames = { [8962] = "Components of Importance" } },
  [8970] = { name = "I See Alcaz Island In Your Future...", req = 58, lvl = 60, why = "Unlocks More Components of Importance.", what = "Gather 20 Bloodkelp from the Strashaz naga and then return to Bodley inside Blackrock Mountain.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8966 }, pall = {  }, pnames = { [8966] = "The Left Piece of Lord Valthalak's Amulet" } },
  [8977] = { name = "Return to Deliana", req = 58, lvl = 60, why = "Unlocks Just Compensation.", what = "Bring the Extra-Dimensional Ghost Revealer to Deliana in Ironforge.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8928 }, pall = {  }, pnames = { [8928] = "A Shifty Merchant" } },
  [8985] = { name = "More Components of Importance", req = 58, lvl = 60, why = "Unlocks The Right Piece of Lord Valthalak's Amulet.", what = "Acquire a Starbreeze Village Relic and return it to Bodley inside Blackrock Mountain.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8970 }, pall = {  }, pnames = { [8970] = "I See Alcaz Island In Your Future..." } },
  [8990] = { name = "The Right Piece of Lord Valthalak's Amulet", req = 58, lvl = 60, why = "Unlocks Final Preparations.", what = "Use the Brazier of Beckoning to summon forth the spirit of Isalien and slay her. Return to Bodley inside Blackrock Mountain with the recombined Lord Valthalak's Amulet and the Brazier of Beckoning.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8985 }, pall = {  }, pnames = { [8985] = "More Components of Importance" } },
  [8994] = { name = "Final Preparations", req = 58, lvl = 60, why = "Unlocks Mea Culpa, Lord Valthalak.", what = "Gather 40 Blackrock Bracers and acquire a Flask of Supreme Power. Return them to Bodley inside Blackrock Mountain.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8990 }, pall = {  }, pnames = { [8990] = "The Right Piece of Lord Valthalak's Amulet" } },
  [8995] = { name = "Mea Culpa, Lord Valthalak", req = 58, lvl = 60, why = "Unlocks Return to Bodley.", what = "Use the Brazier of Beckoning to summon Lord Valthalak. Dispatch him, and use Lord Valthalak's Amulet on the corpse. Then, return Lord Valthalak's Amulet to the Spirit of Lord Valthalak.", enders = { { 16073, "Spirit of Lord Valthalak", 0, 0, 0 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8994 }, pall = {  }, pnames = { [8994] = "Final Preparations" } },
  [8996] = { name = "Return to Bodley", req = 58, lvl = 60, why = "Unlocks Back to the Beginning.", what = "Return to Bodley inside Blackrock Mountain and give him the Brazier of Beckoning.", enders = { { 16033, "Bodley", 0, 0, 0 } }, givers = { { 16073, "Spirit of Lord Valthalak", 0, 0, 0 } }, pany = { 8995 }, pall = {  }, pnames = { [8995] = "Mea Culpa, Lord Valthalak" } },
  [8997] = { name = "Back to the Beginning", req = 58, lvl = 60, why = "Unlocks Saving the Best for Last.", what = "Speak with Deliana at The High Seat in Ironforge.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8996 }, pall = {  }, pnames = { [8996] = "Return to Bodley" } },
  [9015] = { name = "The Challenge", req = 58, lvl = 60, why = "Unlocks Anthion's Parting Words.", what = "Travel to the Ring of the Law in Blackrock Depths and place the Banner of Provocation in its center as you are sentenced by High Justice Grimstone. Slay Theldren and his gladiators and return to Anthion Harmon in the Eastern Plaguelands with the first piece of Lord Valthalak's amulet.", enders = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8950 }, pall = {  }, pnames = { [8950] = "The Instigator's Enchantment" } },
  [83934] = { name = "Show Me the Money!", req = 55, lvl = 60, why = "Undermine Reals buy BiS pieces.", what = "Bring a Tarnished Undermine Real to Pix Xizzix in Booty Bay.", enders = { { 227853, "Pix Xizzix", 1434, 28.5, 75.9 } }, givers = { { 227853, "Pix Xizzix", 1434, 28.5, 75.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [84154] = { name = "An Earnest Proposition", req = 58, lvl = 60, why = "Takes your Bracers of Valor for the Heroism upgrade. Unlocks A Supernatural Device.", what = "Acquire 15 Winterspring Blood Samples and 20 gold and bring them along with a set of Bracers of Valor to Deliana in Ironforge.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [84170] = { name = "Just Compensation", req = 58, lvl = 60, why = "Takes Belt and Gauntlets of Valor for the Heroism upgrade. Unlocks In Search of Anthion.", what = "Bring a Belt of Valor and a set of Gauntlets of Valor to Deliana in Ironforge.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 8977 }, pall = {  }, pnames = { [8977] = "Return to Deliana" } },
  [84186] = { name = "Anthion's Parting Words", req = 58, lvl = 60, why = "Takes Boots, Legplates and Spaulders of Valor for the Heroism upgrade. Unlocks Bodley's Unfortunate Fate.", what = "Return to Deliana in Ironforge with a set of Boots of Valor, Legplates of Valor and Spaulders of Valor.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 9015 }, pall = {  }, pnames = { [9015] = "The Challenge" } },
  [84202] = { name = "Saving the Best for Last", req = 58, lvl = 60, why = "Final Tier 0.5 step.", what = "Give Deliana your Helm of Valor and Breastplate of Valor.", enders = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 8997 }, pall = {  }, pnames = { [8997] = "Back to the Beginning" } },
  [90487] = { name = "Ancient Allies", req = 54, lvl = 56, why = "", what = "Travel west from the hermit's cave to find an outpost of ancients and dryads on the lower slopes of Mount Hyjal.", enders = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 93747, 95611 }, pnames = { [93747] = "Violence Into Verdure", [95611] = "Rites of Respect" } },
  [90647] = { name = "The Staff of the Mountain", req = 54, lvl = 57, why = "Step on the way to Horn of Ve'han. Unlocks Paying Back the Pact.", what = "Bring the Staff of the Mountain to Tiala Whitemane at the Summit of Eternity.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 92317, 92335, 92500 }, pnames = { [92317] = "Stolen Life", [92335] = "Ashes of the Legion Ascent", [92500] = "A Bit of the Sky" } },
  [90702] = { name = "Disturbed Grave", req = 54, lvl = 58, why = "", what = "Search the area for the grave's missing contents.", enders = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, givers = { { 0, "obj 651262" } }, pany = {  }, pall = {  }, pnames = {  } },
  [90750] = { name = "More Work?", req = 54, lvl = 55, why = "Unlocks More of the Same.", what = "Speak with the peasant to let him know the job's done.", enders = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = { 92449 }, pall = {  }, pnames = { [92449] = "Blight No More" } },
  [90865] = { name = "Eyes of the Watchers", req = 54, lvl = 58, why = "", what = "Retrieve 8 Watcher's Eyes for Eluneth.", enders = { { 264089, "Eluneth", 2482, 18.8, 62.0 } }, givers = { { 264089, "Eluneth", 2482, 18.8, 62.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91688] = { name = "To the Summit of Eternity", req = 54, lvl = 59, why = "", what = "Travel to the Summit of Eternity and speak with the druids about the survivor village.", enders = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = { 92449, 92591 }, pnames = { [92449] = "Blight No More", [92591] = "Final Death" } },
  [91696] = { name = "Open Season", req = 54, lvl = 58, why = "", what = "Escort the Barkskin Matriarch out of Deadwood Den and return to Barkskin Burrow.", enders = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, givers = { { 244425, "Barkskin Matriarch", 2482, 31.5, 58.6 } }, pany = { 91698 }, pall = {  }, pnames = { [91698] = "Barkskin Breakout" } },
  [91697] = { name = "Meet the Elders", req = 54, lvl = 57, why = "Unlocks Barkbound Blessings, Deal Dread to Deadwood, Windswept Wards.", what = "Find and speak with Elder Mistpaw and Elder Pinespeaker within Barkskin Burrow.", enders = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, givers = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, pany = { 93831 }, pall = {  }, pnames = { [93831] = "Sweetpaw Jam" } },
  [91698] = { name = "Barkskin Breakout", req = 54, lvl = 58, why = "Unlocks Open Season.", what = "Recover a Deadwood Key from a Deadwood Warden and return to the Barkskin Cage.", enders = { { 244425, "Barkskin Matriarch", 2482, 31.5, 58.6 } }, givers = { { 244425, "Barkskin Matriarch", 2482, 31.5, 58.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91754] = { name = "Rub Some Dirt In It", req = 54, lvl = 56, why = "Unlocks Bark Bite.", what = "Collect 6 samples of Untainted Soil from around the foothills of Mount Hyjal.", enders = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91755] = { name = "Leaves to Ligatures", req = 54, lvl = 56, why = "Unlocks Bark Bite.", what = "Collect 12 Verdant Leaves from Tainted Shrubbery in the foothills of Mount Hyjal.", enders = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91770] = { name = "Bark Bite", req = 54, lvl = 56, why = "Unlocks Fine Feathered Friend, The Dying Ancients.", what = "Apply the poultice to Fraxinus.", enders = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = { 91754, 91755 }, pnames = { [91754] = "Rub Some Dirt In It", [91755] = "Leaves to Ligatures" } },
  [91881] = { name = "The Western Post", req = 54, lvl = 57, why = "", what = "Meet Sefira Everbright at the outpost.", enders = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95316 }, pall = {  }, pnames = { [95316] = "The Experimental Method" } },
  [91883] = { name = "Spear of the Skylord", req = 55, lvl = 59, why = "", what = "Slay Zarrat Wormwing and return Omnuron's Spear.", enders = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, givers = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91923] = { name = "Celastrus the Bitter", req = 54, lvl = 57, why = "", what = "Find and destroy Celastrus the Bitter, and return to Thylaen with its broken frond.", enders = { { 265586, "Thylaen", 2482, 54.8, 84.6 } }, givers = { { 265586, "Thylaen", 2482, 54.8, 84.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92008] = { name = "Premiere Parts", req = 54, lvl = 56, why = "Unlocks Crate Expectations.", what = "Retrieve Kaylaena Springbolt's parts order from Nami in Everlook.", enders = { { 228216, "Nami", 2482, 60.1, 61.2 } }, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92009] = { name = "Crate Expectations", req = 54, lvl = 56, why = "Unlocks Rubble Rummage.", what = "Gently transport the crate of parts and baubles to Kaylaena Springwhisper in Mount Hyjal.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 228216, "Nami", 2482, 60.1, 61.2 } }, pany = { 92008 }, pall = {  }, pnames = { [92008] = "Premiere Parts" } },
  [92011] = { name = "Rubble Rummage", req = 54, lvl = 58, why = "Unlocks Siegecraft.", what = "Scavenge the remains of the Horde base and return 5 Frayed Wire, 5 Scrap Metal, and 5 Calcified Excrement to Kaylaena.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92009 }, pall = {  }, pnames = { [92009] = "Crate Expectations" } },
  [92014] = { name = "Fox Hole", req = 54, lvl = 57, why = "Unlocks Resupply.", what = "Return 9 Rustleaf Fox Tails to Johun \"Punchy\" Dillas in Hyjal.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92015 }, pall = {  }, pnames = { [92015] = "Area Denial Skunks" } },
  [92015] = { name = "Area Denial Skunks", req = 54, lvl = 56, why = "Unlocks Fox Hole.", what = "Make skunks leave the area around Johun's equipment without killing them.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92016] = { name = "Rootwork", req = 56, lvl = 60, why = "", what = "Enter the Well of Eternity and examine the roots of Nordrassil.", enders = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 92017 }, pall = {  }, pnames = { [92017] = "Cleansing Winds" } },
  [92017] = { name = "Cleansing Winds", req = 56, lvl = 59, why = "Unlocks Rootwork, Arch Absolution.", what = "Collect 5 Grand Hippogryph Feathers and 3 Oily Chimaera Hair for Marn.", enders = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92064] = { name = "Tree Free", req = 54, lvl = 56, why = "Unlocks Supply Drop.", what = "Break the tree branch to free Fenwick Togglespring.", enders = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = { 92702 }, pall = {  }, pnames = { [92702] = "Branch Out" } },
  [92100] = { name = "Anywhere But Here", req = 54, lvl = 58, why = "Unlocks Battle Recall.", what = "Find the Veteran of the Third War's scabbard near Elderwild.", enders = { { 0, "an object" } }, givers = { { 255009, "Veteran of the Third War", 2482, 20.4, 59.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92111] = { name = "Of Friend and Fur", req = 54, lvl = 57, why = "Unlocks Sweetpaw Jam, Barkskin Beginnings.", what = "Enter Barkskin Burrow and find the furbolg they call Osi.", enders = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, givers = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, pany = { 93952 }, pall = {  }, pnames = { [93952] = "Balance Through Strength" } },
  [92147] = { name = "Highfeather Helper", req = 55, lvl = 58, why = "", what = "Slay 18 Wormwing harpies on Mount Hyjal and bring their feathers to Phoebe Highfeather.", enders = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, givers = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92169] = { name = "Paying Back the Pact", req = 54, lvl = 59, why = "Step on the way to Horn of Ve'han. Unlocks Ve'han's Fall.", what = "Use the Staff of the Mountain on 10 members of the Blackthorne Pact on the Summit of Eternity to remove their wards and then kill them.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 90647 }, pall = {  }, pnames = { [90647] = "The Staff of the Mountain" } },
  [92171] = { name = "Taking to New Heights", req = 54, lvl = 58, why = "Unlocks A Bit of the Sky.", what = "Travel to the Shrine of Aviana on Mount Hyjal and seek out Skylord Omnuron for aid.", enders = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93773 }, pall = {  }, pnames = { [93773] = "The Pact" } },
  [92317] = { name = "Stolen Life", req = 54, lvl = 58, why = "Unlocks The Staff of the Mountain.", what = "Acquire a Drop of Stolen Life from the Scourge in the ruins on Mount Hyjal, then return to Ketharas.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, pany = { 96939 }, pall = {  }, pnames = { [96939] = "The Balance of Life and Death" } },
  [92328] = { name = "Siegecraft", req = 54, lvl = 56, why = "Unlocks Drum Up Trouble.", what = "Turn the two gears and connect the two battery terminals on both sides of Kaylaena's Glaive Thrower.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92011 }, pall = {  }, pnames = { [92011] = "Rubble Rummage" } },
  [92329] = { name = "Drum Up Trouble", req = 54, lvl = 60, why = "Unlocks Bait the Beast.", what = "Walk to the ridge south of Kaylaena's workshop and find a way to make a loud distracting commotion to draw the chimaera Ghansurok in range to be attacked.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92328 }, pall = {  }, pnames = { [92328] = "Siegecraft" } },
  [92335] = { name = "Ashes of the Legion Ascent", req = 54, lvl = 59, why = "Unlocks The Staff of the Mountain.", what = "Fetch a pinch of Azgalor's Ashes from the ruins of Dae'gun on Mount Hyjal.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, pany = { 96964 }, pall = {  }, pnames = { [96964] = "A Clever Creature" } },
  [92433] = { name = "Now We're Cooking", req = 54, lvl = 57, why = "", what = "Bring 6 Savory Stag Sliders to Hnaz Blunderflame in Elderwild.", enders = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, givers = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92449] = { name = "Blight No More", req = 54, lvl = 58, why = "Unlocks More Work?, To the Summit of Eternity.", what = "Eliminate 3 Forgotten Soldiers and 12 Fleshflay Raveners.", enders = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92500] = { name = "A Bit of the Sky", req = 54, lvl = 58, why = "Unlocks The Staff of the Mountain.", what = "Find the Jewel of the Horizon in the Wormwing harpy nests on Mount Hyjal and bring it to Ketharas.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, pany = { 92171 }, pall = {  }, pnames = { [92171] = "Taking to New Heights" } },
  [92533] = { name = "Twisted Tools", req = 56, lvl = 60, why = "Unlocks Bait the Beast.", what = "Recover a Wicked Ritualist's Kris and a Recoiling Gnarlybark Staff from Blackthorne cultists.", enders = { { 243855, "Toron Rockhoof", 2482, 68.9, 48.4 } }, givers = { { 243855, "Toron Rockhoof", 2482, 68.9, 48.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92591] = { name = "Final Death", req = 57, lvl = 59, why = "Unlocks To the Summit of Eternity.", what = "Use the Survivor's Torch on the Bone Pile, then collect the Reanimator's Amulet.", enders = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92593] = { name = "Avalanche of Corruption", req = 54, lvl = 59, why = "Unlocks Gathering Storm.", what = "Enter Dae'gun and locate a high vantage point, then report details to Johun.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 96992 }, pall = {  }, pnames = { [96992] = "Resupply" } },
  [92594] = { name = "Kindling, Kinda", req = 54, lvl = 56, why = "", what = "Destroy 15 Tainted Shrubbery for Kaylaena Springwhisper at the workshop in the Tainted Foothills.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92612] = { name = "Aid from Moonglade", req = 54, lvl = 58, why = "Unlocks The Ancient, Orokai.", what = "Travel to Nighthaven, in Moonglade, and ask Dendrite Starblaze for assistance on Ketharas' behalf.", enders = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 96131 }, pall = {  }, pnames = { [96131] = "An Oldstone But An Old Friend" } },
  [92702] = { name = "Branch Out", req = 54, lvl = 56, why = "Unlocks Tree Free.", what = "Locate a sturdy branch capable of reaching Fenwick Togglespring.", enders = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92833] = { name = "Ve'han's Fall", req = 54, lvl = 60, why = "Unlocks Work Well Done, Return to Jereman.", what = "Use the Staff of the Mountain to strip Ve'han Talongrasp of his stolen power, then destroy him.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92169 }, pall = {  }, pnames = { [92169] = "Paying Back the Pact" } },
  [92859] = { name = "Shroud of the Winter Wilds", req = 55, lvl = 60, why = "", what = "Bring 5 Winterspring Chimaera Fur and 5 Winterspring Owl Feathers to Evie Whirlbrew.", enders = { { 11188, "Evie Whirlbrew", 1452, 60.8, 37.8 } }, givers = { { 11188, "Evie Whirlbrew", 1452, 60.8, 37.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92959] = { name = "The Dying Ancients", req = 55, lvl = 56, why = "", what = "Hunt down and destroy the corrupted ancient Sunderbark, then plant a seed in his remains.", enders = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, givers = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, pany = { 91770 }, pall = {  }, pnames = { [91770] = "Bark Bite" } },
  [92960] = { name = "Siphoned Ephemeral Essence", req = 54, lvl = 59, why = "Unlocks Drawing Down the Malevolent.", what = "Retrieve 6 Ephemeral Essences for Elaena Moonwhisper.", enders = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93127] = { name = "Summit Sentries", req = 54, lvl = 60, why = "", what = "Reactivate the sentinel stones north, west, and south around the Blackthorne cultists.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 93407 }, pall = {  }, pnames = { [93407] = "A Thorn in the Paw" } },
  [93197] = { name = "Mending Communications", req = 56, lvl = 58, why = "Unlocks Unfrozen Deliveries.", what = "Take mail parcels from Sebelia at the summit camp on Mount Hyjal to Innkeeper Vizzie in Everlook.", enders = { { 11118, "Innkeeper Vizzie", 1452, 61.4, 38.8 } }, givers = { { 243815, "Sebelia", 2482, 70.9, 51.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93383] = { name = "Contents Under Pressure", req = 54, lvl = 57, why = "", what = "Wait until you can safely open the Personal Survival Pack.", enders = { { 254644, "Personal Survival Pack", 2482, 25.5, 74.6 } }, givers = { { 254644, "Personal Survival Pack", 2482, 25.5, 74.6 } }, pany = { 96559 }, pall = {  }, pnames = { [96559] = "Supply Drop" } },
  [93406] = { name = "Unfrozen Deliveries", req = 56, lvl = 56, why = "", what = "Find 4 pieces of Missing Mail in the hills north of Everlook and bring it back to Innkeeper Vizzie.", enders = { { 11118, "Innkeeper Vizzie", 1452, 61.4, 38.8 } }, givers = { { 11118, "Innkeeper Vizzie", 1452, 61.4, 38.8 } }, pany = { 93197 }, pall = {  }, pnames = { [93197] = "Mending Communications" } },
  [93407] = { name = "A Thorn in the Paw", req = 57, lvl = 60, why = "Unlocks Summit Sentries, A Thorny Solution, Bait the Beast.", what = "Find thorn seeds in the forests at the summit of Mount Hyjal and bring them back to Tiala Whitemane.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93422] = { name = "Blackthorne Blackout", req = 54, lvl = 60, why = "", what = "Kill the Blackthorne Courier and confiscate her message.", enders = { { 255151, "Rhylin Stonethorn", 2482, 70.7, 51.2 } }, givers = { { 255151, "Rhylin Stonethorn", 2482, 70.7, 51.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93444] = { name = "Bait the Beast", req = 56, lvl = 60, why = "Unlocks Power Wash.", what = "Kill a Nightsaber Guardian, then bait out and kill Ghansurok using the Nightsaber Guardian haunch on the northern ridge of the summit.", enders = { { 41861, "Fayran Elthas", 2482, 68.7, 46.8 } }, givers = { { 41861, "Fayran Elthas", 2482, 68.7, 46.8 } }, pany = {  }, pall = { 92329, 92533, 93407 }, pnames = { [92329] = "Drum Up Trouble", [92533] = "Twisted Tools", [93407] = "A Thorn in the Paw" } },
  [93510] = { name = "Wake Memories", req = 54, lvl = 58, why = "", what = "Find the anchor on Lake Everstill the War Veteran remembers from childhood.", enders = { { 0, "an object" } }, givers = { { 255038, "Veteran of the Third War", 2482, 8.8, 46.5 } }, pany = { 96550 }, pall = {  }, pnames = { [96550] = "Battle Recall" } },
  [93547] = { name = "A Thorny Solution", req = 57, lvl = 60, why = "", what = "Plant thorn seeds near the inn, the storage tower, and the grouping of trees at the loyalist druid camp.", enders = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 93407 }, pall = {  }, pnames = { [93407] = "A Thorn in the Paw" } },
  [93584] = { name = "Cult Closure", req = 56, lvl = 60, why = "Unlocks Memory Mist.", what = "Kill 10 Blackthorne Adepts and 10 Wild-branded Cultists.", enders = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, givers = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93615] = { name = "Kits and Cats", req = 54, lvl = 57, why = "", what = "Find Shalla'kal's kittens in the wilds of Mount Hyjal.", enders = { { 255683, "Shalla'kal", 2482, 31.3, 50.3 } }, givers = { { 255683, "Shalla'kal", 2482, 31.3, 50.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93617] = { name = "Prey and Predator", req = 54, lvl = 57, why = "", what = "Dissuade stags from acting as predators.", enders = { { 255693, "Kala'th", 2482, 28.7, 43.0 } }, givers = { { 255693, "Kala'th", 2482, 28.7, 43.0 } }, pany = { 96978 }, pall = {  }, pnames = { [96978] = "Violent Venison" } },
  [93747] = { name = "Violence Into Verdure", req = 54, lvl = 56, why = "Unlocks Ancient Allies.", what = "Plant the Enchanted Seeds near the Ruined Ballista, the Ruined Catapult, and the Ruined Flying Machine.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 95568 }, pall = {  }, pnames = { [95568] = "Seeds for a New Season" } },
  [93759] = { name = "The Bounty of Nature", req = 54, lvl = 56, why = "Unlocks Rites of Respect.", what = "Collect 2 Hyjal Venison Cuts from untainted Hyjal Stags and 6 Scarlet Dart Tubers for the hermit's stew.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 94479, 95568, 95569 }, pnames = { [94479] = "One Person's Trash", [95568] = "Seeds for a New Season", [95569] = "Hope for Hatchlings" } },
  [93773] = { name = "The Pact", req = 54, lvl = 58, why = "Unlocks The Capricious Corvid, Taking to New Heights.", what = "Report back Ketharas on Mount Hyjal.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, pany = { 95006 }, pall = {  }, pnames = { [95006] = "Stolen Power" } },
  [93825] = { name = "Barkbound Blessings", req = 54, lvl = 57, why = "", what = "Gather 12 clumps of Moonveil Moss and return to Suma Mossmane.", enders = { { 260661, "Suma Mossmane", 2482, 20.8, 79.8 } }, givers = { { 260661, "Suma Mossmane", 2482, 20.8, 79.8 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93826] = { name = "Deal Dread to Deadwood", req = 54, lvl = 57, why = "", what = "Defeat 8 Deadwood Totemics and 8 Deadwood Fel-Tenders and return to Elder Pinespeaker.", enders = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, givers = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93827] = { name = "Windswept Wards", req = 54, lvl = 58, why = "", what = "Collect 16 Enchanted Harpy Amulet and return to Thobon Sapclaw.", enders = { { 256660, "Thobon Sapclaw", 2482, 18.5, 78.6 } }, givers = { { 256660, "Thobon Sapclaw", 2482, 18.5, 78.6 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93828] = { name = "Herbs of the Hollow", req = 54, lvl = 57, why = "", what = "Collect 10 Dried Hanging Herbs from around Barkskin Burrow and return them to Fennar Mossmane.", enders = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, givers = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93830] = { name = "Water of Hyjal", req = 54, lvl = 57, why = "", what = "Fill a waterskin provided by Fennar Mossmane at the pond outside of the Deadwood Furbolg den.", enders = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, givers = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93831] = { name = "Sweetpaw Jam", req = 54, lvl = 57, why = "Unlocks Meet the Elders.", what = "Gather 30 Bear Berries from Hyjal and return to Osi Mistpaw.", enders = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, givers = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, pany = { 92111 }, pall = {  }, pnames = { [92111] = "Of Friend and Fur" } },
  [93833] = { name = "Wicked Wisdom", req = 54, lvl = 57, why = "", what = "Bring 5 owl bodies to Elder Pinespeaker in Barkskin Burrow in Hyjal.", enders = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, givers = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93834] = { name = "Burrow Beetles", req = 54, lvl = 57, why = "", what = "Gather 10 Burrow Beetle Bits for Dala Fairmaw.", enders = { { 256629, "Dala Fairmaw", 2482, 21.1, 78.5 } }, givers = { { 256629, "Dala Fairmaw", 2482, 21.1, 78.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93848] = { name = "Work Well Done", req = 54, lvl = 60, why = "Rewards Horn of Ve'han, BiS neck.", what = "Return to Ketharas and inform him of what occurred at the Summit of Eternity.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92833 }, pall = {  }, pnames = { [92833] = "Ve'han's Fall" } },
  [93952] = { name = "Balance Through Strength", req = 54, lvl = 57, why = "Unlocks Of Friend and Fur.", what = "Defeat 9 Deadwood Den Guardians and return to Brerufa.", enders = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, givers = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [94479] = { name = "One Person's Trash", req = 54, lvl = 56, why = "Unlocks Woods Workshop, The Bounty of Nature.", what = "Search the Tainted Foothills for someone interested in the metallic piece you found.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 0, "obj 650234" } }, pany = {  }, pall = {  }, pnames = {  } },
  [94504] = { name = "Barkskin Beginnings", req = 54, lvl = 57, why = "", what = "Raise your reputation with the Barkskin Burrow to Neutral.", enders = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, givers = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, pany = { 92111 }, pall = {  }, pnames = { [92111] = "Of Friend and Fur" } },
  [94832] = { name = "Belle's Ring", req = 54, lvl = 58, why = "Unlocks Belle's Ring.", what = "Show the ring to Daythor Brellan.", enders = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = { 95218 }, pall = {  }, pnames = { [95218] = "More of the Same" } },
  [95006] = { name = "Stolen Power", req = 54, lvl = 58, why = "Unlocks The Pact.", what = "Speak with Orokai when you are ready to see what he learned from the Faintly Glowing Branch.", enders = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, givers = { { 216289, "Orokai", 1450, 41.5, 43.6 } }, pany = { 96209 }, pall = {  }, pnames = { [96209] = "The Ancient, Orokai" } },
  [95027] = { name = "Feathers in Flight", req = 54, lvl = 57, why = "", what = "Head south into the valley and collect owl feathers from their nests.", enders = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, givers = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95218] = { name = "More of the Same", req = 54, lvl = 56, why = "Unlocks Belle's Ring.", what = "Speak with Sefira Everbright.", enders = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, givers = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, pany = { 90750 }, pall = {  }, pnames = { [90750] = "More Work?" } },
  [95316] = { name = "The Experimental Method", req = 54, lvl = 57, why = "Unlocks The Western Post.", what = "Use the pinecones to destroy the Ashen Reign workstations.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = { 95380, 96262 }, pnames = { [95380] = "A Prolific Source", [96262] = "Prickly Pinecones" } },
  [95317] = { name = "Notation, Notation, Notation", req = 54, lvl = 57, why = "Unlocks A Prolific Source, Prickly Pinecones.", what = "Find 12 Fel Ash Experimentation Notes.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95318] = { name = "Taste of Ash", req = 54, lvl = 57, why = "Unlocks Crystalline Collection.", what = "Slay 12 Ashen Acolytes.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95320 }, pall = {  }, pnames = { [95320] = "A Curious Question" } },
  [95319] = { name = "Crystalline Collection", req = 54, lvl = 57, why = "Unlocks A Revenge So Sweet, The Hydra's Head.", what = "Gather 8 Fel-Slime Crystals and 1 Pristine Fel-Slime Crystal.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95318 }, pall = {  }, pnames = { [95318] = "Taste of Ash" } },
  [95320] = { name = "A Curious Question", req = 54, lvl = 57, why = "Unlocks Taste of Ash.", what = "Find the imprisoned demon.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95378] = { name = "The Hydra's Head", req = 54, lvl = 58, why = "Unlocks A Fitting End.", what = "Retrieve the bones of Frezzlie Popwhiz, Tyaeha Darkoath and Dazka Shadowsleep.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95319 }, pall = {  }, pnames = { [95319] = "Crystalline Collection" } },
  [95379] = { name = "A Revenge So Sweet", req = 54, lvl = 58, why = "Unlocks A Revenge Now Bitter.", what = "Slay Brashann Grimdark and search his body for his soulstone.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95319 }, pall = {  }, pnames = { [95319] = "Crystalline Collection" } },
  [95380] = { name = "A Prolific Source", req = 54, lvl = 57, why = "Unlocks The Experimental Method.", what = "Gather 8 Fel-Slime Ooze.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95317 }, pall = {  }, pnames = { [95317] = "Notation, Notation, Notation" } },
  [95568] = { name = "Seeds for a New Season", req = 54, lvl = 56, why = "Unlocks Violence Into Verdure, The Bounty of Nature.", what = "Collect 10 Untainted Seeds for Ketharas.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95569] = { name = "Hope for Hatchlings", req = 54, lvl = 56, why = "Unlocks The Bounty of Nature.", what = "Rescue 12 Hyjal Owl Eggs and bring them to Ketharas.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95611] = { name = "Rites of Respect", req = 54, lvl = 56, why = "Unlocks Ancient Allies.", what = "Bury the remains at Ketharas' shrine.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93759 }, pall = {  }, pnames = { [93759] = "The Bounty of Nature" } },
  [95766] = { name = "Fine Feathered Friend", req = 54, lvl = 56, why = "", what = "Find the strange bird in the corrupted lands on the southwest slope.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, pany = { 91770 }, pall = {  }, pnames = { [91770] = "Bark Bite" } },
  [95793] = { name = "Stemming the Demon Tide", req = 54, lvl = 59, why = "", what = "Slay 12 Felguard Sentinels in Dae'gun.", enders = { { 249052, "Witherbeard", 2482, 43.7, 31.9 } }, givers = { { 249052, "Witherbeard", 2482, 43.7, 31.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96003] = { name = "Drawing Down the Malevolent", req = 54, lvl = 60, why = "Unlocks As the Crow Flies.", what = "Use the Eye of Endless Influence on Bethra'zel and Mazzogore to siphon their power, then deliver the killing blow.", enders = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = { 92960 }, pall = {  }, pnames = { [92960] = "Siphoned Ephemeral Essence" } },
  [96025] = { name = "As the Crow Flies", req = 54, lvl = 59, why = "", what = "Meet Elaena's friend at the summit in Hyjal.", enders = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = { 96003 }, pall = {  }, pnames = { [96003] = "Drawing Down the Malevolent" } },
  [96077] = { name = "Belle's Ring", req = 54, lvl = 58, why = "", what = "Deliver the ring to Michelle Belle at the Lion's Pride Inn in Elwynn Forest.", enders = { { 2329, "Michelle Belle", 1429, 43.4, 65.5 } }, givers = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, pany = { 94832 }, pall = {  }, pnames = { [94832] = "Belle's Ring" } },
  [96131] = { name = "An Oldstone But An Old Friend", req = 54, lvl = 58, why = "Unlocks Aid from Moonglade.", what = "Take the Faintly Glowing Branch to Ketharas.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 96321 }, pall = {  }, pnames = { [96321] = "The Dying God" } },
  [96145] = { name = "Past Wing and Claw", req = 55, lvl = 58, why = "", what = "Seek Phoebe Highfeather at the Shrine of Aviana.", enders = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, givers = { { 268168, "Lisbael Highfeather", 2482, 42.1, 52.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96209] = { name = "The Ancient, Orokai", req = 54, lvl = 58, why = "Unlocks Stolen Power.", what = "Seek out Orokai in Moonglade.", enders = { { 216289, "Orokai", 1450, 41.5, 43.6 } }, givers = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, pany = { 92612 }, pall = {  }, pnames = { [92612] = "Aid from Moonglade" } },
  [96252] = { name = "Tarnished Treasures", req = 55, lvl = 58, why = "", what = "Collect 8 Tarnished Highfeather Bangles from Wormwing Harpy nests.", enders = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, givers = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96255] = { name = "Amalgamated Marrow", req = 54, lvl = 58, why = "Unlocks A Revenge Now Bitter.", what = "Slay the Awakened Fel Ash Slime.", enders = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, givers = { { 0, "obj 652449" } }, pany = { 96435 }, pall = {  }, pnames = { [96435] = "A Fitting End" } },
  [96262] = { name = "Prickly Pinecones", req = 54, lvl = 57, why = "Unlocks The Experimental Method.", what = "Collect 10 Prickly Pinecones under healthy trees.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95317 }, pall = {  }, pnames = { [95317] = "Notation, Notation, Notation" } },
  [96301] = { name = "Power Wash", req = 54, lvl = 60, why = "", what = "Enter the Well of Eternity and observe its effects on the Venom-dripping Heart.", enders = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 93444 }, pall = {  }, pnames = { [93444] = "Bait the Beast" } },
  [96302] = { name = "Arch Absolution", req = 56, lvl = 60, why = "", what = "Take Marn's incense and allow the smoke to ward the air around Archimonde's remains.", enders = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 92017 }, pall = {  }, pnames = { [92017] = "Cleansing Winds" } },
  [96303] = { name = "Memory Mist", req = 54, lvl = 60, why = "", what = "Use the Enchanted Branch to release 5 wisps around Nordrassil.", enders = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, givers = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, pany = { 93584 }, pall = {  }, pnames = { [93584] = "Cult Closure" } },
  [96321] = { name = "The Dying God", req = 54, lvl = 58, why = "Unlocks An Oldstone But An Old Friend.", what = "Find someone on Mount Hyjal who may be interested in the Faintly Glowing Staff.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 278305, "Velician", 2482, 36.7, 78.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96322] = { name = "A Revenge Now Bitter", req = 54, lvl = 58, why = "", what = "Speak to Felflick.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = {  }, pall = { 96255, 95379 }, pnames = { [96255] = "Amalgamated Marrow", [95379] = "A Revenge So Sweet" } },
  [96435] = { name = "A Fitting End", req = 54, lvl = 58, why = "Unlocks Amalgamated Marrow.", what = "Throw the warlock bones onto the bone pile near the slime pools.", enders = { { 0, "an object" } }, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95378 }, pall = {  }, pnames = { [95378] = "The Hydra's Head" } },
  [96494] = { name = "Gathering Storm", req = 54, lvl = 59, why = "Unlocks A Shaw Deal.", what = "Find the Blackthorne reinforcement point at the entrance to Hyjal Summit.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92593 }, pall = {  }, pnames = { [92593] = "Avalanche of Corruption" } },
  [96529] = { name = "A Shaw Deal", req = 54, lvl = 59, why = "Unlocks Shaw's Unsealing Blackthorne Pact. Unlocks Unsealing Blackthorne Pact.", what = "Bring the Blackthorne Information to Master Mathias Shaw in Stormwind.", enders = { { 332, "Master Mathias Shaw", 1453, 78.3, 70.7 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 96494 }, pall = {  }, pnames = { [96494] = "Gathering Storm" } },
  [96550] = { name = "Battle Recall", req = 54, lvl = 58, why = "Unlocks Wake Memories.", what = "Use the Embroidered Scabbard to speak with the war veteran and hear his story at the overlook in Elderwild.", enders = { { 255038, "Veteran of the Third War", 2482, 8.8, 46.5 } }, givers = { { 0, "obj 654121" } }, pany = { 92100 }, pall = {  }, pnames = { [92100] = "Anywhere But Here" } },
  [96559] = { name = "Supply Drop", req = 54, lvl = 57, why = "Unlocks Contents Under Pressure.", what = "Locate Fenwick Togglespring's Pilot Survival Kit.", enders = { { 254644, "Personal Survival Pack", 2482, 25.5, 74.6 } }, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = { 92064 }, pall = {  }, pnames = { [92064] = "Tree Free" } },
  [96666] = { name = "Burrow Bonding", req = 54, lvl = 57, why = "", what = "Raise your reputation with the Barkskin Burrow to Friendly.", enders = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, givers = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96676] = { name = "Unsealing Blackthorne Pact", req = 54, lvl = 59, why = "8,050 XP; Shaw offers it only after A Shaw Deal.", what = "Bring the Alliance Equipment to Johun \"Punchy\" Dillas in Hyjal.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 332, "Master Mathias Shaw", 1453, 78.3, 70.7 } }, pany = { 96529 }, pall = {  }, pnames = { [96529] = "A Shaw Deal" } },
  [96796] = { name = "Woods Workshop", req = 54, lvl = 56, why = "", what = "Bring the Spare Part to the tinker known as Kaylaena in lower Hyjal.", enders = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 94479 }, pall = {  }, pnames = { [94479] = "One Person's Trash" } },
  [96833] = { name = "Venom Maws", req = 54, lvl = 56, why = "", what = "Pass on the warning of the aggressive chimaera known as Ghansurok to others on the mountain.", enders = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, givers = { { 266803, "Quintus Wainworth", 2482, 79.8, 70.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96930] = { name = "The Capricious Corvid", req = 54, lvl = 58, why = "Unlocks Heading Up the Mountain.", what = "Return to the Curious Crow.", enders = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93773 }, pall = {  }, pnames = { [93773] = "The Pact" } },
  [96931] = { name = "Heading Up the Mountain", req = 54, lvl = 58, why = "Unlocks The Balance of Life and Death, A Clever Creature, Violent Venison.", what = "Touch the Crow Effigy on the bridge overlooking the Cradle of Tranquility to call the Wild God, Jereman.", enders = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 96930 }, pall = {  }, pnames = { [96930] = "The Capricious Corvid" } },
  [96939] = { name = "The Balance of Life and Death", req = 54, lvl = 58, why = "Unlocks Bone Sweet Bone, Stolen Life.", what = "Speak to the Wild God, Marrosis.", enders = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96957] = { name = "Bone Sweet Bone", req = 54, lvl = 58, why = "", what = "Collect 20 Sun-Bleached Bones.", enders = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, givers = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, pany = { 96939 }, pall = {  }, pnames = { [96939] = "The Balance of Life and Death" } },
  [96959] = { name = "Blademaster's Bonfires", req = 56, lvl = 59, why = "Unlocks Yashiro's Windwalk.", what = "Light the two bonfires in Dae'gun and return to Yashiro.", enders = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, givers = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96964] = { name = "A Clever Creature", req = 54, lvl = 59, why = "Unlocks Ashes of the Legion Ascent, To Outfox a Demon.", what = "Speak to the Wild God Renalard.", enders = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96971] = { name = "To Outfox a Demon", req = 54, lvl = 59, why = "", what = "Collect 8 Abandoned Supplies.", enders = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, givers = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, pany = { 96964 }, pall = {  }, pnames = { [96964] = "A Clever Creature" } },
  [96978] = { name = "Violent Venison", req = 54, lvl = 57, why = "Unlocks Prey and Predator.", what = "Speak to the Wild God, Kala'th.", enders = { { 255693, "Kala'th", 2482, 28.7, 43.0 } }, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96979] = { name = "Sacred Refreshment", req = 54, lvl = 57, why = "Unlocks Trail Assist.", what = "Fill Galvinquam Leafsyre's drinking gourd at the waterfall ahead.", enders = { { 267109, "Galvinquam Leafsyre", 2482, 32.9, 54.4 } }, givers = { { 267109, "Galvinquam Leafsyre", 2482, 32.9, 54.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96983] = { name = "Yashiro's Windwalk", req = 56, lvl = 60, why = "", what = "Fight your way through Dae'gun with Yashiro.", enders = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, givers = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, pany = { 96959 }, pall = {  }, pnames = { [96959] = "Blademaster's Bonfires" } },
  [96991] = { name = "Trail Assist", req = 56, lvl = 59, why = "", what = "Deliver Galvinquam's Belongings to Marn Euhron in the Summit.", enders = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, givers = { { 267109, "Galvinquam Leafsyre", 2482, 32.9, 54.4 } }, pany = { 96979 }, pall = {  }, pnames = { [96979] = "Sacred Refreshment" } },
  [96992] = { name = "Resupply", req = 54, lvl = 57, why = "Unlocks Avalanche of Corruption.", what = "Look through the burned buildings in the Cradle of Tranquility for 6 Metal Brackets and 30 Nails and return to Johun \"Punchy\" Dillas in Hyjal.", enders = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92014 }, pall = {  }, pnames = { [92014] = "Fox Hole" } },
  [97009] = { name = "Maerion's Misery", req = 56, lvl = 59, why = "Unlocks Blind Vengeance.", what = "Bring 12 Felhound Spikes to Maerion Thaelemaches in Dae'gun.", enders = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, givers = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [97010] = { name = "Blind Vengeance", req = 56, lvl = 59, why = "", what = "Climb to the top of the Horde Mage Tower and throw an Explosive Runeshard to signal for Maerion Thaelemaches to launch his attack on the demons.", enders = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, givers = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, pany = { 97009 }, pall = {  }, pnames = { [97009] = "Maerion's Misery" } },
  [99670] = { name = "Return to Jereman", req = 54, lvl = 60, why = "", what = "Return to Jereman at the Cradle of Tranquility.", enders = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92833 }, pall = {  }, pnames = { [92833] = "Ve'han's Fall" } },
}
R.GUIDES.road = { key = "road", class = "WARRIOR", title = "Road to 60", phases = R.PHASES, qi = R.QI }
G = R.GUIDES.road
function R.Register(g) R.GUIDES[g.key] = g; allQI = nil end

-- Guides are written for one class (g.class). Yours shows only your class's guides
-- (0.10.0): warriors see the warrior ones, warlocks the warlock one.
local DEFAULT_GUIDE = { WARRIOR = "road", WARLOCK = "warlock" }
local function MyClass() local _, c = UnitClass("player"); return c end
function R.Allowed(g) return g and (not g.class or g.class == MyClass()) or false end
function R.DefaultKey()
  local k = DEFAULT_GUIDE[MyClass() or ""]
  return k and R.GUIDES[k] and k or nil
end
local function NoGuide(key)
  local g = key and R.GUIDES[key]
  if g then ns.Print(("\"%s\" is a %s guide."):format(g.title, (g.class or ""):lower()))
  else ns.Print("there's no guide for your class yet.") end
end

local TAG = {
  ATTUNE = { "|cffc080ff", "Attunement" },
  KEY = { "|cffff9933", "Key" },
  BIS = { "|cff66b3ff", "BiS" },
  RAID = { "|cffff5555", "Raid" },
  XP = { "|cffffffff", nil },
  PVP = { "|cff4da6ff", "Every game" },
  REP = { "|cffffd200", "Reputation" },
  AVQ = { "|cff33ff99", "Quest credit" },
  DROP = { "|cff66b3ff", "Dungeon drop" },
  BOE = { "|cff1eff00", "BoE: AH or drop" },
  QUEST = { "|cffffd200", "Quest reward" },
  VENDOR = { "|cffe8c46a", "Vendor" },
  CRAFT = { "|cffff9933", "Crafted" },
  T05 = { "|cffc080ff", "Tier 0.5" },
}

-- -------------------------------------------------------------------------
-- State
local function DB()
  AskQuestDB = AskQuestDB or {}
  AskQuestDB.route = AskQuestDB.route or { manual = {} }
  AskQuestDB.route.manual = AskQuestDB.route.manual or {}
  return AskQuestDB.route
end

local function QIof(id)
  if G and G.qi and G.qi[id] then return G.qi[id] end
  for _, g in pairs(R.GUIDES) do if R.Allowed(g) and g.qi and g.qi[id] then return g.qi[id] end end
end
function R.AllQI()
  if allQI then return allQI end
  allQI = {}
  for _, g in pairs(R.GUIDES) do
    if R.Allowed(g) then for id, qi in pairs(g.qi or {}) do allQI[id] = allQI[id] or qi end end
  end
  return allQI
end

local function QDone(id) return ns.IsDone and ns.IsDone(id) or false end
local function QInLog(id) return ns.InLog and ns.InLog(id) or false end

local function QName(id, step)
  local qi = QIof(id)
  if qi then return qi.name end
  local q = ns.quests and ns.quests[id]
  if q then return q[ns.F.NAME] end
  return (step.names and step.names[id]) or ("quest " .. id)
end

local function QXP(id)
  local own = G and G.key ~= "road" and G.qi and G.qi[id]
  if own and (own.xp or 0) > 0 then return own.xp end
  local q = ns.quests and ns.quests[id]
  if q and (q[ns.F.XP] or 0) > 0 then return q[ns.F.XP] end
  local qi = QIof(id)
  return qi and qi.xp or 0
end

local function MapName(map)
  if MAPS[map] then return MAPS[map] end
  if C_Map and C_Map.GetMapInfo then
    local info = C_Map.GetMapInfo(map)
    if info and info.name then return info.name end
  end
  return "?"
end

-- Prerequisites from Forever's quest DB: returns nil when unlocked, else the names still needed.
local function Missing(id)
  local qi = QIof(id)
  if not qi then return nil end
  local need = {}
  if qi.pany and #qi.pany > 0 then
    local any = false
    for _, p in ipairs(qi.pany) do if QDone(p) then any = true break end end
    if not any then need[#need + 1] = qi.pnames[qi.pany[1]] or ("quest " .. qi.pany[1]) end
  end
  for _, p in ipairs(qi.pall or {}) do
    if not QDone(p) then need[#need + 1] = qi.pnames[p] or ("quest " .. p) end
  end
  if #need > 0 then return need end
end
R.Missing = Missing

local function Giver(id)
  local qi = QIof(id)
  if not qi or not qi.givers then return nil end
  for _, g in ipairs(qi.givers) do
    if g[1] > 0 then return g end
  end
  return qi.givers[1]
end

local function PinGiver(id)
  local g = Giver(id)
  if g and g[1] > 0 and (g[3] or 0) > 0 and ns.GoToPoint then
    return ns.GoToPoint(g[3], g[4], g[5], g[2])
  end
  if ns.PointTo then return ns.PointTo(id) end
end

function R.StepDone(step)
  if DB().manual[step.id] then return true end
  if step.every then return false end
  if step.check then
    local ok, v = pcall(step.check)
    if ok and v then return true end
    if not step.q or #step.q == 0 then return false end
  end
  if not step.q or #step.q == 0 then return false end
  for _, id in ipairs(step.q) do
    -- a pickup step is finished once you hold its quests
    if not QDone(id) and not (step.pickup and QInLog(id)) then return false end
  end
  return true
end

local function StepLeft(step)
  local n, xp = 0, 0
  for _, id in ipairs(step.q or {}) do
    if not QDone(id) then n = n + 1; xp = xp + QXP(id) end
  end
  return n, xp
end

-- XP still on offer: every not-done quest counted once
local function RouteXPLeft()
  local seen, xp = {}, 0
  for _, p in ipairs(G.phases) do
    for _, s in ipairs(p.steps) do
      for _, id in ipairs(s.q or {}) do
        if not seen[id] then
          seen[id] = true
          if not QDone(id) then xp = xp + QXP(id) end
        end
      end
    end
  end
  return xp
end

local function XPTo60()
  local lvl = UnitLevel("player") or 1
  if lvl >= 60 then return 0, lvl end
  local need = (UnitXPMax("player") or 0) - (UnitXP("player") or 0)
  for l = lvl + 1, 59 do need = need + (XP_TO_NEXT[l] or 0) end
  return need, lvl
end

function R.NextStep()
  for pi, p in ipairs(G.phases) do
    for si, s in ipairs(p.steps) do
      if not s.every and not s.info and not R.StepDone(s) then return s, p, pi, si end
    end
  end
end

-- Pin a step: its own spot, else the giver of its first open quest.
local function PinStep(step)
  if step.at and ns.GoToPoint then
    return ns.GoToPoint(step.at[1], step.at[2], step.at[3], step.at[4])
  end
  for _, id in ipairs(step.q or {}) do
    local g = Giver(id)
    if not QDone(id) and g and (g[3] or 0) > 0 then return PinGiver(id) end
    local q = ns.quests and ns.quests[id]
    if q and not QDone(id) and (q[ns.F.GMAP] or 0) > 0 then
      return ns.PointTo(id)
    end
  end
  ns.Print(("%s: no map spot to pin (inside a dungeon or from a drop)."):format(step.title))
end

-- -------------------------------------------------------------------------
-- Questie: open a quest in Questie's Journey window, and borrow its quest tooltip.
local function QuestieModule(name)
  if not (QuestieLoader and QuestieLoader.ImportModule) then return nil end
  local ok, m = pcall(QuestieLoader.ImportModule, QuestieLoader, name)
  if ok and type(m) == "table" then return m end
end

local function QuestieKnows(id)
  local DBm = QuestieModule("QuestieDB")
  if not (DBm and DBm.GetQuest) then return false end
  local ok, q = pcall(DBm.GetQuest, id)
  return ok and q ~= nil
end

function R.OpenInQuestie(id, name)
  local J = QuestieModule("QuestieJourney")
  if not (J and J.OpenTab) then
    ns.Print("Questie isn't loaded, so its quest window can't open.")
    return
  end
  local ok, shown = pcall(J.OpenTab, "quests")
  if not ok or not shown then return end -- Questie still loading or you're in combat; it says so itself
  local W = QuestieModule("JourneyWindow")
  if QuestieKnows(id) and W and W.OpenLink and pcall(W.OpenLink, "quest", id) then return end
  -- Not in Questie's data: search for it by name in the same window
  local P = J.private
  if P and P.quests and P.quests.ShowSearch then pcall(P.quests.ShowSearch, name) end
end

-- Questie's own quest lines (name, status, description) at the top of a tooltip; false when Questie can't.
local function QuestieTooltip(id)
  if not QuestieKnows(id) then return false end
  local L = QuestieModule("JourneyLinks")
  if not (L and L.FillTooltip) then return false end
  return pcall(L.FillTooltip, "quest", id)
end

-- -------------------------------------------------------------------------
-- Window: phases and steps on the left, the selected step as a numbered checklist on the right.
local Commas = function(n) return ns.Commas and ns.Commas(n) or tostring(n) end

local COL = {
  gold = "|cffffd100", head = "|cfff2c94c", label = "|cff8ab4f8", text = "|cffe6e6e6", dim = "|cff8c8c8c",
  done = "|cff5fd068", log = "|cffffb84d", lock = "|cffff6b6b", xp = "|cff9be38f", warn = "|cffff9f43",
}
local TAGCOL = {
  ATTUNE = { 0.72, 0.52, 1.00, "Attunement" }, KEY = { 1.00, 0.60, 0.20, "Dungeon key" },
  BIS = { 0.40, 0.70, 1.00, "BiS gear" }, RAID = { 1.00, 0.36, 0.36, "Raid" }, XP = { 0.80, 0.80, 0.80, "Leveling" },
  PVP = { 0.30, 0.65, 1.00, "Every game" }, REP = { 1.00, 0.82, 0.00, "Reputation" },
  AVQ = { 0.20, 1.00, 0.60, "Quest credit" },
  DROP = { 0.40, 0.70, 1.00, "Dungeon drop" }, BOE = { 0.12, 1.00, 0.00, "BoE: buy on the AH or farm it" },
  QUEST = { 1.00, 0.82, 0.00, "Quest reward" }, VENDOR = { 0.91, 0.77, 0.42, "Vendor" },
  CRAFT = { 1.00, 0.60, 0.20, "Crafted" }, T05 = { 0.72, 0.52, 1.00, "Tier 0.5 hand-in" },
}
local ICON = {
  done = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14:14|t",
  partial = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14:14|t",
  locked = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14:14|t",
  pin = "|TInterface\\Minimap\\Tracking\\None:14:14|t",
  quest = "|TInterface\\GossipFrame\\AvailableQuestIcon:14:14|t",
  turnin = "|TInterface\\GossipFrame\\ActiveQuestIcon:14:14|t",
  every = "|TInterface\\Buttons\\UI-RefreshButton:14:14|t",
}
local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end

local WIN_W, WIN_H, NAV_W = 960, 640, 280
local DET_W = WIN_W - NAV_W - 70
local win, navScroll, navChild, detScroll, detChild, xpBar, xpText, hideBtn, restoreButton
local selected, selPhase, selIndex
local navPool, navUsed, detPool, detUsed = {}, 0, {}, 0
local Redraw

local function NewRow(parent)
  local r = CreateFrame("Button", nil, parent)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints()
  r.bar = r:CreateTexture(nil, "BORDER"); r.bar:SetPoint("TOPLEFT"); r.bar:SetPoint("BOTTOMLEFT"); r.bar:SetWidth(3)
  r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.fs:SetJustifyH("LEFT"); r.fs:SetJustifyV("TOP"); r.fs:SetSpacing(3)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.05)
  r:SetScript("OnClick", function(self, button) if self.onClick then self.onClick(button) end end)
  r:SetScript("OnEnter", function(self)
    if not self.tip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self.questId and self.questieTip and self.questieTip(self.questId) then
      GameTooltip:AddLine(" ")
      for i = 2, #self.tip do GameTooltip:AddLine(self.tip[i], 1, 1, 1, true) end
    else
      for i, line in ipairs(self.tip) do
        if i == 1 then GameTooltip:SetText(line, 1, 0.82, 0) else GameTooltip:AddLine(line, 1, 1, 1, true) end
      end
    end
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

-- One block of text. o: indent, font, bg {r,g,b,a}, bar {r,g,b}, pad, onClick, tip, questId, width
local function Put(pool, which, parent, width, y, text, o)
  o = o or {}
  local idx
  if which == "nav" then navUsed = navUsed + 1; idx = navUsed else detUsed = detUsed + 1; idx = detUsed end
  local r = pool[idx]
  if not r then r = NewRow(parent); pool[idx] = r end
  r:Show()
  local indent, pad = o.indent or 0, o.pad or 3
  r.fs:SetFontObject(o.font or "GameFontHighlight")
  r.fs:ClearAllPoints()
  r.fs:SetPoint("TOPLEFT", (o.bar and 10 or 6), -pad)
  r.fs:SetWidth(width - indent - (o.bar and 16 or 12))
  r.fs:SetText(text)
  if o.bg then r.bg:SetColorTexture(o.bg[1], o.bg[2], o.bg[3], o.bg[4] or 0.08); r.bg:Show() else r.bg:Hide() end
  if o.bar then r.bar:SetColorTexture(o.bar[1], o.bar[2], o.bar[3], 1); r.bar:Show() else r.bar:Hide() end
  local h = r.fs:GetStringHeight() + pad * 2
  r:ClearAllPoints()
  r:SetPoint("TOPLEFT", parent, "TOPLEFT", indent, -y)
  r:SetSize(width - indent, h)
  r.onClick, r.tip, r.questId, r.questieTip = o.onClick, o.tip, o.questId, o.questieTip
  r:EnableMouse(o.onClick ~= nil or o.tip ~= nil)
  return y + h + (o.gap or 2), r
end

local function StepState(s)
  if s.every and not DB().manual[s.id] then return "every" end
  if R.StepDone(s) then return "done" end
  for _, id in ipairs(s.q or {}) do
    if QDone(id) or QInLog(id) then return "partial" end
  end
  return "todo"
end

local listMode
local function Select(s, p, i)
  selected, selPhase, selIndex = s, p, i
  listMode = false
  if detScroll then detScroll:SetVerticalScroll(0) end
  Redraw()
end

-- ---- left pane
local navY = {}
local function DrawNav(nxt)
  for i = 1, navUsed do navPool[i]:Hide() end
  navUsed = 0
  local y, db = 4, DB()
  for pi, p in ipairs(G.phases) do
    local total, doneN = 0, 0
    for _, s in ipairs(p.steps) do
      if not s.every and not s.info then total = total + 1; if R.StepDone(s) then doneN = doneN + 1 end end
    end
    local col = doneN == total and COL.done or COL.head
    y = Put(navPool, "nav", navChild, NAV_W, y,
      total == 0 and ("%s%d. %s|r\n%s%s|r"):format(COL.head, pi, p.title, COL.dim, p.sub or "every game")
        or ("%s%d. %s|r\n%s%s%s  -  %d of %d steps done|r"):format(col, pi, p.title, COL.dim, p.sub and "" or "level ", p.sub or p.lvl, doneN, total),
      { font = "GameFontNormal", bg = { 1, 0.82, 0, 0.06 }, pad = 5, gap = 3 })
    for si, s in ipairs(p.steps) do
      local st = StepState(s)
      if not (db.hideDone and st == "done" and s ~= selected) then
        local icon = st == "done" and ICON.done or st == "partial" and ICON.partial or st == "every" and ICON.every or ("|cff555555" .. "  o  " .. "|r")
        local tc = TAGCOL[s.tag] or TAGCOL.XP
        local name = st == "done" and (COL.dim .. s.title .. "|r") or (s == nxt and (COL.gold .. s.title .. "|r") or s.title)
        local isSel = s == selected
        local r
        navY[s] = y
        y, r = Put(navPool, "nav", navChild, NAV_W, y, icon .. " " .. name .. (s == nxt and ("  " .. COL.gold .. "<< next|r") or ""),
          { indent = 8, font = "GameFontHighlightSmall", bar = { tc[1], tc[2], tc[3] },
            bg = isSel and { 0.25, 0.45, 0.9, 0.35 } or nil, pad = 4, gap = 1,
            onClick = function(button)
              if button == "RightButton" then
                DB().manual[s.id] = not DB().manual[s.id] or nil
                Redraw()
              else
                Select(s, pi, si)
              end
            end,
            tip = { s.title, "Click: show this step.", "Right-click: mark it done / not done by hand." } })
      end
    end
    y = y + 8
  end
  navChild:SetHeight(y + 10)
end

-- ---- right pane
local function QuestStatus(id)
  if QDone(id) then return "done", COL.done .. "Done|r" end
  if QInLog(id) then
    local complete = C_QuestLog and C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)
    if complete then return "ready", COL.done .. "Ready to turn in|r" end
    return "log", COL.log .. "In your log|r"
  end
  local qi = QIof(id)
  local miss = Missing(id)
  if miss then return "locked", COL.lock .. "Locked|r", miss end
  if qi and (UnitLevel("player") or 0) < (qi.req or 0) then return "level", COL.lock .. "Needs level " .. qi.req .. "|r" end
  if qi and qi.minrep and G and G.repNow and G.repNow() < qi.minrep then
    return "level", COL.lock .. "Needs " .. (qi.minrepName or "more reputation") .. "|r"
  end
  return "open", COL.label .. "Ready to pick up|r"
end

local function Spot(n)
  if not n then return "" end
  if n[1] > 0 and (n[3] or 0) > 0 then
    return ("%s%s|r  %s(%s %.1f, %.1f)|r"):format(COL.text, n[2], COL.dim, MapName(n[3]), n[4], n[5])
  elseif n[1] > 0 then
    return COL.text .. n[2] .. "|r  " .. COL.dim .. "(inside the dungeon)|r"
  end
  return COL.dim .. (n[2] or "an item or object") .. "|r"
end

local function QuestCard(y, n, id, s)
  local qi = QIof(id) or {}
  local name = QName(id, s)
  local key, label, miss = QuestStatus(id)
  local xp = QXP(id)
  local lvl = UnitLevel("player") or 0
  local L = {}
  L[#L + 1] = ("%s%d.|r  %s%s|r     %s"):format(COL.gold, n, key == "done" and COL.dim or COL.gold, name, label)
  L[#L + 1] = ("%sQuest level %d  -  you can take it at %s%d|r%s%s|r"):format(COL.dim, qi.lvl or 0,
    lvl < (qi.req or 0) and COL.lock or "", qi.req or 0, COL.dim, (xp > 0 and ("  -  " .. COL.xp .. Commas(xp) .. " XP|r") or "")
    .. (qi.rep and ("  -  " .. COL.head .. qi.rep .. "|r") or ""))
  if key ~= "done" then
    local g = Giver(id)
    if key == "log" or key == "ready" then
      L[#L + 1] = ICON.done .. " " .. COL.dim .. "Picked up already|r"
    else
      L[#L + 1] = ICON.quest .. " " .. COL.label .. "Pick up from:|r " .. Spot(g)
    end
    if miss then L[#L + 1] = "      " .. COL.lock .. "First finish: " .. table.concat(miss, ", ") .. "|r" end
    if qi.what and qi.what ~= "" and key ~= "ready" then
      L[#L + 1] = "      " .. COL.label .. "Do:|r " .. COL.text .. qi.what .. "|r"
    end
    local e = qi.enders and qi.enders[1]
    if e then
      local same = g and e[1] > 0 and g[1] == e[1]
      L[#L + 1] = ICON.turnin .. " " .. COL.label .. "Turn in to:|r " .. Spot(e) .. (same and (COL.dim .. "  (same NPC)|r") or "")
    end
    if qi.why and qi.why ~= "" then L[#L + 1] = "      " .. COL.label .. "Why:|r " .. COL.dim .. qi.why .. "|r" end
    local rep = DB().reports and DB().reports[id]
    if rep and key ~= "log" and key ~= "ready" then
      L[#L + 1] = "      " .. COL.lock .. rep.npc .. " did not offer this when you talked to them at level " .. rep.level .. ".|r"
    end
  end
  local barc = key == "done" and { 0.37, 0.82, 0.41 } or (key == "log" or key == "ready") and { 1, 0.72, 0.3 }
    or (key == "locked" or key == "level") and { 1, 0.42, 0.42 } or { 0.54, 0.71, 0.97 }
  local tip = { name }
  if qi.what and qi.what ~= "" then tip[#tip + 1] = "What you do: " .. qi.what end
  if qi.why and qi.why ~= "" then tip[#tip + 1] = "Why: " .. qi.why end
  tip[#tip + 1] = "Click: open in Questie.   Shift-click: pin the giver.   Right-click: pin the turn-in."
  local r
  y, r = Put(detPool, "det", detChild, DET_W, y, table.concat(L, "\n"), {
    font = "GameFontHighlightSmall", bar = barc, bg = { 1, 1, 1, key == "done" and 0.02 or 0.045 }, pad = 7, gap = 6,
    onClick = function(button)
      if button == "RightButton" then ns.PointTo(id, "ender")
      elseif IsShiftKeyDown() then PinGiver(id)
      else R.OpenInQuestie(id, name) end
    end,
    tip = tip, questId = id, questieTip = QuestieTooltip })
  return y
end

local qlPool, qlUsed = {}, 0
local function StepQuestKinds(s)
  local found, labels = {}, {}
  local F, quests = ns.F, ns.quests
  for _, id in ipairs(s.q or {}) do
    local q = quests and quests[id]
    local kind = q and F and q[F.KIND]
    if (not kind or kind == 0) and ns.QuestieKind then kind = ns.QuestieKind(id) end
    if kind == 1 then found.Elite = true elseif kind == 2 then found.Dungeon = true end
  end
  if found.Elite then labels[#labels + 1] = "Elite" end
  if found.Dungeon then labels[#labels + 1] = "Dungeon" end
  return table.concat(labels, " / ")
end
local function DrawDetail(nxt)
  for i = 1, detUsed do detPool[i]:Hide() end
  detUsed = 0
  for i = 1, qlUsed do qlPool[i]:Hide() end
  qlUsed = 0
  local s, pi, si = selected, selPhase, selIndex
  if not s then return end
  local p = G.phases[pi]
  local tc = TAGCOL[s.tag] or TAGCOL.XP
  local y = 4
  y = Put(detPool, "det", detChild, DET_W, y, ("%sPhase %d - %s  -  step %d of %d|r"):format(COL.dim, pi, p.title, si, #p.steps),
    { font = "GameFontDisableSmall", gap = 0 })
  local st = StepState(s)
  y = Put(detPool, "det", detChild, DET_W, y, (st == "done" and (ICON.done .. " ") or "") .. COL.gold .. s.title .. "|r",
    { font = "GameFontNormalLarge", gap = 2 })
  local badge = Hex(tc) .. tc[4] .. "|r"
  local n, xp = StepLeft(s)
  local questKinds = StepQuestKinds(s)
  local meta = badge .. (questKinds ~= "" and ("   " .. COL.warn .. "[" .. questKinds .. "]|r") or "")
    .. (n > 0 and ("   " .. COL.dim .. n .. " quest" .. (n > 1 and "s" or "") .. " left|r") or "")
    .. (xp > 0 and ("   " .. COL.xp .. Commas(xp) .. " XP|r") or "") .. (s.gain and ("   " .. COL.head .. s.gain .. "|r") or "")
    .. (s.every and ("   " .. COL.label .. "every game|r") or "") .. (s == nxt and ("   " .. COL.gold .. "<< your next step|r") or "")
  y = Put(detPool, "det", detChild, DET_W, y, meta, { font = "GameFontHighlightSmall", gap = 8 })

  local where
  if s.at then where = ("%s, %s %.1f, %.1f"):format(s.at[4], MapName(s.at[1]), s.at[2], s.at[3]) elseif s.where then where = s.where end
  if where then
    y = Put(detPool, "det", detChild, DET_W, y, ICON.pin .. " " .. COL.label .. "Go to:|r " .. COL.text .. where .. "|r" ..
      (s.at and ("   " .. COL.dim .. "(click to pin on your map)|r") or ""),
      { font = "GameFontHighlight", bg = { 0.54, 0.71, 0.97, 0.08 }, pad = 6, gap = 6,
        onClick = s.at and function() PinStep(s) end or nil, tip = s.at and { where, "Click: pin it on your map." } or nil })
  end
  if s.why then
    y = Put(detPool, "det", detChild, DET_W, y, COL.label .. "Why this step|r\n" .. COL.text .. s.why .. "|r",
      { font = "GameFontHighlight", bar = { tc[1], tc[2], tc[3] }, bg = { tc[1], tc[2], tc[3], 0.07 }, pad = 7, gap = 6 })
  end
  y = Put(detPool, "det", detChild, DET_W, y, COL.label .. "Notes|r\n" .. COL.text .. s.text .. "|r",
    { font = "GameFontHighlight", pad = 4, gap = 6 })
  if s.also and st ~= "done" then
    y = Put(detPool, "det", detChild, DET_W, y, COL.dim .. s.also .. "|r", { font = "GameFontHighlightSmall", gap = 6 })
  end
  if s.warn then
    y = Put(detPool, "det", detChild, DET_W, y, COL.warn .. "Not confirmed:|r " .. COL.text .. s.warn .. "|r",
      { font = "GameFontHighlightSmall", bar = { 1, 0.62, 0.26 }, bg = { 1, 0.62, 0.26, 0.07 }, pad = 6, gap = 8 })
  end
  if s.walk and #s.walk > 0 then
    y = Put(detPool, "det", detChild, DET_W, y + 4, COL.head .. "Do this, in order|r", { font = "GameFontNormalLarge", gap = 6 })
    local current
    for k, w in ipairs(s.walk) do
      local text, kind, ids, at, chk = w[1], w[2], w[3] or {}, w[4], w[5]
      local ok = #ids > 0
      for _, id in ipairs(ids) do
        local d = QDone(id)
        if kind == "a" then d = d or QInLog(id)
        elseif kind == "d" then d = d or (QInLog(id) and C_QuestLog and C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)) end
        if not d then ok = false end
      end
      if kind == "g" then ok = st == "done" end
      if chk then local good, v = pcall(chk); ok = good and v and true or false end
      if s.every and not chk and #ids == 0 then ok = false end
      local isCur = not ok and not current
      if isCur then current = k end
      local verb = kind == "a" and ICON.quest or kind == "t" and ICON.turnin or (kind == "g" or at) and ICON.pin or ""
      if at then text = text .. COL.dim .. ("  (%s %.1f, %.1f)"):format(MapName(at[1]), at[2], at[3]) .. "|r" end
      local num = ok and ICON.done or (isCur and (COL.gold .. ">>|r") or (COL.dim .. k .. ".|r"))
      local body = ok and (COL.dim .. text .. "|r") or (isCur and (COL.gold .. text .. "|r") or (COL.text .. text .. "|r"))
      y = Put(detPool, "det", detChild, DET_W, y, num .. " " .. verb .. " " .. body, {
        font = isCur and "GameFontHighlight" or "GameFontHighlightSmall",
        bg = isCur and { 1, 0.82, 0, 0.10 } or nil, bar = isCur and { 1, 0.82, 0 } or nil, pad = isCur and 6 or 3, gap = 3,
        onClick = (at or #ids > 0) and function(button)
          local id = ids[1]
          if at and (button ~= "RightButton" or not id) and not (id and IsShiftKeyDown()) then
            ns.GoToPoint(at[1], at[2], at[3], at[4])
          elseif button == "RightButton" then ns.PointTo(id, "ender")
          elseif kind == "a" or IsShiftKeyDown() then PinGiver(id)
          else R.OpenInQuestie(id, QName(id, s)) end
        end or nil,
        tip = at and { text, "Click: pin " .. (at[4] or "this spot") .. " on your map.", id and "Shift-click: the quest in Questie." or nil }
          or (#ids > 0) and { text, kind == "a" and "Click: pin the quest giver on your map." or "Click: open the quest in Questie.  Shift-click: pin the giver.", "Right-click: pin where you turn it in." } or nil })
    end
    y = y + 8
  end
  if s.q and #s.q > 0 then
    y = Put(detPool, "det", detChild, DET_W, y + 4, COL.head .. "Quest details|r   " .. COL.dim .. "click a quest to open it in Questie|r",
      { font = "GameFontNormal", gap = 6 })
    local n2, doneList = 0, {}
    for _, id in ipairs(s.q) do
      if QDone(id) then doneList[#doneList + 1] = id else n2 = n2 + 1; y = QuestCard(y, n2, id, s) end
    end
    if #doneList > 0 then
      local names = {}
      for _, id in ipairs(doneList) do names[#names + 1] = QName(id, s) end
      y = Put(detPool, "det", detChild, DET_W, y + 2, ICON.done .. " " .. COL.dim .. "Already done: " .. table.concat(names, ", ") .. "|r",
        { font = "GameFontHighlightSmall", gap = 6 })
    end
  end
  detChild:SetHeight(y + 20)
end

-- ---- right pane, list mode: every quest of the guide as one checklist, laid out like
-- AskAH's shopping list (a table with a header row and one row per quest).
local QCOLW = { 150, 150, 92 } -- Giver, Where, Status (the quest name takes the rest)

local function QLRow()
  qlUsed = qlUsed + 1
  local r = qlPool[qlUsed]
  if not r then
    r = CreateFrame("Button", nil, detChild)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints()
    r.bar = r:CreateTexture(nil, "BORDER"); r.bar:SetPoint("TOPLEFT"); r.bar:SetPoint("BOTTOMLEFT"); r.bar:SetWidth(3)
    r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.05)
    r.cols = {}
    local right = -6
    for i = #QCOLW, 1, -1 do
      local fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      fs:SetJustifyH("LEFT"); fs:SetWordWrap(false)
      fs:SetWidth(QCOLW[i] - 6)
      fs:SetPoint("LEFT", r, "RIGHT", right - QCOLW[i], 0)
      r.cols[i] = fs
      right = right - QCOLW[i]
    end
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.name:SetJustifyH("LEFT"); r.name:SetWordWrap(false)
    r.name:SetPoint("LEFT", 8, 0)
    r.name:SetPoint("RIGHT", r, "RIGHT", right - 6, 0)
    r:SetScript("OnClick", function(self, button) if self.onClick then self.onClick(button) end end)
    r:SetScript("OnEnter", function(self)
      if not self.tip then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      for i, line in ipairs(self.tip) do
        if i == 1 then GameTooltip:SetText(line, 1, 0.82, 0) else GameTooltip:AddLine(line, 1, 1, 1, true) end
      end
      GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    qlPool[qlUsed] = r
  end
  r:Show()
  return r
end

-- Every quest of the guide, in route order, once each: walk lines first (their order is
-- the order you do them), then the step's own quest list.
function R.QuestList(g)
  g = g or G
  local out, seen = {}, {}
  for pi, p in ipairs(g.phases or {}) do
    for _, s in ipairs(p.steps) do
      local function add(id)
        if id and id > 0 and not seen[id] then
          seen[id] = true
          out[#out + 1] = { id = id, step = s, phase = pi }
        end
      end
      for _, w in ipairs(s.walk or {}) do for _, id in ipairs(w[3] or {}) do add(id) end end
      for _, id in ipairs(s.q or {}) do add(id) end
    end
  end
  return out
end

local function ShortSpot(n)
  if not n then return COL.dim .. "-|r", nil end
  if n[1] > 0 and (n[3] or 0) > 0 then
    return ("%s %.0f, %.0f"):format(MapName(n[3]), n[4], n[5]), true
  elseif n[1] > 0 then
    return COL.dim .. "no map pin (indoors)|r"
  end
  return COL.dim .. "from an item|r"
end

local QSHORT = {
  done = COL.done .. "Done|r", ready = COL.done .. "Turn in|r", log = COL.log .. "In your log|r",
  locked = COL.lock .. "Locked|r", open = COL.label .. "Pick up|r",
}

local function DrawQuestList()
  for i = 1, detUsed do detPool[i]:Hide() end
  detUsed = 0
  for i = 1, qlUsed do qlPool[i]:Hide() end
  qlUsed = 0
  local list = R.QuestList()
  local counts = { done = 0, open = 0, log = 0, ready = 0 }
  local rows = {}
  for _, e in ipairs(list) do
    local key, label, miss = QuestStatus(e.id)
    e.key, e.label, e.miss = key, label, miss
    counts[key] = (counts[key] or 0) + 1
  end
  local y = 4
  y = Put(detPool, "det", detChild, DET_W, y, COL.gold .. "Quest list|r", { font = "GameFontNormalLarge", gap = 2 })
  y = Put(detPool, "det", detChild, DET_W, y,
    ("%s%d of %d quests done|r   %s%d to pick up now|r   %s%d in your log|r   %s%d ready to turn in|r"):format(
      COL.done, counts.done, #list, COL.label, counts.open, COL.log, counts.log, COL.done, counts.ready),
    { font = "GameFontHighlightSmall", gap = 4 })
  y = Put(detPool, "det", detChild, DET_W, y,
    COL.dim .. "Every quest this guide uses, in order. Rows tick themselves. Click: pin the giver (or the turn-in once it's in your log). Right-click: open it in Questie. Click a step on the left to go back to the step view.|r",
    { font = "GameFontHighlightSmall", gap = 8 })
  local db = DB()
  local lastPhase
  local stripe = false
  for _, e in ipairs(list) do
    if not (db.hideDone and e.key == "done") then
      if e.phase ~= lastPhase then
        lastPhase = e.phase
        local h = QLRow()
        h.bg:SetColorTexture(1, 0.82, 0, 0.08); h.bg:Show()
        h.bar:SetColorTexture(1, 0.82, 0, 1); h.bar:Show()
        h.name:SetFontObject("GameFontNormal")
        h.name:SetText(("%d. %s"):format(e.phase, G.phases[e.phase].title))
        local heads = { "Giver", "Where", "Status" }
        for i = 1, 3 do h.cols[i]:SetFontObject("GameFontDisableSmall"); h.cols[i]:SetText(heads[i]) end
        h.onClick, h.tip = nil, nil
        h:EnableMouse(false)
        h:ClearAllPoints(); h:SetPoint("TOPLEFT", detChild, "TOPLEFT", 0, -y); h:SetSize(DET_W, 22)
        y = y + 24
        stripe = false
      end
      local r = QLRow()
      local id, key = e.id, e.key
      local name = QName(id, e.step)
      local qi = QIof(id) or {}
      local inLog = key == "log" or key == "ready"
      local who = inLog and qi.enders and qi.enders[1] or Giver(id)
      local icon = key == "done" and ICON.done or (inLog and ICON.turnin) or (key == "locked" and ICON.locked) or ICON.quest
      r.name:SetFontObject("GameFontHighlightSmall")
      r.name:SetText(icon .. " " .. (key == "done" and (COL.dim .. name .. "|r") or (COL.text .. name .. "|r")))
      for i = 1, 3 do r.cols[i]:SetFontObject("GameFontHighlightSmall") end
      local whoName = who and who[1] > 0 and who[2] or (who and who[2]) or "?"
      r.cols[1]:SetText(key == "done" and (COL.dim .. whoName .. "|r") or whoName)
      local spot, pinnable = ShortSpot(who)
      r.cols[2]:SetText(key == "done" and (COL.dim .. spot .. "|r") or spot)
      local st = QSHORT[key] or (key == "level" and (COL.lock .. "Level " .. (qi.req or "?") .. "|r")) or e.label
      r.cols[3]:SetText(st)
      r.bg:SetColorTexture(1, 1, 1, 0.035)
      if stripe then r.bg:Show() else r.bg:Hide() end
      stripe = not stripe
      local barc = key == "done" and { 0.37, 0.82, 0.41 } or inLog and { 1, 0.72, 0.3 }
        or (key == "locked" or key == "level") and { 1, 0.42, 0.42 } or { 0.54, 0.71, 0.97 }
      r.bar:SetColorTexture(barc[1], barc[2], barc[3], 1); r.bar:Show()
      local tip = { name, ("Step: %s"):format(e.step.title) }
      if who then tip[#tip + 1] = (inLog and "Turn in to: " or "Pick up from: ") .. who[2] .. (pinnable and (" (" .. spot .. ")") or "") end
      if e.miss then tip[#tip + 1] = "First finish: " .. table.concat(e.miss, ", ") end
      if qi.what and qi.what ~= "" then tip[#tip + 1] = "Do: " .. qi.what end
      tip[#tip + 1] = "Click: pin " .. (inLog and "the turn-in" or "the giver") .. " on your map.  Right-click: open in Questie."
      r.tip = tip
      r.onClick = function(button)
        if button == "RightButton" then R.OpenInQuestie(id, name)
        elseif inLog then ns.PointTo(id, "ender")
        else PinGiver(id) end
      end
      r:EnableMouse(true)
      r:ClearAllPoints(); r:SetPoint("TOPLEFT", detChild, "TOPLEFT", 0, -y); r:SetSize(DET_W, 20)
      y = y + 20
    end
  end
  if #list == 0 then
    y = Put(detPool, "det", detChild, DET_W, y, COL.dim .. "This guide has no quests.|r", { font = "GameFontHighlightSmall" })
  end
  detChild:SetHeight(y + 20)
end

local titleFS, listBtn
local function DrawHeader()
  if G.header then
    local lo, hi, v, text, c = G.header()
    if xpBar then
      xpBar:SetMinMaxValues(lo, math.max(hi, lo + 1)); xpBar:SetValue(v)
      xpBar:SetStatusBarColor(c and c[1] or 0.58, c and c[2] or 0, c and c[3] or 0.55)
    end
    if xpText then xpText:SetText(text) end
    return
  end
  if xpBar then xpBar:SetStatusBarColor(0.58, 0.0, 0.55) end
  local need, lvl = XPTo60()
  local total = 0
  for l = lvl, 59 do total = total + (XP_TO_NEXT[l] or 0) end
  if xpBar then
    xpBar:SetMinMaxValues(0, math.max(total, 1))
    xpBar:SetValue(math.max(total - need, 0))
  end
  if xpText then
    xpText:SetText(lvl >= 60 and (COL.done .. "Level 60|r") or
      ("Level %d   -   %s XP to 60   -   the route's quests still give %s XP"):format(lvl, Commas(need), Commas(RouteXPLeft())))
  end
end

Redraw = function()
  if not win or not win:IsShown() then return end
  local nxt, np, npi, nsi = R.NextStep()
  if not selected then
    if nxt then selected, selPhase, selIndex = nxt, npi, nsi else selected, selPhase, selIndex = G.phases[1].steps[1], 1, 1 end
  end
  DrawHeader()
  DrawNav(nxt)
  if listMode then DrawQuestList() else DrawDetail(nxt) end
  if listBtn then listBtn:SetText(listMode and "Step view" or "Quest list") end
end
R.Redraw = Redraw

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22); b:SetText(text); b:SetScript("OnClick", onClick)
  return b
end

local function EnsureRestoreButton()
  if restoreButton then return restoreButton end
  restoreButton = CreateFrame("Button", "AskQuestRouteRestoreButton", UIParent, "UIPanelButtonTemplate")
  restoreButton:SetSize(78, 24)
  local p = AskQuestDB and AskQuestDB.routeMiniPos
  if p and p[1] and p[2] and p[3] then restoreButton:SetPoint(p[1], UIParent, p[1], p[2], p[3])
  else restoreButton:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 24, -210) end
  restoreButton:SetText("Guide")
  restoreButton:SetFrameStrata("DIALOG")
  restoreButton:SetClampedToScreen(true)
  restoreButton:SetMovable(true)
  restoreButton:RegisterForDrag("LeftButton")
  restoreButton:SetScript("OnDragStart", restoreButton.StartMoving)
  restoreButton:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, _, x, y = self:GetPoint(1)
    AskQuestDB = AskQuestDB or {}
    AskQuestDB.routeMiniPos = { point, x, y }
  end)
  restoreButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  restoreButton:SetScript("OnClick", function(self, which)
    if which == "RightButton" then R.GuideMenu(self) return end
    self:Hide()
    if win then win:Show() end
  end)
  restoreButton:Hide()
  return restoreButton
end

local function GoNext()
  local s, p, pi, si = R.NextStep()
  if not s then return end
  Select(s, pi, si)
  if navScroll and navY[s] then
    navScroll:SetVerticalScroll(math.min(math.max(0, navY[s] - 80), navScroll:GetVerticalScrollRange()))
  end
end

local function Step(delta)
  if not selected then return end
  local pi, si = selPhase, selIndex + delta
  while G.phases[pi] do
    if G.phases[pi].steps[si] then return Select(G.phases[pi].steps[si], pi, si) end
    if delta > 0 then pi, si = pi + 1, 1 else pi = pi - 1; si = G.phases[pi] and #G.phases[pi].steps or 0 end
  end
end

local function Create()
  win = CreateFrame("Frame", "AskQuestRouteWindow", UIParent, ns.WindowTemplate())
  win:SetSize(WIN_W, WIN_H)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
  titleFS = ns.Skin(win, G.title)
  if win.closeButton then
    -- X dismisses the guide; Min explicitly keeps the one-click reopen button.
    win.closeButton:SetScript("OnClick", function()
      win:Hide()
      if restoreButton then restoreButton:Hide() end
    end)
  end
  tinsert(UISpecialFrames, "AskQuestRouteWindow")

  -- top: XP bar and buttons
  xpBar = CreateFrame("StatusBar", nil, win)
  xpBar:SetPoint("TOPLEFT", 16, -38); xpBar:SetSize(WIN_W - 500, 18)
  xpBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  xpBar:SetStatusBarColor(0.58, 0.0, 0.55)
  local xbg = xpBar:CreateTexture(nil, "BACKGROUND"); xbg:SetAllPoints(); xbg:SetColorTexture(0, 0, 0, 0.5)
  xpText = xpBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  xpText:SetPoint("CENTER")

  hideBtn = Button(win, DB().hideDone and "Show done" or "Hide done", 100, function(self)
    DB().hideDone = not DB().hideDone
    self:SetText(DB().hideDone and "Show done" or "Hide done")
    Redraw()
  end)
  hideBtn:SetPoint("TOPRIGHT", -16, -36)
  local nextB = Button(win, "Go to next step", 140, GoNext)
  nextB:SetPoint("RIGHT", hideBtn, "LEFT", -6, 0)
  listBtn = Button(win, "Quest list", 100, function()
    listMode = not listMode
    if detScroll then detScroll:SetVerticalScroll(0) end
    Redraw()
  end)
  listBtn:SetPoint("RIGHT", nextB, "LEFT", -6, 0)
  local guidesB = Button(win, "Guides", 84, function(self) R.GuideMenu(self) end)
  guidesB:SetPoint("RIGHT", listBtn, "LEFT", -6, 0)

  -- left: phases and steps
  local navBg = win:CreateTexture(nil, "BACKGROUND", nil, 1)
  navBg:SetPoint("TOPLEFT", 12, -64); navBg:SetSize(NAV_W + 22, WIN_H - 64 - 40)
  navBg:SetColorTexture(0, 0, 0, 0.25)
  navScroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  navScroll:SetPoint("TOPLEFT", 14, -66); navScroll:SetSize(NAV_W, WIN_H - 64 - 44)
  navChild = CreateFrame("Frame", nil, navScroll); navChild:SetSize(NAV_W, 10)
  navScroll:SetScrollChild(navChild)

  -- right: the selected step
  detScroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  detScroll:SetPoint("TOPLEFT", NAV_W + 46, -66); detScroll:SetSize(DET_W, WIN_H - 64 - 44)
  detChild = CreateFrame("Frame", nil, detScroll); detChild:SetSize(DET_W, 10)
  detScroll:SetScrollChild(detChild)

  -- bottom: step navigation
  local prevB = Button(win, "< Previous", 100, function() Step(-1) end)
  prevB:SetPoint("BOTTOMLEFT", NAV_W + 46, 10)
  local nextS = Button(win, "Next >", 100, function() Step(1) end)
  nextS:SetPoint("LEFT", prevB, "RIGHT", 6, 0)
  local mark = Button(win, "Mark step done", 130, function()
    if selected then DB().manual[selected.id] = not DB().manual[selected.id] or nil; Redraw() end
  end)
  mark:SetPoint("LEFT", nextS, "RIGHT", 6, 0)
  local minimize = Button(win, "Min", 48, function()
    EnsureRestoreButton():Show()
    win:Hide()
  end)
  minimize:SetPoint("BOTTOMRIGHT", -16, 10)
  local foot = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  foot:SetPoint("BOTTOMLEFT", 16, 14)
  foot:SetText(G.foot or "Steps tick themselves as you play.")
  win.foot = foot

  win:SetScript("OnShow", function() Redraw() end)
  win:SetScript("OnHide", function() EnsureRestoreButton():Show() end)
end

function R.Use(key)
  local g = R.GUIDES[key or R.DefaultKey() or ""]
  if not R.Allowed(g) then return nil end
  if G == g then return false end
  G = g
  selected, selPhase, selIndex = nil, nil, nil
  listMode = false
  if titleFS then titleFS:SetText(G.title) end
  if win and win.foot then win.foot:SetText(G.foot or "Steps tick themselves as you play.") end
  return true
end

function R.Toggle(key)
  local switched = R.Use(key)
  if switched == nil then return NoGuide(key) end
  if not win then Create() win:Show() Redraw() GoNext() return end
  if switched then
    if restoreButton then restoreButton:Hide() end
    win:Show(); Redraw(); GoNext()
    return
  end
  if win:IsShown() then win:Hide()
  else
    if restoreButton then restoreButton:Hide() end
    win:Show()
  end
end

-- Open a guide (always shows it; Toggle hides it when it's already open).
function R.Open(key)
  local switched = R.Use(key)
  if switched == nil then return NoGuide(key) end
  if not win then Create() win:Show() Redraw() GoNext() return end
  if restoreButton then restoreButton:Hide() end
  win:Show()
  if switched then Redraw(); GoNext() end
end

-- Guides menu: every registered guide as a button, so none needs a slash command.
-- Opened from the Guides button in this window, the AskQuest window, right-click
-- on the minimized "Guide" button and Ctrl-click on the minimap button.
R.ORDER = { "warlock", "wlbis", "road", "hyjal", "horn", "av", "bis" }
local guideMenu
function R.GuideMenu(anchor)
  if guideMenu and guideMenu:IsShown() and guideMenu.anchor == anchor then guideMenu:Hide() return end
  if not guideMenu then
    guideMenu = CreateFrame("Frame", "AskQuestGuideMenu", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    guideMenu:SetFrameStrata("FULLSCREEN_DIALOG")
    guideMenu:SetClampedToScreen(true)
    guideMenu:EnableMouse(true)
    if guideMenu.SetBackdrop then
      guideMenu:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
      guideMenu:SetBackdropColor(0, 0, 0, 0.92)
    else
      local bg = guideMenu:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.9)
    end
    local head = guideMenu:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    head:SetPoint("TOPLEFT", 12, -10); head:SetText("AskQuest guides")
    guideMenu.buttons = {}
    tinsert(UISpecialFrames, "AskQuestGuideMenu")
  end
  local keys, seen = {}, {}
  for _, k in ipairs(R.ORDER) do if R.Allowed(R.GUIDES[k]) then keys[#keys + 1] = k; seen[k] = true end end
  local extra = {}
  for k, g in pairs(R.GUIDES) do if not seen[k] and R.Allowed(g) then extra[#extra + 1] = k end end
  table.sort(extra)
  if #keys == 0 and #extra == 0 then NoGuide() return end
  for _, k in ipairs(extra) do keys[#keys + 1] = k end
  for i, k in ipairs(keys) do
    local b = guideMenu.buttons[i]
    if not b then
      b = CreateFrame("Button", nil, guideMenu, "UIPanelButtonTemplate")
      b:SetSize(300, 22); b:SetPoint("TOPLEFT", 10, -30 - (i - 1) * 25)
      guideMenu.buttons[i] = b
    end
    b:SetText(R.GUIDES[k].title or k)
    b:SetScript("OnClick", function() guideMenu:Hide(); R.Open(k) end)
    b:Show()
  end
  for i = #keys + 1, #guideMenu.buttons do guideMenu.buttons[i]:Hide() end
  guideMenu:SetSize(320, 40 + #keys * 25)
  guideMenu:ClearAllPoints()
  if anchor then guideMenu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2) else guideMenu:SetPoint("CENTER") end
  guideMenu.anchor = anchor
  guideMenu:Show()
end
ns.GuideMenu = R.GuideMenu

function R.PrintNext(key)
  if key or not R.Allowed(G) then
    if R.Use(key) == nil then return NoGuide(key) end
  end
  local s, p, pi, si = R.NextStep()
  if not s then ns.Print(G.title .. ": every step is done.") return end
  ns.Print(("%s, phase %d (%s), step %d: |cffffd200%s|r"):format(G.title, pi, p.title, si, s.title))
  print("   " .. s.text)
  for _, id in ipairs(s.q or {}) do
    if not QDone(id) then
      local miss = not QInLog(id) and Missing(id)
      print("   - " .. QName(id, s) .. (QInLog(id) and " (in your log)" or "") .. (miss and (" |cffff8040(locked until: " .. table.concat(miss, ", ") .. ")|r") or ""))
    end
  end
  PinStep(s)
end

local ev = CreateFrame("Frame")
-- Bag and gear changes too: the BiS guide ticks items you own. One redraw per burst.
for _, e in ipairs({ "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE",
                     "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
-- Dec 14: a full redraw rebuilds every step and quest row, and in AV XP and loot
-- events fire every few seconds, so an open guide stalled frames mid-fight.
-- XP now only refreshes the header bar; a full redraw waits until you leave
-- combat, and runs at most once every 2 seconds.
pcall(ev.RegisterEvent, ev, "PLAYER_REGEN_ENABLED")
local redrawQueued, redrawAfterCombat, headerQueued
local function InFight() return (InCombatLockdown and InCombatLockdown()) or (UnitAffectingCombat and UnitAffectingCombat("player")) end
ev:SetScript("OnEvent", function(_, event)
  if not (win and win:IsShown() and C_Timer) then redrawAfterCombat = false return end
  if event == "PLAYER_XP_UPDATE" then
    if not headerQueued then
      headerQueued = true
      C_Timer.After(2, function() headerQueued = false; if win and win:IsShown() then pcall(DrawHeader) end end)
    end
    return
  end
  if event == "PLAYER_REGEN_ENABLED" then
    if not redrawAfterCombat then return end
    redrawAfterCombat = false
  elseif InFight() then
    redrawAfterCombat = true
    return
  end
  if not redrawQueued then
    redrawQueued = true
    C_Timer.After(2, function()
      redrawQueued = false
      if InFight() then redrawAfterCombat = true return end
      Redraw()
    end)
  end
end)


-- -------------------------------------------------------------------------
-- Self-check: when you talk to a quest giver, compare what they actually offer with what
-- the route expects from them (quests you can take now: level met, prerequisites done,
-- not done, not in your log). A mismatch is printed and saved in AskQuestDB.route.reports
-- so the guide can be corrected. /aqcheck lists the reports.
local function NpcID(unit)
  local guid = UnitGUID and UnitGUID(unit)
  if not guid or (issecretvalue and issecretvalue(guid)) then return nil end
  local kind, _, _, _, _, id = strsplit("-", guid)
  if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

local function Expected(npc)
  local out, lvl = {}, UnitLevel("player") or 0
  for id, qi in pairs(R.AllQI()) do
    for _, g in ipairs(qi.givers or {}) do
      if g[1] == npc and not QDone(id) and not QInLog(id) and (qi.req or 0) <= lvl and not Missing(id) then
        out[#out + 1] = id
      end
    end
  end
  return out
end

local function Offered()
  local ids, titles = {}, {}
  if C_GossipInfo and C_GossipInfo.GetAvailableQuests then
    local ok, list = pcall(C_GossipInfo.GetAvailableQuests)
    if ok and type(list) == "table" then
      for _, q in ipairs(list) do
        if q.questID then ids[q.questID] = true end
        if q.title then titles[q.title] = true end
      end
    end
  end
  if GetNumAvailableQuests and GetAvailableTitle then
    local ok, n = pcall(GetNumAvailableQuests)
    if ok and n then for i = 1, n do local tt = GetAvailableTitle(i) if tt then titles[tt] = true end end end
  end
  return ids, titles
end

local function CheckNPC()
  local inInst, itype = IsInInstance and IsInInstance()
  if inInst and (itype == "pvp" or itype == "arena") then return end
  local npc = NpcID("npc")
  if not npc then return end
  local exp = Expected(npc)
  if #exp == 0 then return end
  local ids, titles = Offered()
  local db = DB()
  db.reports = db.reports or {}
  local who = UnitName("npc") or ("NPC " .. npc)
  for _, id in ipairs(exp) do
    local qi = R.AllQI()[id]
    if ids[id] or titles[qi.name] then
      db.reports[id] = nil
    else
      if not db.reports[id] then
        ns.Print(("Guide check: %s did not offer |cffffd200%s|r, which the guide expects from them now. Saved; type /aqcheck to list."):format(who, qi.name))
      end
      db.reports[id] = { npc = who, npcID = npc, level = UnitLevel("player") or 0, when = date and date("%Y-%m-%d %H:%M") or "" }
    end
  end
  if win and win:IsShown() then Redraw() end
end
R.CheckNPC = CheckNPC

function R.PrintReports()
  local db, n = DB(), 0
  for id, r in pairs(db.reports or {}) do
    if not QDone(id) then
      n = n + 1
      local qi = R.AllQI()[id]
      ns.Print(("%s (%d): %s did not offer it at level %d, %s"):format(qi and qi.name or "quest", id, r.npc, r.level, r.when or ""))
    end
  end
  if n == 0 then ns.Print("Guide check: no mismatches recorded. Every quest giver you talked to offered what the guide expected.") end
end

local chk = CreateFrame("Frame")
for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do pcall(chk.RegisterEvent, chk, e) end
chk:SetScript("OnEvent", function()
  if C_Timer then C_Timer.After(0.2, CheckNPC) else CheckNPC() end
end)

SLASH_ASKQUESTROUTECHECK1 = "/aqcheck"
SlashCmdList["ASKQUESTROUTECHECK"] = function() R.PrintReports() end
