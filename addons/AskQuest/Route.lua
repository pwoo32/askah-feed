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

local MAPS = { [1434] = "Stranglethorn Vale", [1453] = "Stormwind", [1455] = "Ironforge", [1428] = "Burning Steppes",
  [1452] = "Winterspring", [2482] = "Mount Hyjal", [1422] = "Western Plaguelands", [1423] = "Eastern Plaguelands",
  [1446] = "Tanaris", [1449] = "Un'Goro Crater", [1444] = "Feralas", [1445] = "Dustwallow Marsh", [1447] = "Azshara",
  [1416] = "Alterac Mountains", [1426] = "Dun Morogh", [1451] = "Silithus", [1443] = "Desolace", [1450] = "Moonglade" }

local XP_TO_NEXT = { [56] = 187900, [57] = 195000, [58] = 202300, [59] = 209800 }

R.PHASES = {
  { title = "Before you leave town", lvl = "56", lead = "Ten minutes of pickups so every later run turns in quests. Do these on your way, in this order.", steps = {
    { id = "if1", tag = "XP", title = "Ironforge: King Magni", text = "Take The Fate of the Kingdom. It sends you to Princess Moira in Blackrock Depths (next phase).", q = { 4362 }, at = { 1455, 39.1, 56.2, "King Magni Bronzebeard" } },
    { id = "bs1", tag = "XP", title = "Burning Steppes, Flame Crest (65, 23)", text = "Tinkee Steamboil: Felnok Steelspring (starts the chain to Egg Freezing, Egg Collection and Dawn's Gambit). Kibler: Kibler's Exotic Pets and En-Ay-Es-Tee-Why. Ragged John: Mother's Milk. Mother's Milk and En-Ay-Es-Tee-Why are LBRS; Kibler's Exotic Pets (worg pup) is UBRS.", q = { 4808, 4729, 4862, 4866 }, at = { 1428, 65.2, 24.0, "Tinkee Steamboil" } },
    { id = "bs2", tag = "XP", title = "Burning Steppes, Morgan's Vigil (85, 69)", text = "Oralius: The Good Stuff (20 Dark Iron Fanny Packs from BRD Dark Irons). Helendis Riverhorn: Put Her Down (kill Halycon in Upper Blackrock Spire, level 55+).", q = { 4286, 4701 }, at = { 1428, 84.6, 68.7, "Oralius" } },
    { id = "tank", tag = "XP", title = "Queue as tank while you quest", text = "Forever's group finder lists BRD, LBRS and the 55-60 dungeons. Tanks get groups fast: queue for BRD now and keep questing until it pops. Dungeon quest XP is about double Classic in Forever, but dungeon kill XP is 60% of Classic (Nov 8 hotfix), so run dungeons for their quests, not for mob grinding. Each dungeon can be entered 5 times per hour (Nov 20)." },
  } },
  { title = "Blackrock Depths: finish the Onyxia and Moira chains", lvl = "56", lead = "One or two BRD runs. These turn-ins are worth about 45,000 XP and move the Onyxia attunement to Stormwind.", steps = {
    { id = "brd1", tag = "ATTUNE", title = "A Shred of Hope (Onyxia step 6)", text = "Kill General Angerforge and Golem Lord Argelmach for Marshal Windsor's Lost Information, then return to Windsor's cell in the Detention Block.", q = { 4282 } },
    { id = "brd2", tag = "ATTUNE", title = "Jail Break! (Onyxia step 7)", text = "Escort Windsor out of the prison; he must survive. Turn in at Marshal Maxwell, Morgan's Vigil, Burning Steppes (84.7, 69.0).", q = { 4322 }, at = { 1428, 84.7, 69.0, "Marshal Maxwell" } },
    { id = "brd3", tag = "XP", title = "Moira: The Fate of the Kingdom, The Princess's Surprise", text = "Kill Emperor Dagran Thaurissan, do NOT kill Princess Moira, talk to her, then turn in at King Magni (Ironforge 39.1, 56.2). 17,700 XP total.", q = { 4362, 4363 }, at = { 1455, 39.1, 56.2, "King Magni Bronzebeard" } },
    { id = "brd4", tag = "BIS", title = "Ironfoe", text = "Ironfoe drops from Emperor Dagran Thaurissan (the main-hand pick in Method's list). Kill him every run you have the Moira quest." },
    { id = "brd5", tag = "XP", title = "The Good Stuff and The Love Potion (optional)", text = "Fanny Packs drop from BRD Dark Irons. The Love Potion (Mistress Nagmara, Grim Guzzler) also needs 4 Gromsblood, 10 Giant Silver Veins (Azshara cliff giants) and her vial filled at Golakka crater in Un'Goro (~31, 50): only worth it if you pass those places anyway.", q = { 4286, 4201 } },
    { id = "brd6", tag = "RAID", title = "Attunement to the Core (optional, Molten Core is not open)", text = "Lothos Riftwaker at the Molten Core portal in Blackrock Mountain gives it; grab the Core Fragment near the portal room in BRD. Molten Core was not among the raids that opened on Dec 9, so this is only for later.", q = { 7848 }, where = "Lothos Riftwaker, Blackrock Mountain (by the Molten Core portal)", warn = "Molten Core is not open in Forever yet (Questie lists the quest in an unreleased phase); no date announced." },
  } },
  { title = "Stormwind: Onyxia steps 8-10", lvl = "56-57", lead = "About 17,000 XP and the Onyxia chain moves to Winterspring, which is on the way to Mount Hyjal.", steps = {
    { id = "sw2", tag = "ATTUNE", title = "Stormwind Rendezvous", text = "Marshal Maxwell gives it after Jail Break!. Meet Squire Rowe at the Stormwind gates and wait for Reginald Windsor.", q = { 6402 }, at = { 1428, 84.7, 69.0, "Marshal Maxwell" } },
    { id = "sw3", tag = "ATTUNE", title = "The Great Masquerade", text = "Follow Windsor to the keep and keep him alive. Guards kill the dragonkin, so you can do it solo. Turn in at Highlord Bolvar (80.2, 38.4). 9,950 XP.", q = { 6403 }, at = { 1453, 80.2, 38.4, "Highlord Bolvar Fordragon" } },
    { id = "sw4", tag = "ATTUNE", title = "The Dragon's Eye", text = "Bolvar sends you to Haleh in Winterspring: Mazthoril cave (54.6, 51.2), take the blue rune up to her ledge.", q = { 6501 }, at = { 1452, 54.6, 51.2, "Haleh" } },
  } },
  { title = "Winterspring: Everlook stop on the way to Hyjal", lvl = "57", lead = "Everlook (61, 38) is the gateway to Mount Hyjal (ride south through Darkwhisper Gorge). Only the quick, on-the-way quests.", steps = {
    { id = "ws1", tag = "ATTUNE", title = "Haleh: Drakefire Amulet (Onyxia step 11)", text = "Turn in The Dragon's Eye and take Drakefire Amulet. It completes in UBRS when you bring her the Blood of the Black Dragon Champion from General Drakkisath.", q = { 6501, 6502 }, at = { 1452, 54.6, 51.2, "Haleh" } },
    { id = "ws2", tag = "XP", title = "Felnok Steelspring: Chillwind Horns", text = "Turn in Felnok Steelspring, take Chillwind Horns (horns from Chillwind Chimaeras around Everlook), then Return to Tinkee.", q = { 4808, 4809, 4810 }, at = { 1452, 61.6, 38.6, "Felnok Steelspring" } },
    { id = "ws3", tag = "XP", title = "Everlook pickups", text = "Umi (60.9, 37.6): Are We There, Yeti?. Evie Whirlbrew (60.8, 37.8): Shroud of the Winter Wilds. Nami's Crate Expectations and Innkeeper Vizzie's Unfrozen Deliveries are NOT offered yet: they unlock from Hyjal quests, and the route picks them up there.", q = { 3783, 92859 }, at = { 1452, 60.9, 37.6, "Umi Rumplesnicker" }, warn = "What Shroud of the Winter Wilds does was not described by any guide checked." },
    { id = "ws4", tag = "XP", title = "Lorax's Tale (for The Demon Forge in UBRS)", text = "Lorax (63.8, 73.8) south of Everlook. Short detour; it unlocks The Demon Forge (8,300 XP) for UBRS.", q = { 5126 }, at = { 1452, 63.8, 73.8, "Lorax" } },
  } },
  { title = "Mount Hyjal", lvl = "56-59", lead = "Hyjal is Forever's 55-60 zone and the fastest XP you have: about 120 quests you haven't done, worth about 450,000 XP (you need about 795,000 for 56 to 60). Enter from Everlook through Darkwhisper Gorge (stay on the road, elite Frostmaul giants), learn the Tainted Foothills flight point, then loop the zone in this order. Barkskin furbolgs start Hostile: don't attack them. When you hit 58, you can break off to Blackrock Spire and finish the last hubs between dungeon queues.", steps = {
    { id = "hy1", tag = "XP", title = "Tainted Foothills: Ketharas's cave (73.3, 81.9)", text = "Starts the Wild Gods story that ends in Work Well Done (Horn of Ve'han, BiS neck). Quintus Wainworth (79.9, 70.7) is nearby.", q = { 94479, 96796, 95568, 93747, 95569, 93759, 95611, 90487, 96833 }, at = { 2482, 73.3, 81.9, "Ketharas" } },
    { id = "hy2", tag = "XP", title = "Tainted Foothills: Bluebell camp (54, 84)", text = "Fraxinus, Hyacinth and Thylaen. Bluebell flight point is next to them (55.0, 82.8).", q = { 91754, 91755, 91770, 95766, 92959, 91923 }, at = { 2482, 54.1, 84.4, "Hyacinth" } },
    { id = "hy3", tag = "XP", title = "Felblood Scar: Felflick (48.6, 73.5) and the Curious Crow (48.3, 85.7)", text = "A Revenge Now Bitter is the best single quest here (7,750 XP). Heading Up the Mountain starts the Crow Effigy line.", q = { 95317, 95320, 95318, 95319, 95379, 95378, 96435, 96255, 96322, 95380, 96262, 95316, 91881 }, at = { 2482, 48.6, 73.5, "Felflick" } },
    { id = "hy4", tag = "XP", title = "Malorne's Retreat and Barkskin Burrow (21, 79)", text = "Fenwick Togglespring (25.3, 75.9) first, then the furbolg elders. Quartermaster Dala Fairmaw (21.0, 78.6) sells for Deadwood Tribal Beads.", q = { 92702, 92064, 96559, 93383, 93828, 93830, 93834, 93833, 96666, 93952, 92111, 93831, 91697, 93825, 93826, 94504, 93827 }, at = { 2482, 21.1, 80.2, "Osi Mistpaw" }, also = "Givers away from this spot: Contents Under Pressure (Personal Survival Pack, Mount Hyjal 25.5, 74.6); Balance Through Strength (Brerufa, Mount Hyjal 20.6, 71.7); Of Friend and Fur (Brerufa, Mount Hyjal 20.6, 71.7)." },
    { id = "hy5", tag = "XP", title = "Mourning's Rest and Elderwild (15, 54)", text = "Sefira Everbright is the Alliance survivor camp. Eluneth (18.8, 62.0) gives Eyes of the Watchers: The Watchers are the reputation behind the Barrow Deeps brooch. Velician (36.7, 78.3) gives The Dying God, a step toward Work Well Done.", q = { 92449, 90750, 92591, 91688, 95218, 94832, 96077, 92433, 95027, 92100, 96550, 93510, 90865, 90702, 96321 }, at = { 2482, 15.7, 54.7, "Sefira Everbright" }, also = "Givers away from this spot: Anywhere But Here (Veteran of the Third War, Mount Hyjal 20.4, 59.3); Wake Memories (Veteran of the Third War, Mount Hyjal 8.8, 46.5).", dropped = { 92101 } },
    { id = "hy5b", tag = "XP", title = "Wild Gods chain: Curious Crow, Ketharas, Moonglade", text = "After The Dying God (Velician) the chain loops: the Curious Crow (48.3, 85.7) gives An Oldstone But An Old Friend, Ketharas (73.3, 81.9) gives Aid from Moonglade, then in Moonglade Dendrite Starblaze (56.2, 30.6) and Orokai (41.5, 43.6) give The Ancient, Orokai, Stolen Power and The Pact. Back at Ketharas: The Capricious Corvid and Taking to New Heights, then the Crow's Heading Up the Mountain. This chain leads to Work Well Done (Horn of Ve'han). Use the Moonglade portal/flight path rather than riding.", q = { 96131, 92612, 96209, 95006, 93773, 96930, 92171, 96931 }, at = { 2482, 48.3, 85.7, "Curious Crow" } },
    { id = "hy6", tag = "XP", title = "Cradle of Tranquility (27-42, 43-58)", text = "Forever's quest data says Ketharas only offers The Staff of the Mountain after you finish Stolen Life (here), A Bit of the Sky (Shrine of Aviana) and Ashes of the Legion Ascent (Renalard): do all three.", q = { 93615, 91698, 91696, 96979, 96991, 96939, 96957, 92317, 96964, 96978, 93617, 96145 }, at = { 2482, 27.1, 50.0, "Marrosis" }, also = "Givers away from this spot: Barkskin Breakout (Barkskin Matriarch, Mount Hyjal 31.5, 58.6); Open Season (Barkskin Matriarch, Mount Hyjal 31.5, 58.6); Sacred Refreshment (Galvinquam Leafsyre, Mount Hyjal 32.9, 54.4); Trail Assist (Galvinquam Leafsyre, Mount Hyjal 32.9, 54.4); The Balance of Life and Death (Jereman, Mount Hyjal 41.1, 45.2); A Clever Creature (Jereman, Mount Hyjal 41.1, 45.2); Violent Venison (Jereman, Mount Hyjal 41.1, 45.2); Prey and Predator (Kala'th, Mount Hyjal 28.7, 43.0); Past Wing and Claw (Lisbael Highfeather, Mount Hyjal 42.1, 52.1).", dropped = { 93567, 96558 } },
    { id = "hy7", tag = "XP", title = "Shrine of Aviana (54, 64) and Kaylaena (60.1, 61.2)", text = "Kaylaena's line: Premiere Parts first, then Nami (standing next to Kaylaena) offers Crate Expectations; it ends with Drum Up Trouble (8,300 XP).", q = { 91883, 92500, 92147, 96252, 92008, 92009, 92011, 92328, 92329, 92594, 92335, 96971 }, at = { 2482, 54.5, 63.9, "Phoebe Highfeather" }, also = "Givers away from this spot: Ashes of the Legion Ascent (Renalard, Mount Hyjal 60.0, 49.4); To Outfox a Demon (Renalard, Mount Hyjal 60.0, 49.4)." },
    { id = "hy8", tag = "XP", title = "Dae'gun (44-49, 32-38)", text = "Punchy Dillas, Witherbeard and Elaena Moonwhisper, Yashiro.", q = { 92015, 92014, 96992, 92593, 96494, 96529, 95793, 92960, 96003, 96025, 96959, 96983 }, at = { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" } },
    { id = "hy8b", tag = "XP", title = "Stormwind round trip for Punchy (Shaw)", text = "Punchy Dillas's A Shaw Deal (after Gathering Storm) sends you to Master Mathias Shaw (SI:7, Stormwind 78.3, 70.7). Only then does Shaw offer Unsealing Blackthorne Pact, which you bring back to Punchy in Dae'gun. Shaw has nothing for you before A Shaw Deal. Fold this into your next Stormwind visit (Onyxia or Ridgewell turn-ins) instead of a special trip.", q = { 96529, 96676 }, at = { 1453, 78.3, 70.7, "Master Mathias Shaw" } },
    { id = "hy9", tag = "BIS", title = "Summit of Eternity (69, 48): finale and Horn of Ve'han", text = "Learn the flight point (Fayran Elthas 68.7, 46.8). Bring The Staff of the Mountain from Ketharas (unlocked after Stolen Life, A Bit of the Sky and Ashes of the Legion Ascent) to Tiala, then her line: Paying Back the Pact, Ve'han's Fall (elite 60: bring 2-3 people), then Work Well Done back at Ketharas. Pick Horn of Ve'han (BiS neck, all 3 lists). Sebelia (70.9, 51.6) gives Mending Communications: Hyjal Postal Satchel (18-slot bag) or Clasp. Maerion (63.3, 25.9) and Blind Vengeance were fixed Nov 25.", q = { 90647, 92169, 92833, 93407, 93127, 93547, 93848, 99670, 92533, 93584, 96303, 93422, 93197, 92017, 92016, 96302, 93444, 96301, 97009, 97010 }, at = { 2482, 68.9, 50.6, "Tiala Whitemane" } },
    { id = "hy10", tag = "XP", title = "Everlook: Innkeeper Vizzie (after Sebelia)", text = "Sebelia's Mending Communications ends at Innkeeper Vizzie in Everlook (61.4, 38.8); she then offers Unfrozen Deliveries. Do it on your way out of Hyjal.", q = { 93197, 93406 }, at = { 1452, 61.4, 38.8, "Innkeeper Vizzie" } },
  } },
  { title = "Blackrock Spire: UBRS key, Onyxia finish, BiS", lvl = "58", lead = "Lower Blackrock Spire first (5 players), then Upper (10 players in Forever; Blizzard restored UBRS to full difficulty on Nov 17, so bring a full group).", steps = {
    { id = "brs0", tag = "XP", title = "Burning Steppes pickups at 57-58", text = "Tinkee (65.2, 24.0): turn in Return to Tinkee, take Egg Freezing then Egg Collection (UBRS Rookery). Mayara Brightwing (Morgan's Vigil 84.8, 69.1, level 57): Doomrigger's Clasp.", q = { 4810, 4734, 4735, 4764 }, at = { 1428, 65.2, 24.0, "Tinkee Steamboil" } },
    { id = "brs1", tag = "KEY", title = "LBRS: Seal of Ascension (UBRS key, part 1)", text = "Vaelan, just inside LBRS, gives it (the quest data lists him as the Scarshield Infiltrator, his disguise; talk to him as soon as you enter). Bring the Gemstones of Spirestone (Highlord Omokk), Smolderthorn (War Master Voone) and Bloodaxe (Overlord Wyrmthalak), plus an Unadorned Seal of Ascension (random LBRS trash drop). Gems are not guaranteed.", q = { 4742 } },
    { id = "brs2", tag = "XP", title = "LBRS quest sweep", text = "Mother's Milk (let Mother Smolderweb poison you, then reach Ragged John at Flame Crest before it wears off), En-Ay-Es-Tee-Why (spider eggs), Urok Doomhowl (from Warosh inside), Bijou: Bijou's Belongings first, then Message to Maxwell, then Maxwell's Mission (kill Voone, Omokk and Wyrmthalak). General Drakkisath's Command drops from Overlord Wyrmthalak and starts the Drakkisath quests.", q = { 4866, 4862, 4867, 5001, 5002, 5081, 5089 } },
    { id = "brs3", tag = "XP", title = "The Final Tablets (if you have the Mosh'aru chain)", text = "You finished The God Hakkar, so Prospector Ironboot (Tanaris 66.9, 24.0) has The Lost Tablets of Mosh'aru (tablets at Zul'Mashar, northeast Eastern Plaguelands) and then The Final Tablets (LBRS). 15,500 XP if you pass Tanaris for the T0.5 errands anyway.", q = { 5065, 4788 }, at = { 1446, 66.9, 24.0, "Prospector Ironboot" } },
    { id = "brs4", tag = "KEY", title = "Seal of Ascension part 2: Emberstrife", text = "Vaelan (Scarshield Infiltrator) gives Vaelan's Gift and the Orb of Draconic Energy. In the Wyrmbog, Dustwallow Marsh (southeast, south of Onyxia's Lair), bring Emberstrife to ~10%, drop the Unforged Seal, mind-control him with the Orb and breathe on the seal. Return to Vaelan. Only one Seal per UBRS group is needed.", q = { 4743 }, where = "Emberstrife, the Wyrmbog, Dustwallow Marsh", warn = "ConquestCapped says the final Seal item is missing from Forever's game data and Blizzard hasn't said if the door still needs it. Get one anyway, or group with someone who has it." },
    { id = "brs5", tag = "ATTUNE", title = "UBRS run: Drakefire Amulet and the Drakkisath quests", text = "Kill General Drakkisath, loot the Blood of the Black Dragon Champion, and turn in Drakefire Amulet at Haleh (Winterspring 54.6, 51.2). Also General Drakkisath's Demise (Maxwell), Egg Freezing / Egg Collection (Rookery), Doomrigger's Clasp, The Demon Forge (kill Goraluk Anvilcrack), Pip Quickwit, At Your Service! (Pip Quickwit inside UBRS; skin The Beast), The Matron Protectorate (Awbee), Put Her Down (Halycon), Kibler's Exotic Pets (worg pup).", q = { 4701, 4729, 6502, 5102, 4734, 4735, 4764, 5127, 5047, 5160 }, at = { 1452, 54.6, 51.2, "Haleh" }, also = "Givers away from this spot: The Demon Forge (Lorax, Winterspring 63.8, 73.8)." },
    { id = "brs6", tag = "BIS", title = "Blackrock Spire drops", text = "Spaulders of Valor (Warchief Rend), Breastplate of Valor (Drakkisath), Handcrafted Mastersmith Leggings (Goraluk Anvilcrack), Bracers of Valor (LBRS/UBRS trash). Keep every Valor piece: they upgrade to Tier 0.5 Heroism." },
    { id = "brs7", tag = "XP", title = "After UBRS turn-ins", text = "Delivery to Ridgewell (Count Remington Ridgewell, Stormwind 76.9, 47.8) then back to Mayara. Leonid Barthalomew from Tinkee leads to Betina and Dawn's Gambit (Scholomance).", q = { 4765, 4766, 5522 } },
    { id = "brs8", tag = "RAID", title = "Blackhand's Command (optional, BWL not open)", text = "The note drops in UBRS (Scarshield Quartermaster area). It is the Blackwing Lair attunement, but BWL is not open in Forever.", q = { 7761 }, names = { [7761] = "Blackhand's Command" }, warn = "Blackwing Lair is not open in Forever (Questie lists the quest in an unreleased phase); no date announced." },
  } },
  { title = "Scholomance and Stratholme", lvl = "58-59", lead = "Pick everything up at Chillwind Camp (WPL 43, 84), Caer Darrow (70, 74) and Light's Hope Chapel (EPL 72, 49), then alternate the two dungeons. Forever redrew the Eastern Plaguelands map, so Light's Hope is at 72, 49 now, not 81, 59 as older guides say.", steps = {
    { id = "sc1", tag = "KEY", title = "Scholomance key: Scholomance and Skeletal Fragments", text = "You already did Clear the Way and All Along the Watchtowers. Commander Ashlam Valorfist (42.7, 84.0) gives Scholomance, then Alchemist Arbington: collect 15 Skeletal Fragments from skeletons in Andorhal and Sorrow Hill.", q = { 5533, 5537 }, at = { 1422, 42.7, 84.0, "Commander Ashlam Valorfist" } },
    { id = "sc2", tag = "KEY", title = "Scholomance key: Mold Rhymes With... and Fire Plume Forged", text = "Krinkle Goodsteel in Gadgetzan (51.5, 28.8) makes the mold (Classic fee was 15g; not confirmed for Forever). Bring 2 Thorium Bars to the lava lake on Fire Plume Ridge, Un'Goro (stand at the edge around 48, 48; climb from the north bridge ~52, 42).", q = { 5538, 5801 }, at = { 1446, 51.5, 28.8, "Krinkle Goodsteel" }, also = "Givers away from this spot: Mold Rhymes With... (Alchemist Arbington, Western Plaguelands 42.7, 83.8)." },
    { id = "sc3", tag = "KEY", title = "Scholomance key: Araj's Scarab and The Key to Scholomance", text = "Kill Araj the Summoner (level 61 elite, center of Andorhal) for his scarab, then Alchemist Arbington gives the Skeleton Key.", q = { 5803, 5505 }, names = { [5803] = "Araj's Scarab" }, at = { 1422, 42.7, 83.8, "Alchemist Arbington" } },
    { id = "sc4", tag = "XP", title = "Scholomance quest pickups", text = "Weldon Barov (Chillwind 43.5, 83.7): Barov Family Fortune. Eva Sarkhoff (Caer Darrow 70.2, 73.7): Doctor Theolen Krastinov, then Krastinov's Bag of Horrors, then Kirtonos the Herald. Magistrate Marduke (70.6, 74.1): the Ras Frostwhisper chain (Human, Dying, Menethil's Gift via Light's Hope, Soulbound Keepsake, The Lich).", q = { 5343, 5344, 5382, 5515, 5384, 5461, 5462, 5463, 5464, 5465, 5466 }, at = { 1422, 70.2, 73.7, "Eva Sarkhoff" }, also = "Givers away from this spot: Menethil's Gift (Leonid Barthalomew the Revered, Eastern Plaguelands 71.9, 48.3); Soulbound Keepsake (Leonid Barthalomew the Revered, Eastern Plaguelands 71.9, 48.3)." },
    { id = "lh1", tag = "XP", title = "Light's Hope Chapel pickups (EPL 72, 49)", text = "Betina Bigglezink (71.7, 49.9): Plagued Hatchlings (Scholo), The Flesh Does Not Lie then The Active Agent (Strat), Dawn's Gambit once Leonid sends you. Smokey LaRue (70.9, 48.4): The Great Fras Siabi. Leonid (71.9, 48.3): Houses of the Holy. Duke Zverenhoff (71.6, 50.1): The Archivist. Caretaker Alen (69.9, 53.7): The Restless Souls (then Egan at 11.4, 26.6).", q = { 5529, 5212, 5213, 5531, 4771, 5214, 5243, 5251, 5281, 5282 }, at = { 1423, 71.7, 49.9, "Betina Bigglezink" } },
    { id = "lh2", tag = "XP", title = "Of Love and Family", text = "You finished the Tirion chain step before it, so Artist Renfray (WPL 65.8, 75.4, Caer Darrow) has it: get the painting in Stratholme Live, turn in at Tirion Fordring (EPL 5.2, 35.6).", q = { 5848 }, at = { 1422, 65.8, 75.4, "Artist Renfray" } },
    { id = "sc5", tag = "BIS", title = "Scholomance runs: Valor drops", text = "Kirtonos (Boots of Valor) needs the Blood of Innocents from inside to summon him. Darkmaster Gandling drops Helm of Valor (level 57). Deathbone gear (Gauntlets, Sabatons) are the backups.", q = { 5384, 5466, 5529, 4771, 5343, 5382, 5515 } },
    { id = "st1", tag = "BIS", title = "Stratholme Live and Undead: Valor drops", text = "Live: The Great Fras Siabi, Houses of the Holy, The Archivist chain, Of Love and Family, Aurius: The Medallion of Faith (loot the medallion from the chest in the Scarlet Bastion, give it to Aurius) then Aurius' Reckoning. Undead: The Flesh Does Not Lie, The Active Agent, The Restless Souls. Ramstein drops Gauntlets of Valor, Baron Rivendare Legplates of Valor; Belt of Valor from trash.", q = { 5214, 5243, 5251, 5262, 5263, 5848, 5122, 5125, 5212, 5213, 5282 } },
    { id = "real", tag = "BIS", title = "Booty Bay: Show Me the Money!", text = "Once you loot a Tarnished Undermine Real (level 55+ dungeon bosses), turn it in at Pix Xizzix, Booty Bay (28.5, 75.9). Reals buy 4 BiS pieces at 60 (375 total).", q = { 83934 }, at = { 1434, 28.5, 75.9, "Pix Xizzix" }, warn = "Sources disagree: our quest data says 8,300 XP from level 55; Wowhead commenters say it gives a couple of gold and unlocks nothing, and that only newly looted Reals count." },
  } },
  { title = "Dire Maul, Alterac Valley and Tier 0.5", lvl = "58-60", lead = "Dire Maul quests are about 100,000 XP; the Alterac Valley quests about 55,000 (see /aq av); the Tier 0.5 chain about 100,000 and your best gear.", steps = {
    { id = "dm1", tag = "XP", title = "Feathermoon and Feralas pickups", text = "Latronicus Moonspear (30.4, 46.2) gives Lethtendris's Web directly; the Feathermoon Stronghold breadcrumb is optional. Scholar Runethorn (31.7, 43.5): Elven Legends. Azj'Tordin (76.9, 37.4): Pusillin and the Elder Azj'Tordin.", q = { 7488, 7482, 7441 }, at = { 1444, 30.4, 46.2, "Latronicus Moonspear" } },
    { id = "dm2", tag = "BIS", title = "Dire Maul East, West, North", text = "East: Pusillin drops the Crescent Key (opens West and North), Lethtendris, Zevrim (Satyr's Bow). North (Gordok): The Gordok Ogre Suit, Free Knot!, Unfinished Gordok Business, tribute run. West: The Madness Within, The Treasure of the Shen'dralar. Codex of Defense (warrior book, random drop in DM) turns in at the library for the Royal Seal of Eldre'Thalas (BiS trinket, level 60 quest).", q = { 7488, 7482, 7441, 5518, 5525, 7703, 7461, 7877, 7499 } },
    { id = "av", tag = "XP", title = "Alterac Valley quests at 58 (/aq av)", text = "Pick up the Stormpike quests at the AV entrance and in Dun Baldar; each objective quest is 6,600 XP and The Battle of Alterac 9,950. Queue while you do Plaguelands quests. Exalted gets you The Immovable Object and Don Julio's Band (BiS)." },
    { id = "t05a", tag = "BIS", title = "Tier 0.5 part 1: Deliana and Mux (Ironforge 43.6, 52.7; Gadgetzan)", text = "Deliana first offers An Earnest Proposition (Forever's warrior version): bring her the items it asks for. Then A Supernatural Device sends you to Mux Manascrambler in Gadgetzan (52.5, 27.2): The Ectoplasmic Distiller, Hunting for Ectoplasm, A Portable Power Source, A Shifty Merchant, then Return to Deliana and Just Compensation (Bracers of Valor in, Wristguards of Heroism out).", q = { 84154, 8922, 8921, 8924, 8925, 8928, 8977, 84170 }, at = { 1455, 43.6, 52.7, "Deliana" } },
    { id = "t05b", tag = "BIS", title = "Tier 0.5 part 2: Anthion and the 45-minute Baron", text = "In Search of Anthion (Anthion Harmon, EPL 26.1, 11.3, outside Stratholme), Dead Man's Plea (kill Baron Rivendare within 45 minutes to save Ysida), Proof of Life, Anthion's Strange Request, then Falrin Treeshaper in Dire Maul (Anthion's Old Friend, Falrin's Vendetta, The Instigator's Enchantment), The Challenge (BRD arena), then Anthion gives Anthion's Parting Words (warrior version), turned in at Deliana.", q = { 8929, 8945, 8946, 8947, 8948, 8949, 8950, 9015, 84186 }, at = { 1423, 26.1, 11.3, "Anthion Harmon" } },
    { id = "t05c", tag = "BIS", title = "Tier 0.5 part 3: Bodley and Lord Valthalak", text = "Bodley's Unfortunate Fate (Deliana sends you; you need Mux's Extra-Dimensional Ghost Revealer to see Bodley in Blackrock Mountain), Three Kings of Flame (Incendius, Theldren, Pyroguard Emberseer), Components of Importance and the Left Piece (warrior version: UBRS), I See Alcaz Island In Your Future..., More Components of Importance and the Right Piece (warrior version: Dire Maul), Final Preparations, Mea Culpa, Lord Valthalak (summon him in UBRS, full group), Return to Bodley, Back to the Beginning, and Saving the Best for Last at Deliana.", q = { 8960, 8961, 8962, 8966, 8970, 8985, 8990, 8994, 8995, 8996, 8997, 84202 }, where = "Bodley, Blackrock Mountain" },
  } },
  { title = "Level 60: raids and weeklies", lvl = "60", lead = "Three raids opened on Dec 9, 2026: Onyxia's Lair (attunement needed), Hyjal Summit (none) and Barrow Deeps (none to enter; a brooch for the last wing).", steps = {
    { id = "r1", tag = "RAID", title = "Onyxia's Lair", text = "Carry the Drakefire Amulet (bags are enough, it doesn't need to be worn). Each character needs its own; there is no Chipped Drakefire shortcut in Forever. Entrance: Wyrmbog, Dustwallow Marsh. BiS: Helm of Wrath, Eskhandar's Collar, Ring of Binding, Vis'kag.", q = { 6502 }, where = "Wyrmbog, Dustwallow Marsh" },
    { id = "r2", tag = "RAID", title = "Barrow Deeps (10 players)", text = "No attunement. The first five bosses each drop a Brooch of the Wardens shard; combine them into a Corrupted Gemstone, which starts Secret of the Barrow Deeps (Thera Duskwhisper, Winterspring). The reforged brooch opens the Vord'anaar Prison wing and needs reputation with The Watchers (Eyes of the Watchers in Hyjal helps). Entrances: Mount Hyjal, Winterspring, Blackmaw Hold.", q = { 90865 }, where = "Mount Hyjal, Winterspring or Blackmaw Hold entrance", warn = "No source states the Watchers standing needed, or whether one brooch covers the whole group." },
    { id = "r3", tag = "RAID", title = "Hyjal Summit (20 players)", text = "No attunement. Entrance at the Summit of Eternity near Nordrassil." },
    { id = "r4", tag = "XP", title = "Weekly: Samy in Booty Bay", text = "At 60, Samy in Booty Bay has a weekly dungeon quest that takes a Tarnished Undermine Real; players report 20-100 gold." },
    { id = "r5", tag = "BIS", title = "Spend Undermine Reals (Pix Xizzix)", text = "Stalwart Cloak 75, Valiant's Waistguard 100, Cutthroat's Signet 75, Adaptive Combat Assistant 125 Reals (all level 60). Full list in AskAH's Guide tab (Prot BiS)." },
  } },
}

-- Per-quest facts from Forever's QuestieDB (v1.1.12, Dec 9): name, required level, quest level,
-- givers {npcId, name, uiMap, x, y} (npcId 0 = item/object), prerequisites any-of / all-of.
R.QI = {
  [3783] = { name = "Are We There, Yeti?", req = 52, lvl = 56, givers = { { 10305, "Umi Rumplesnicker", 1452, 60.9, 37.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4201] = { name = "The Love Potion", req = 50, lvl = 54, givers = { { 9500, "Mistress Nagmara", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4282] = { name = "A Shred of Hope", req = 50, lvl = 58, givers = { { 9023, "Marshal Windsor", 0, 0, 0 } }, pany = { 4264 }, pall = {  }, pnames = { [4264] = "A Crumpled Up Note" } },
  [4286] = { name = "The Good Stuff", req = 50, lvl = 56, givers = { { 9177, "Oralius", 1428, 84.6, 68.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4322] = { name = "Jail Break!", req = 50, lvl = 58, givers = { { 9023, "Marshal Windsor", 0, 0, 0 } }, pany = { 4282 }, pall = {  }, pnames = { [4282] = "A Shred of Hope" } },
  [4362] = { name = "The Fate of the Kingdom", req = 50, lvl = 59, givers = { { 2784, "King Magni Bronzebeard", 1455, 39.1, 56.2 } }, pany = { 4361 }, pall = {  }, pnames = { [4361] = "The Bearer of Bad News" } },
  [4363] = { name = "The Princess's Surprise", req = 50, lvl = 59, givers = { { 8929, "Princess Moira Bronzebeard", 0, 0, 0 } }, pany = { 4362 }, pall = {  }, pnames = { [4362] = "The Fate of the Kingdom" } },
  [4701] = { name = "Put Her Down", req = 55, lvl = 59, givers = { { 9562, "Helendis Riverhorn", 1428, 85.8, 69.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4729] = { name = "Kibler's Exotic Pets", req = 55, lvl = 59, givers = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4734] = { name = "Egg Freezing", req = 57, lvl = 60, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4810 }, pall = {  }, pnames = { [4810] = "Return to Tinkee" } },
  [4735] = { name = "Egg Collection", req = 57, lvl = 60, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4734 }, pall = {  }, pnames = { [4734] = "Egg Freezing" } },
  [4742] = { name = "Seal of Ascension", req = 57, lvl = 60, givers = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4743] = { name = "Seal of Ascension", req = 57, lvl = 60, givers = { { 10299, "Scarshield Infiltrator", 0, 0, 0 } }, pany = { 4742 }, pall = {  }, pnames = { [4742] = "Seal of Ascension" } },
  [4764] = { name = "Doomrigger's Clasp", req = 57, lvl = 60, givers = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4765] = { name = "Delivery to Ridgewell", req = 57, lvl = 60, givers = { { 9565, "Mayara Brightwing", 1428, 84.8, 69.1 } }, pany = { 4764 }, pall = {  }, pnames = { [4764] = "Doomrigger's Clasp" } },
  [4766] = { name = "Mayara Brightwing", req = 57, lvl = 60, givers = { { 2285, "Count Remington Ridgewell", 1453, 76.9, 47.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4771] = { name = "Dawn's Gambit", req = 57, lvl = 60, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = { 5531 }, pall = {  }, pnames = { [5531] = "Betina Bigglezink" } },
  [4788] = { name = "The Final Tablets", req = 40, lvl = 58, givers = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, pany = { 5065 }, pall = {  }, pnames = { [5065] = "The Lost Tablets of Mosh'aru" } },
  [4808] = { name = "Felnok Steelspring", req = 50, lvl = 54, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4726 }, pall = {  }, pnames = { [4726] = "Broodling Essence" } },
  [4809] = { name = "Chillwind Horns", req = 50, lvl = 54, givers = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, pany = { 4808 }, pall = {  }, pnames = { [4808] = "Felnok Steelspring" } },
  [4810] = { name = "Return to Tinkee", req = 50, lvl = 54, givers = { { 10468, "Felnok Steelspring", 1452, 61.6, 38.6 } }, pany = { 4809 }, pall = {  }, pnames = { [4809] = "Chillwind Horns" } },
  [4862] = { name = "En-Ay-Es-Tee-Why", req = 55, lvl = 59, givers = { { 10260, "Kibler", 1428, 65.9, 21.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4866] = { name = "Mother's Milk", req = 55, lvl = 60, givers = { { 9563, "Ragged John", 1428, 65.0, 23.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [4867] = { name = "Urok Doomhowl", req = 55, lvl = 60, givers = { { 10799, "Warosh", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5001] = { name = "Bijou's Belongings", req = 55, lvl = 59, givers = { { 10257, "Bijou", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5002] = { name = "Message to Maxwell", req = 55, lvl = 59, givers = { { 10257, "Bijou", 0, 0, 0 } }, pany = { 5001 }, pall = {  }, pnames = { [5001] = "Bijou's Belongings" } },
  [5047] = { name = "Pip Quickwit, At Your Service!", req = 55, lvl = 60, givers = { { 10776, "Pip Quickwit", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5065] = { name = "The Lost Tablets of Mosh'aru", req = 40, lvl = 58, givers = { { 10460, "Prospector Ironboot", 1446, 66.9, 24.0 } }, pany = { 3528 }, pall = {  }, pnames = { [3528] = "The God Hakkar" } },
  [5081] = { name = "Maxwell's Mission", req = 55, lvl = 60, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 5002 }, pall = {  }, pnames = { [5002] = "Message to Maxwell" } },
  [5089] = { name = "General Drakkisath's Command", req = 55, lvl = 60, givers = { { 0, "item 12780" } }, pany = {  }, pall = {  }, pnames = {  } },
  [5102] = { name = "General Drakkisath's Demise", req = 55, lvl = 60, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 5089 }, pall = {  }, pnames = { [5089] = "General Drakkisath's Command" } },
  [5122] = { name = "The Medallion of Faith", req = 55, lvl = 60, givers = { { 10917, "Aurius", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5125] = { name = "Aurius' Reckoning", req = 55, lvl = 60, givers = { { 10917, "Aurius", 0, 0, 0 } }, pany = { 5122 }, pall = {  }, pnames = { [5122] = "The Medallion of Faith" } },
  [5126] = { name = "Lorax's Tale", req = 55, lvl = 60, givers = { { 10918, "Lorax", 1452, 63.8, 73.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5127] = { name = "The Demon Forge", req = 55, lvl = 60, givers = { { 10918, "Lorax", 1452, 63.8, 73.8 } }, pany = { 5126 }, pall = {  }, pnames = { [5126] = "Lorax's Tale" } },
  [5160] = { name = "The Matron Protectorate", req = 57, lvl = 60, givers = { { 10740, "Awbee", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5212] = { name = "The Flesh Does Not Lie", req = 55, lvl = 60, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5213] = { name = "The Active Agent", req = 55, lvl = 60, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = { 5212 }, pall = {  }, pnames = { [5212] = "The Flesh Does Not Lie" } },
  [5214] = { name = "The Great Ezra Grimm", req = 55, lvl = 60, givers = { { 11033, "Smokey LaRue", 1423, 70.9, 48.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5243] = { name = "Houses of the Holy", req = 55, lvl = 60, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5251] = { name = "The Archivist", req = 55, lvl = 60, givers = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5262] = { name = "The Truth Comes Crashing Down", req = 55, lvl = 60, givers = { { 0, "item 13250" } }, pany = { 5251 }, pall = {  }, pnames = { [5251] = "The Archivist" } },
  [5263] = { name = "Above and Beyond", req = 55, lvl = 60, givers = { { 11039, "Duke Nicholas Zverenhoff", 1423, 71.6, 50.1 } }, pany = { 5262 }, pall = {  }, pnames = { [5262] = "The Truth Comes Crashing Down" } },
  [5281] = { name = "The Restless Souls", req = 55, lvl = 60, givers = { { 11038, "Caretaker Alen", 1423, 69.9, 53.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5282] = { name = "The Restless Souls", req = 55, lvl = 60, givers = { { 11140, "Egan", 1423, 11.4, 26.6 } }, pany = { 5281 }, pall = {  }, pnames = { [5281] = "The Restless Souls" } },
  [5343] = { name = "Barov Family Fortune", req = 52, lvl = 60, givers = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5344] = { name = "The Last Barov", req = 52, lvl = 60, givers = { { 11023, "Weldon Barov", 1422, 43.5, 83.7 } }, pany = { 5343 }, pall = {  }, pnames = { [5343] = "Barov Family Fortune" } },
  [5382] = { name = "Doctor Theolen Krastinov, the Butcher", req = 55, lvl = 60, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5384] = { name = "Kirtonos the Herald", req = 55, lvl = 60, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = { 5515 }, pall = {  }, pnames = { [5515] = "Krastinov's Bag of Horrors" } },
  [5461] = { name = "The Human, Ras Frostwhisper", req = 57, lvl = 60, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5384 }, pall = {  }, pnames = { [5384] = "Kirtonos the Herald" } },
  [5462] = { name = "The Dying, Ras Frostwhisper", req = 57, lvl = 60, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5461 }, pall = {  }, pnames = { [5461] = "The Human, Ras Frostwhisper" } },
  [5463] = { name = "Menethil's Gift", req = 57, lvl = 60, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5462 }, pall = {  }, pnames = { [5462] = "The Dying, Ras Frostwhisper" } },
  [5464] = { name = "Menethil's Gift", req = 57, lvl = 60, givers = { { 0, "obj 176631" } }, pany = { 5463 }, pall = {  }, pnames = { [5463] = "Menethil's Gift" } },
  [5465] = { name = "Soulbound Keepsake", req = 57, lvl = 60, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5464 }, pall = {  }, pnames = { [5464] = "Menethil's Gift" } },
  [5466] = { name = "The Lich, Ras Frostwhisper", req = 57, lvl = 60, givers = { { 11286, "Magistrate Marduke", 1422, 70.6, 74.1 } }, pany = { 5465 }, pall = {  }, pnames = { [5465] = "Soulbound Keepsake" } },
  [5505] = { name = "The Key to Scholomance", req = 55, lvl = 60, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5803 }, pall = {  }, pnames = { [5803] = "Araj's Scarab" } },
  [5515] = { name = "Krastinov's Bag of Horrors", req = 55, lvl = 60, givers = { { 11216, "Eva Sarkhoff", 1422, 70.2, 73.7 } }, pany = { 5382 }, pall = {  }, pnames = { [5382] = "Doctor Theolen Krastinov, the Butcher" } },
  [5518] = { name = "The Gordok Ogre Suit", req = 56, lvl = 60, givers = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5522] = { name = "Leonid Barthalomew", req = 57, lvl = 60, givers = { { 10267, "Tinkee Steamboil", 1428, 65.2, 24 } }, pany = { 4735 }, pall = {  }, pnames = { [4735] = "Egg Collection" } },
  [5525] = { name = "Free Knot!", req = 57, lvl = 60, givers = { { 14338, "Knot Thimblejack", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5529] = { name = "Plagued Hatchlings", req = 55, lvl = 58, givers = { { 11035, "Betina Bigglezink", 1423, 71.7, 49.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [5531] = { name = "Betina Bigglezink", req = 57, lvl = 60, givers = { { 11036, "Leonid Barthalomew the Revered", 1423, 71.9, 48.3 } }, pany = { 5522 }, pall = {  }, pnames = { [5522] = "Leonid Barthalomew" } },
  [5533] = { name = "Scholomance", req = 55, lvl = 55, givers = { { 10838, "Commander Ashlam Valorfist", 1422, 42.7, 84.0 } }, pany = { 5097 }, pall = {  }, pnames = { [5097] = "All Along the Watchtowers" } },
  [5537] = { name = "Skeletal Fragments", req = 55, lvl = 57, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5533 }, pall = {  }, pnames = { [5533] = "Scholomance" } },
  [5538] = { name = "Mold Rhymes With...", req = 55, lvl = 57, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5537 }, pall = {  }, pnames = { [5537] = "Skeletal Fragments" } },
  [5801] = { name = "Fire Plume Forged", req = 55, lvl = 57, givers = { { 5411, "Krinkle Goodsteel", 1446, 51.5, 28.8 } }, pany = { 5538 }, pall = {  }, pnames = { [5538] = "Mold Rhymes With..." } },
  [5803] = { name = "Araj's Scarab", req = 55, lvl = 60, givers = { { 11056, "Alchemist Arbington", 1422, 42.7, 83.8 } }, pany = { 5801 }, pall = {  }, pnames = { [5801] = "Fire Plume Forged" } },
  [5848] = { name = "Of Love and Family", req = 52, lvl = 60, givers = { { 11936, "Artist Renfray", 1422, 65.8, 75.4 } }, pany = { 5846 }, pall = {  }, pnames = { [5846] = "Of Love and Family" } },
  [6402] = { name = "Stormwind Rendezvous", req = 50, lvl = 60, givers = { { 9560, "Marshal Maxwell", 1428, 84.7, 69.0 } }, pany = { 4322 }, pall = {  }, pnames = { [4322] = "Jail Break!" } },
  [6403] = { name = "The Great Masquerade", req = 50, lvl = 60, givers = { { 12580, "Reginald Windsor", 1453, 73.6, 91.0 } }, pany = { 6402 }, pall = {  }, pnames = { [6402] = "Stormwind Rendezvous" } },
  [6501] = { name = "The Dragon's Eye", req = 50, lvl = 60, givers = { { 1748, "Highlord Bolvar Fordragon", 1453, 80.2, 38.4 } }, pany = { 6403, 99435 }, pall = {  }, pnames = { [6403] = "The Great Masquerade", [99435] = "The Great Masquerade" } },
  [6502] = { name = "Drakefire Amulet", req = 50, lvl = 60, givers = { { 10929, "Haleh", 1452, 54.5, 51.2 } }, pany = { 6501 }, pall = {  }, pnames = { [6501] = "The Dragon's Eye" } },
  [7441] = { name = "Pusillin and the Elder Azj'Tordin", req = 54, lvl = 58, givers = { { 14355, "Azj'Tordin", 1444, 76.9, 37.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7461] = { name = "The Madness Within", req = 56, lvl = 60, givers = { { 14358, "Shen'dralar Ancient", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7482] = { name = "Elven Legends", req = 54, lvl = 60, givers = { { 14374, "Scholar Runethorn", 1444, 31.6, 43.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7488] = { name = "Lethtendris's Web", req = 54, lvl = 57, givers = { { 7877, "Latronicus Moonspear", 1444, 30.4, 46.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7499] = { name = "Codex of Defense", req = 54, lvl = 60, givers = { { 0, "item 18357" } }, pany = {  }, pall = {  }, pnames = {  } },
  [7703] = { name = "Unfinished Gordok Business", req = 56, lvl = 60, givers = { { 14325, "Captain Kromcrush", 0, 0, 0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7761] = { name = "Blackhand's Command", req = 55, lvl = 60, givers = { { 0, "item 18987" } }, pany = {  }, pall = {  }, pnames = {  } },
  [7848] = { name = "Attunement to the Core", req = 55, lvl = 60, givers = { { 14387, "Lothos Riftwaker", 1427, 32.1, 94.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [7877] = { name = "The Treasure of the Shen'dralar", req = 56, lvl = 60, givers = { { 14358, "Shen'dralar Ancient", 0, 0, 0 } }, pany = { 7461 }, pall = {  }, pnames = { [7461] = "The Madness Within" } },
  [8921] = { name = "The Ectoplasmic Distiller", req = 58, lvl = 60, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8922 }, pall = {  }, pnames = { [8922] = "A Supernatural Device" } },
  [8922] = { name = "A Supernatural Device", req = 58, lvl = 60, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84154 }, pall = {  }, pnames = { [84154] = "An Earnest Proposition" } },
  [8924] = { name = "Hunting for Ectoplasm", req = 58, lvl = 60, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8921 }, pall = {  }, pnames = { [8921] = "The Ectoplasmic Distiller" } },
  [8925] = { name = "A Portable Power Source", req = 58, lvl = 60, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8924 }, pall = {  }, pnames = { [8924] = "Hunting for Ectoplasm" } },
  [8928] = { name = "A Shifty Merchant", req = 58, lvl = 60, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8925 }, pall = {  }, pnames = { [8925] = "A Portable Power Source" } },
  [8929] = { name = "In Search of Anthion", req = 58, lvl = 60, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84170 }, pall = {  }, pnames = { [84170] = "Just Compensation" } },
  [8945] = { name = "Dead Man's Plea", req = 58, lvl = 60, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8929 }, pall = {  }, pnames = { [8929] = "In Search of Anthion" } },
  [8946] = { name = "Proof of Life", req = 58, lvl = 60, givers = { { 16031, "Ysida Harmon", 0, 0, 0 } }, pany = { 8945 }, pall = {  }, pnames = { [8945] = "Dead Man's Plea" } },
  [8947] = { name = "Anthion's Strange Request", req = 58, lvl = 60, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8946 }, pall = {  }, pnames = { [8946] = "Proof of Life" } },
  [8948] = { name = "Anthion's Old Friend", req = 58, lvl = 60, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 8947 }, pall = {  }, pnames = { [8947] = "Anthion's Strange Request" } },
  [8949] = { name = "Falrin's Vendetta", req = 58, lvl = 60, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8948 }, pall = {  }, pnames = { [8948] = "Anthion's Old Friend" } },
  [8950] = { name = "The Instigator's Enchantment", req = 58, lvl = 60, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8949 }, pall = {  }, pnames = { [8949] = "Falrin's Vendetta" } },
  [8960] = { name = "Bodley's Unfortunate Fate", req = 58, lvl = 60, givers = { { 230317, "Mokvar", 1454, 35.0, 38.3 }, { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 84186 }, pall = {  }, pnames = { [84186] = "Anthion's Parting Words" } },
  [8961] = { name = "Three Kings of Flame", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8960 }, pall = {  }, pnames = { [8960] = "Bodley's Unfortunate Fate" } },
  [8962] = { name = "Components of Importance", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8961 }, pall = {  }, pnames = { [8961] = "Three Kings of Flame" } },
  [8966] = { name = "The Left Piece of Lord Valthalak's Amulet", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8962 }, pall = {  }, pnames = { [8962] = "Components of Importance" } },
  [8970] = { name = "I See Alcaz Island In Your Future...", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8966 }, pall = {  }, pnames = { [8966] = "The Left Piece of Lord Valthalak's Amulet" } },
  [8977] = { name = "Return to Deliana", req = 58, lvl = 60, givers = { { 16014, "Mux Manascrambler", 1446, 52.5, 27.2 } }, pany = { 8928 }, pall = {  }, pnames = { [8928] = "A Shifty Merchant" } },
  [8985] = { name = "More Components of Importance", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8970 }, pall = {  }, pnames = { [8970] = "I See Alcaz Island In Your Future..." } },
  [8990] = { name = "The Right Piece of Lord Valthalak's Amulet", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8985 }, pall = {  }, pnames = { [8985] = "More Components of Importance" } },
  [8994] = { name = "Final Preparations", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8990 }, pall = {  }, pnames = { [8990] = "The Right Piece of Lord Valthalak's Amulet" } },
  [8995] = { name = "Mea Culpa, Lord Valthalak", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8994 }, pall = {  }, pnames = { [8994] = "Final Preparations" } },
  [8996] = { name = "Return to Bodley", req = 58, lvl = 60, givers = { { 16073, "Spirit of Lord Valthalak", 0, 0, 0 } }, pany = { 8995 }, pall = {  }, pnames = { [8995] = "Mea Culpa, Lord Valthalak" } },
  [8997] = { name = "Back to the Beginning", req = 58, lvl = 60, givers = { { 16033, "Bodley", 0, 0, 0 } }, pany = { 8996 }, pall = {  }, pnames = { [8996] = "Return to Bodley" } },
  [9015] = { name = "The Challenge", req = 58, lvl = 60, givers = { { 16032, "Falrin Treeshaper", 0, 0, 0 } }, pany = { 8950 }, pall = {  }, pnames = { [8950] = "The Instigator's Enchantment" } },
  [83934] = { name = "Show Me the Money!", req = 55, lvl = 60, givers = { { 227853, "Pix Xizzix", 1434, 28.5, 75.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [84154] = { name = "An Earnest Proposition", req = 58, lvl = 60, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [84170] = { name = "Just Compensation", req = 58, lvl = 60, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 8977 }, pall = {  }, pnames = { [8977] = "Return to Deliana" } },
  [84186] = { name = "Anthion's Parting Words", req = 58, lvl = 60, givers = { { 16016, "Anthion Harmon", 1423, 26.1, 11.3 } }, pany = { 9015 }, pall = {  }, pnames = { [9015] = "The Challenge" } },
  [84202] = { name = "Saving the Best for Last", req = 58, lvl = 60, givers = { { 230319, "Deliana", 1455, 43.6, 52.6 } }, pany = { 8997 }, pall = {  }, pnames = { [8997] = "Back to the Beginning" } },
  [90487] = { name = "Ancient Allies", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 93747, 95611 }, pnames = { [93747] = "Violence Into Verdure", [95611] = "Rites of Respect" } },
  [90647] = { name = "The Staff of the Mountain", req = 54, lvl = 57, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 92317, 92335, 92500 }, pnames = { [92317] = "Stolen Life", [92335] = "Ashes of the Legion Ascent", [92500] = "A Bit of the Sky" } },
  [90702] = { name = "Disturbed Grave", req = 54, lvl = 58, givers = { { 0, "obj 651262" } }, pany = {  }, pall = {  }, pnames = {  } },
  [90750] = { name = "More Work?", req = 54, lvl = 55, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = { 92449 }, pall = {  }, pnames = { [92449] = "Blight No More" } },
  [90865] = { name = "Eyes of the Watchers", req = 54, lvl = 58, givers = { { 264089, "Eluneth", 2482, 18.8, 62.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91688] = { name = "To the Summit of Eternity", req = 54, lvl = 59, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = { 92449, 92591 }, pnames = { [92449] = "Blight No More", [92591] = "Final Death" } },
  [91696] = { name = "Open Season", req = 54, lvl = 58, givers = { { 244425, "Barkskin Matriarch", 2482, 31.5, 58.6 } }, pany = { 91698 }, pall = {  }, pnames = { [91698] = "Barkskin Breakout" } },
  [91697] = { name = "Meet the Elders", req = 54, lvl = 57, givers = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, pany = { 93831 }, pall = {  }, pnames = { [93831] = "Sweetpaw Jam" } },
  [91698] = { name = "Barkskin Breakout", req = 54, lvl = 58, givers = { { 244425, "Barkskin Matriarch", 2482, 31.5, 58.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91754] = { name = "Rub Some Dirt In It", req = 54, lvl = 56, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91755] = { name = "Leaves to Ligatures", req = 54, lvl = 56, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91770] = { name = "Bark Bite", req = 54, lvl = 56, givers = { { 248367, "Hyacinth", 2482, 54.0, 84.4 } }, pany = {  }, pall = { 91754, 91755 }, pnames = { [91754] = "Rub Some Dirt In It", [91755] = "Leaves to Ligatures" } },
  [91881] = { name = "The Western Post", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95316 }, pall = {  }, pnames = { [95316] = "The Experimental Method" } },
  [91883] = { name = "Spear of the Skylord", req = 55, lvl = 59, givers = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [91923] = { name = "Celastrus the Bitter", req = 54, lvl = 57, givers = { { 265586, "Thylaen", 2482, 54.8, 84.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92008] = { name = "Premiere Parts", req = 54, lvl = 56, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92009] = { name = "Crate Expectations", req = 54, lvl = 56, givers = { { 228216, "Nami", 2482, 60.1, 61.2 } }, pany = { 92008 }, pall = {  }, pnames = { [92008] = "Premiere Parts" } },
  [92011] = { name = "Rubble Rummage", req = 54, lvl = 58, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92009 }, pall = {  }, pnames = { [92009] = "Crate Expectations" } },
  [92014] = { name = "Fox Hole", req = 54, lvl = 57, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92015 }, pall = {  }, pnames = { [92015] = "Area Denial Skunks" } },
  [92015] = { name = "Area Denial Skunks", req = 54, lvl = 56, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92016] = { name = "Rootwork", req = 56, lvl = 60, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 92017 }, pall = {  }, pnames = { [92017] = "Cleansing Winds" } },
  [92017] = { name = "Cleansing Winds", req = 56, lvl = 59, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92064] = { name = "Tree Free", req = 54, lvl = 56, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = { 92702 }, pall = {  }, pnames = { [92702] = "Branch Out" } },
  [92100] = { name = "Anywhere But Here", req = 54, lvl = 58, givers = { { 255009, "Veteran of the Third War", 2482, 20.4, 59.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92111] = { name = "Of Friend and Fur", req = 54, lvl = 57, givers = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, pany = { 93952 }, pall = {  }, pnames = { [93952] = "Balance Through Strength" } },
  [92147] = { name = "Highfeather Helper", req = 55, lvl = 58, givers = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92169] = { name = "Paying Back the Pact", req = 54, lvl = 59, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 90647 }, pall = {  }, pnames = { [90647] = "The Staff of the Mountain" } },
  [92171] = { name = "Taking to New Heights", req = 54, lvl = 58, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93773 }, pall = {  }, pnames = { [93773] = "The Pact" } },
  [92317] = { name = "Stolen Life", req = 54, lvl = 58, givers = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, pany = { 96939 }, pall = {  }, pnames = { [96939] = "The Balance of Life and Death" } },
  [92328] = { name = "Siegecraft", req = 54, lvl = 56, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92011 }, pall = {  }, pnames = { [92011] = "Rubble Rummage" } },
  [92329] = { name = "Drum Up Trouble", req = 54, lvl = 60, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = { 92328 }, pall = {  }, pnames = { [92328] = "Siegecraft" } },
  [92335] = { name = "Ashes of the Legion Ascent", req = 54, lvl = 59, givers = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, pany = { 96964 }, pall = {  }, pnames = { [96964] = "A Clever Creature" } },
  [92433] = { name = "Now We're Cooking", req = 54, lvl = 57, givers = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92449] = { name = "Blight No More", req = 54, lvl = 58, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92500] = { name = "A Bit of the Sky", req = 54, lvl = 58, givers = { { 254131, "Skylord Omnuron", 2482, 54.3, 64.0 } }, pany = { 92171 }, pall = {  }, pnames = { [92171] = "Taking to New Heights" } },
  [92533] = { name = "Twisted Tools", req = 56, lvl = 60, givers = { { 243855, "Toron Rockhoof", 2482, 68.9, 48.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92591] = { name = "Final Death", req = 57, lvl = 59, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92593] = { name = "Avalanche of Corruption", req = 54, lvl = 59, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 96992 }, pall = {  }, pnames = { [96992] = "Resupply" } },
  [92594] = { name = "Kindling, Kinda", req = 54, lvl = 56, givers = { { 249235, "Kaylaena Springwhisper", 2482, 60.1, 61.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92612] = { name = "Aid from Moonglade", req = 54, lvl = 58, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 96131 }, pall = {  }, pnames = { [96131] = "An Oldstone But An Old Friend" } },
  [92702] = { name = "Branch Out", req = 54, lvl = 56, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92833] = { name = "Ve'han's Fall", req = 54, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92169 }, pall = {  }, pnames = { [92169] = "Paying Back the Pact" } },
  [92859] = { name = "Shroud of the Winter Wilds", req = 55, lvl = 60, givers = { { 11188, "Evie Whirlbrew", 1452, 60.8, 37.8 } }, pany = {  }, pall = {  }, pnames = {  } },
  [92959] = { name = "The Dying Ancients", req = 55, lvl = 56, givers = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, pany = { 91770 }, pall = {  }, pnames = { [91770] = "Bark Bite" } },
  [92960] = { name = "Siphoned Ephemeral Essence", req = 54, lvl = 59, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93127] = { name = "Summit Sentries", req = 54, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 93407 }, pall = {  }, pnames = { [93407] = "A Thorn in the Paw" } },
  [93197] = { name = "Mending Communications", req = 56, lvl = 58, givers = { { 243815, "Sebelia", 2482, 70.9, 51.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93383] = { name = "Contents Under Pressure", req = 54, lvl = 57, givers = { { 254644, "Personal Survival Pack", 2482, 25.5, 74.6 } }, pany = { 96559 }, pall = {  }, pnames = { [96559] = "Supply Drop" } },
  [93406] = { name = "Unfrozen Deliveries", req = 56, lvl = 56, givers = { { 11118, "Innkeeper Vizzie", 1452, 61.4, 38.8 } }, pany = { 93197 }, pall = {  }, pnames = { [93197] = "Mending Communications" } },
  [93407] = { name = "A Thorn in the Paw", req = 57, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93422] = { name = "Blackthorne Blackout", req = 54, lvl = 60, givers = { { 255151, "Rhylin Stonethorn", 2482, 70.7, 51.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93444] = { name = "Bait the Beast", req = 56, lvl = 60, givers = { { 41861, "Fayran Elthas", 2482, 68.7, 46.8 } }, pany = {  }, pall = { 92329, 92533, 93407 }, pnames = { [92329] = "Drum Up Trouble", [92533] = "Twisted Tools", [93407] = "A Thorn in the Paw" } },
  [93510] = { name = "Wake Memories", req = 54, lvl = 58, givers = { { 255038, "Veteran of the Third War", 2482, 8.8, 46.5 } }, pany = { 96550 }, pall = {  }, pnames = { [96550] = "Battle Recall" } },
  [93547] = { name = "A Thorny Solution", req = 57, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 93407 }, pall = {  }, pnames = { [93407] = "A Thorn in the Paw" } },
  [93584] = { name = "Cult Closure", req = 56, lvl = 60, givers = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93615] = { name = "Kits and Cats", req = 54, lvl = 57, givers = { { 255683, "Shalla'kal", 2482, 31.3, 50.3 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93617] = { name = "Prey and Predator", req = 54, lvl = 57, givers = { { 255693, "Kala'th", 2482, 28.7, 43.0 } }, pany = { 96978 }, pall = {  }, pnames = { [96978] = "Violent Venison" } },
  [93747] = { name = "Violence Into Verdure", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 95568 }, pall = {  }, pnames = { [95568] = "Seeds for a New Season" } },
  [93759] = { name = "The Bounty of Nature", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = { 94479, 95568, 95569 }, pnames = { [94479] = "One Person's Trash", [95568] = "Seeds for a New Season", [95569] = "Hope for Hatchlings" } },
  [93773] = { name = "The Pact", req = 54, lvl = 58, givers = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, pany = { 95006 }, pall = {  }, pnames = { [95006] = "Stolen Power" } },
  [93825] = { name = "Barkbound Blessings", req = 54, lvl = 57, givers = { { 260661, "Suma Mossmane", 2482, 20.8, 79.8 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93826] = { name = "Deal Dread to Deadwood", req = 54, lvl = 57, givers = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93827] = { name = "Windswept Wards", req = 54, lvl = 58, givers = { { 256660, "Thobon Sapclaw", 2482, 18.5, 78.6 } }, pany = { 91697 }, pall = {  }, pnames = { [91697] = "Meet the Elders" } },
  [93828] = { name = "Herbs of the Hollow", req = 54, lvl = 57, givers = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93830] = { name = "Water of Hyjal", req = 54, lvl = 57, givers = { { 256626, "Fennar Mossmane", 2482, 20.2, 78.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93831] = { name = "Sweetpaw Jam", req = 54, lvl = 57, givers = { { 256646, "Osi Mistpaw", 2482, 21.1, 80.2 } }, pany = { 92111 }, pall = {  }, pnames = { [92111] = "Of Friend and Fur" } },
  [93833] = { name = "Wicked Wisdom", req = 54, lvl = 57, givers = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93834] = { name = "Burrow Beetles", req = 54, lvl = 57, givers = { { 256629, "Dala Fairmaw", 2482, 21.1, 78.5 } }, pany = {  }, pall = {  }, pnames = {  } },
  [93848] = { name = "Work Well Done", req = 54, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92833 }, pall = {  }, pnames = { [92833] = "Ve'han's Fall" } },
  [93952] = { name = "Balance Through Strength", req = 54, lvl = 57, givers = { { 256978, "Brerufa", 2482, 20.6, 71.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [94479] = { name = "One Person's Trash", req = 54, lvl = 56, givers = { { 0, "obj 650234" } }, pany = {  }, pall = {  }, pnames = {  } },
  [94504] = { name = "Barkskin Beginnings", req = 54, lvl = 57, givers = { { 256627, "Elder Mistpaw", 2482, 21.8, 79.0 } }, pany = { 92111 }, pall = {  }, pnames = { [92111] = "Of Friend and Fur" } },
  [94832] = { name = "Belle's Ring", req = 54, lvl = 58, givers = { { 244517, "Sefira Everbright", 2482, 15.7, 54.7 } }, pany = { 95218 }, pall = {  }, pnames = { [95218] = "More of the Same" } },
  [95006] = { name = "Stolen Power", req = 54, lvl = 58, givers = { { 216289, "Orokai", 1450, 41.5, 43.6 } }, pany = { 96209 }, pall = {  }, pnames = { [96209] = "The Ancient, Orokai" } },
  [95027] = { name = "Feathers in Flight", req = 54, lvl = 57, givers = { { 249968, "Hnaz Blunderflame", 2482, 15.6, 50.0 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95218] = { name = "More of the Same", req = 54, lvl = 56, givers = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, pany = { 90750 }, pall = {  }, pnames = { [90750] = "More Work?" } },
  [95316] = { name = "The Experimental Method", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = { 95380, 96262 }, pnames = { [95380] = "A Prolific Source", [96262] = "Prickly Pinecones" } },
  [95317] = { name = "Notation, Notation, Notation", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95318] = { name = "Taste of Ash", req = 54, lvl = 57, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95320 }, pall = {  }, pnames = { [95320] = "A Curious Question" } },
  [95319] = { name = "Crystalline Collection", req = 54, lvl = 57, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95318 }, pall = {  }, pnames = { [95318] = "Taste of Ash" } },
  [95320] = { name = "A Curious Question", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95378] = { name = "The Hydra's Head", req = 54, lvl = 58, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95319 }, pall = {  }, pnames = { [95319] = "Crystalline Collection" } },
  [95379] = { name = "A Revenge So Sweet", req = 54, lvl = 58, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95319 }, pall = {  }, pnames = { [95319] = "Crystalline Collection" } },
  [95380] = { name = "A Prolific Source", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95317 }, pall = {  }, pnames = { [95317] = "Notation, Notation, Notation" } },
  [95568] = { name = "Seeds for a New Season", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95569] = { name = "Hope for Hatchlings", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [95611] = { name = "Rites of Respect", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93759 }, pall = {  }, pnames = { [93759] = "The Bounty of Nature" } },
  [95766] = { name = "Fine Feathered Friend", req = 54, lvl = 56, givers = { { 248366, "Fraxinus", 2482, 53.3, 84.3 } }, pany = { 91770 }, pall = {  }, pnames = { [91770] = "Bark Bite" } },
  [95793] = { name = "Stemming the Demon Tide", req = 54, lvl = 59, givers = { { 249052, "Witherbeard", 2482, 43.7, 31.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96003] = { name = "Drawing Down the Malevolent", req = 54, lvl = 60, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = { 92960 }, pall = {  }, pnames = { [92960] = "Siphoned Ephemeral Essence" } },
  [96025] = { name = "As the Crow Flies", req = 54, lvl = 59, givers = { { 263406, "Elaena Moonwhisper", 2482, 43.8, 32.2 } }, pany = { 96003 }, pall = {  }, pnames = { [96003] = "Drawing Down the Malevolent" } },
  [96077] = { name = "Belle's Ring", req = 54, lvl = 58, givers = { { 264521, "Daythor Brellan", 2482, 15.6, 52.1 } }, pany = { 94832 }, pall = {  }, pnames = { [94832] = "Belle's Ring" } },
  [96131] = { name = "An Oldstone But An Old Friend", req = 54, lvl = 58, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 96321 }, pall = {  }, pnames = { [96321] = "The Dying God" } },
  [96145] = { name = "Past Wing and Claw", req = 55, lvl = 58, givers = { { 268168, "Lisbael Highfeather", 2482, 42.1, 52.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96209] = { name = "The Ancient, Orokai", req = 54, lvl = 58, givers = { { 11802, "Dendrite Starblaze", 1450, 56.2, 30.6 } }, pany = { 92612 }, pall = {  }, pnames = { [92612] = "Aid from Moonglade" } },
  [96252] = { name = "Tarnished Treasures", req = 55, lvl = 58, givers = { { 260825, "Phoebe Highfeather", 2482, 54.5, 63.9 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96255] = { name = "Amalgamated Marrow", req = 54, lvl = 58, givers = { { 0, "obj 652449" } }, pany = { 96435 }, pall = {  }, pnames = { [96435] = "A Fitting End" } },
  [96262] = { name = "Prickly Pinecones", req = 54, lvl = 57, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 95317 }, pall = {  }, pnames = { [95317] = "Notation, Notation, Notation" } },
  [96301] = { name = "Power Wash", req = 54, lvl = 60, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 93444 }, pall = {  }, pnames = { [93444] = "Bait the Beast" } },
  [96302] = { name = "Arch Absolution", req = 56, lvl = 60, givers = { { 264795, "Marn Euhorn", 2482, 68.3, 46.7 } }, pany = { 92017 }, pall = {  }, pnames = { [92017] = "Cleansing Winds" } },
  [96303] = { name = "Memory Mist", req = 54, lvl = 60, givers = { { 254915, "Thisalee Crow", 2482, 69.0, 50.0 } }, pany = { 93584 }, pall = {  }, pnames = { [93584] = "Cult Closure" } },
  [96321] = { name = "The Dying God", req = 54, lvl = 58, givers = { { 278305, "Velician", 2482, 36.7, 78.2 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96322] = { name = "A Revenge Now Bitter", req = 54, lvl = 58, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = {  }, pall = { 96255, 95379 }, pnames = { [96255] = "Amalgamated Marrow", [95379] = "A Revenge So Sweet" } },
  [96435] = { name = "A Fitting End", req = 54, lvl = 58, givers = { { 263757, "Felflick", 2482, 48.6, 73.5 } }, pany = { 95378 }, pall = {  }, pnames = { [95378] = "The Hydra's Head" } },
  [96494] = { name = "Gathering Storm", req = 54, lvl = 59, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92593 }, pall = {  }, pnames = { [92593] = "Avalanche of Corruption" } },
  [96529] = { name = "A Shaw Deal", req = 54, lvl = 59, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 96494 }, pall = {  }, pnames = { [96494] = "Gathering Storm" } },
  [96550] = { name = "Battle Recall", req = 54, lvl = 58, givers = { { 0, "obj 654121" } }, pany = { 92100 }, pall = {  }, pnames = { [92100] = "Anywhere But Here" } },
  [96559] = { name = "Supply Drop", req = 54, lvl = 57, givers = { { 249549, "Fenwick Togglespring", 2482, 25.3, 75.9 } }, pany = { 92064 }, pall = {  }, pnames = { [92064] = "Tree Free" } },
  [96666] = { name = "Burrow Bonding", req = 54, lvl = 57, givers = { { 256650, "Elder Pinespeaker", 2482, 21.8, 79.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96676] = { name = "Unsealing Blackthorne Pact", req = 54, lvl = 59, givers = { { 332, "Master Mathias Shaw", 1453, 78.3, 70.7 } }, pany = { 96529 }, pall = {  }, pnames = { [96529] = "A Shaw Deal" } },
  [96796] = { name = "Woods Workshop", req = 54, lvl = 56, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 94479 }, pall = {  }, pnames = { [94479] = "One Person's Trash" } },
  [96833] = { name = "Venom Maws", req = 54, lvl = 56, givers = { { 266803, "Quintus Wainworth", 2482, 79.8, 70.7 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96930] = { name = "The Capricious Corvid", req = 54, lvl = 58, givers = { { 256222, "Ketharas", 2482, 73.3, 81.9 } }, pany = { 93773 }, pall = {  }, pnames = { [93773] = "The Pact" } },
  [96931] = { name = "Heading Up the Mountain", req = 54, lvl = 58, givers = { { 257753, "Curious Crow", 2482, 48.3, 85.7 } }, pany = { 96930 }, pall = {  }, pnames = { [96930] = "The Capricious Corvid" } },
  [96939] = { name = "The Balance of Life and Death", req = 54, lvl = 58, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96957] = { name = "Bone Sweet Bone", req = 54, lvl = 58, givers = { { 267113, "Marrosis", 2482, 27.1, 50.0 } }, pany = { 96939 }, pall = {  }, pnames = { [96939] = "The Balance of Life and Death" } },
  [96959] = { name = "Blademaster's Bonfires", req = 56, lvl = 59, givers = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96964] = { name = "A Clever Creature", req = 54, lvl = 59, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96971] = { name = "To Outfox a Demon", req = 54, lvl = 59, givers = { { 259695, "Renalard", 2482, 60.0, 49.4 } }, pany = { 96964 }, pall = {  }, pnames = { [96964] = "A Clever Creature" } },
  [96978] = { name = "Violent Venison", req = 54, lvl = 57, givers = { { 267158, "Jereman", 2482, 41.1, 45.2 } }, pany = { 96931 }, pall = {  }, pnames = { [96931] = "Heading Up the Mountain" } },
  [96979] = { name = "Sacred Refreshment", req = 54, lvl = 57, givers = { { 267109, "Galvinquam Leafsyre", 2482, 32.9, 54.4 } }, pany = {  }, pall = {  }, pnames = {  } },
  [96983] = { name = "Yashiro's Windwalk", req = 56, lvl = 60, givers = { { 267121, "Yashiro", 2482, 49.3, 32.6 } }, pany = { 96959 }, pall = {  }, pnames = { [96959] = "Blademaster's Bonfires" } },
  [96991] = { name = "Trail Assist", req = 56, lvl = 59, givers = { { 267109, "Galvinquam Leafsyre", 2482, 32.9, 54.4 } }, pany = { 96979 }, pall = {  }, pnames = { [96979] = "Sacred Refreshment" } },
  [96992] = { name = "Resupply", req = 54, lvl = 57, givers = { { 249234, "Johun \"Punchy\" Dillas", 2482, 43.9, 37.8 } }, pany = { 92014 }, pall = {  }, pnames = { [92014] = "Fox Hole" } },
  [97009] = { name = "Maerion's Misery", req = 56, lvl = 59, givers = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, pany = {  }, pall = {  }, pnames = {  } },
  [97010] = { name = "Blind Vengeance", req = 56, lvl = 59, givers = { { 267097, "Maerion Thaelemaches", 2482, 63.4, 26.1 } }, pany = { 97009 }, pall = {  }, pnames = { [97009] = "Maerion's Misery" } },
  [99670] = { name = "Return to Jereman", req = 54, lvl = 60, givers = { { 40833, "Tiala Whitemane", 2482, 68.8, 50.6 } }, pany = { 92833 }, pall = {  }, pnames = { [92833] = "Ve'han's Fall" } },
}
local TAG = {
  ATTUNE = { "|cffc080ff", "Attunement" },
  KEY = { "|cffff9933", "Key" },
  BIS = { "|cff66b3ff", "BiS" },
  RAID = { "|cffff5555", "Raid" },
  XP = { "|cffffffff", nil },
}

-- -------------------------------------------------------------------------
-- State
local function DB()
  AskQuestDB = AskQuestDB or {}
  AskQuestDB.route = AskQuestDB.route or { manual = {} }
  AskQuestDB.route.manual = AskQuestDB.route.manual or {}
  return AskQuestDB.route
end

local function QDone(id) return ns.IsDone and ns.IsDone(id) or false end
local function QInLog(id) return ns.InLog and ns.InLog(id) or false end

local function QName(id, step)
  local qi = R.QI and R.QI[id]
  if qi then return qi.name end
  local q = ns.quests and ns.quests[id]
  if q then return q[ns.F.NAME] end
  return (step.names and step.names[id]) or ("quest " .. id)
end

local function QXP(id)
  local q = ns.quests and ns.quests[id]
  return q and q[ns.F.XP] or 0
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
  local qi = R.QI and R.QI[id]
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
  local qi = R.QI and R.QI[id]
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
  if not step.q or #step.q == 0 then return false end
  for _, id in ipairs(step.q) do
    if not QDone(id) then return false end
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
  for _, p in ipairs(R.PHASES) do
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
  for pi, p in ipairs(R.PHASES) do
    for si, s in ipairs(p.steps) do
      if not R.StepDone(s) then return s, p, pi, si end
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
-- Window
local win, scroll, child, header
local rows, used = {}, 0
local W = 660

local function GetRow()
  used = used + 1
  local r = rows[used]
  if not r then
    r = CreateFrame("Button", nil, child)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.fs:SetPoint("TOPLEFT", 0, -2)
    r.fs:SetJustifyH("LEFT")
    r.fs:SetSpacing(2)
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 1, 1, 0.06)
    r:SetScript("OnClick", function(self, button)
      if self.onClick then self.onClick(button) end
    end)
    r:SetScript("OnEnter", function(self)
      if not self.tip then return end
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      for i, line in ipairs(self.tip) do
        if i == 1 then GameTooltip:SetText(line, 1, 0.82, 0) else GameTooltip:AddLine(line, 1, 1, 1, true) end
      end
      GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    rows[used] = r
  end
  r:Show()
  return r
end

local y
local function AddLine(text, indent, font, onClick, tip)
  local r = GetRow()
  indent = indent or 0
  r.fs:SetFontObject(font or "GameFontHighlight")
  r.fs:SetWidth(W - indent)
  r.fs:SetText(text)
  r:ClearAllPoints()
  r:SetPoint("TOPLEFT", child, "TOPLEFT", indent, -y)
  local h = r.fs:GetStringHeight() + 4
  r:SetSize(W - indent, h)
  r.onClick, r.tip = onClick, tip
  r:EnableMouse(onClick ~= nil or tip ~= nil)
  y = y + h
  return r
end

local function Commas(n) return ns.Commas and ns.Commas(n) or tostring(n) end

local function QuestLine(id, step)
  local q = ns.quests and ns.quests[id]
  local done, inlog = QDone(id), QInLog(id)
  local box = done and "|cff00ff00[done]|r " or inlog and "|cffffd200[in log]|r " or "|cff808080[  ]|r "
  local name = QName(id, step)
  local info = ""
  local qi = R.QI and R.QI[id]
  if qi then
    local lvlc = (UnitLevel("player") or 0) < (qi.req or 0) and "|cffff4040" or "|cffa0a0a0"
    info = ("  %s(L%d, req %d)|r"):format(lvlc, qi.lvl or 0, qi.req or 0)
    if q and (q[ns.F.XP] or 0) > 0 then info = info .. ("  |cff80ff80%s XP|r"):format(Commas(q[ns.F.XP])) end
    local g = Giver(id)
    if g and g[1] > 0 and (g[3] or 0) > 0 then
      info = info .. ("  |cffa0a0a0%s, %s %.1f, %.1f|r"):format(g[2], MapName(g[3]), g[4], g[5])
    elseif g and g[1] > 0 then
      info = info .. ("  |cffa0a0a0%s (inside)|r"):format(g[2])
    else
      info = info .. "  |cffa0a0a0starts from an item or object|r"
    end
    local miss = not done and not inlog and Missing(id)
    if miss then info = info .. "\n        |cffff8040locked until you finish: " .. table.concat(miss, ", ") .. "|r" end
    local rep = DB().reports and DB().reports[id]
    if rep and not done and not inlog then
      info = info .. "\n        |cffff4040" .. rep.npc .. " did not offer this when you talked to them (level " .. rep.level .. ")|r"
    end
  elseif q then
    local F = ns.F
    local lvlc = (UnitLevel("player") or 0) < (q[F.REQ] or 0) and "|cffff4040" or "|cffa0a0a0"
    info = ("  %s(L%d, req %d)|r |cff80ff80%s XP|r"):format(lvlc, q[F.LVL] or 0, q[F.REQ] or 0, Commas(q[F.XP] or 0))
    if (q[F.GMAP] or 0) > 0 and (q[F.GX] or 0) > 0 then
      local who = (q[F.GIVER] or 0) > 0 and ns.givers[q[F.GIVER]] or "giver"
      info = info .. ("  |cffa0a0a0%s, %s %.1f, %.1f|r"):format(who, MapName(q[F.GMAP]), q[F.GX], q[F.GY])
    elseif (q[F.GIVER] or 0) > 0 then
      info = info .. ("  |cffa0a0a0%s (inside)|r"):format(ns.givers[q[F.GIVER]])
    else
      info = info .. "  |cffa0a0a0starts from a drop|r"
    end
  end
  local text = box .. (done and ("|cff808080" .. name .. "|r") or name) .. info
  AddLine(text, 28, "GameFontHighlightSmall", function(button)
    if button == "RightButton" then ns.PointTo(id, "ender") else PinGiver(id) end
  end, { name, "Left-click: pin the quest giver.", "Right-click: pin where you turn it in." })
end

local function Redraw()
  if not win or not win:IsShown() then return end
  for i = 1, used do rows[i]:Hide() end
  used, y = 0, 4
  local db = DB()
  local need, lvl = XPTo60()
  local left = RouteXPLeft()
  local nxt = R.NextStep()
  header:SetText(("Level %d  |  %s XP to 60  |  this route still offers %s XP from quests%s"):format(
    lvl, Commas(need), Commas(left), nxt and ("\n|cffffd200Next:|r " .. nxt.title) or "\n|cff00ff00Route finished.|r"))

  for pi, p in ipairs(R.PHASES) do
    local total, doneN = #p.steps, 0
    for _, s in ipairs(p.steps) do if R.StepDone(s) then doneN = doneN + 1 end end
    AddLine(("|cffffd200%d. %s|r  |cffa0a0a0(level %s, %d/%d done)|r"):format(pi, p.title, p.lvl, doneN, total), 0, "GameFontNormalLarge")
    if not (db.hideDone and doneN == total) then
      AddLine("|cffc0c0c0" .. p.lead .. "|r", 8, "GameFontHighlightSmall")
    end
    for si, s in ipairs(p.steps) do
      local isDone = R.StepDone(s)
      if not (db.hideDone and isDone) then
        local tg = TAG[s.tag] or TAG.XP
        local mark = isDone and "|cff00ff00[done]|r " or (s == nxt and "|cffffd200>>|r " or "|cff808080[  ]|r ")
        local label = tg[2] and (tg[1] .. tg[2] .. ":|r ") or ""
        local where = ""
        if s.at then where = ("  |cffa0a0a0(%s, %s %.1f, %.1f)|r"):format(s.at[4], MapName(s.at[1]), s.at[2], s.at[3])
        elseif s.where then where = "  |cffa0a0a0(" .. s.where .. ")|r" end
        local n, xp = StepLeft(s)
        local xpText = (xp > 0) and ("  |cff80ff80" .. Commas(xp) .. " XP left|r") or ""
        AddLine(mark .. label .. (isDone and ("|cff808080" .. s.title .. "|r") or s.title) .. where .. xpText, 8, "GameFontNormal",
          function(button)
            if button == "RightButton" or IsShiftKeyDown() then
              DB().manual[s.id] = not DB().manual[s.id] or nil
              Redraw()
            else
              PinStep(s)
            end
          end,
          { s.title, "Left-click: pin it on the map.", "Right-click: mark done / not done by hand." })
        if not isDone or not db.hideDone then
          AddLine(s.text, 20, "GameFontHighlightSmall")
          if s.also and not isDone then AddLine("|cffa0c8ff" .. s.also .. "|r", 20, "GameFontHighlightSmall") end
          if s.warn then AddLine("|cffff8040Not confirmed:|r " .. s.warn, 20, "GameFontHighlightSmall") end
          if not isDone then
            for _, id in ipairs(s.q or {}) do
              if not (db.hideDone and QDone(id)) then QuestLine(id, s) end
            end
          end
        end
      end
    end
    y = y + 6
  end
  child:SetHeight(y + 10)
end
R.Redraw = Redraw

local function JumpToNext()
  local nxt = R.NextStep()
  if not nxt or not scroll then return end
  -- find the row that shows it
  for i = 1, used do
    local r = rows[i]
    local t = r.fs:GetText() or ""
    if t:find(nxt.title, 1, true) and t:find(">>", 1, true) then
      local _, _, _, _, top = r:GetPoint(1)
      scroll:SetVerticalScroll(math.min(math.max(0, -(top or 0) - 20), scroll:GetVerticalScrollRange()))
      return
    end
  end
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function Create()
  win = CreateFrame("Frame", "AskQuestRouteWindow", UIParent, ns.WindowTemplate())
  win:SetSize(W + 60, 580)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
  ns.Skin(win, "Road to 60: dungeon quests, attunements, BiS (Forever, Alliance)")
  tinsert(UISpecialFrames, "AskQuestRouteWindow")

  header = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  header:SetPoint("TOPLEFT", 14, -40)
  header:SetPoint("RIGHT", win, "RIGHT", -230, 0)
  header:SetJustifyH("LEFT")

  local hide = Button(win, "", 110, function(self)
    DB().hideDone = not DB().hideDone
    self:SetText(DB().hideDone and "Show done" or "Hide done")
    Redraw()
  end)
  hide:SetPoint("TOPRIGHT", -14, -38)
  hide:SetText(DB().hideDone and "Show done" or "Hide done")
  local nextB = Button(win, "Next step", 100, function()
    JumpToNext()
    local nxt = R.NextStep()
    if nxt then PinStep(nxt) end
  end)
  nextB:SetPoint("RIGHT", hide, "LEFT", -6, 0)

  scroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 12, -76); scroll:SetPoint("BOTTOMRIGHT", -32, 26)
  child = CreateFrame("Frame", nil, scroll)
  child:SetSize(W, 10)
  scroll:SetScrollChild(child)

  local foot = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  foot:SetPoint("BOTTOMLEFT", 14, 8)
  foot:SetText("Click a step or quest to pin it on your map. Right-click a step to tick it by hand. Ticks update as you turn quests in.")

  win:SetScript("OnShow", Redraw)
end

function R.Toggle()
  if not win then Create() win:Show() Redraw() return end
  win:SetShown(not win:IsShown())
end

function R.PrintNext()
  local s, p, pi, si = R.NextStep()
  if not s then ns.Print("Road to 60: every step is done.") return end
  ns.Print(("Road to 60, phase %d (%s), step %d: |cffffd200%s|r"):format(pi, p.title, si, s.title))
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
for _, e in ipairs({ "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function()
  if win and win:IsShown() and C_Timer then C_Timer.After(0.5, Redraw) end
end)


-- -------------------------------------------------------------------------
-- Self-check: when you talk to a quest giver, compare what they actually offer with what
-- the route expects from them (quests you can take now: level met, prerequisites done,
-- not done, not in your log). A mismatch is printed and saved in AskQuestDB.route.reports
-- so the guide can be corrected. /aqcheck lists the reports.
local function NpcID(unit)
  local guid = UnitGUID and UnitGUID(unit)
  if not guid then return nil end
  local kind, _, _, _, _, id = strsplit("-", guid)
  if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

local function Expected(npc)
  local out, lvl = {}, UnitLevel("player") or 0
  for id, qi in pairs(R.QI or {}) do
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
  local npc = NpcID("npc")
  if not npc or not R.QI then return end
  local exp = Expected(npc)
  if #exp == 0 then return end
  local ids, titles = Offered()
  local db = DB()
  db.reports = db.reports or {}
  local who = UnitName("npc") or ("NPC " .. npc)
  for _, id in ipairs(exp) do
    local qi = R.QI[id]
    if ids[id] or titles[qi.name] then
      db.reports[id] = nil
    else
      if not db.reports[id] then
        ns.Print(("Road to 60 check: %s did not offer |cffffd200%s|r, which the guide expects from them now. Saved; type /aqcheck to list."):format(who, qi.name))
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
      local qi = R.QI and R.QI[id]
      ns.Print(("%s (%d): %s did not offer it at level %d, %s"):format(qi and qi.name or "quest", id, r.npc, r.level, r.when or ""))
    end
  end
  if n == 0 then ns.Print("Road to 60 check: no mismatches recorded. Every quest giver you talked to offered what the guide expected.") end
end

local chk = CreateFrame("Frame")
for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do pcall(chk.RegisterEvent, chk, e) end
chk:SetScript("OnEvent", function()
  if C_Timer then C_Timer.After(0.2, CheckNPC) else CheckNPC() end
end)

SLASH_ASKQUESTROUTECHECK1 = "/aqcheck"
SlashCmdList["ASKQUESTROUTECHECK"] = function() R.PrintReports() end
