# Route data for the 56-60 guide (doc + AskQuest Route.lua). One source for both.
# Step: dict(id, lvl, title, text, q=[quest ids that tick it], at=(map,x,y,label), tag, warn, names={id:name})
# tags: ATTUNE (raid attunement/key), KEY (dungeon key), BIS (gear), XP (leveling), RAID
MAPS = {1434: "Stranglethorn Vale", 1453: "Stormwind", 1455: "Ironforge", 1428: "Burning Steppes",
        1452: "Winterspring", 2482: "Mount Hyjal", 1422: "Western Plaguelands", 1423: "Eastern Plaguelands",
        1446: "Tanaris", 1449: "Un'Goro Crater", 1444: "Feralas", 1445: "Dustwallow Marsh", 1447: "Azshara",
        1416: "Alterac Mountains", 1426: "Dun Morogh", 1451: "Silithus", 1443: "Desolace", 1450: "Moonglade"}

PHASES = []
def phase(key, title, lvl, lead):
    PHASES.append(dict(key=key, title=title, lvl=lvl, lead=lead, steps=[]))
def step(**k):
    k.setdefault("q", []); k.setdefault("names", {})
    PHASES[-1]["steps"].append(k)

# ---------------------------------------------------------------- 0
phase("prep", "Before you leave town", "56",
      "Ten minutes of pickups so every later run turns in quests. Do these on your way, in this order.")
step(id="if1", title="Ironforge: King Magni", tag="XP",
     text="Take The Fate of the Kingdom. It sends you to Princess Moira in Blackrock Depths (next phase).",
     q=[4362], at=(1455, 39.1, 56.2, "King Magni Bronzebeard"))
step(id="bs1", title="Burning Steppes, Flame Crest (65, 23)", tag="XP",
     text="Tinkee Steamboil: Felnok Steelspring (starts the chain to Egg Freezing, Egg Collection and Dawn's Gambit). "
          "Kibler: Kibler's Exotic Pets and En-Ay-Es-Tee-Why. Ragged John: Mother's Milk. Mother's Milk and En-Ay-Es-Tee-Why are LBRS; Kibler's Exotic Pets (worg pup) is UBRS.",
     q=[4808, 4729, 4862, 4866], at=(1428, 65.2, 24.0, "Tinkee Steamboil"))
step(id="bs2", title="Burning Steppes, Morgan's Vigil (85, 69)", tag="XP",
     text="Oralius: The Good Stuff (20 Dark Iron Fanny Packs from BRD Dark Irons). Helendis Riverhorn: Put Her Down (kill Halycon in Upper Blackrock Spire, level 55+).",
     q=[4286, 4701], at=(1428, 84.6, 68.7, "Oralius"))
step(id="tank", title="Queue as tank while you quest", tag="XP",
     text="Forever's group finder lists BRD, LBRS and the 55-60 dungeons. Tanks get groups fast: queue for BRD now and keep questing until it pops. "
          "Dungeon quest XP is about double Classic in Forever, but dungeon kill XP is 60% of Classic (Nov 8 hotfix), so run dungeons for their quests, not for mob grinding. "
          "Each dungeon can be entered 5 times per hour (Nov 20).")

# ---------------------------------------------------------------- 1
phase("brd", "Blackrock Depths: finish the Onyxia and Moira chains", "56",
      "One or two BRD runs. These turn-ins are worth about 45,000 XP and move the Onyxia attunement to Stormwind.")
step(id="brd1", title="A Shred of Hope (Onyxia step 6)", tag="ATTUNE",
     text="Kill General Angerforge and Golem Lord Argelmach for Marshal Windsor's Lost Information, then return to Windsor's cell in the Detention Block.",
     q=[4282])
step(id="brd2", title="Jail Break! (Onyxia step 7)", tag="ATTUNE",
     text="Escort Windsor out of the prison; he must survive. Turn in at Marshal Maxwell, Morgan's Vigil, Burning Steppes (84.7, 69.0).",
     q=[4322], at=(1428, 84.7, 69.0, "Marshal Maxwell"))
step(id="brd3", title="Moira: The Fate of the Kingdom, The Princess's Surprise", tag="XP",
     text="Kill Emperor Dagran Thaurissan, do NOT kill Princess Moira, talk to her, then turn in at King Magni (Ironforge 39.1, 56.2). 17,700 XP total.",
     q=[4362, 4363], at=(1455, 39.1, 56.2, "King Magni Bronzebeard"))
step(id="brd4", title="Ironfoe", tag="BIS",
     text="Ironfoe drops from Emperor Dagran Thaurissan (the main-hand pick in Method's list). Kill him every run you have the Moira quest.")
step(id="brd5", title="The Good Stuff and The Love Potion (optional)", tag="XP",
     text="Fanny Packs drop from BRD Dark Irons. The Love Potion (Mistress Nagmara, Grim Guzzler) also needs 4 Gromsblood, 10 Giant Silver Veins (Azshara cliff giants) "
          "and her vial filled at Golakka crater in Un'Goro (~31, 50): only worth it if you pass those places anyway.",
     q=[4286, 4201])
step(id="brd6", title="Attunement to the Core (optional, Molten Core is not open)", tag="RAID",
     text="Lothos Riftwaker at the Molten Core portal in Blackrock Mountain gives it; grab the Core Fragment near the portal room in BRD. "
          "Molten Core was not among the raids that opened on Dec 9, so this is only for later.",
     q=[7848], where="Lothos Riftwaker, Blackrock Mountain (by the Molten Core portal)", warn="Molten Core is not open in Forever yet (Questie lists the quest in an unreleased phase); no date announced.", locked=True)

# ---------------------------------------------------------------- 2
phase("sw", "Stormwind: Onyxia steps 8-10", "56-57",
      "About 17,000 XP and the Onyxia chain moves to Winterspring, which is on the way to Mount Hyjal.")
step(id="sw2", title="Stormwind Rendezvous", tag="ATTUNE",
     text="Marshal Maxwell gives it after Jail Break!. Meet Squire Rowe at the Stormwind gates and wait for Reginald Windsor.",
     q=[6402], at=(1428, 84.7, 69.0, "Marshal Maxwell"))
step(id="sw3", title="The Great Masquerade", tag="ATTUNE",
     text="Follow Windsor to the keep and keep him alive. Guards kill the dragonkin, so you can do it solo. Turn in at Highlord Bolvar (80.2, 38.4). 9,950 XP.",
     q=[6403], at=(1453, 80.2, 38.4, "Highlord Bolvar Fordragon"))
step(id="sw4", title="The Dragon's Eye", tag="ATTUNE",
     text="Bolvar sends you to Haleh in Winterspring: Mazthoril cave (54.6, 51.2), take the blue rune up to her ledge.",
     q=[6501], at=(1452, 54.6, 51.2, "Haleh"))

# ---------------------------------------------------------------- 3
phase("ws", "Winterspring: Everlook stop on the way to Hyjal", "57",
      "Everlook (61, 38) is the gateway to Mount Hyjal (ride south through Darkwhisper Gorge). Only the quick, on-the-way quests.")
step(id="ws1", title="Haleh: Drakefire Amulet (Onyxia step 11)", tag="ATTUNE",
     text="Turn in The Dragon's Eye and take Drakefire Amulet. It completes in UBRS when you bring her the Blood of the Black Dragon Champion from General Drakkisath.",
     q=[6501, 6502], at=(1452, 54.6, 51.2, "Haleh"))
step(id="ws2", title="Felnok Steelspring: Chillwind Horns", tag="XP",
     text="Turn in Felnok Steelspring, take Chillwind Horns (horns from Chillwind Chimaeras around Everlook), then Return to Tinkee.",
     q=[4808, 4809, 4810], at=(1452, 61.6, 38.6, "Felnok Steelspring"))
step(id="ws3", title="Everlook pickups", tag="XP",
     text="Umi (60.9, 37.6): Are We There, Yeti?. Evie Whirlbrew (60.8, 37.8): Shroud of the Winter Wilds. "
          "Nami's Crate Expectations and Innkeeper Vizzie's Unfrozen Deliveries are NOT offered yet: they unlock from Hyjal quests, and the route picks them up there.",
     q=[3783, 92859], at=(1452, 60.9, 37.6, "Umi Rumplesnicker"),
     warn="What Shroud of the Winter Wilds does was not described by any guide checked.")
step(id="ws4", title="Lorax's Tale (for The Demon Forge in UBRS)", tag="XP",
     text="Lorax (63.8, 73.8) south of Everlook. Short detour; it unlocks The Demon Forge (8,300 XP) for UBRS.",
     q=[5126], at=(1452, 63.8, 73.8, "Lorax"))

# ---------------------------------------------------------------- 4 Hyjal
phase("hyjal", "Mount Hyjal", "56-59",
      "Hyjal is Forever's 55-60 zone and the fastest XP you have: about 120 quests you haven't done, worth about 450,000 XP (you need about 795,000 for 56 to 60). "
      "Enter from Everlook through Darkwhisper Gorge (stay on the road, elite Frostmaul giants), learn the Tainted Foothills flight point, then loop the zone in this order. "
      "Barkskin furbolgs start Hostile: don't attack them. When you hit 58, you can break off to Blackrock Spire and finish the last hubs between dungeon queues.")
HY = [
 ("hy1", "Tainted Foothills: Ketharas's cave (73.3, 81.9)", (2482, 73.3, 81.9, "Ketharas"),
  "Starts the Wild Gods story that ends in Work Well Done (Horn of Ve'han, BiS neck). Quintus Wainworth (79.9, 70.7) is nearby.",
  [95611, 90487, 96796, 93747, 93759, 95568, 95569, 96833]),
 ("hy2", "Tainted Foothills: Bluebell camp (54, 84)", (2482, 54.1, 84.4, "Hyacinth"),
  "Fraxinus, Hyacinth and Thylaen. Bluebell flight point is next to them (55.0, 82.8).",
  [92959, 95766, 91754, 91755, 91770, 91923]),
 ("hy3", "Felblood Scar: Felflick (48.6, 73.5) and the Curious Crow (48.3, 85.7)", (2482, 48.6, 73.5, "Felflick"),
  "A Revenge Now Bitter is the best single quest here (7,750 XP). Heading Up the Mountain starts the Crow Effigy line.",
  [95318, 95319, 95378, 95379, 96322, 96435, 95316, 95317, 95320, 95380, 96262, 91881]),
 ("hy4", "Malorne's Retreat and Barkskin Burrow (21, 79)", (2482, 21.1, 80.2, "Osi Mistpaw"),
  "Fenwick Togglespring (25.3, 75.9) first, then the furbolg elders. Quartermaster Dala Fairmaw (21.0, 78.6) sells for Deadwood Tribal Beads.",
  [92064, 92702, 96559, 93383, 93828, 93830, 93825, 93834, 91697, 93831, 93826, 94504, 93833, 96666, 92111, 93952, 93827]),
 ("hy5", "Mourning's Rest and Elderwild (15, 54)", (2482, 15.7, 54.7, "Sefira Everbright"),
  "Sefira Everbright is the Alliance survivor camp. Eluneth (18.8, 62.0) gives Eyes of the Watchers: The Watchers are the reputation behind the Barrow Deeps brooch. "
  "Velician (36.7, 78.3) gives The Dying God, a step toward Work Well Done.",
  [90750, 91688, 92449, 92591, 95218, 96077, 92433, 95027, 92101, 93510, 92100, 90865, 90702, 96321]),
 ("hy6", "Cradle of Tranquility (27-42, 43-58)", (2482, 27.1, 50.0, "Marrosis"),
  "Forever's quest data says Ketharas only offers The Staff of the Mountain after you finish Stolen Life (here), A Bit of the Sky (Shrine of Aviana) and Ashes of the Legion Ascent (Renalard): do all three.",
  [92317, 96957, 93567, 96558, 93617, 93615, 91696, 91698, 96979, 96991, 96939, 96964, 96978, 96145]),
 ("hy7", "Shrine of Aviana (54, 64) and Kaylaena (60.1, 61.2)", (2482, 54.5, 63.9, "Phoebe Highfeather"),
  "Kaylaena's line: Premiere Parts first, then Nami (standing next to Kaylaena) offers Crate Expectations; it ends with Drum Up Trouble (8,300 XP).",
  [91883, 92500, 92147, 96252, 92008, 92011, 92328, 92329, 92594, 92335, 96971]),
 ("hy8", "Dae'gun (44-49, 32-38)", (2482, 43.9, 37.8, "Johun \"Punchy\" Dillas"),
  "Punchy Dillas, Witherbeard and Elaena Moonwhisper, Yashiro.",
  [92014, 92015, 92593, 96494, 96529, 96992, 95793, 92960, 96003, 96025, 96959, 96983]),
 ("hy9", "Summit of Eternity (69, 48): finale and Horn of Ve'han", (2482, 68.9, 50.6, "Tiala Whitemane"),
  "Learn the flight point (Fayran Elthas 68.7, 46.8). Bring The Staff of the Mountain from Ketharas (unlocked after Stolen Life, A Bit of the Sky and Ashes of the Legion Ascent) to Tiala, then her line: Paying Back the Pact, Ve'han's Fall (elite 60: bring 2-3 people), then Work Well Done back at Ketharas. "
  "Pick Horn of Ve'han (BiS neck, all 3 lists). Sebelia (70.9, 51.6) gives Mending Communications: Hyjal Postal Satchel (18-slot bag) or Clasp. Maerion (63.3, 25.9) and Blind Vengeance were fixed Nov 25.",
  [92169, 92833, 93127, 93407, 93547, 93848, 99670, 92533, 93584, 96303, 93422, 93197, 92016, 92017, 96301, 96302, 93444, 97009, 97010]),
]
for sid, title, at, text, qs in HY:
    step(id=sid, title=title, text=text, q=qs, at=at, tag="XP")
    if sid == "hy5":
        step(id="hy5b", title="Wild Gods chain: Curious Crow, Ketharas, Moonglade", tag="XP",
             text="After The Dying God (Velician) the chain loops: the Curious Crow (48.3, 85.7) gives An Oldstone But An Old Friend, Ketharas (73.3, 81.9) gives Aid from Moonglade, "
                  "then in Moonglade Dendrite Starblaze (56.2, 30.6) and Orokai (41.5, 43.6) give The Ancient, Orokai, Stolen Power and The Pact. Back at Ketharas: The Capricious Corvid and Taking to New Heights, "
                  "then the Crow's Heading Up the Mountain. This chain leads to Work Well Done (Horn of Ve'han). Use the Moonglade portal/flight path rather than riding.",
             q=[96131, 92612, 96209, 95006, 93773, 96930, 92171, 96931], at=(2482, 48.3, 85.7, "Curious Crow"))
    if sid == "hy8":
        step(id="hy8b", title="Stormwind round trip for Punchy (Shaw)", tag="XP",
             text="Punchy Dillas's A Shaw Deal (after Gathering Storm) sends you to Master Mathias Shaw (SI:7, Stormwind 78.3, 70.7). "
                  "Only then does Shaw offer Unsealing Blackthorne Pact, which you bring back to Punchy in Dae'gun. "
                  "Shaw has nothing for you before A Shaw Deal. Fold this into your next Stormwind visit (Onyxia or Ridgewell turn-ins) instead of a special trip.",
             q=[96529, 96676], at=(1453, 78.3, 70.7, "Master Mathias Shaw"))
PHASES[-1]["steps"][-1]["tag"] = "BIS"
step(id="hy10", title="Everlook: Innkeeper Vizzie (after Sebelia)", tag="XP",
     text="Sebelia's Mending Communications ends at Innkeeper Vizzie in Everlook (61.4, 38.8); she then offers Unfrozen Deliveries. Do it on your way out of Hyjal.",
     q=[93197, 93406], at=(1452, 61.4, 38.8, "Innkeeper Vizzie"))

# ---------------------------------------------------------------- 5 LBRS/UBRS
phase("brs", "Blackrock Spire: UBRS key, Onyxia finish, BiS", "58",
      "Lower Blackrock Spire first (5 players), then Upper (10 players in Forever; Blizzard restored UBRS to full difficulty on Nov 17, so bring a full group).")
step(id="brs0", title="Burning Steppes pickups at 57-58", tag="XP",
     text="Tinkee (65.2, 24.0): turn in Return to Tinkee, take Egg Freezing then Egg Collection (UBRS Rookery). "
          "Mayara Brightwing (Morgan's Vigil 84.8, 69.1, level 57): Doomrigger's Clasp.",
     q=[4810, 4734, 4735, 4764], at=(1428, 65.2, 24.0, "Tinkee Steamboil"))
step(id="brs1", title="LBRS: Seal of Ascension (UBRS key, part 1)", tag="KEY",
     text="Vaelan, just inside LBRS, gives it (the quest data lists him as the Scarshield Infiltrator, his disguise; talk to him as soon as you enter). Bring the Gemstones of Spirestone (Highlord Omokk), Smolderthorn (War Master Voone) and Bloodaxe (Overlord Wyrmthalak), "
          "plus an Unadorned Seal of Ascension (random LBRS trash drop). Gems are not guaranteed.",
     q=[4742])
step(id="brs2", title="LBRS quest sweep", tag="XP",
     text="Mother's Milk (let Mother Smolderweb poison you, then reach Ragged John at Flame Crest before it wears off), En-Ay-Es-Tee-Why (spider eggs), "
          "Urok Doomhowl (from Warosh inside), Bijou: Bijou's Belongings first, then Message to Maxwell, then Maxwell's Mission (kill Voone, Omokk and Wyrmthalak). "
          "General Drakkisath's Command drops from Overlord Wyrmthalak and starts the Drakkisath quests.",
     q=[4866, 4862, 4867, 5001, 5002, 5081, 5089])
step(id="brs3", title="The Final Tablets (if you have the Mosh'aru chain)", tag="XP",
     text="You finished The God Hakkar, so Prospector Ironboot (Tanaris 66.9, 24.0) has The Lost Tablets of Mosh'aru (tablets at Zul'Mashar, northeast Eastern Plaguelands) "
          "and then The Final Tablets (LBRS). 15,500 XP if you pass Tanaris for the T0.5 errands anyway.",
     q=[5065, 4788], at=(1446, 66.9, 24.0, "Prospector Ironboot"))
step(id="brs4", title="Seal of Ascension part 2: Emberstrife", tag="KEY", where="Emberstrife, the Wyrmbog, Dustwallow Marsh",
     text="Vaelan (Scarshield Infiltrator) gives Vaelan's Gift and the Orb of Draconic Energy. In the Wyrmbog, Dustwallow Marsh (southeast, south of Onyxia's Lair), bring Emberstrife to ~10%, "
          "drop the Unforged Seal, mind-control him with the Orb and breathe on the seal. Return to Vaelan. Only one Seal per UBRS group is needed.",
     q=[4743],
     warn="ConquestCapped says the final Seal item is missing from Forever's game data and Blizzard hasn't said if the door still needs it. Get one anyway, or group with someone who has it.")
step(id="brs5", title="UBRS run: Drakefire Amulet and the Drakkisath quests", tag="ATTUNE",
     text="Kill General Drakkisath, loot the Blood of the Black Dragon Champion, and turn in Drakefire Amulet at Haleh (Winterspring 54.6, 51.2). "
          "Also General Drakkisath's Demise (Maxwell), Egg Freezing / Egg Collection (Rookery), Doomrigger's Clasp, The Demon Forge (kill Goraluk Anvilcrack), "
          "Pip Quickwit, At Your Service! (Pip Quickwit inside UBRS; skin The Beast), The Matron Protectorate (Awbee), Put Her Down (Halycon), Kibler's Exotic Pets (worg pup).",
     q=[4701, 4729, 6502, 5102, 4734, 4735, 4764, 5127, 5047, 5160], at=(1452, 54.6, 51.2, "Haleh"))
step(id="brs6", title="Blackrock Spire drops", tag="BIS",
     text="Spaulders of Valor (Warchief Rend), Breastplate of Valor (Drakkisath), Handcrafted Mastersmith Leggings (Goraluk Anvilcrack), Bracers of Valor (LBRS/UBRS trash). "
          "Keep every Valor piece: they upgrade to Tier 0.5 Heroism.")
step(id="brs7", title="After UBRS turn-ins", tag="XP",
     text="Delivery to Ridgewell (Count Remington Ridgewell, Stormwind 76.9, 47.8) then back to Mayara. Leonid Barthalomew from Tinkee leads to Betina and Dawn's Gambit (Scholomance).",
     q=[4765, 4766, 5522])
step(id="brs8", title="Blackhand's Command (optional, BWL not open)", tag="RAID",
     text="The note drops in UBRS (Scarshield Quartermaster area). It is the Blackwing Lair attunement, but BWL is not open in Forever.",
     q=[7761], names={7761: "Blackhand's Command"}, warn="Blackwing Lair is not open in Forever (Questie lists the quest in an unreleased phase); no date announced.", locked=True)

# ---------------------------------------------------------------- 6 Plaguelands
phase("plague", "Scholomance and Stratholme", "58-59",
      "Pick everything up at Chillwind Camp (WPL 43, 84), Caer Darrow (70, 74) and Light's Hope Chapel (EPL 72, 49), then alternate the two dungeons. "
      "Forever redrew the Eastern Plaguelands map, so Light's Hope is at 72, 49 now, not 81, 59 as older guides say.")
step(id="sc1", title="Scholomance key: Scholomance and Skeletal Fragments", tag="KEY",
     text="You already did Clear the Way and All Along the Watchtowers. Commander Ashlam Valorfist (42.7, 84.0) gives Scholomance, then Alchemist Arbington: "
          "collect 15 Skeletal Fragments from skeletons in Andorhal and Sorrow Hill.",
     q=[5533, 5537], at=(1422, 42.7, 84.0, "Commander Ashlam Valorfist"))
step(id="sc2", title="Scholomance key: Mold Rhymes With... and Fire Plume Forged", tag="KEY",
     text="Krinkle Goodsteel in Gadgetzan (51.5, 28.8) makes the mold (Classic fee was 15g; not confirmed for Forever). Bring 2 Thorium Bars to the lava lake on Fire Plume Ridge, "
          "Un'Goro (stand at the edge around 48, 48; climb from the north bridge ~52, 42).",
     q=[5538, 5801], at=(1446, 51.5, 28.8, "Krinkle Goodsteel"))
step(id="sc3", title="Scholomance key: Araj's Scarab and The Key to Scholomance", tag="KEY",
     text="Kill Araj the Summoner (level 61 elite, center of Andorhal) for his scarab, then Alchemist Arbington gives the Skeleton Key.",
     q=[5803, 5505], names={5803: "Araj's Scarab"}, at=(1422, 42.7, 83.8, "Alchemist Arbington"))
step(id="sc4", title="Scholomance quest pickups", tag="XP",
     text="Weldon Barov (Chillwind 43.5, 83.7): Barov Family Fortune. Eva Sarkhoff (Caer Darrow 70.2, 73.7): Doctor Theolen Krastinov, then Krastinov's Bag of Horrors, then Kirtonos the Herald. "
          "Magistrate Marduke (70.6, 74.1): the Ras Frostwhisper chain (Human, Dying, Menethil's Gift via Light's Hope, Soulbound Keepsake, The Lich).",
     q=[5343, 5344, 5382, 5515, 5384, 5461, 5462, 5463, 5464, 5465, 5466], at=(1422, 70.2, 73.7, "Eva Sarkhoff"))
step(id="lh1", title="Light's Hope Chapel pickups (EPL 72, 49)", tag="XP",
     text="Betina Bigglezink (71.7, 49.9): Plagued Hatchlings (Scholo), The Flesh Does Not Lie then The Active Agent (Strat), Dawn's Gambit once Leonid sends you. "
          "Smokey LaRue (70.9, 48.4): The Great Ezra Grimm (Forever renamed it from The Great Fras Siabi). Leonid (71.9, 48.3): Houses of the Holy. Duke Zverenhoff (71.6, 50.1): The Archivist. "
          "Caretaker Alen (69.9, 53.7): The Restless Souls (then Egan at 11.4, 26.6).",
     q=[5529, 5212, 5213, 5531, 4771, 5214, 5243, 5251, 5281, 5282], at=(1423, 71.7, 49.9, "Betina Bigglezink"))
step(id="lh2", title="Of Love and Family", tag="XP",
     text="You finished the Tirion chain step before it, so Artist Renfray (WPL 65.8, 75.4, Caer Darrow) has it: get the painting in Stratholme Live, turn in at Tirion Fordring (EPL 5.2, 35.6).",
     q=[5848], at=(1422, 65.8, 75.4, "Artist Renfray"))
step(id="sc5", title="Scholomance runs: Valor drops", tag="BIS",
     text="Kirtonos (Boots of Valor) needs the Blood of Innocents from inside to summon him. Darkmaster Gandling drops Helm of Valor (level 57). "
          "Deathbone gear (Gauntlets, Sabatons) are the backups.",
     q=[5384, 5466, 5529, 4771, 5343, 5382, 5515])
step(id="st1", title="Stratholme Live and Undead: Valor drops", tag="BIS",
     text="Live: The Great Ezra Grimm (Forever renamed it from The Great Fras Siabi), Houses of the Holy, The Archivist chain, Of Love and Family, Aurius: The Medallion of Faith (loot the medallion from the chest in the Scarlet Bastion, give it to Aurius) then Aurius' Reckoning. "
          "Undead: The Flesh Does Not Lie, The Active Agent, The Restless Souls. Ramstein drops Gauntlets of Valor, Baron Rivendare Legplates of Valor; Belt of Valor from trash.",
     q=[5214, 5243, 5251, 5262, 5263, 5848, 5122, 5125, 5212, 5213, 5282])
step(id="real", title="Booty Bay: Show Me the Money!", tag="BIS",
     text="Once you loot a Tarnished Undermine Real (level 55+ dungeon bosses), turn it in at Pix Xizzix, Booty Bay (28.5, 75.9). Reals buy 4 BiS pieces at 60 (375 total).",
     q=[83934], at=(1434, 28.5, 75.9, "Pix Xizzix"),
     warn="Sources disagree: our quest data says 8,300 XP from level 55; Wowhead commenters say it gives a couple of gold and unlocks nothing, and that only newly looted Reals count.")

# ---------------------------------------------------------------- 7 Dire Maul + AV + T0.5
phase("dm", "Dire Maul, Alterac Valley and Tier 0.5", "58-60",
      "Dire Maul quests are about 100,000 XP; the Alterac Valley quests about 55,000 (see /aq av); the Tier 0.5 chain about 100,000 and your best gear.")
step(id="dm1", title="Feathermoon and Feralas pickups", tag="XP",
     text="Latronicus Moonspear (30.4, 46.2) gives Lethtendris's Web directly; the Feathermoon Stronghold breadcrumb is optional. Scholar Runethorn (31.7, 43.5): Elven Legends. "
          "Azj'Tordin (76.9, 37.4): Pusillin and the Elder Azj'Tordin.",
     q=[7488, 7482, 7441], at=(1444, 30.4, 46.2, "Latronicus Moonspear"))
step(id="dm2", title="Dire Maul East, West, North", tag="BIS",
     text="East: Pusillin drops the Crescent Key (opens West and North), Lethtendris, Zevrim (Satyr's Bow). "
          "North (Gordok): The Gordok Ogre Suit, Free Knot!, Unfinished Gordok Business, tribute run. "
          "West: The Madness Within, The Treasure of the Shen'dralar. Codex of Defense (warrior book, random drop in DM) turns in at the library for the Royal Seal of Eldre'Thalas (BiS trinket, level 60 quest).",
     q=[7488, 7482, 7441, 5518, 5525, 7703, 7461, 7877, 7499])
step(id="av", title="Alterac Valley quests at 58 (/aq av)", tag="XP",
     text="Pick up the Stormpike quests at the AV entrance and in Dun Baldar; each objective quest is 6,600 XP and The Battle of Alterac 9,950. "
          "Queue while you do Plaguelands quests. Exalted gets you The Immovable Object and Don Julio's Band (BiS).")
step(id="t05a", title="Tier 0.5 part 1: Deliana and Mux (Ironforge 43.6, 52.7; Gadgetzan)", tag="BIS",
     text="Deliana first offers An Earnest Proposition (Forever's warrior version): bring her the items it asks for. Then A Supernatural Device sends you to Mux Manascrambler in Gadgetzan (52.5, 27.2): "
          "The Ectoplasmic Distiller, Hunting for Ectoplasm, A Portable Power Source, A Shifty Merchant, then Return to Deliana and Just Compensation (Bracers of Valor in, Wristguards of Heroism out).",
     q=[84154, 8922, 8921, 8924, 8925, 8928, 8977, 84170], at=(1455, 43.6, 52.7, "Deliana"))
step(id="t05b", title="Tier 0.5 part 2: Anthion and the 45-minute Baron", tag="BIS",
     text="In Search of Anthion (Anthion Harmon, EPL 26.1, 11.3, outside Stratholme), Dead Man's Plea (kill Baron Rivendare within 45 minutes to save Ysida), Proof of Life, "
          "Anthion's Strange Request, then Falrin Treeshaper in Dire Maul (Anthion's Old Friend, Falrin's Vendetta, The Instigator's Enchantment), The Challenge (BRD arena), "
          "then Anthion gives Anthion's Parting Words (warrior version), turned in at Deliana.",
     q=[8929, 8945, 8946, 8947, 8948, 8949, 8950, 9015, 84186], at=(1423, 26.1, 11.3, "Anthion Harmon"))
step(id="t05c", title="Tier 0.5 part 3: Bodley and Lord Valthalak", tag="BIS", where="Bodley, Blackrock Mountain",
     text="Bodley's Unfortunate Fate (Deliana sends you; you need Mux's Extra-Dimensional Ghost Revealer to see Bodley in Blackrock Mountain), Three Kings of Flame (Incendius, Theldren, Pyroguard Emberseer), "
          "Components of Importance and the Left Piece (warrior version: UBRS), I See Alcaz Island In Your Future..., More Components of Importance and the Right Piece (warrior version: Dire Maul), "
          "Final Preparations, Mea Culpa, Lord Valthalak (summon him in UBRS, full group), Return to Bodley, Back to the Beginning, and Saving the Best for Last at Deliana.",
     q=[8960, 8961, 8962, 8966, 8970, 8985, 8990, 8994, 8995, 8996, 8997, 84202])

# ---------------------------------------------------------------- 8 Raids
phase("raid", "Level 60: raids and weeklies", "60",
      "Three raids opened on Dec 9, 2026: Onyxia's Lair (attunement needed), Hyjal Summit (none) and Barrow Deeps (none to enter; a brooch for the last wing).")
step(id="r1", title="Onyxia's Lair", tag="RAID", where="Wyrmbog, Dustwallow Marsh",
     text="Carry the Drakefire Amulet (bags are enough, it doesn't need to be worn). Each character needs its own; there is no Chipped Drakefire shortcut in Forever. "
          "Entrance: Wyrmbog, Dustwallow Marsh. BiS: Helm of Wrath, Eskhandar's Collar, Ring of Binding, Vis'kag.",
     q=[6502])
step(id="r2", title="Barrow Deeps (10 players)", tag="RAID", where="Mount Hyjal, Winterspring or Blackmaw Hold entrance",
     text="No attunement. The first five bosses each drop a Brooch of the Wardens shard; combine them into a Corrupted Gemstone, which starts Secret of the Barrow Deeps (Thera Duskwhisper, Winterspring). "
          "The reforged brooch opens the Vord'anaar Prison wing and needs reputation with The Watchers (Eyes of the Watchers in Hyjal helps). Entrances: Mount Hyjal, Winterspring, Blackmaw Hold.",
     q=[90865], warn="No source states the Watchers standing needed, or whether one brooch covers the whole group.")
step(id="r3", title="Hyjal Summit (20 players)", tag="RAID",
     text="No attunement. Entrance at the Summit of Eternity near Nordrassil.")
step(id="r4", title="Weekly: Samy in Booty Bay", tag="XP",
     text="At 60, Samy in Booty Bay has a weekly dungeon quest that takes a Tarnished Undermine Real; players report 20-100 gold.")
step(id="r5", title="Spend Undermine Reals (Pix Xizzix)", tag="BIS",
     text="Stalwart Cloak 75, Valiant's Waistguard 100, Cutthroat's Signet 75, Adaptive Combat Assistant 125 Reals (all level 60). Full list in AskAH's Guide tab (Prot BiS).")
