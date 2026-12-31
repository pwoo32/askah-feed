-- AskQuest: Mount Hyjal to 60, fastest route with the Horn of Ve'han (Work Well Done), Alliance.
-- Built for Richard from Forever's QuestieDB data (quests, real Forever XP, NPC spots, prerequisites),
-- ordered hub by hub for XP per minute: densest hubs first, every prerequisite before the quest it unlocks,
-- the Moonglade/Everlook trip done once. Open with /aq hyjal.
local _, ns = ...
if not ns.Route or not ns.Route.Register then return end

local XP_TO_NEXT = { [56] = 187900, [57] = 195000, [58] = 202300, [59] = 209800 }
local function Commas(n)
  local s = tostring(math.floor(n or 0))
  local k
  repeat s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
  return s
end
local function Done(id) return ns.IsDone and ns.IsDone(id) or false end

local function InLog(id)
  if ns.InLog then return ns.InLog(id) and true or false end
  if GetQuestLogIndexByID then local i = GetQuestLogIndexByID(id); return (i and i > 0) and true or false end
  return false
end
local function Complete(id)
  if C_QuestLog and C_QuestLog.IsComplete then
    local ok, v = pcall(C_QuestLog.IsComplete, id)
    if ok and v then return true end
  end
  if GetQuestLogIndexByID and GetQuestLogTitle then
    local i = GetQuestLogIndexByID(id)
    if i and i > 0 then return select(7, GetQuestLogTitle(i)) == 1 end
  end
  return false
end
-- A step is done once each quest it works on is turned in or ready to turn in,
-- so a step ticks even when the hand-in happens in a later step.
local function Ticked(ids)
  for _, id in ipairs(ids) do
    if not Done(id) and not (InLog(id) and Complete(id)) then return false end
  end
  return true
end

local PHASES = {
  { title = "Tainted Foothills: Ketharas", sub = "start here - about 11,600 XP", lvl = "", lead = "You already hold Hope for Hatchlings and Seeds for a New Season. Finish them around the cave, then hand in and take the next one before heading west.", steps = {
    { id = "hz1",
      tag = "XP",
      title = "Ketharas's cave (73.3, 81.9)",
      text = "Owl eggs and Untainted Flowers are both around the cave and to the north-east (78, 73 and 82, 71). Bounty of Nature only appears if you looted the metallic piece that starts One Person's Trash; skip it if Ketharas doesn't offer it.",
      q = { 95569, 95568, 93747 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      why = "Two quests you already hold plus a quick plant-the-seeds follow-up: about 11,600 XP without leaving the camp.",
      check = function() return Ticked({ 95569, 95568, 93747 }) end,
      walk = {
      { "Hope for Hatchlings: Rescue 12 Hyjal Owl Eggs and bring them to Ketharas.  Where: get Hyjal Owl Egg from Hyjal Owl Egg objects.  (no fixed spot: Questie marks it on your map)", "d", { 95569 } },
      { "Seeds for a New Season: Collect 10 Untainted Seeds for Ketharas.  Where: get Untainted Seed from a creature or Untainted Flower objects (Mount Hyjal 78, 73) or Untainted Flower objects (Mount Hyjal 82, 71).", "d", { 95568 }, { 2482, 78.0, 73.0, "Untainted Flower" } },
      { "   also: Untainted Flower for Seeds for a New Season", "d", { 95568 }, { 2482, 82.0, 71.0, "Untainted Flower" } },
      { "Go to Ketharas and turn in: Hope for Hatchlings, Seeds for a New Season.", "t", { 95569, 95568 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Talk to Ketharas and accept: Violence Into Verdure.", "a", { 93747 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Violence Into Verdure: Plant the Enchanted Seeds near the Ruined Ballista, the Ruined Catapult, and the Ruined Flying Machine.  (no fixed spot: Questie marks it on your map)", "d", { 93747 } },
      { "Go to Ketharas and turn in: Violence Into Verdure.", "t", { 93747 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
  } },
  { title = "Bluebell camp", sub = "Tainted Foothills (54, 84) - about 24,130 XP", lvl = "", lead = "Short loop next to the Bluebell flight point (55.0, 82.8). Learn the flight point. Celastrus (66, 72) and Sunderbark (63, 74) sit east of camp, so kill both on one trip.", steps = {
    { id = "hz2",
      tag = "XP",
      title = "Bluebell: Hyacinth, Thylaen, Fraxinus",
      text = "You already hold Leaves to Ligatures. Grab Rub Some Dirt In It and Celastrus the Bitter, do the soil, leaves and Celastrus together, then Bark Bite unlocks The Dying Ancients (Sunderbark, 63, 74).",
      q = { 91754, 91923, 91755, 91770, 95766, 92959 },
      at = { 2482, 54.0, 84.4, "Hyacinth" },
      why = "About 24,700 XP in a tight loop, and Fine Feathered Friend walks you to the Curious Crow, the next hub.",
      check = function() return Ticked({ 91754, 91755, 91923, 91770, 92959 }) end,
      walk = {
      { "Talk to Hyacinth and accept: Rub Some Dirt In It.", "a", { 91754 }, { 2482, 54.0, 84.4, "Hyacinth" } },
      { "Talk to Thylaen and accept: Celastrus the Bitter.", "a", { 91923 }, { 2482, 54.8, 84.6, "Thylaen" } },
      { "Rub Some Dirt In It: Collect 6 samples of Untainted Soil from around the foothills of Mount Hyjal.  Where: get Untainted Soil from Untainted Soil objects.  (no fixed spot: Questie marks it on your map)", "d", { 91754 } },
      { "Leaves to Ligatures: Collect 12 Verdant Leaves from Tainted Shrubbery in the foothills of Mount Hyjal.  Where: get Verdant Leaves from Tainted Shrubbery.", "d", { 91755 }, { 2482, 55.0, 83.0, "Tainted Shrubbery" } },
      { "Celastrus the Bitter: Find and destroy Celastrus the Bitter, and return to Thylaen with its broken frond.  Where: get Broken Frond of Celastrus from Celastrus the Bitter (Mount Hyjal 66, 72).", "d", { 91923 }, { 2482, 66.0, 72.0, "Celastrus the Bitter" } },
      { "Go to Hyacinth and turn in: Rub Some Dirt In It, Leaves to Ligatures.", "t", { 91754, 91755 }, { 2482, 54.0, 84.4, "Hyacinth" } },
      { "Go to Thylaen and turn in: Celastrus the Bitter.", "t", { 91923 }, { 2482, 54.8, 84.6, "Thylaen" } },
      { "Talk to Hyacinth and accept: Bark Bite.", "a", { 91770 }, { 2482, 54.0, 84.4, "Hyacinth" } },
      { "Bark Bite: Apply the poultice to Fraxinus.  Where: kill Fraxinus (around Mount Hyjal 53, 84).", "d", { 91770 }, { 2482, 53.0, 84.0, "Fraxinus" } },
      { "Go to Fraxinus and turn in: Bark Bite.", "t", { 91770 }, { 2482, 53.3, 84.3, "Fraxinus" } },
      { "Talk to Fraxinus and accept: Fine Feathered Friend, The Dying Ancients.", "a", { 95766, 92959 }, { 2482, 53.3, 84.3, "Fraxinus" } },
      { "The Dying Ancients: Hunt down and destroy the corrupted ancient Sunderbark, then plant a seed in his remains.  Where: Seed planted in Sunderbark's remains (Mount Hyjal 63, 74).", "d", { 92959 }, { 2482, 63.0, 74.0, "Seed planted in Sunderbark's remains" } },
      { "Go to Fraxinus and turn in: The Dying Ancients.", "t", { 92959 }, { 2482, 53.3, 84.3, "Fraxinus" } } } },
  } },
  { title = "Felblood Scar: Velician, Felflick and the Curious Crow", sub = "the best XP hub in Hyjal - about 57,070 XP", lvl = "", lead = "About 57,000 XP between two NPCs 12 yards apart on the map. Grab The Dying God from Velician first so the Crow can start the Horn of Ve'han chain the moment you arrive.", steps = {
    { id = "hz3",
      tag = "BIS",
      title = "Velician (36.7, 78.2): The Dying God",
      text = "First step of the Wild Gods story that ends in Work Well Done (Horn of Ve'han). Just accept it; you hand it to the Curious Crow.",
      q = { 96321 },
      at = { 2482, 36.7, 78.2, "Velician" },
      why = "Without it the Crow won't offer An Oldstone But An Old Friend, and the whole Horn chain stays locked.",
      pickup = true,
      walk = {
      { "Talk to Velician and accept: The Dying God.", "a", { 96321 }, { 2482, 36.7, 78.2, "Velician" } } } },
    { id = "hz4",
      tag = "XP",
      title = "Curious Crow (48.3, 85.7) and Felflick (48.6, 73.5)",
      text = "Ashen Acolytes and Brashann are at 49, 70; the slime pools, crystals, bone pile and Awakened Fel Ash Slime are at 41-44, 80; pinecones are under the trees by the Crow (48, 87). Kill acolytes for Notation and Taste of Ash together, and pick up Fel-Slime Ooze from slimes while you're at the pools.",
      q = { 95766, 96321, 96131, 95320, 95318, 95319, 95317, 95380, 96262, 95379, 95378, 96435, 96255, 96322, 95316 },
      at = { 2482, 48.3, 85.7, "Curious Crow" },
      why = "A Revenge Now Bitter (7,750) is the best single quest on the mountain. Every quest here is solo.",
      check = function() return Ticked({ 95766, 96321, 95320, 95317, 95318, 96262, 95319, 95380, 95379, 95378, 96435, 96255, 95316, 96322 }) end,
      walk = {
      { "Go to Curious Crow and turn in: Fine Feathered Friend.", "t", { 95766 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Go to Curious Crow and turn in: The Dying God.", "t", { 96321 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Talk to Curious Crow and accept: An Oldstone But An Old Friend. This is the Horn chain: keep it, you hand it to Ketharas later.", "a", { 96131 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Talk to Curious Crow and accept: A Curious Question.", "a", { 95320 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Go to Felflick and turn in: A Curious Question.", "t", { 95320 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Talk to Felflick and accept: Taste of Ash.", "a", { 95318 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Notation, Notation, Notation: Find 12 Fel Ash Experimentation Notes.  Where: get Fel Ash Experimentation Notes from Ashen Acolyte (Mount Hyjal 49, 70).", "d", { 95317 }, { 2482, 49.0, 70.0, "Ashen Acolyte" } },
      { "Taste of Ash: Slay 12 Ashen Acolytes.  Where: kill Ashen Acolyte (around Mount Hyjal 49, 70).", "d", { 95318 }, { 2482, 49.0, 70.0, "Ashen Acolyte" } },
      { "Go to Felflick and turn in: Taste of Ash.", "t", { 95318 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Talk to Felflick and accept: Crystalline Collection.", "a", { 95319 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Go to Curious Crow and turn in: Notation, Notation, Notation.", "t", { 95317 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Talk to Curious Crow and accept: A Prolific Source, Prickly Pinecones.", "a", { 95380, 96262 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Prickly Pinecones: Collect 10 Prickly Pinecones under healthy trees.  Where: get Prickly Pinecone from Prickly Pinecone objects (Mount Hyjal 48, 87).", "d", { 96262 }, { 2482, 48.0, 87.0, "Prickly Pinecone" } },
      { "Crystalline Collection: Gather 8 Fel-Slime Crystals and 1 Pristine Fel-Slime Crystal.  Where: get Fel-Slime Crystal from Crystallized Fel-Slime objects (Mount Hyjal 44, 80); get Pristine Fel-Slime Crystal from Pristine Crystallized Fel-Slime objects (Mount Hyjal 48, 83).", "d", { 95319 }, { 2482, 44.0, 80.0, "Crystallized Fel-Slime" } },
      { "   also: Pristine Crystallized Fel-Slime for Crystalline Collection", "d", { 95319 }, { 2482, 48.0, 83.0, "Pristine Crystallized Fel-Slime" } },
      { "A Prolific Source: Gather 8 Fel-Slime Ooze.  Where: get Fel-Slime Ooze from Noxious Slime (Mount Hyjal 71, 78) or a creature.", "d", { 95380 }, { 2482, 71.0, 78.0, "Noxious Slime" } },
      { "Go to Felflick and turn in: Crystalline Collection.", "t", { 95319 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Talk to Felflick and accept: A Revenge So Sweet, The Hydra's Head.", "a", { 95379, 95378 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "A Revenge So Sweet: Slay Brashann Grimdark and search his body for his soulstone.  Where: kill Brashann Grimdark (around Mount Hyjal 49, 70).", "d", { 95379 }, { 2482, 49.0, 70.0, "Brashann Grimdark" } },
      { "The Hydra's Head: Retrieve the bones of Frezzlie Popwhiz, Tyaeha Darkoath and Dazka Shadowsleep.  Where: get Bones of Tyaeha Darkoath from Tyaeha Darkoath (Mount Hyjal 46, 69); get Bones of Dazka Shadowsleep from Dazka Shadowsleep (Mount Hyjal 45, 69); get Bones of Frezzlie Popwhiz from Frezzlie Popwhiz (Mount Hyjal 43, 72).", "d", { 95378 }, { 2482, 46.0, 69.0, "Tyaeha Darkoath" } },
      { "   also: Dazka Shadowsleep for The Hydra's Head", "d", { 95378 }, { 2482, 45.0, 69.0, "Dazka Shadowsleep" } },
      { "   also: Frezzlie Popwhiz for The Hydra's Head", "d", { 95378 }, { 2482, 43.0, 72.0, "Frezzlie Popwhiz" } },
      { "Go to Felflick and turn in: A Revenge So Sweet, The Hydra's Head.", "t", { 95379, 95378 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Talk to Felflick and accept: A Fitting End.", "a", { 96435 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "A Fitting End: Throw the warlock bones onto the bone pile near the slime pools.  Where: click Bone Pile (around Mount Hyjal 41, 80).", "d", { 96435 }, { 2482, 41.0, 80.0, "Bone Pile" } },
      { "Turn in: A Fitting End.", "t", { 96435 } },
      { "Accept: Amalgamated Marrow.", "a", { 96255 } },
      { "Amalgamated Marrow: Slay the Awakened Fel Ash Slime.  Where: kill Awakened Fel Ash Slime (around Mount Hyjal 41, 80).", "d", { 96255 }, { 2482, 41.0, 80.0, "Awakened Fel Ash Slime" } },
      { "Go to Felflick and turn in: Amalgamated Marrow.", "t", { 96255 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Talk to Felflick and accept: A Revenge Now Bitter.", "a", { 96322 }, { 2482, 48.6, 73.5, "Felflick" } },
      { "Go to Curious Crow and turn in: A Prolific Source, Prickly Pinecones.", "t", { 95380, 96262 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Talk to Curious Crow and accept: The Experimental Method.", "a", { 95316 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "The Experimental Method: Use the pinecones to destroy the Ashen Reign workstations.", "d", { 95316 }, { 2482, 49.0, 70.0, "Ashen Reign camp (area)" } },
      { "Go to Curious Crow and turn in: The Experimental Method, A Revenge Now Bitter.", "t", { 95316, 96322 }, { 2482, 48.3, 85.7, "Curious Crow" } } } },
  } },
  { title = "Shrine of Aviana and Kaylaena", sub = "north of the foothills (54-60, 61-64) - about 18,450 XP", lvl = "", lead = "Harpies and two quest givers a few steps apart. Take Kaylaena's Premiere Parts now: it is your excuse to stop in Everlook on the Moonglade trip.", steps = {
    { id = "hz5",
      tag = "XP",
      title = "Phoebe, Omnuron and Kaylaena",
      text = "Wormwing harpies are at 48, 56 with the bangle nests at 49, 59; Zarrat Wormwing drops the spear. Kindling, Kinda is Tainted Shrubbery around Kaylaena's workshop.",
      q = { 92147, 96252, 91883, 92594, 92008 },
      at = { 2482, 54.5, 63.9, "Phoebe Highfeather" },
      why = "About 18,500 XP of plain kill-and-collect while the Horn chain waits on Ketharas.",
      check = function() return Ticked({ 92147, 96252, 91883, 92594 }) end,
      walk = {
      { "Talk to Phoebe Highfeather and accept: Highfeather Helper, Tarnished Treasures.", "a", { 92147, 96252 }, { 2482, 54.5, 63.9, "Phoebe Highfeather" } },
      { "Talk to Skylord Omnuron and accept: Spear of the Skylord.", "a", { 91883 }, { 2482, 54.3, 64.0, "Skylord Omnuron" } },
      { "Talk to Kaylaena Springwhisper and accept: Kindling, Kinda, Premiere Parts.", "a", { 92594, 92008 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Highfeather Helper: Slay 18 Wormwing harpies on Mount Hyjal and bring their feathers to Phoebe Highfeather.  Where: get Wormwing Pinfeather from Wormwing Harpy (Mount Hyjal 48, 56) or Wormwing Windwitch or Wormwing Ambusher.", "d", { 92147 }, { 2482, 48.0, 56.0, "Wormwing Harpy" } },
      { "Tarnished Treasures: Collect 8 Tarnished Highfeather Bangles from Wormwing Harpy nests.  Where: get Tarnished Highfeather Bangle from Tarnished Highfeather Bangle objects (Mount Hyjal 49, 59).", "d", { 96252 }, { 2482, 49.0, 59.0, "Tarnished Highfeather Bangle" } },
      { "Spear of the Skylord: Slay Zarrat Wormwing and return Omnuron's Spear.  Where: get Omnuron's Spear from Zarrat Wormwing or a creature.", "d", { 91883 }, { 2482, 48.0, 56.0, "Wormwing harpies (area)" } },
      { "Kindling, Kinda: Destroy 15 Tainted Shrubbery for Kaylaena Springwhisper at the workshop in the Tainted Foothills.  Where: kill Tainted Shrubbery.", "d", { 92594 }, { 2482, 55.0, 83.0, "Tainted Shrubbery" } },
      { "Go to Kaylaena Springwhisper and turn in: Kindling, Kinda.", "t", { 92594 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Go to Phoebe Highfeather and turn in: Highfeather Helper, Tarnished Treasures.", "t", { 92147, 96252 }, { 2482, 54.5, 63.9, "Phoebe Highfeather" } },
      { "Go to Skylord Omnuron and turn in: Spear of the Skylord.", "t", { 91883 }, { 2482, 54.3, 64.0, "Skylord Omnuron" } } } },
  } },
  { title = "Horn chain: Ketharas, Everlook and Moonglade", sub = "one trip off the mountain - about 8,480 XP", lvl = "", lead = "Low XP but it unlocks the rest of the Horn chain, so do it once and in one go: Ketharas, then Everlook (Nami) and Nighthaven, then straight back to Ketharas.", steps = {
    { id = "hz6",
      tag = "BIS",
      title = "Ketharas: An Oldstone, then Aid from Moonglade",
      text = "Fly from Bluebell (55.0, 82.8) if you have it. Hand in the branch and take Aid from Moonglade.",
      q = { 96131, 92612 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      check = function() return Ticked({ 96131 }) end,
      walk = {
      { "Go to Ketharas and turn in: An Oldstone But An Old Friend.", "t", { 96131 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Talk to Ketharas and accept: Aid from Moonglade.", "a", { 92612 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
    { id = "hz7",
      tag = "BIS",
      title = "Everlook (Nami) and Nighthaven (Dendrite, Orokai)",
      text = "Nami is in Everlook (Winterspring 61.3, 36.9): hand in Premiere Parts and take Crate Expectations. It is a timed delivery back to Kaylaena, so check its timer on the quest. If it is too short to cover Moonglade first, do Moonglade first and Everlook last. In Nighthaven, Dendrite Starblaze and Orokai sit across the lake.",
      q = { 92008, 92009, 92612, 96209, 95006, 93773 },
      at = { 1450, 56.2, 30.6, "Dendrite Starblaze" },
      warn = "Crate Expectations is timed. AskQuest's data doesn't give the timer, so read it on the quest before you take the Moonglade detour.",
      check = function() return Ticked({ 92008, 92612, 96209, 95006 }) end,
      walk = {
      { "Go to Nami and turn in: Premiere Parts.", "t", { 92008 }, { 2482, 60.1, 61.2, "Nami" } },
      { "Talk to Nami and accept: Crate Expectations.", "a", { 92009 }, { 2482, 60.1, 61.2, "Nami" } },
      { "Go to Dendrite Starblaze and turn in: Aid from Moonglade.", "t", { 92612 }, { 1450, 56.2, 30.6, "Dendrite Starblaze" } },
      { "Talk to Dendrite Starblaze and accept: The Ancient, Orokai.", "a", { 96209 }, { 1450, 56.2, 30.6, "Dendrite Starblaze" } },
      { "Go to Orokai and turn in: The Ancient, Orokai.", "t", { 96209 }, { 1450, 41.5, 43.6, "Orokai" } },
      { "Talk to Orokai and accept: Stolen Power.", "a", { 95006 }, { 1450, 41.5, 43.6, "Orokai" } },
      { "Stolen Power: Speak with Orokai when you are ready to see what he learned from the Faintly Glowing Branch.  Where: Events Observed (Moonglade 41, 43).", "d", { 95006 }, { 1450, 41.0, 43.0, "Events Observed" } },
      { "Go to Dendrite Starblaze and turn in: Stolen Power.", "t", { 95006 }, { 1450, 56.2, 30.6, "Dendrite Starblaze" } },
      { "Talk to Dendrite Starblaze and accept: The Pact.", "a", { 93773 }, { 1450, 56.2, 30.6, "Dendrite Starblaze" } } } },
    { id = "hz8",
      tag = "BIS",
      title = "Back to Ketharas: The Pact",
      text = "Hand in The Pact and take both follow-ups. Drop Crate Expectations at Kaylaena (60.1, 61.2) on the way north if it is still running.",
      q = { 93773, 96930, 92171 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      check = function() return Ticked({ 93773 }) end,
      walk = {
      { "Go to Ketharas and turn in: The Pact.", "t", { 93773 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Talk to Ketharas and accept: The Capricious Corvid, Taking to New Heights.", "a", { 96930, 92171 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
  } },
  { title = "Crow, Kaylaena and Omnuron again", sub = "on the way north - about 7,040 XP", lvl = "", lead = "Three quick hand-ins that point you up the mountain.", steps = {
    { id = "hz9",
      tag = "BIS",
      title = "Curious Crow: Heading Up the Mountain",
      text = "Hand in The Capricious Corvid; the Crow sends you to Jereman in the Cradle.",
      q = { 96930, 96931 },
      at = { 2482, 48.3, 85.7, "Curious Crow" },
      check = function() return Ticked({ 96930 }) end,
      walk = {
      { "Go to Curious Crow and turn in: The Capricious Corvid.", "t", { 96930 }, { 2482, 48.3, 85.7, "Curious Crow" } },
      { "Talk to Curious Crow and accept: Heading Up the Mountain.", "a", { 96931 }, { 2482, 48.3, 85.7, "Curious Crow" } } } },
    { id = "hz10",
      tag = "XP",
      title = "Kaylaena and Skylord Omnuron",
      text = "Rubble Rummage is done at the Horde base (54, 36) next to Dae'gun, so keep it until then. The Jewel of the Horizon is in the harpy nests at 48, 59.",
      q = { 92009, 92011, 92171, 92500 },
      at = { 2482, 60.1, 61.2, "Kaylaena Springwhisper" },
      check = function() return Ticked({ 92009, 92171, 92500 }) end,
      walk = {
      { "Go to Kaylaena Springwhisper and turn in: Crate Expectations.", "t", { 92009 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Talk to Kaylaena Springwhisper and accept: Rubble Rummage.", "a", { 92011 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Go to Skylord Omnuron and turn in: Taking to New Heights.", "t", { 92171 }, { 2482, 54.3, 64.0, "Skylord Omnuron" } },
      { "Talk to Skylord Omnuron and accept: A Bit of the Sky.", "a", { 92500 }, { 2482, 54.3, 64.0, "Skylord Omnuron" } },
      { "A Bit of the Sky: Find the Jewel of the Horizon in the Wormwing harpy nests on Mount Hyjal and bring it to Ketharas.  Where: get The Jewel of the Horizon from The Jewel of the Horizon objects (Mount Hyjal 48, 59).", "d", { 92500 }, { 2482, 48.0, 59.0, "The Jewel of the Horizon" } } } },
  } },
  { title = "Cradle of Tranquility", sub = "Jereman (41.1, 45.2) and the Wild Gods - about 15,490 XP", lvl = "", lead = "Jereman opens three Wild Gods. Marrosis's Stolen Life is one of the three keys to The Staff of the Mountain.", steps = {
    { id = "hz11",
      tag = "BIS",
      title = "Jereman, Marrosis, Kala'th, Shalla'kal, Galvinquam",
      text = "Touch the Crow Effigy on the bridge to call Jereman. Marrosis (27.1, 50.0): bones at 24, 52 and the Scourge for Stolen Life at 24, 53. Kala'th (28.7, 43.0): stags at 35, 42. Shalla'kal (31.3, 50.3): kittens at 39, 47, 27, 62 and 42, 36. Galvinquam (32.9, 54.4): gourd at 41, 45, then carry his belongings to the Summit.",
      q = { 96931, 96939, 96964, 96978, 96957, 92317, 93615, 93617, 96979, 96991 },
      at = { 2482, 41.1, 45.2, "Jereman" },
      why = "About 30,000 XP, and Stolen Life plus A Clever Creature are two of the three keys to the Horn.",
      also = "Optional if you pass it: Barkskin Breakout (Barkskin Matriarch, 31.5, 58.6; key from Deadwood Wardens at 30, 58), 4,650 XP.",
      check = function() return Ticked({ 96931, 96939, 96957, 92317, 96978, 96979, 93615, 93617 }) end,
      walk = {
      { "Go to Jereman and turn in: Heading Up the Mountain.", "t", { 96931 }, { 2482, 41.1, 45.2, "Jereman" } },
      { "Talk to Jereman and accept: The Balance of Life and Death, A Clever Creature, Violent Venison.", "a", { 96939, 96964, 96978 }, { 2482, 41.1, 45.2, "Jereman" } },
      { "Go to Marrosis and turn in: The Balance of Life and Death.", "t", { 96939 }, { 2482, 27.1, 50.0, "Marrosis" } },
      { "Talk to Marrosis and accept: Bone Sweet Bone, Stolen Life.", "a", { 96957, 92317 }, { 2482, 27.1, 50.0, "Marrosis" } },
      { "Bone Sweet Bone: Collect 20 Sun-Bleached Bones.  Where: get Sun-Bleached Bone from Sun-Bleached Bonepile objects (Mount Hyjal 24, 52).", "d", { 96957 }, { 2482, 24.0, 52.0, "Sun-Bleached Bonepile" } },
      { "Stolen Life: Acquire a Drop of Stolen Life from the Scourge in the ruins on Mount Hyjal, then return to Ketharas.  Where: get Drop of Stolen Life from Death Wailer or Fleshflay Ravener or Forgotten Soldier (Mount Hyjal 24, 53).", "d", { 92317 }, { 2482, 24.0, 53.0, "Forgotten Soldier" } },
      { "Go to Marrosis and turn in: Bone Sweet Bone.", "t", { 96957 }, { 2482, 27.1, 50.0, "Marrosis" } },
      { "Talk to Shalla'kal and accept: Kits and Cats.", "a", { 93615 }, { 2482, 31.3, 50.3, "Shalla'kal" } },
      { "Go to Kala'th and turn in: Violent Venison.", "t", { 96978 }, { 2482, 28.7, 43.0, "Kala'th" } },
      { "Talk to Kala'th and accept: Prey and Predator.", "a", { 93617 }, { 2482, 28.7, 43.0, "Kala'th" } },
      { "Talk to Galvinquam Leafsyre and accept: Sacred Refreshment.", "a", { 96979 }, { 2482, 32.9, 54.4, "Galvinquam Leafsyre" } },
      { "Sacred Refreshment: Fill Galvinquam Leafsyre's drinking gourd at the waterfall ahead.  Where: Galvinquam's Drinking Gourd refilled (Mount Hyjal 41, 45).", "d", { 96979 }, { 2482, 41.0, 45.0, "Galvinquam's Drinking Gourd refilled" } },
      { "Go to Galvinquam Leafsyre and turn in: Sacred Refreshment.", "t", { 96979 }, { 2482, 32.9, 54.4, "Galvinquam Leafsyre" } },
      { "Talk to Galvinquam Leafsyre and accept: Trail Assist.", "a", { 96991 }, { 2482, 32.9, 54.4, "Galvinquam Leafsyre" } },
      { "Kits and Cats: Find Shalla'kal's kittens in the wilds of Mount Hyjal.  Where: kill Solstice (around Mount Hyjal 39, 47); kill Whisperfur (around Mount Hyjal 27, 62); kill Brie (around Mount Hyjal 42, 36).", "d", { 93615 }, { 2482, 39.0, 47.0, "Solstice" } },
      { "   also: Whisperfur for Kits and Cats", "d", { 93615 }, { 2482, 27.0, 62.0, "Whisperfur" } },
      { "   also: Brie for Kits and Cats", "d", { 93615 }, { 2482, 42.0, 36.0, "Brie" } },
      { "Prey and Predator: Dissuade stags from acting as predators.  Where: kill Predatory Hyjal Stag (around Mount Hyjal 35, 42).", "d", { 93617 }, { 2482, 35.0, 42.0, "Predatory Hyjal Stag" } },
      { "Go to Shalla'kal and turn in: Kits and Cats.", "t", { 93615 }, { 2482, 31.3, 50.3, "Shalla'kal" } },
      { "Go to Kala'th and turn in: Prey and Predator.", "t", { 93617 }, { 2482, 28.7, 43.0, "Kala'th" } } } },
  } },
  { title = "Dae'gun and Renalard", sub = "44-64, 26-38 - about 53,390 XP", lvl = "", lead = "The densest demon area: Felguard, Defiling Hounds and the Horde base all overlap, so stack every quest before you start killing. You likely ding 60 here.", steps = {
    { id = "hz12",
      tag = "XP",
      title = "Dae'gun: Witherbeard, Elaena, Punchy, Yashiro",
      text = "You already hold Siphoned Ephemeral Essence and Stemming the Demon Tide. Defiling Hounds (64, 35) give both the essences and Maerion's spikes, so take Maerion's quest (63.4, 26.1) before you farm them. Rubble Rummage (54, 36), To Outfox a Demon (54, 37) and Azgalor's Ashes (49, 34) are all in the same ruins.",
      q = { 92015, 96959, 92014, 96964, 96971, 92335, 97009, 97010, 92960, 96003, 95793, 96983, 96025 },
      at = { 2482, 43.8, 32.2, "Elaena Moonwhisper" },
      why = "About 60,000 XP of overlapping kill quests, plus Ashes of the Legion Ascent: the second Horn key.",
      also = "Skipped on purpose for speed: Punchy's Resupply, Avalanche, Gathering Storm and A Shaw Deal (needs a trip to Stormwind).",
      check = function() return Ticked({ 92015, 96964, 92960, 97009, 95793, 96959, 92011, 96971, 92335, 92014, 97010, 96003, 96983 }) end,
      walk = {
      { "Talk to Johun \"Punchy\" Dillas and accept: Area Denial Skunks.", "a", { 92015 }, { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" } },
      { "Talk to Yashiro and accept: Blademaster's Bonfires.", "a", { 96959 }, { 2482, 49.3, 32.6, "Yashiro" } },
      { "Area Denial Skunks: Make skunks leave the area around Johun's equipment without killing them.  Where: kill Skunk (around Mount Hyjal 43, 36).", "d", { 92015 }, { 2482, 43.0, 36.0, "Skunk" } },
      { "Go to Johun \"Punchy\" Dillas and turn in: Area Denial Skunks.", "t", { 92015 }, { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" } },
      { "Talk to Johun \"Punchy\" Dillas and accept: Fox Hole.", "a", { 92014 }, { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" } },
      { "Ride to Renalard (60.0, 49.4) and hand in A Clever Creature, then come back to the ruins.", "g", {  }, { 2482, 60.0, 49.4, "Renalard" } },
      { "Go to Renalard and turn in: A Clever Creature.", "t", { 96964 }, { 2482, 60.0, 49.4, "Renalard" } },
      { "Talk to Renalard and accept: To Outfox a Demon, Ashes of the Legion Ascent.", "a", { 96971, 92335 }, { 2482, 60.0, 49.4, "Renalard" } },
      { "Talk to Maerion Thaelemaches and accept: Maerion's Misery.", "a", { 97009 }, { 2482, 63.4, 26.1, "Maerion Thaelemaches" } },
      { "Siphoned Ephemeral Essence: Retrieve 6 Ephemeral Essences for Elaena Moonwhisper.  Where: get Ephemeral Essence from Defiling Hound (Mount Hyjal 64, 35).", "d", { 92960 }, { 2482, 64.0, 35.0, "Defiling Hound" } },
      { "Maerion's Misery: Bring 12 Felhound Spikes to Maerion Thaelemaches in Dae'gun.  Where: get Felhound Spike from Defiling Hound (Mount Hyjal 64, 35).", "d", { 97009 }, { 2482, 64.0, 35.0, "Defiling Hound" } },
      { "Stemming the Demon Tide: Slay 12 Felguard Sentinels in Dae'gun.  Where: kill Felguard Sentinel (around Mount Hyjal 51, 36).", "d", { 95793 }, { 2482, 51.0, 36.0, "Felguard Sentinel" } },
      { "Blademaster's Bonfires: Light the two bonfires in Dae'gun and return to Yashiro.  (no fixed spot: Questie marks it on your map)", "d", { 96959 } },
      { "Rubble Rummage: Scavenge the remains of the Horde base and return 5 Frayed Wire, 5 Scrap Metal, and 5 Calcified Excrement to Kaylaena.  Where: get Frayed Wire from Tangle of Wire objects (Mount Hyjal 54, 36); get Calcified Excrement from Calcified Excrement objects (Mount Hyjal 59, 40); get Warped Metal Scrap from Tarnished Shield Dome objects (Mount Hyjal 57, 37) or Rusting Metal Chunk objects (Mount Hyjal 50, 39).", "d", { 92011 }, { 2482, 54.0, 36.0, "Tangle of Wire" } },
      { "   also: Calcified Excrement for Rubble Rummage", "d", { 92011 }, { 2482, 59.0, 40.0, "Calcified Excrement" } },
      { "   also: Tarnished Shield Dome for Rubble Rummage", "d", { 92011 }, { 2482, 57.0, 37.0, "Tarnished Shield Dome" } },
      { "   also: Rusting Metal Chunk for Rubble Rummage", "d", { 92011 }, { 2482, 50.0, 39.0, "Rusting Metal Chunk" } },
      { "To Outfox a Demon: Collect 8 Abandoned Supplies.  Where: get Abandoned Supplies from Abandoned Supplies objects (Mount Hyjal 54, 37).", "d", { 96971 }, { 2482, 54.0, 37.0, "Abandoned Supplies" } },
      { "Ashes of the Legion Ascent: Fetch a pinch of Azgalor's Ashes from the ruins of Dae'gun on Mount Hyjal.  Where: get Azgalor's Ashes from Azgalor's Remains objects (Mount Hyjal 49, 34).", "d", { 92335 }, { 2482, 49.0, 34.0, "Azgalor's Remains" } },
      { "Fox Hole: Return 9 Rustleaf Fox Tails to Johun \"Punchy\" Dillas in Hyjal.  Where: get Rustleaf Fox Tail from Rustleaf Fox.  (no fixed spot: Questie marks it on your map)", "d", { 92014 } },
      { "Go to Maerion Thaelemaches and turn in: Maerion's Misery.", "t", { 97009 }, { 2482, 63.4, 26.1, "Maerion Thaelemaches" } },
      { "Talk to Maerion Thaelemaches and accept: Blind Vengeance.", "a", { 97010 }, { 2482, 63.4, 26.1, "Maerion Thaelemaches" } },
      { "Blind Vengeance: Climb to the top of the Horde Mage Tower and throw an Explosive Runeshard to signal for Maerion Thaelemaches to launch his attack on the demons.  Where: Explosive Runeshards detonated (Mount Hyjal 53, 33).", "d", { 97010 }, { 2482, 53.0, 33.0, "Explosive Runeshards detonated" } },
      { "Go to Maerion Thaelemaches and turn in: Blind Vengeance.", "t", { 97010 }, { 2482, 63.4, 26.1, "Maerion Thaelemaches" } },
      { "Go to Elaena Moonwhisper and turn in: Siphoned Ephemeral Essence.", "t", { 92960 }, { 2482, 43.8, 32.2, "Elaena Moonwhisper" } },
      { "Talk to Elaena Moonwhisper and accept: Drawing Down the Malevolent.", "a", { 96003 }, { 2482, 43.8, 32.2, "Elaena Moonwhisper" } },
      { "Go to Witherbeard and turn in: Stemming the Demon Tide.", "t", { 95793 }, { 2482, 43.7, 31.9, "Witherbeard" } },
      { "Go to Yashiro and turn in: Blademaster's Bonfires.", "t", { 96959 }, { 2482, 49.3, 32.6, "Yashiro" } },
      { "Talk to Yashiro and accept: Yashiro's Windwalk.", "a", { 96983 }, { 2482, 49.3, 32.6, "Yashiro" } },
      { "Go to Johun \"Punchy\" Dillas and turn in: Fox Hole.", "t", { 92014 }, { 2482, 43.9, 37.8, "Johun \"Punchy\" Dillas" } },
      { "Drawing Down the Malevolent: Use the Eye of Endless Influence on Bethra'zel and Mazzogore to siphon their power, then deliver the killing blow.  Where: kill Bethra'zel the Feeble (around Mount Hyjal 58, 33); kill Mazzogore (around Mount Hyjal 50, 39).", "d", { 96003 }, { 2482, 58.0, 33.0, "Bethra'zel the Feeble" } },
      { "   also: Mazzogore for Drawing Down the Malevolent", "d", { 96003 }, { 2482, 50.0, 39.0, "Mazzogore" } },
      { "Yashiro's Windwalk: Fight your way through Dae'gun with Yashiro.  Where: kill Doomguard Xarkul (around Mount Hyjal 61, 31).", "d", { 96983 }, { 2482, 61.0, 31.0, "Doomguard Xarkul" } },
      { "Go to Elaena Moonwhisper and turn in: Drawing Down the Malevolent.", "t", { 96003 }, { 2482, 43.8, 32.2, "Elaena Moonwhisper" } },
      { "Talk to Elaena Moonwhisper and accept: As the Crow Flies.", "a", { 96025 }, { 2482, 43.8, 32.2, "Elaena Moonwhisper" } },
      { "Go to Yashiro and turn in: Yashiro's Windwalk.", "t", { 96983 }, { 2482, 49.3, 32.6, "Yashiro" } },
      { "Go to Renalard and turn in: To Outfox a Demon.", "t", { 96971 }, { 2482, 60.0, 49.4, "Renalard" } } } },
  } },
  { title = "Summit of Eternity", sub = "69, 48: learn the flight point - about 54,840 XP", lvl = "", lead = "Do every Summit quest in one sweep. You need Twisted Tools, A Thorn in the Paw and Drum Up Trouble done before Fayran offers Bait the Beast.", steps = {
    { id = "hz13",
      tag = "XP",
      title = "Summit sweep",
      text = "Learn the flight point at Fayran Elthas. Cultists at 72, 40 and adepts at 73, 34 cover Twisted Tools and Cult Closure. Thorn bushes at 74, 41. The Well of Eternity steps (Rootwork 74, 36, Arch Absolution 71, 40) are a few steps apart. Grand Hippogryph Feathers for Cleansing Winds come from Mountain Squallclimbers.",
      q = { 96025, 96991, 92017, 93407, 93584, 93422, 92533, 93127, 93547, 96303, 92016, 96302 },
      at = { 2482, 68.7, 46.8, "Fayran Elthas" },
      why = "About 50,000 XP; by here you should be 60 or very close.",
      also = "Mending Communications (Sebelia, 70.9, 51.5) ends at Innkeeper Vizzie in Everlook: only take it if you're heading that way.",
      check = function() return Ticked({ 96025, 96991, 92533, 93584, 93407, 93422, 92017, 93127, 93547, 96303, 92016, 96302 }) end,
      walk = {
      { "Go to Thisalee Crow and turn in: As the Crow Flies.", "t", { 96025 }, { 2482, 69.0, 50.0, "Thisalee Crow" } },
      { "Go to Marn Euhorn and turn in: Trail Assist.", "t", { 96991 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Talk to Marn Euhorn and accept: Cleansing Winds.", "a", { 92017 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Talk to Tiala Whitemane and accept: A Thorn in the Paw.", "a", { 93407 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Thisalee Crow and accept: Cult Closure.", "a", { 93584 }, { 2482, 69.0, 50.0, "Thisalee Crow" } },
      { "Talk to Rhylin Stonethorn and accept: Blackthorne Blackout.", "a", { 93422 }, { 2482, 70.7, 51.2, "Rhylin Stonethorn" } },
      { "Twisted Tools: Recover a Wicked Ritualist's Kris and a Recoiling Gnarlybark Staff from Blackthorne cultists.  Where: get Wicked Ritualist's Kris from Blackthorne Cultist (Mount Hyjal 72, 40) or Blackthorne Outrunner (Mount Hyjal 71, 35); get Recoiling Gnarlybark Staff from Blackthorne Adept (Mount Hyjal 73, 34) or Blackthorne Priest.", "d", { 92533 }, { 2482, 72.0, 40.0, "Blackthorne Cultist" } },
      { "   also: Blackthorne Outrunner for Twisted Tools", "d", { 92533 }, { 2482, 71.0, 35.0, "Blackthorne Outrunner" } },
      { "   also: Blackthorne Adept for Twisted Tools", "d", { 92533 }, { 2482, 73.0, 34.0, "Blackthorne Adept" } },
      { "Cult Closure: Kill 10 Blackthorne Adepts and 10 Wild-branded Cultists.  Where: kill Blackthorne Cultist (around Mount Hyjal 72, 40); kill Blackthorne Adept (around Mount Hyjal 73, 34).", "d", { 93584 }, { 2482, 72.0, 40.0, "Blackthorne Cultist" } },
      { "   also: Blackthorne Adept for Cult Closure", "d", { 93584 }, { 2482, 73.0, 34.0, "Blackthorne Adept" } },
      { "A Thorn in the Paw: Find thorn seeds in the forests at the summit of Mount Hyjal and bring them back to Tiala Whitemane.  Where: get Thorn Seed from Thorn Bush objects (Mount Hyjal 74, 41).", "d", { 93407 }, { 2482, 74.0, 41.0, "Thorn Bush" } },
      { "Blackthorne Blackout: Kill the Blackthorne Courier and confiscate her message.  Where: kill Blackthorne Courier; get Blackthorne Intelligence from Blackthorne Courier.", "d", { 93422 }, { 2482, 69.0, 24.0, "Blackthorne Courier" } },
      { "Cleansing Winds: Collect 5 Grand Hippogryph Feathers and 3 Oily Chimaera Hair for Marn.  Where: get Grand Hippogryph Feather from Mountain Squallclimber (Mount Hyjal 36, 67); get Oily Chimaera Hair from Wildbreath Chimaerok.", "d", { 92017 }, { 2482, 36.0, 67.0, "Mountain Squallclimber" } },
      { "Go to Toron Rockhoof and turn in: Twisted Tools.", "t", { 92533 }, { 2482, 68.9, 48.4, "Toron Rockhoof" } },
      { "Go to Tiala Whitemane and turn in: A Thorn in the Paw.", "t", { 93407 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Tiala Whitemane and accept: Summit Sentries, A Thorny Solution.", "a", { 93127, 93547 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Go to Thisalee Crow and turn in: Cult Closure.", "t", { 93584 }, { 2482, 69.0, 50.0, "Thisalee Crow" } },
      { "Talk to Thisalee Crow and accept: Memory Mist.", "a", { 96303 }, { 2482, 69.0, 50.0, "Thisalee Crow" } },
      { "Go to Rhylin Stonethorn and turn in: Blackthorne Blackout.", "t", { 93422 }, { 2482, 70.7, 51.2, "Rhylin Stonethorn" } },
      { "Go to Marn Euhorn and turn in: Cleansing Winds.", "t", { 92017 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Talk to Marn Euhorn and accept: Rootwork, Arch Absolution.", "a", { 92016, 96302 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Summit Sentries: Reactivate the sentinel stones north, west, and south around the Blackthorne cultists.  (no fixed spot: Questie marks it on your map)", "d", { 93127 } },
      { "A Thorny Solution: Plant thorn seeds near the inn, the storage tower, and the grouping of trees at the loyalist druid camp.  (no fixed spot: Questie marks it on your map)", "d", { 93547 } },
      { "Memory Mist: Use the Enchanted Branch to release 5 wisps around Nordrassil.  Where: kill Wisp.  (no fixed spot: Questie marks it on your map)", "d", { 96303 } },
      { "Rootwork: Enter the Well of Eternity and examine the roots of Nordrassil.  Where: Nordrassil's deep roots examined (Mount Hyjal 74, 36).", "d", { 92016 }, { 2482, 74.0, 36.0, "Nordrassil's deep roots examined" } },
      { "Arch Absolution: Take Marn's incense and allow the smoke to ward the air around Archimonde's remains.  Where: Warding Ritual performed (Mount Hyjal 71, 40).", "d", { 96302 }, { 2482, 71.0, 40.0, "Warding Ritual performed" } },
      { "Go to Tiala Whitemane and turn in: Summit Sentries, A Thorny Solution.", "t", { 93127, 93547 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Go to Thisalee Crow and turn in: Memory Mist.", "t", { 96303 }, { 2482, 69.0, 50.0, "Thisalee Crow" } },
      { "Go to Marn Euhorn and turn in: Rootwork, Arch Absolution.", "t", { 92016, 96302 }, { 2482, 68.3, 46.7, "Marn Euhorn" } } } },
  } },
  { title = "Horn of Ve'han", sub = "finale: Work Well Done - about 61,720 XP", lvl = "", lead = "Close the last open loops: Drum Up Trouble at Kaylaena, the three keys at Ketharas, then the Staff line at the Summit.", steps = {
    { id = "hz14",
      tag = "XP",
      title = "Kaylaena: Siegecraft and Drum Up Trouble",
      text = "Fly to Bluebell or ride south. Siegecraft is the glaive thrower beside Kaylaena; Drum Up Trouble pulls Ghansurok to the ridge south of the workshop (60, 62).",
      q = { 92011, 92328, 92329 },
      at = { 2482, 60.1, 61.2, "Kaylaena Springwhisper" },
      why = "8,300 XP for Drum Up Trouble, and it unlocks Bait the Beast at the Summit.",
      check = function() return Ticked({ 92011, 92328, 92329 }) end,
      walk = {
      { "Go to Kaylaena Springwhisper and turn in: Rubble Rummage.", "t", { 92011 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Talk to Kaylaena Springwhisper and accept: Siegecraft.", "a", { 92328 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Siegecraft: Turn the two gears and connect the two battery terminals on both sides of Kaylaena's Glaive Thrower.", "d", { 92328 }, { 2482, 60.1, 61.2, "Kaylaena's Glaive Thrower" } },
      { "Go to Kaylaena Springwhisper and turn in: Siegecraft.", "t", { 92328 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Talk to Kaylaena Springwhisper and accept: Drum Up Trouble.", "a", { 92329 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } },
      { "Drum Up Trouble: Walk to the ridge south of Kaylaena's workshop and find a way to make a loud distracting commotion to draw the chimaera Ghansurok in range to be attacked.  Where: kill Ghansurok (around Mount Hyjal 60, 62).", "d", { 92329 }, { 2482, 60.0, 62.0, "Ghansurok" } },
      { "Go to Kaylaena Springwhisper and turn in: Drum Up Trouble.", "t", { 92329 }, { 2482, 60.1, 61.2, "Kaylaena Springwhisper" } } } },
    { id = "hz15",
      tag = "BIS",
      title = "Ketharas: hand in the three keys, take the Staff",
      text = "Hand in Stolen Life, A Bit of the Sky and Ashes of the Legion Ascent. Ketharas then offers The Staff of the Mountain.",
      q = { 92317, 92500, 92335, 90647 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      check = function() return Ticked({ 92317, 92500, 92335 }) end,
      walk = {
      { "Go to Ketharas and turn in: Stolen Life, A Bit of the Sky, Ashes of the Legion Ascent.", "t", { 92317, 92500, 92335 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Talk to Ketharas and accept: The Staff of the Mountain.", "a", { 90647 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
    { id = "hz16",
      tag = "BIS",
      title = "Summit: Tiala's Staff line and Bait the Beast",
      text = "Fly to the Summit. Paying Back the Pact is 10 Blackthorne members on the Summit. Ve'han Talongrasp is at 76, 34: Questie data lists the quest as solo, but bring a friend or two if he hits too hard. Bait the Beast: kill a Nightsaber Guardian for the haunch, then bait Ghansurok on the northern ridge (69, 23). Then fly back to Ketharas for the Horn.",
      q = { 90647, 92169, 93444, 92833, 96301, 93848 },
      at = { 2482, 68.8, 50.6, "Tiala Whitemane" },
      why = "Work Well Done rewards the Horn of Ve'han, the best tank neck before raids.",
      warn = "Ve'han's Fall was tagged elite in some community guides; AskQuest's data says solo. Judge it when you see him.",
      check = function() return Ticked({ 90647, 92169, 92833, 93444, 96301, 93848 }) end,
      walk = {
      { "Go to Tiala Whitemane and turn in: The Staff of the Mountain.", "t", { 90647 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Tiala Whitemane and accept: Paying Back the Pact.", "a", { 92169 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Fayran Elthas and accept: Bait the Beast.", "a", { 93444 }, { 2482, 68.7, 46.8, "Fayran Elthas" } },
      { "Paying Back the Pact: Use the Staff of the Mountain on 10 members of the Blackthorne Pact on the Summit of Eternity to remove their wards and then kill them.", "d", { 92169 }, { 2482, 72.0, 40.0, "Blackthorne Pact (area)" } },
      { "Go to Tiala Whitemane and turn in: Paying Back the Pact.", "t", { 92169 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Tiala Whitemane and accept: Ve'han's Fall.", "a", { 92833 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Ve'han's Fall: Use the Staff of the Mountain to strip Ve'han Talongrasp of his stolen power, then destroy him.  Where: kill Ve'han Talongrasp (around Mount Hyjal 76, 34).", "d", { 92833 }, { 2482, 76.0, 34.0, "Ve'han Talongrasp" } },
      { "Bait the Beast: Kill a Nightsaber Guardian, then bait out and kill Ghansurok using the Nightsaber Guardian haunch on the northern ridge of the summit.  Where: kill Ghansurok (around Mount Hyjal 69, 23); get Venom-dripping Heart from Ghansurok (Mount Hyjal 69, 23).", "d", { 93444 }, { 2482, 69.0, 23.0, "Ghansurok" } },
      { "Go to Fayran Elthas and turn in: Bait the Beast.", "t", { 93444 }, { 2482, 68.7, 46.8, "Fayran Elthas" } },
      { "Talk to Marn Euhorn and accept: Power Wash.", "a", { 96301 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Power Wash: Enter the Well of Eternity and observe its effects on the Venom-dripping Heart.  Where: get Vacant Heart (the quest text above says how); Well of Eternity entered with the chimaera heart (Mount Hyjal 74, 39).", "d", { 96301 }, { 2482, 74.0, 39.0, "Well of Eternity entered with the chimae" } },
      { "Go to Marn Euhorn and turn in: Power Wash.", "t", { 96301 }, { 2482, 68.3, 46.7, "Marn Euhorn" } },
      { "Go to Tiala Whitemane and turn in: Ve'han's Fall.", "t", { 92833 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Tiala Whitemane and accept: Work Well Done.", "a", { 93848 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Go to Ketharas and turn in: Work Well Done. Pick the Horn of Ve'han.", "t", { 93848 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
  } },
}

local HORN = {
  { title = "Keys 1-2: Omnuron and the Cradle", sub = "Shrine of Aviana, then Jereman and Marrosis - about 5,270 XP", lvl = "", lead = "Ketharas only hands over The Staff of the Mountain after three quests: A Bit of the Sky, Stolen Life and Ashes of the Legion Ascent. This phase gets the first two.", steps = {
    { id = "hn1",
      tag = "BIS",
      title = "Skylord Omnuron: A Bit of the Sky",
      text = "Omnuron stands at the Shrine of Aviana. The Jewel of the Horizon sits in the Wormwing harpy nests just west of the shrine. Keep the quest: you hand it to Ketharas later with the other two keys.",
      q = { 92500 },
      at = { 2482, 54.3, 64.0, "Skylord Omnuron" },
      why = "Horn key 1 of 3.",
      check = function() return Ticked({ 92500 }) end,
      walk = {
      { "Talk to Skylord Omnuron and accept: A Bit of the Sky.", "a", { 92500 }, { 2482, 54.3, 64.0, "Skylord Omnuron" } },
      { "A Bit of the Sky: Find the Jewel of the Horizon in the Wormwing harpy nests on Mount Hyjal and bring it to Ketharas.  Where: get The Jewel of the Horizon from The Jewel of the Horizon objects (Mount Hyjal 48, 59).", "d", { 92500 }, { 2482, 48.0, 59.0, "The Jewel of the Horizon" } } } },
    { id = "hn2",
      tag = "BIS",
      title = "Jereman, then Marrosis: Stolen Life",
      text = "Touch the Crow Effigy on the bridge over the Cradle of Tranquility if Jereman isn't standing there. He gives two quests: The Balance of Life and Death sends you to Marrosis (27.1, 50.0) and A Clever Creature sends you to Renalard later. Marrosis gives Stolen Life: the Scourge in the ruins just south-west of him drop the Drop of Stolen Life. Bone Sweet Bone is optional (4,650 XP, the bonepiles are in the same ruins).",
      q = { 96939, 96964, 92317 },
      at = { 2482, 41.1, 45.2, "Jereman" },
      why = "Horn key 2 of 3, and A Clever Creature opens key 3.",
      check = function() return Ticked({ 96939, 92317 }) end,
      walk = {
      { "Talk to Jereman and accept: The Balance of Life and Death, A Clever Creature.", "a", { 96939, 96964 }, { 2482, 41.1, 45.2, "Jereman" } },
      { "Go to Marrosis and turn in: The Balance of Life and Death.", "t", { 96939 }, { 2482, 27.1, 50.0, "Marrosis" } },
      { "Talk to Marrosis and accept: Stolen Life, Bone Sweet Bone.", "a", { 92317, 96957 }, { 2482, 27.1, 50.0, "Marrosis" } },
      { "Stolen Life: Acquire a Drop of Stolen Life from the Scourge in the ruins on Mount Hyjal, then return to Ketharas.  Where: get Drop of Stolen Life from Death Wailer or Fleshflay Ravener or Forgotten Soldier (Mount Hyjal 24, 53).", "d", { 92317 }, { 2482, 24.0, 53.0, "Forgotten Soldier" } },
      { "Bone Sweet Bone: Collect 20 Sun-Bleached Bones.  Where: get Sun-Bleached Bone from Sun-Bleached Bonepile objects (Mount Hyjal 24, 52).", "d", { 96957 }, { 2482, 24.0, 52.0, "Sun-Bleached Bonepile" } },
      { "Go to Marrosis and turn in: Bone Sweet Bone.", "t", { 96957 }, { 2482, 27.1, 50.0, "Marrosis" } } } },
  } },
  { title = "Key 3 and your Dae'gun quests", sub = "Renalard, then Dae'gun - about 18,240 XP", lvl = "", lead = "Renalard gives the last key. The ashes, the Felguard and the Defiling Hounds you already have quests for are all in the same ruins, so do all three in one sweep.", steps = {
    { id = "hn3",
      tag = "BIS",
      title = "Renalard: Ashes of the Legion Ascent",
      text = "Hand in A Clever Creature and take Ashes of the Legion Ascent. To Outfox a Demon is optional (4,800 XP; the supply crates are at 54, 37, on the way).",
      q = { 96964, 92335 },
      at = { 2482, 60.0, 49.4, "Renalard" },
      why = "Horn key 3 of 3.",
      check = function() return Ticked({ 96964 }) end,
      walk = {
      { "Go to Renalard and turn in: A Clever Creature.", "t", { 96964 }, { 2482, 60.0, 49.4, "Renalard" } },
      { "Talk to Renalard and accept: Ashes of the Legion Ascent, To Outfox a Demon.", "a", { 92335, 96971 }, { 2482, 60.0, 49.4, "Renalard" } } } },
    { id = "hn4",
      tag = "XP",
      title = "Dae'gun sweep: ashes, Felguard, hounds",
      text = "Loot Azgalor's Remains (49, 34) for the ashes. Felguard Sentinels for Stemming the Demon Tide are around 51, 36, and Defiling Hounds for Siphoned Ephemeral Essence are east at 64, 35. Hand both in to Witherbeard and Elaena Moonwhisper side by side at 43.7, 32.",
      q = { 95793, 92960 },
      at = { 2482, 49.0, 34.0, "Azgalor's Remains" },
      why = "12,800 XP from the two quests already in your log, while you're here for the ashes.",
      check = function() return Ticked({ 92335, 95793, 92960 }) end,
      walk = {
      { "Ashes of the Legion Ascent: Fetch a pinch of Azgalor's Ashes from the ruins of Dae'gun on Mount Hyjal.  Where: get Azgalor's Ashes from Azgalor's Remains objects (Mount Hyjal 49, 34).", "d", { 92335 }, { 2482, 49.0, 34.0, "Azgalor's Remains" } },
      { "To Outfox a Demon: Collect 8 Abandoned Supplies.  Where: get Abandoned Supplies from Abandoned Supplies objects (Mount Hyjal 54, 37).", "d", { 96971 }, { 2482, 54.0, 37.0, "Abandoned Supplies" } },
      { "Stemming the Demon Tide: Slay 12 Felguard Sentinels in Dae'gun.  Where: kill Felguard Sentinel (around Mount Hyjal 51, 36).", "d", { 95793 }, { 2482, 51.0, 36.0, "Felguard Sentinel" } },
      { "Siphoned Ephemeral Essence: Retrieve 6 Ephemeral Essences for Elaena Moonwhisper.  Where: get Ephemeral Essence from Defiling Hound (Mount Hyjal 64, 35).", "d", { 92960 }, { 2482, 64.0, 35.0, "Defiling Hound" } },
      { "Go to Renalard and turn in: To Outfox a Demon.", "t", { 96971 }, { 2482, 60.0, 49.4, "Renalard" } },
      { "Go to Witherbeard and turn in: Stemming the Demon Tide.", "t", { 95793 }, { 2482, 43.7, 31.9, "Witherbeard" } },
      { "Go to Elaena Moonwhisper and turn in: Siphoned Ephemeral Essence.", "t", { 92960 }, { 2482, 43.8, 32.2, "Elaena Moonwhisper" } } } },
  } },
  { title = "The Staff and Ve'han", sub = "Ketharas, the Summit, Ketharas - about 42,420 XP", lvl = "", lead = "Hand in the three keys, take the Staff to Tiala, finish the Pact and Ve'han, then bring the news back to Ketharas for the Horn.", steps = {
    { id = "hn5",
      tag = "BIS",
      title = "Ketharas: three keys in, Staff out",
      text = "Fly to Bluebell (55.0, 82.8) and ride east to the cave, or ride the whole way. Hand in all three keys; Ketharas then offers The Staff of the Mountain.",
      q = { 92500, 92317, 92335, 90647 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      check = function() return Ticked({ 92500, 92317, 92335 }) end,
      walk = {
      { "Go to Ketharas and turn in: A Bit of the Sky, Stolen Life, Ashes of the Legion Ascent.", "t", { 92500, 92317, 92335 }, { 2482, 73.3, 81.9, "Ketharas" } },
      { "Talk to Ketharas and accept: The Staff of the Mountain.", "a", { 90647 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
    { id = "hn6",
      tag = "BIS",
      title = "Tiala: Paying Back the Pact (and Twisted Tools)",
      text = "Learn the Summit flight point at Fayran Elthas (68.7, 46.8). Use the Staff on 10 Blackthorne Pact members to strip their wards, then kill them; the cultist camps at 72, 40 and the adepts at 73, 34 are the same mobs that drop Twisted Tools' kris and staff, so finish both together. Twisted Tools goes to Toron Rockhoof (68.9, 48.4).",
      q = { 90647, 92169, 92533 },
      at = { 2482, 68.8, 50.6, "Tiala Whitemane" },
      why = "8,050 + 6,600 XP; you should ding 60 around here.",
      check = function() return Ticked({ 90647, 92169, 92533 }) end,
      walk = {
      { "Go to Tiala Whitemane and turn in: The Staff of the Mountain.", "t", { 90647 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Talk to Tiala Whitemane and accept: Paying Back the Pact.", "a", { 92169 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Paying Back the Pact: Use the Staff of the Mountain on 10 members of the Blackthorne Pact on the Summit of Eternity to remove their wards and then kill them.", "d", { 92169 }, { 2482, 72.0, 40.0, "Blackthorne Pact (area)" } },
      { "Twisted Tools: Recover a Wicked Ritualist's Kris and a Recoiling Gnarlybark Staff from Blackthorne cultists.  Where: get Wicked Ritualist's Kris from Blackthorne Cultist (Mount Hyjal 72, 40) or Blackthorne Outrunner (Mount Hyjal 71, 35); get Recoiling Gnarlybark Staff from Blackthorne Adept (Mount Hyjal 73, 34) or Blackthorne Priest.", "d", { 92533 }, { 2482, 72.0, 40.0, "Blackthorne Cultist" } },
      { "   also: Blackthorne Outrunner for Twisted Tools", "d", { 92533 }, { 2482, 71.0, 35.0, "Blackthorne Outrunner" } },
      { "   also: Blackthorne Adept for Twisted Tools", "d", { 92533 }, { 2482, 73.0, 34.0, "Blackthorne Adept" } },
      { "Go to Toron Rockhoof and turn in: Twisted Tools.", "t", { 92533 }, { 2482, 68.9, 48.4, "Toron Rockhoof" } },
      { "Go to Tiala Whitemane and turn in: Paying Back the Pact.", "t", { 92169 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } } } },
    { id = "hn7",
      tag = "BIS",
      title = "Ve'han's Fall",
      text = "Use the Staff of the Mountain on Ve'han Talongrasp to strip his stolen power, then kill him. Forever's data lists the quest as solo; some guides call him elite, so look at him first and bring a friend if he hits too hard.",
      q = { 92833 },
      at = { 2482, 76.0, 34.0, "Ve'han Talongrasp" },
      warn = "Elite or not isn't confirmed for Forever.",
      check = function() return Ticked({ 92833 }) end,
      walk = {
      { "Talk to Tiala Whitemane and accept: Ve'han's Fall.", "a", { 92833 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Ve'han's Fall: Use the Staff of the Mountain to strip Ve'han Talongrasp of his stolen power, then destroy him.  Where: kill Ve'han Talongrasp (around Mount Hyjal 76, 34).", "d", { 92833 }, { 2482, 76.0, 34.0, "Ve'han Talongrasp" } },
      { "Go to Tiala Whitemane and turn in: Ve'han's Fall.", "t", { 92833 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } } } },
    { id = "hn8",
      tag = "BIS",
      title = "Work Well Done: the Horn of Ve'han",
      text = "Tiala gives Work Well Done; fly back down and hand it to Ketharas. Pick the Horn of Ve'han. Return to Jereman from Tiala is a tiny optional extra.",
      q = { 93848 },
      at = { 2482, 73.3, 81.9, "Ketharas" },
      check = function() return Ticked({ 93848 }) end,
      walk = {
      { "Talk to Tiala Whitemane and accept: Work Well Done.", "a", { 93848 }, { 2482, 68.8, 50.6, "Tiala Whitemane" } },
      { "Go to Ketharas and turn in: Work Well Done. Pick the Horn of Ve'han.", "t", { 93848 }, { 2482, 73.3, 81.9, "Ketharas" } } } },
  } },
}

local function XPOf(id)
  local q = ns.quests and ns.quests[id]
  return q and ns.F and q[ns.F.XP] or 0
end

local function Header()
  local lvl = UnitLevel("player") or 1
  local seen, left = {}, 0
  for _, p in ipairs(PHASES) do
    for _, s in ipairs(p.steps) do
      for _, id in ipairs(s.q or {}) do
        if not seen[id] then seen[id] = true; if not Done(id) then left = left + XPOf(id) end end
      end
    end
  end
  local horn = Done(93848) and "|cff33ff99Horn of Ve'han: done|r" or "Horn of Ve'han: not yet"
  if lvl >= 60 then
    return 0, 1, 1, "|cff33ff99Level 60|r   -   " .. horn .. "   -   " .. Commas(left) .. " quest XP left on the route (turns into gold at 60)", { 0.58, 0.0, 0.55 }
  end
  local need = (UnitXPMax("player") or 0) - (UnitXP("player") or 0)
  for l = lvl + 1, 59 do need = need + (XP_TO_NEXT[l] or 0) end
  local total = 0
  for l = lvl, 59 do total = total + (XP_TO_NEXT[l] or 0) end
  return 0, math.max(total, 1), math.max(total - need, 0),
    ("Level %d   -   %s XP to 60   -   this route still gives %s   -   %s"):format(lvl, Commas(need), Commas(left), horn),
    { 0.58, 0.0, 0.55 }
end

ns.Route.Register({
  key = "hyjal",
  class = "WARRIOR",
  title = "Mount Hyjal to 60 (with the Horn of Ve'han)",
  foot = "Forever data: quests, XP, prerequisites and NPC spots from Forever's QuestieDB.  Click a line to pin it.  /aq hyjal next",
  phases = PHASES,
  qi = ns.Route.QI,
  header = Header,
})

-- Horn of Ve'han only: the rest of the Wild Gods chain from where Richard is now
-- (Heading Up the Mountain and Taking to New Heights done), plus the Dae'gun and
-- Summit quests already in his log. Open with /aq horn or the Guides button.
local function HornHeader()
  local left, n = 0, 0
  for _, p in ipairs(HORN) do
    for _, s in ipairs(p.steps) do
      for _, id in ipairs(s.q or {}) do if not Done(id) then left = left + XPOf(id); n = n + 1 end end
    end
  end
  if Done(93848) then return 0, 1, 1, "|cff33ff99Horn of Ve'han: done|r", { 0.2, 0.6, 1 } end
  local lvl = UnitLevel("player") or 1
  local need = 0
  if lvl < 60 then
    need = (UnitXPMax("player") or 0) - (UnitXP("player") or 0)
    for l = lvl + 1, 59 do need = need + (XP_TO_NEXT[l] or 0) end
  end
  local total = 9
  local done = 0
  for _, id in ipairs({ 92500, 96939, 92317, 96964, 92335, 90647, 92169, 92833, 93848 }) do if Done(id) then done = done + 1 end end
  return 0, total, done, ("Horn chain: %d of %d quests done   -   %s XP left in this guide%s"):format(done, total, Commas(left),
    lvl < 60 and ("   -   " .. Commas(need) .. " XP to 60") or ""), { 0.2, 0.6, 1 }
end

ns.Route.Register({
  key = "horn",
  class = "WARRIOR",
  title = "Horn of Ve'han (Work Well Done)",
  foot = "Every objective has a map pin: click a line to pin it.  /aq horn",
  phases = HORN,
  qi = ns.Route.QI,
  header = HornHeader,
})
