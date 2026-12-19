-- ProfTips.lua
-- Short, per-profession advice for the professions this character has right
-- now (read live from the client by Professions.lua):
--   * Next: the cheapest leveling route from your skill, built point by point
--     from every guide in Guides.lua plus Forever-checked steps below, priced
--     at your AH (feed + scans). One route, not one per guide site.
--   * Cooldowns: Arcanite / Legionite / Mooncloth / Salt with profit and the
--     real timer read from your profession window.
--   * Sell: your known recipes (or gathered goods) that make the most now.
--   * Free slot: which cooldown profession pays back best if you have room.
-- Sources (Dec 2026): Wowhead + wow-professions Forever guides (Guides.lua),
-- kami-labs.fr cooldown list (Forever timers), wow-professions.com Merchant's
-- Favor list, destructoid moonwell list, Gfinity tailoring trainers.
local _, ns = ...
local T = {}
ns.ProfTips = T

local function Char() return ns.Data.Char() end
local function Short(c)
  c = c or 0
  local neg = c < 0
  c = math.abs(c)
  local s
  if c >= 1000000 then s = ("%dg"):format(math.floor(c / 10000 + 0.5))
  elseif c >= 10000 then s = ("%.1fg"):format(c / 10000)
  elseif c >= 100 then s = ("%ds"):format(math.floor(c / 100 + 0.5))
  else s = ("%dc"):format(math.floor(c + 0.5)) end
  return (neg and "-" or "") .. s
end
T.Short = Short

local function ItemName(id)
  local n = GetItemInfo and GetItemInfo(id)
  if not n and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
  return n or ("item " .. id)
end

local ST = ns.Style or {}
local G, Y, W, GR, R0 = ST.GREEN or "|cff8fd694", ST.GOLD or "|cffffd200", "|cffffffff", ST.MUTED or "|cffeedc9c", "|r"

T.PRIMARY = { Alchemy = true, Blacksmithing = true, Enchanting = true, Engineering = true, Herbalism = true,
  Leatherworking = true, Mining = true, Skinning = true, Tailoring = true, Jewelcrafting = true }

-------------------------------------------------------------------------------
-- Prices
-------------------------------------------------------------------------------
-- Vendor goods the AH rarely lists (buy price in copper).
local VENDOR = {
  [3371] = 17, [3372] = 85, [8925] = 2500, [18256] = 15000,      -- Empty / Leaded / Crystal / Imbued Vial
  [2320] = 10, [2321] = 100, [4291] = 500, [8343] = 2000, [14341] = 5000, -- threads
  [2324] = 25, [2604] = 50, [6260] = 50, [2605] = 100, [4340] = 350, [4342] = 2500, [6261] = 1000, [2325] = 1000, -- bleach / dyes
  [2678] = 10, [4289] = 50, [2880] = 100, [3466] = 2000, [3857] = 500, [7005] = 80, -- spice, salt, flux, coal
}
T.VENDOR = VENDOR
local function Prices() return ns.Data.Prices("faction") end
local function Market(e) return e and (e.m or e.p) end
-- copper per unit, or nil if we don't know
local function Price(id, prices)
  local e = (prices or Prices())[id]
  local p = Market(e)
  if p and e.t and (time() - e.t) < 14 * 86400 then
    if VENDOR[id] then return math.min(p, VENDOR[id]) end
    return p
  end
  return VENDOR[id] or p
end
T.Price = Price
local function Rate(id)
  local e = Prices()[id]
  return e and e.spdN and e.spdN >= 1 and e.spd or nil
end

-------------------------------------------------------------------------------
-- Forever-checked route steps and fixes (added to Guides.lua's sites)
-------------------------------------------------------------------------------
-- From the Alchemy 1-275 route doc (Dec 8): Darnassus 150, Feralas 225, Gadgetzan 275.
T.EXTRA = {
  Alchemy = {
    { 195, 225, "Nature Protection Potion", 40, { [3357] = 1, [3820] = 1, [3372] = 1 } },
    { 225, 240, "Greater Mana Potion", 20, { [3358] = 1, [3821] = 1, [3372] = 1 } },
    { 240, 265, "Elixir of Greater Agility", 37, { [8838] = 1, [3821] = 1, [8925] = 1 } },
    { 265, 275, "Superior Mana Potion", 12, { [8838] = 2, [8839] = 2, [8925] = 1 } },
    { 275, 285, "Superior Mana Potion", 20, { [8838] = 2, [8839] = 2, [8925] = 1 } },
  },
  -- Leatherworking 1-250 (Salt Shaker), checked against the Forever client
  -- (foreverdiff.com, Dec 5 build: most yellow/grey levels are 25 lower than
  -- Classic) and Blizzard's recipe API (Cured Rugged Hide makes 2). Crafts use
  -- the usual skill-up odds. Cured Light/Heavy Hide steps make the hides the
  -- later steps use, so those steps don't list them again.
  Leatherworking = {
    { 1, 50, "Light Armor Kit", 61, { [2318] = 1 } },
    { 50, 62, "Cured Light Hide", 21, { [783] = 1, [4289] = 1 } },
    { 62, 85, "Embossed Leather Gloves", 29, { [2318] = 3, [2320] = 2 } },
    { 85, 100, "Fine Leather Belt", 21, { [2318] = 6, [2320] = 2 } },
    { 100, 115, "Light Leather Pants", 21, { [2318] = 10, [2321] = 1 } },
    { 115, 125, "Dark Leather Pants", 13, { [2319] = 12, [4340] = 1, [2321] = 1 } },
    { 125, 144, "Cured Heavy Hide", 30, { [4235] = 1, [4289] = 3 } },
    { 144, 155, "Heavy Armor Kit", 15, { [4234] = 5, [2321] = 1 } },
    { 155, 170, "Barbaric Shoulders", 15, { [4234] = 8, [2321] = 2 } },
    { 170, 185, "Guardian Gloves", 15, { [4234] = 4, [4291] = 1 } },
    { 185, 205, "Nightscape Headband", 21, { [4304] = 5, [4291] = 2 } },
    { 205, 235, "Nightscape Pants", 34, { [4304] = 14, [4291] = 4 } },
    { 235, 250, "Wicked Leather Gauntlets", 15, { [8170] = 8, [2325] = 1, [14341] = 1 } },
  },
  -- Cooking 275-300 (Dec 9): Forever kept Classic skill ranks for these
  -- (foreverdiff.com). The live client shows Spotted Yellowtail still yellow
  -- at 281; wow-professions' Forever guide counts ~72 crafts for 225-285 and
  -- ~69 for 285-300 (green, low odds). Mightfish Steak (Vivianna, Feathermoon)
  -- skills up better but its fish is ~30x the price. The Iron Oven (Forever
  -- camping item) needs 300, so it's never a leveling step.
  Cooking = {
    { 275, 285, "Spotted Yellowtail", 12, { [4603] = 1 } },
    { 285, 300, "Spotted Yellowtail", 69, { [4603] = 1 } },
    { 275, 300, "Mightfish Steak", 30, { [13893] = 1, [2692] = 1, [3713] = 1 } },
  },
  -- Tailoring 1-230 (Mooncloth), Dec 10. Skill colors from metabot.gg's
  -- Forever recipe table (Runecloth Belt yellow 225, Mooncloth 230/270/300:
  -- Forever moved the Artisan recipes ~25-30 points down from Classic);
  -- reagents from Blizzard's Forever recipe API; learn levels from the
  -- Wowhead and wow-professions Forever guides. Crafts = expected count with
  -- the usual (grey - skill) / (grey - yellow) odds. Priced at the Dec 9
  -- Alliance AH, this is the cheapest path even selling nothing; no wool, no
  -- elementals. Mats are raw cloth (2 Linen / 4 Silk / 5 Mageweave /
  -- 5 Runecloth per bolt); the two bolt-only steps list nothing because the
  -- steps after them count that cloth. Sell the Hoods and Runecloth Belts,
  -- vendor the rest.
  Tailoring = {
    -- Rebuilt Dec 10 after the Reinforced Linen Cape step stalled in game: on
    -- Forever it's yellow at 60 / grey at 95 (bindonforever), so at 72-82 it's
    -- green and skills up slowly. Every step now stays orange or yellow, and
    -- each one is a step at least one Forever guide uses at that skill
    -- (kami-labs Nov 10 data check, Wowhead, wow-professions, Warcraft
    -- Tavern). Counts use (grey - skill) / (grey - yellow) with bindonforever /
    -- metabot colors; they match kami-labs' counts (Linen Belt 61, Woolen
    -- Cape 36). Mats are raw cloth; bolt-only steps list nothing (the next
    -- steps count that cloth) and the in-game text names the bolts.
    { 1, 26, "Bolt of Linen Cloth", 25, {}, "sew 61 Bolts of Linen Cloth (122 Linen): the first 25 take you to 26, keep all 61 for the Linen Belts" },
    { 26, 73, "Linen Belt", 61, { [2589] = 2, [2320] = 1 } },
    -- Bolt of Woolen Cloth is yellow 70 / green 78 / grey 85 on Forever (metabot),
    -- and the Capes need the bolts anyway, so sew them first for free points.
    { 73, 83, "Bolt of Woolen Cloth", 24, {}, "sew 28 Bolts of Woolen Cloth (84 Wool): about 24 take you to 83, keep all of them for the 26 Capes" },
    { 83, 100, "Woolen Cape", 26, { [2592] = 3, [2321] = 1 } },
    { 100, 120, "Bolt of Silk Cloth", 40, {}, "sew 224 Bolts of Silk Cloth (896 Silk): the first 40 take you to 120, the rest are for the next 4 steps (Hoods 32, Packs 48, Vests 80, Pantaloons 64)" },
    { 120, 135, "Azure Silk Hood", 16, { [4306] = 8, [6260] = 2, [2321] = 1 } },
    { 135, 150, "Small Silk Pack", 16, { [4306] = 12, [4234] = 2, [2321] = 3 } },
    { 150, 170, "Crimson Silk Vest", 20, { [4306] = 16, [2604] = 2, [2321] = 2 } },
    { 170, 185, "Crimson Silk Pantaloons", 16, { [4306] = 16, [2604] = 2, [4291] = 2 } },
    { 185, 205, "Black Mageweave Leggings", 32, { [4338] = 10, [4291] = 3 } },
    { 205, 214, "Bolt of Runecloth", 11, {}, "sew 51 Bolts of Runecloth (255 Runecloth): the first 11 take you to 214, keep all 51 for the 17 Belts" },
    { 214, 230, "Runecloth Belt", 17, { [14047] = 15, [14341] = 1 } },
  },
}
-- Skill above which guide-site steps are dropped (their counts were off).
T.UPTO = { Cooking = 275 }
-- Skill below which a profession uses only the steps above: the guide sites
-- are cut to start here (their Classic-era brackets were off for Forever).
T.OWN = { Leatherworking = 250, Tailoring = 230 }
-- Recipes the guides use that Alliance trainers don't teach in Forever.
T.BLOCK = { Alchemy = { ["Elixir of Greater Defense"] = true },
  -- needs 40g Refined Deeprock Salt per craft, so it's the cooldown, not a step
  Leatherworking = { ["Cured Rugged Hide"] = true } }
-- Where to get recipes the route uses (shown only if you don't know it yet).
T.WHERE = {
  ["Nature Protection Potion"] = "Logannas, Feathermoon (Feralas)",
  ["Superior Mana Potion"] = "AH, ~2.75g",
  ["Elixir of Greater Agility"] = "Artisan trainer",
  ["Major Discolored Healing Potion"] = "Artisan trainer",
  ["Wicked Leather Gauntlets"] = "pattern, Leonard Porter, Chillwind Camp (W. Plaguelands), BoP",
  ["Nightscape Pants"] = "Telonis (Darnassus) or Drakk Stonehand (Aerie Peak)",
  ["Spotted Yellowtail"] = "Gikkix, Steamwheedle Port (Tanaris)",
  ["Mightfish Steak"] = "Vivianna, Feathermoon (Feralas), 2g",
  ["Runecloth Belt"] = "Artisan trainer, Theramore; Rune Thread from Ironforge trade goods, not Theramore",
}
-- Alliance trainers: { cap you're stuck at, "where to train" }
T.TRAIN = {
  Alchemy = { { 75, "Journeyman: any city trainer" }, { 150, "Expert: Ainethil, Darnassus" },
    { 225, "Artisan: Kylanna Windwhisper, Feathermoon (Feralas)" } },
  Tailoring = { { 75, "Journeyman: Sellandus (Stormwind Mage Quarter) or Jormund Stonebrow (Ironforge, Stonebrow's Clothier)" }, { 150, "Expert: Georgio Bolero, Stormwind Mage Quarter" },
    { 225, "Artisan: Timothy Worthington, Theramore" } },
  Leatherworking = { { 75, "Journeyman: any city trainer" }, { 150, "Expert: Telonis, Darnassus (Craftsmen's Terrace)" },
    { 225, "Artisan: Drakk Stonehand, Aerie Peak (Hinterlands), level 35" } },
  ["First Aid"] = { { 225, "Artisan: Triage quest, Doctor Gustaf VanHowzen, Theramore (level 35)" } },
  Fishing = { { 225, "Artisan: Nat Pagle quest, Dustwallow Marsh" } },
}

-------------------------------------------------------------------------------
-- Cooldowns (Forever timers; the live timer is read from your window)
-------------------------------------------------------------------------------
T.COOLDOWNS = {
  { prof = "Alchemy", short = "Arcanite", recipe = "Transmute: Arcanite", skill = 275, out = 12360,
    mats = { [12359] = 1, [12363] = 1 }, hours = 47, where = "Pestlezugg, Gadgetzan (5g); needs Philosopher's Stone" },
  { prof = "Alchemy", short = "Legionite", recipe = "Transmute: Legionite", skill = 275, out = 251290,
    hours = 47, where = "Forever recipe" },
  { prof = "Tailoring", short = "Mooncloth", recipe = "Mooncloth", skill = 230, out = 14342,
    mats = { [14256] = 2 }, hours = 95, where = "Qia, Everlook (2g, BoP); make at a moonwell (Stormwind Park, by the druid trainers)" },
  { prof = "Leatherworking", short = "Salt", recipe = "Refined Deeprock Salt", skill = 250, out = 15409,
    mats = { [8150] = 1 }, hours = 71, where = "Salt Shaker (AH, ~2.5g, made by engineers); sell the Salt, or at 225 learn Cured Rugged Hide (Drakk Stonehand): 1 Rugged Hide + 1 Salt = 2 hides at a Tanning Rack" },
}

local function KnownRecipe(prof, name)
  local r = Char().recipes and Char().recipes[prof]
  if not r then return nil end -- unknown: window never opened
  for _, rec in ipairs(r.list or {}) do if rec.n == name then return rec end end
  return false
end

-- profit (copper) of one cooldown craft at AH prices, or nil
function T.CooldownProfit(cd)
  local rec = KnownRecipe(cd.prof, cd.recipe)
  local mats = (rec and rec.r) or cd.mats
  local out = (rec and rec.o) or cd.out
  if not mats or not out then return nil end
  local prices = Prices()
  local sell = Price(out, prices)
  if not sell then return nil end
  local cost = 0
  for id, q in pairs(mats) do
    local p = Price(id, prices)
    if not p then return nil end
    cost = cost + p * q
  end
  return sell * 0.95 * ((rec and rec.mk) or 1) - cost
end

-------------------------------------------------------------------------------
-- Cheapest route: every guide step is an edge; pick the cheapest recipe per
-- skill point (sticking with the current one unless another is 15% cheaper),
-- then merge points into steps.
-------------------------------------------------------------------------------
local cache, cacheT = {}, 0
function T.Invalidate() cache = {} end

local function StepCost(mats, prices)
  local c, unpriced = 0, 0
  for id, per in pairs(mats) do
    local p = Price(id, prices)
    if p then c = c + p * per else unpriced = unpriced + 1 end
  end
  return c, unpriced
end

function T.Route(prof, skill, target)
  target = target or 300
  if skill >= target then return {}, 0 end
  if time() - cacheT > 300 then cache, cacheT = {}, time() end
  local key = prof .. ":" .. skill .. ":" .. target
  if cache[key] then return cache[key][1], cache[key][2], cache[key][3] end

  local steps, prices = {}, Prices()
  local block = T.BLOCK[prof] or {}
  local own = T.OWN[prof]
  local function addSite(list, site)
    for _, st in ipairs(list or {}) do
      if site and own and st[1] < own then -- cut the part our own steps cover
        if st[2] <= own then st = nil
        else st = { own, st[2], st[3], st[4] * (st[2] - own) / (st[2] - st[1]), st[5] } end
      end
      local upto = site and T.UPTO[prof]
      if st and upto and st[2] > upto then -- cut the part our own steps cover
        if st[1] >= upto then st = nil
        else st = { st[1], upto, st[3], st[4] * (upto - st[1]) / (st[2] - st[1]), st[5] } end
      end
      if st and not block[st[3]] and st[2] > st[1] then
        local c, unp = StepCost(st[5], prices)
        local perPoint = c * st[4] / (st[2] - st[1])
        if unp > 0 then perPoint = perPoint * 1.5 + 2000 end -- prefer fully priced steps
        steps[#steps + 1] = { from = st[1], to = st[2], rec = st[3], crafts = st[4], mats = st[5],
                              per = perPoint, unp = unp, note = st[6] }
      end
    end
  end
  for _, list in pairs((ns.Guides and ns.Guides[prof]) or {}) do addSite(list, true) end
  addSite(T.EXTRA[prof])
  if #steps == 0 then return nil end

  local out, total, unpriced = {}, 0, false
  local cur
  for s = skill, target - 1 do
    local best
    for _, st in ipairs(steps) do
      if st.from <= s and s < st.to and (not best or st.per < best.per) then best = st end
    end
    if best then
      if cur and cur.step.from <= s and s < cur.step.to and cur.step.per <= best.per * 1.15 then best = cur.step end
      local craftsPt = best.crafts / (best.to - best.from)
      if cur and cur.rec == best.rec then
        cur.to, cur.crafts = s + 1, cur.crafts + craftsPt
        cur.step = best
      else
        cur = { from = s, to = s + 1, rec = best.rec, crafts = craftsPt, mats = best.mats, step = best, note = best.note }
        out[#out + 1] = cur
      end
    end
  end
  for _, seg in ipairs(out) do
    seg.crafts = math.max(1, math.ceil(seg.crafts))
    local c, unp = StepCost(seg.mats, prices)
    seg.cost, seg.unp = c * seg.crafts, unp
    total = total + seg.cost
    if unp > 0 then unpriced = true end
    seg.step = nil
  end
  cache[key] = { out, total, unpriced }
  return out, total, unpriced
end

-- Raw cloth listed by a step that sews bolts: say the bolts, and the cloth
-- that makes them (Dec 10: "Reinforced Linen Cape: 80 Linen Cloth" read as
-- cloth, but the recipe takes 40 Bolts of Linen Cloth).
local CLOTH_BOLT = { [2589] = { 2996, 2 }, [2592] = { 2997, 3 }, [4306] = { 4305, 4 }, [4338] = { 4339, 5 }, [14047] = { 14048, 5 } }
local function MatsText(seg, max)
  local parts = {}
  local boltStep = seg.rec and seg.rec:find("^Bolt of")
  for id, per in pairs(seg.mats) do
    local q = math.ceil(per * seg.crafts)
    local b = not boltStep and CLOTH_BOLT[id]
    if b then
      local nb = math.ceil(q / b[2])
      parts[#parts + 1] = { n = ItemName(b[1]) .. " (sew from " .. nb * b[2] .. " " .. ItemName(id) .. ")", q = nb, k = nb * b[2] }
    else
      parts[#parts + 1] = { n = ItemName(id), q = q, k = q }
    end
  end
  table.sort(parts, function(a, b) return a.k > b.k end)
  local t = {}
  for i = 1, math.min(#parts, max or 4) do t[#t + 1] = parts[i].q .. " " .. parts[i].n end
  return table.concat(t, ", ")
end

-------------------------------------------------------------------------------
-- Gathering: what's worth selling at your skill
-------------------------------------------------------------------------------
T.GATHER_ITEMS = {
  Skinning = { { 2318, 1 }, { 2319, 100 }, { 4234, 150 }, { 4304, 200 }, { 8169, 200 }, { 8167, 200 },
    { 8154, 200 }, { 8170, 250 }, { 8171, 250 }, { 15417, 270 } },
  Mining = { { 2770, 1 }, { 2771, 65 }, { 2772, 125 }, { 2776, 155 }, { 3858, 175 }, { 7911, 230 },
    { 10620, 245 }, { 12363, 245 } },
  Herbalism = { { 2447, 1 }, { 765, 1 }, { 785, 50 }, { 2450, 70 }, { 3820, 85 }, { 3356, 125 }, { 3357, 150 },
    { 3821, 170 }, { 3358, 185 }, { 4625, 205 }, { 8831, 210 }, { 8838, 230 }, { 8839, 235 }, { 8845, 245 },
    { 8846, 250 }, { 13464, 260 }, { 13463, 270 }, { 13465, 280 }, { 13466, 285 }, { 13467, 290 }, { 13468, 300 } },
}

local function GatherSell(prof, skill)
  local rows = {}
  for _, it in ipairs(T.GATHER_ITEMS[prof] or {}) do
    if it[2] <= skill then
      local p, spd = Price(it[1]), Rate(it[1])
      if p and (not spd or spd >= 3) then rows[#rows + 1] = { id = it[1], p = p, spd = spd } end
    end
  end
  table.sort(rows, function(a, b) return a.p > b.p end)
  local t = {}
  for i = 1, math.min(#rows, 3) do
    local r = rows[i]
    t[#t + 1] = ("%s %s%s"):format(ItemName(r.id), Short(r.p), r.spd and (GR .. (" (%d/day)"):format(r.spd) .. R0) or "")
  end
  return #t > 0 and table.concat(t, " · ") or nil
end

-------------------------------------------------------------------------------
-- Crafting: your known recipes that make money now
-------------------------------------------------------------------------------
local CD_RECIPE = {}
for _, cd in ipairs(T.COOLDOWNS) do CD_RECIPE[cd.recipe] = true end

function T.CraftSell(prof, n)
  local data = Char().recipes and Char().recipes[prof]
  if not data then return nil end
  local prices, rows = Prices(), {}
  for _, rec in ipairs(data.list or {}) do
    if rec.o and not CD_RECIPE[rec.n] then
      local sell, spd = Price(rec.o, prices), Rate(rec.o)
      if sell and (not spd or spd >= 1) then
        local cost, ok = 0, true
        for id, q in pairs(rec.r) do
          local p = Price(id, prices)
          if p then cost = cost + p * q else ok = false break end
        end
        local profit = ok and (sell * 0.95 * (rec.mk or 1) - cost)
        if profit and profit >= 2000 and profit >= cost * 0.2 then
          rows[#rows + 1] = { n = rec.n, profit = profit, spd = spd, score = profit * math.min(spd or 2, 20) }
        end
      end
    end
  end
  table.sort(rows, function(a, b) return a.score > b.score end)
  local t = {}
  for i = 1, math.min(#rows, n or 3) do
    local r = rows[i]
    t[#t + 1] = ("%s %s+%s%s%s"):format(r.n, G, Short(r.profit), R0, r.spd and (GR .. (" %d/day"):format(r.spd) .. R0) or "")
  end
  return #t > 0 and table.concat(t, " · ") or nil
end

-------------------------------------------------------------------------------
-- Cards
-------------------------------------------------------------------------------
local function Ago(secs)
  if secs >= 3600 then return ("%dh"):format(math.ceil(secs / 3600)) end
  return ("%dm"):format(math.max(1, math.ceil(secs / 60)))
end

local function CooldownLines(prof, skill)
  local bits, unknown = {}, false
  local cds = Char().cooldowns or {}
  for _, cd in ipairs(T.COOLDOWNS) do
    if cd.prof == prof and skill >= cd.skill - 25 then
      local profit = T.CooldownProfit(cd)
      local pt = profit and ((profit >= 0 and G .. "+" or "|cffff6060") .. Short(profit) .. R0) or (GR .. "unpriced" .. R0)
      local known = KnownRecipe(prof, cd.recipe)
      local state
      if skill < cd.skill then state = ("at %d"):format(cd.skill)
      elseif known == false then state = "learn: " .. cd.where
      else
        local at = cds[cd.recipe]
        if at == nil then state = GR .. "?" .. R0; unknown = true
        elseif at <= time() then state = G .. "READY" .. R0
        else state = Ago(at - time()) end
      end
      bits[#bits + 1] = ("%s %s · %s"):format(W .. cd.short .. R0, state, pt)
    end
  end
  if #bits == 0 then return nil end
  return table.concat(bits, "   ") .. ((unknown and (Char().recipes or {})[prof]) and (GR .. "\n   open " .. prof .. " once to read the timers" .. R0) or "")
end

local function TrainLine(prof, p)
  local skill, max = p.skill or 0, p.max or 0
  if max >= 300 or skill < max - 10 then return nil end
  if UnitFactionGroup and UnitFactionGroup("player") ~= "Alliance" then return "|cffff6060Train next rank|r" end
  for _, t in ipairs(T.TRAIN[prof] or {}) do
    if t[1] == max then return ("|cffff6060Train:|r %s"):format(t[2]) end
  end
  return "|cffff6060At your cap: train the next rank.|r"
end

-- Next leveling step(s), one line each.
local function NextLines(prof, skill, target, lines)
  local route, total, unp = T.Route(prof, skill, target)
  if route and route[1] then
    local s1 = route[1]
    local learn = ""
    if KnownRecipe(prof, s1.rec) == false and T.WHERE[s1.rec] then learn = GR .. " (learn: " .. T.WHERE[s1.rec] .. ")" .. R0 end
    lines[#lines + 1] = ("%sNext|r %d-%d %s x%d · %s%s"):format(G, s1.from, s1.to, s1.rec, s1.crafts, Short(s1.cost), learn)
    lines[#lines + 1] = GR .. "   " .. (s1.note or ("needs " .. MatsText(s1))) .. R0
    local s2 = route[2]
    local tail = ("to %d ~%s%s"):format(target, Short(total), unp and "+" or "")
    if s2 then
      lines[#lines + 1] = ("%sThen|r %d-%d %s x%d   %s"):format(Y, s2.from, s2.to, s2.rec, s2.crafts, GR .. tail .. R0)
    else
      lines[#lines + 1] = GR .. "   " .. tail .. R0
    end
    return true
  end
  local g = ns.Routes and ns.Routes.GATHER and ns.Routes.GATHER[prof]
  for _, st in ipairs(g or {}) do
    if skill < st[2] then
      lines[#lines + 1] = ("%sNext|r %s"):format(G, st[3])
      return true
    end
  end
end

-- One card per profession you have: { title, body }
function T.Card(prof, p)
  local skill = p.skill or 0
  local lines = {}
  local tl = TrainLine(prof, p)
  if tl then lines[#lines + 1] = tl end
  -- a profession leveled for a cooldown shows the route to that skill first
  local goal = (T.OWN[prof] and skill < T.OWN[prof]) and T.OWN[prof] or 300
  if skill < 300 and NextLines(prof, skill, goal, lines) then
    lines[#lines + 1] = GR .. "   all steps + shopping list: Full guide button, or /askah route" .. R0
  end
  local cd = CooldownLines(prof, skill)
  if cd then lines[#lines + 1] = Y .. "Cooldown|r " .. cd end
  local sell = T.GATHER_ITEMS[prof] and GatherSell(prof, skill) or T.CraftSell(prof, 3)
  if sell then lines[#lines + 1] = Y .. "Sell|r " .. sell
  elseif not T.GATHER_ITEMS[prof] and not (Char().recipes or {})[prof] and ns.Guides and ns.Guides[prof] then
    lines[#lines + 1] = GR .. "Open your " .. prof .. " window once for timers and craft-and-sell picks." .. R0
  end
  if #lines == 0 then lines[1] = skill >= 300 and "Maxed." or "Nothing to add." end
  local title = ("%s %d/%d"):format(prof, skill, p.max or 0)
  return title, table.concat(lines, "\n")
end

-- Free primary slot: what a cooldown profession pays back, cheapest first.
function T.FreeSlot()
  local profs = Char().professions or {}
  local n = 0
  for name in pairs(profs) do if T.PRIMARY[name] then n = n + 1 end end
  local plan = Char().plan or {}
  local full = n >= 2
  if full and not next(plan) then return nil end
  local rows = {}
  for _, cd in ipairs(T.COOLDOWNS) do
    if not profs[cd.prof] and cd.out ~= 251290 and (not full or plan[cd.prof]) then
      local profit = T.CooldownProfit(cd)
      local _, cost, unp = T.Route(cd.prof, 1, cd.skill)
      if profit and profit > 0 and cost then
        local perDay = profit * 24 / cd.hours
        rows[#rows + 1] = { cd = cd, perDay = perDay, cost = cost, unp = unp, days = cost / perDay,
                            planned = plan[cd.prof] ~= nil }
      end
    end
  end
  table.sort(rows, function(a, b)
    if a.planned ~= b.planned then return a.planned end
    return a.days < b.days
  end)
  local lines = {}
  for i = 1, math.min(#rows, 3) do
    local r = rows[i]
    lines[#lines + 1] = ("%s%s|r to %d (%s) · ~%s to level · %s+%s/day|r%s"):format(r.planned and G or W, r.cd.prof,
      r.cd.skill, r.cd.short, Short(r.cost) .. (r.unp and "+" or ""), G, Short(r.perDay), r.planned and (GR .. " planned" .. R0) or "")
    if i == 1 then
      local route = T.Route(r.cd.prof, 1, r.cd.skill)
      if route and route[1] then
        lines[#lines + 1] = GR .. ("   start: %s x%d, %s"):format(route[1].rec, route[1].crafts, MatsText(route[1], 2)) .. R0
      end
      local keep = r.planned and T.KeepText(r.cd.prof, r.cd.skill)
      if keep then lines[#lines + 1] = GR .. "   keep: " .. keep .. R0 end
    end
  end
  if #lines == 0 then return nil end
  if full then return "Planned (drop one to start)", table.concat(lines, "\n") end
  return ("%d free profession slot%s"):format(2 - n, n == 0 and "s" or ""), table.concat(lines, "\n")
end

-- Gathered items (leather, hides, ore, herbs) the route to target uses,
-- biggest first: what to stop selling before you switch.
local GATHERED = {}
for _, list in pairs(T.GATHER_ITEMS) do for _, it in ipairs(list) do GATHERED[it[1]] = true end end
for _, id in ipairs({ 783, 4232, 4235, 2934, 4231, 4233, 4236 }) do GATHERED[id] = true end -- hides, scraps, cured
function T.KeepText(prof, target)
  local route = T.Route(prof, 1, target)
  if not route then return nil end
  local need = {}
  for _, seg in ipairs(route) do
    for id, per in pairs(seg.mats) do
      if GATHERED[id] then need[id] = (need[id] or 0) + per * seg.crafts end
    end
  end
  local rows = {}
  for id, q in pairs(need) do rows[#rows + 1] = { id = id, q = math.ceil(q) } end
  table.sort(rows, function(a, b) return a.q > b.q end)
  local t = {}
  for i = 1, math.min(#rows, 5) do t[#t + 1] = rows[i].q .. " " .. ItemName(rows[i].id) end
  return #t > 0 and table.concat(t, ", ") or nil
end

-- One-time plan seed (Dec 9): the warrior keeps Alchemy and swaps Skinning
-- for Tailoring (Mooncloth); Leatherworking (Salt Shaker) is no longer planned.
local function SeedPlan()
  local c = Char()
  if c.planSeed == 3 then return end
  c.planSeed = 3
  local profs = c.professions or {}
  if not profs.Tailoring then
    c.plan = c.plan or {}
    c.plan.Leatherworking = nil
    c.plan.Tailoring = true
  end
end

-- Seed at login too, so tooltips and the plan are right without opening the Guide tab.
do
  local ev = CreateFrame and CreateFrame("Frame")
  if ev then
    ev:RegisterEvent("PLAYER_LOGIN")
    ev:SetScript("OnEvent", function() pcall(SeedPlan) end)
  end
end

-- Adds the Professions block to the Guide tab (Knowledge.lua's Add).
function T.AddEntries(Add)
  pcall(SeedPlan)
  local profs = Char().professions or {}
  local order = {}
  for name in pairs(profs) do order[#order + 1] = name end
  -- primaries first, then by name
  table.sort(order, function(a, b)
    local pa, pb = T.PRIMARY[a] and 1 or 0, T.PRIMARY[b] and 1 or 0
    if pa ~= pb then return pa > pb end
    return a < b
  end)
  local topic = "Professions"
  local maxedSecondary = {}
  for _, name in ipairs(order) do
    local p = profs[name]
    local title, body = T.Card(name, p)
    if body == "Maxed." or body == "Nothing to add." then
      maxedSecondary[#maxedSecondary + 1] = title
    else
      Add(topic, title, body, "profession skill cooldown craft sell " .. name:lower())
    end
  end
  local ft, fb = T.FreeSlot()
  if ft then Add(topic, ft, fb, "profession free slot cooldown plan") end
  if #maxedSecondary > 0 then Add(topic, "Done", GR .. table.concat(maxedSecondary, ", ") .. R0, "profession maxed") end
  if #order == 0 then Add(topic, "No professions found", "Open your Skills tab (K) once.", "profession") end
end

-- /askah plan <profession> | clear: marks a profession you mean to take.
function T.Plan(arg)
  arg = strtrim(arg or "")
  local c = Char()
  c.plan = c.plan or {}
  if arg == "" then
    local t = {}
    for k in pairs(c.plan) do t[#t + 1] = k end
    return #t > 0 and ("planned: " .. table.concat(t, ", ")) or "nothing planned. /askah plan tailoring"
  end
  if arg:lower() == "clear" then c.plan = {} return "plan cleared." end
  for name in pairs(ns.Prof and ns.Prof.PROFS or {}) do
    if name:lower() == arg:lower() then
      c.plan[name] = true
      if ns.RefreshWindow then ns.RefreshWindow() end
      return name .. " planned. It shows first under free slots."
    end
  end
  return "unknown profession \"" .. arg .. "\"."
end
