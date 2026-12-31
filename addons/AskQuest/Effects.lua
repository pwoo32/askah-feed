-- Effects.lua
-- Gives gear effects a value, not just plain stats: "Chance on hit:", "Equip:",
-- "Use:" and set bonuses. Each effect becomes stat points for your spec:
--   procs that deal damage   -> PDPS  (extra damage per second, counts like weapon DPS)
--   heals, drains, absorbs   -> HPS   (health per second, counts like Stamina)
--   stuns, slows, enemy-miss -> MIT   (% less damage taken, counts like Dodge)
--   stat or armor buffs      -> that stat, times how often it's up
--   attack speed / extra attacks -> WDPS (extra white swings: damage, threat
--                                     and rage, so they count like weapon DPS)
--   proc damage                  -> PDPS (threat, but no rage)
--   stuns and slows on the mob   -> MIT; fear, knockback and root count as 0
--     for a tank (a feared mob runs off and pulls more)
--   weapon skill ("Increased Swords +1") -> about 1 Expertise per point
-- How often a proc fires (WoW: Forever): weapon procs are 1 per minute scaled
-- by weapon speed (chance per hit = speed / 60, the Crusader rule), and they
-- also roll on instant attacks. "X% chance" effects use your swings per
-- minute, "when struck" effects use about 24 hits taken per minute (tanking
-- 1-2 mobs). On-use effects count for their duration / cooldown, times 0.8
-- because you won't press them on cooldown every time.
-- This file is the same in AskAH and AskQuest.
local _, ns = ...
local E = {}
ns.Effects = E

local HITS_TAKEN_PM = 24      -- melee hits you take per minute while tanking
-- Instant attacks per minute (procs roll on them too), by the spec being scored:
-- Prot: Revenge, Sunder, Shield Slam, Thunder Clap (8). Arms: Mortal Strike,
-- Slam, Overpower, Execute, Sweeping Strikes hits (20). Fury: Bloodthirst,
-- Whirlwind, Execute, Hamstring (18). Rough counts, not sims (Dec 16 2026).
-- (Warlocks never melee, so weapon procs count nothing for them: see AddText.)
local INSTANTS = { PROT = 8, ARMS = 20, FURY = 18, FURY_PVP = 18 }
local USE_FACTOR = 0.8
local PCT_TO_RATING = { HIT = 10, CRIT = 14, DODGE = 12, PARRY = 15, BLOCK = 5 } -- Forever item ratings per 1%

local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, f2, g, h, i, j, k, l, m, n = pcall(f, ...)
  if ok then return a, b, c, d, e, f2, g, h, i, j, k, l, m, n end
end

-- The spec being scored: E.scoringSpec while a tooltip scores your other
-- spec, else your active talents; if talents can't be read, a two-hander
-- with an empty off-hand counts as Arms, anything else as Prot.
local function InstantsPM()
  local spec = E.scoringSpec
  if not spec and E.ActiveSpec then
    local ok, s = pcall(E.ActiveSpec)
    if ok then spec = s end
  end
  if spec and INSTANTS[spec] then return INSTANTS[spec] end
  if GetInventoryItemLink and not GetInventoryItemLink("player", 17) then
    local link = GetInventoryItemLink("player", 16)
    local loc = link and GetItemInfoInstant and select(4, try(GetItemInfoInstant, link))
    if loc == "INVTYPE_2HWEAPON" then return INSTANTS.ARMS end
  end
  return INSTANTS.PROT
end

-------------------------------------------------------------------------------
-- One class, one set of numbers (0.21.0). Warriors get warrior specs, warlocks
-- get warlock specs; a spec saved on another character is ignored.
-------------------------------------------------------------------------------
local CLASS_SPECS = {
  WARRIOR = { PROT = true, ARMS = true, FURY = true, FURY_PVP = true },
  WARLOCK = { AFFLICTION = true, DEMONOLOGY = true, DESTRUCTION = true },
  ROGUE = { ROGUE = true }, HUNTER = { HUNTER = true }, MAGE = { CASTER = true },
  PRIEST = { CASTER = true, HEALER = true },
  PALADIN = { HYBRID = true, HEALER = true, CASTER = true },
  SHAMAN = { HYBRID = true, HEALER = true, CASTER = true },
  DRUID = { HYBRID = true, HEALER = true, CASTER = true },
}
function E.Class()
  local _, c = UnitClass("player")
  return c
end
function E.SpecOK(spec)
  local t = CLASS_SPECS[E.Class() or ""]
  return (t and spec and t[spec]) or false
end
-- Stats the class can't use, left out of the "+5 X, -3 Y" line.
local HIDE = {
  WARLOCK = { STR = true, AGI = true, AP = true, RAP = true, BLOCKVALUE = true, BLOCK = true, DODGE = true, PARRY = true,
              DEFENSE = true, EXP = true, PDPS = true, WDPS = true, MIT = true, THREAT = true, HEAL = true },
  WARRIOR = { INT = true, SP = true, HEAL = true, MP5 = true },
}
function E.HideStat(key)
  local h = HIDE[E.Class() or ""]
  return h and h[key] or false
end

-- Warlock weights, 1 Spell Power = 1. 10 hit rating = 1%, 14 crit rating = 1%.
--   Under 58: Timesaver's Forever warlock leveling weights (Dec 1 2026): 1% hit 12,
--     1% crit 7, wand DPS 2, Int 0.4, Spirit 0.3, Stamina 0.3, MP5 1. Warcraft Tavern
--     has the same order. From 30 Drain Life beats the wand, so wand DPS drops to 0.3.
--     Fire share under 58 is a judgment: Immolate early, then only on tough mobs.
--   58+: WoWSims Forever (commit b13a5478e, Dec 30 2026), pre-raid gear, level 63
--     boss, raid buffs, 2000 iterations. Affliction 35/11/5 with Wrack, Demonology
--     Shadow, Destruction Fire. The sim gives Stamina 0; 0.15 is a judgment so that
--     health breaks ties.
--   PvP mode: no sim or published numbers exist. These follow the guides' stat order
--     (Affliction: damage, Stamina, Int, Spirit, hit, crit; Soul Link: Stamina first).
local WLW = {
  LEVEL = { SP = 1, SHADOW = 1, FIRE = 0.15, HIT = 1.2, CRIT = 0.5, HASTE = 0.3, INT = 0.4, SPI = 0.3, STA = 0.3, MP5 = 1, PIERCE = 0.2 },
  AFFLICTION = { SP = 1, SHADOW = 1, FIRE = 0, HIT = 0.73, CRIT = 0.76, HASTE = 0.34, INT = 0.36, SPI = 0.04, MP5 = 0.28, PIERCE = 0.35, STA = 0.15 },
  DEMONOLOGY = { SP = 1, SHADOW = 0.91, FIRE = 0.09, HIT = 1.35, CRIT = 0.71, HASTE = 1.06, INT = 0.41, SPI = 0.26, MP5 = 0.42, PIERCE = 1.41, STA = 0.15 },
  DESTRUCTION = { SP = 1, SHADOW = 0.34, FIRE = 0.66, HIT = 1.02, CRIT = 0.70, HASTE = 1.08, INT = 0.32, SPI = 0.20, MP5 = 0.30, PIERCE = 2.72, STA = 0.15 },
  PVP = { SP = 1, SHADOW = 1, FIRE = 0, STA = 0.7, INT = 0.45, SPI = 0.35, HIT = 0.3, CRIT = 0.25, HASTE = 0.2, MP5 = 0.4, PIERCE = 0.3 },
}
E.WARLOCK_NAMES = { AFFLICTION = "Affliction", DEMONOLOGY = "Demonology", DESTRUCTION = "Destruction" }
local wlCache = {}
-- Spell hit % from gear (rating), or nil when it can't be read.
local function GearSpellHit()
  if not (GetCombatRatingBonus and CR_HIT_SPELL) then return nil end
  local v = try(GetCombatRatingBonus, CR_HIT_SPELL)
  if type(v) ~= "number" or (issecretvalue and issecretvalue(v)) then return nil end
  return v
end
function E.WarlockWeights(spec, pvp)
  local level = UnitLevel("player") or 1
  if issecretvalue and issecretvalue(level) then level = 60 end
  local hit = GearSpellHit()
  -- Misses to remove: 17% on a boss, about 6% on mobs up to 2 levels above you.
  -- Affliction's Suppression gives 5% (points 15-18 while leveling).
  local need = level >= 58 and 17 or 6
  if spec == "AFFLICTION" then need = need - (level >= 58 and 5 or math.max(0, math.min(4, level - 14))) end
  local capped = hit and hit >= need + 1 or false -- 1% spare, so taking a hit piece off isn't free
  pvp = pvp and level >= 50 or false
  local key = table.concat({ spec, level, tostring(pvp), tostring(capped) }, ":")
  if wlCache[key] then return wlCache[key] end
  local base = pvp and WLW.PVP or (level >= 58 and WLW[spec]) or WLW.LEVEL
  local w = {}
  for k, v in pairs(base) do w[k] = v end
  if base ~= WLW[spec] then
    if spec == "DEMONOLOGY" then w.SHADOW, w.FIRE = 0.9, 0.1
    elseif spec == "DESTRUCTION" then w.SHADOW, w.FIRE = 0.3, 0.7
    elseif base == WLW.LEVEL and level < 10 then w.FIRE = 0.5 end
  end
  if pvp and spec == "DEMONOLOGY" then w.STA = 1.2 end -- Soul Link: Stamina first
  if capped and not pvp then w.HIT = 0.05 end
  w.ARMOR = 0.005
  w.DPS, w.PDPS, w.WDPS, w.MIT, w.THREAT, w.RES = 0, 0, 0, 0, 0, 0.03
  w.RDPS = level < 30 and 2 or (level < 58 and 0.3 or 0.05) -- wand damage
  wlCache[key] = w
  return w
end
-- One line saying where a warlock score comes from (Shift detail).
function E.WarlockNote(spec, pvp)
  local level = UnitLevel("player") or 1
  local name = E.WARLOCK_NAMES[spec] or "Warlock"
  if pvp and level >= 50 then return name .. " PvP: guides' stat order, no tested numbers exist." end
  if level >= 58 then return name .. " weights: WoWSims Forever, Dec 30, pre-raid gear." end
  return ("%s leveling weights: Timesaver (Dec 1). Wand damage counts %s."):format(name, level < 30 and "most until 30" or "little from 30")
end
-- What a warlock doesn't use from an item: melee damage and weapon speed.
function E.ClassStats(s, link)
  if E.Class() ~= "WARLOCK" or not s.DPS then return s end
  local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local loc = link and inst and select(4, try(inst, link))
  if not loc then
    local B = AskAHBlizzAPI
    local it = link and B and B.Item and B.Item(tonumber(link:match("item:(%d+)")))
    loc = it and it.equipLoc
  end
  if loc and loc ~= "INVTYPE_RANGEDRIGHT" and loc ~= "INVTYPE_RANGED" then s.DPS = nil end
  return s
end
-- Spell stats in item text: "+18 Spell Power", "Increases damage done by Shadow
-- spells and effects by up to 14", "Restores 5 mana per 5 sec".
local SCHOOL = { shadow = "SHADOW", fire = "FIRE" }
local function SpellText(t, buff)
  local school
  if not t:find("resist") and not t:find("chance") then
    for word, key in pairs(SCHOOL) do
      -- "+21 Shadow Spell Damage" / "+21 Shadow Power" (random suffixes "of Shadow Wrath"),
      -- "+21 Damage Done by Shadow Spells", "Increases Shadow spell power by 21"
      local x = t:match("damage done by " .. word .. " spells and effects by up to (%d+)") or t:match("%+(%d+) damage done by " .. word)
        or t:match("%+(%d+) " .. word .. " %a") or t:match(word .. " wrath %+(%d+)")
        or t:match(word .. " spell damage by[%a ]- (%d+)") or t:match(word .. " spell power by[%a ]- (%d+)") or t:match(word .. " damage by[%a ]- (%d+)")
      if x then buff[key] = (buff[key] or 0) + tonumber(x); school = true end
    end
  end
  local n = not school and (t:match("damage and healing done by magical spells and effects by up to (%d+)")
    or t:match("spell power by up to (%d+)") or t:match("spell power by (%d+)") or t:match("%+(%d+) spell power")
    or t:match("%+(%d+) damage and healing spells") or t:match("%+(%d+) spell damage"))
  if n then buff.SP = (buff.SP or 0) + tonumber(n) end
  local mp5 = t:match("(%d+) mana per 5 sec") or t:match("(%d+) mana every 5 sec")
  if mp5 then buff.MP5 = (buff.MP5 or 0) + tonumber(mp5) end
end

-------------------------------------------------------------------------------
-- Tooltip text of an item, cached
-------------------------------------------------------------------------------
local cache, scan = {}, nil
local function Lines(link)
  if not link then return {} end
  local c = cache[link]
  if c then return c end
  local out = {}
  if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
    local data = try(C_TooltipInfo.GetHyperlink, link)
    if data and data.lines then
      for _, l in ipairs(data.lines) do
        if l.leftText then out[#out + 1] = l.leftText end
        if l.rightText then out[#out + 1] = l.rightText end
      end
    end
  end
  if #out == 0 and CreateFrame then
    if not scan then
      scan = CreateFrame("GameTooltip", "AskEffectsScanTT" .. tostring(math.random(1e6)), nil, "GameTooltipTemplate")
    end
    scan:SetOwner(WorldFrame, "ANCHOR_NONE")
    scan:ClearLines()
    try(scan.SetHyperlink, scan, link)
    local name = scan:GetName()
    for i = 1, scan:NumLines() do
      for _, side in ipairs({ "Left", "Right" }) do
        local fs = _G[name .. "Text" .. side .. i]
        local t = fs and fs:GetText()
        if t and t ~= "" then out[#out + 1] = t end
      end
    end
    scan:Hide()
  end
  if #out > 1 then cache[link] = out end -- name only = not loaded yet, try again later
  return out
end
E.Lines = Lines

local function Clean(t) return (t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

-------------------------------------------------------------------------------
-- Parse one effect's text into stat points
-------------------------------------------------------------------------------
local STATWORDS = {
  { "attack power", "AP" }, { "strength", "STR" }, { "agility", "AGI" }, { "stamina", "STA" },
  { "armor", "ARMOR" }, { "defense", "DEFENSE" }, { "block value", "BLOCKVALUE" },
  { "intellect", "INT" }, { "spirit", "SPI" },
}

local function Num(s) return tonumber(s) end

local function Seconds(t)
  local n = tonumber(t:match("for (%d+%.?%d*) sec") or t:match("lasts (%d+%.?%d*) sec") or t:match("over (%d+%.?%d*) sec"))
  if n then return n end
  n = tonumber(t:match("for (%d+%.?%d*) min") or t:match("lasts (%d+%.?%d*) min"))
  return n and n * 60 or nil
end

local function Cooldown(t)
  local n, unit = t:match("%((%d+%.?%d*) (%a+) cooldown%)")
  n = tonumber(n)
  if not n then
    n, unit = t:match("(%d+%.?%d*) (%a+) cooldown")
    n = tonumber(n)
  end
  if not n then return nil end
  if unit:find("^min") then n = n * 60 elseif unit:find("^hour") then n = n * 3600 end
  return n
end

-- How much one firing does. Returns a table of stat -> amount per firing for
-- instant effects, plus { buff = {stat=amt}, dur = seconds } for timed ones.
local function Effect(t, ctx)
  local inst, buff = {}, {}
  local dur = Seconds(t)
  -- damage: "X to Y (school) damage", "for X (school) damage", "deals X"
  local a, b = t:match("(%d+) to (%d+) %a* ?damage")
  if not a then a, b = t:match("(%d+) to (%d+) damage") end
  local dmg = a and (Num(a) + Num(b)) / 2
  if not dmg then
    local x = t:match("drains? (%d+) health") or t:match("for (%d+) %a* ?damage") or t:match("for (%d+) damage") or t:match("deals? (%d+) %a* ?damage")
      or t:match("inflicts? (%d+) %a* ?damage") or t:match("(%d+) %a+ damage")
    dmg = tonumber(x)
  end
  -- damage over time: "7 Physical damage every 2 sec for 20 sec" = 70 total
  local tick, every = t:match("(%d+) %a* ?damage every (%d+%.?%d*) sec")
  if tick and dur then dmg = Num(tick) * dur / Num(every) end
  if dmg and not t:find("absorb") and not t:find("damage taken") and not t:find("damage done") then
    inst.DMG = dmg
  end
  -- heals / drains
  local spellish = t:find("healing done") or t:find("spells") or t:find("healing spells")
  local heal = not spellish and t:match("heals? [%a ]-(%d+) to (%d+)")
  if spellish then heal = nil
  elseif heal then
    local h1, h2 = t:match("heals? [%a ]-(%d+) to (%d+)")
    heal = (Num(h1) + Num(h2)) / 2
  else
    heal = tonumber(t:match("heals? [%a ]-for (%d+)") or t:match("restores? (%d+) health") or t:match("heals? [%a ]-(%d+)"))
  end
  if t:find("drain") and inst.DMG then heal = heal or inst.DMG end
  if heal and not t:find("every 5 sec") then inst.HEAL = heal end
  local hp5 = t:match("restores? (%d+) health every 5 sec")
  if hp5 then inst.HP5 = Num(hp5) end
  local absorb = t:match("absorbs? (%d+)")
  if absorb then inst.ABSORB = Num(absorb) end
  -- attack speed, extra attacks
  local haste = t:match("attack speed by (%d+)%%")
  if haste and not t:find("target") and not t:find("enemy") and not t:find("its ") then buff.HASTE = Num(haste) end
  local extra = t:match("(%d+) extra attacks?") or (t:find("an extra attack") and "1") or (t:find("one extra attack") and "1")
  if extra then inst.EXTRA = Num(extra) end
  -- target debuffs that lower damage you take
  -- only effects that stop the mob hitting you while it stays on you
  local stun = (t:find("stun") or t:find("incapacitat")) and not t:find("stun resist")
  if stun then inst.CC = dur or 2 end
  local slow = t:match("attack speed[%a ]-reduced by (%d+)%%") or t:match("reduces? [%a' ]-attack speed by (%d+)%%")
    or t:match("slow[%a ]-attack[%a ]-by (%d+)%%")
  if slow then inst.SLOW = { Num(slow), dur or 10 } end
  -- mob's attack power lowered: "reduces the target's attack power by 100"
  local apdown = t:match("reduces? [%a' ]-attack power by (%d+)") or t:match("lowers? [%a' ]-attack power by (%d+)")
  if apdown and (t:find("target") or t:find("enem") or t:find("its ")) then inst.APDOWN = { Num(apdown), dur or 10 } end
  -- weapon skill: "Increased Swords +1", "+2 Axe skill". Forever keeps weapon
  -- skill but gear gives far less of it; each point lowers miss, dodge and
  -- parry a little, about what 1 Expertise does.
  local wsk = t:match("increased [%a%- ]-%+(%d+)") or t:match("%+(%d+) [%a%- ]-skill")
  if wsk and (t:find("sword") or t:find("axe") or t:find("mace") or t:find("dagger") or t:find("fist") or t:find("polearm") or t:find("staves")) then
    buff.EXP = (buff.EXP or 0) + Num(wsk)
  end
  local arpen = t:match("reduces? [%a' ]-armor by (%d+)") or t:match("lowers? [%a' ]-armor by (%d+)")
  if arpen then inst.ARPEN = { Num(arpen), dur or 20 } end
  -- stat buffs on you
  for _, sw in ipairs(STATWORDS) do
    local n = t:match("increases? your " .. sw[1] .. " by (%d+)") or t:match("increases? " .. sw[1] .. " by (%d+)")
      or t:match("increasing your " .. sw[1] .. " by (%d+)") or t:match("%+(%d+) " .. sw[1]) or t:match(sw[1] .. " increased by (%d+)") or t:match(sw[1] .. " %+(%d+)")
    if n and not (sw[2] == "ARMOR" and (t:find("reduc") or t:find("lower"))) then buff[sw[2]] = (buff[sw[2]] or 0) + Num(n) end
  end
  -- Forever rating wording: "Increases your hit rating by 10", "Improves
  -- expertise rating by 5", "defense rating by 7"
  for word, key in pairs({ hit = "HIT", ["critical strike"] = "CRIT", crit = "CRIT", dodge = "DODGE",
                           parry = "PARRY", block = "BLOCK", defense = "DEFENSE", expertise = "EXP",
                           haste = "HASTE_RATING" }) do
    local n = t:match(word .. " rating by (%d+)")
    if n then buff[key] = (buff[key] or 0) + Num(n) end
  end
  for word, key in pairs({ ["chance to block"] = "BLOCK", ["chance to dodge"] = "DODGE", ["chance to parry"] = "PARRY",
                           ["chance to hit"] = "HIT", ["a critical strike"] = "CRIT" }) do
    local n = t:match(word .. "[%a ]-by (%d+%.?%d*)%%")
    if n then buff[key] = (buff[key] or 0) + Num(n) * PCT_TO_RATING[key] end
  end
  -- Forever's unnamed expertise: "reduces the chance your attacks are dodged
  -- or parried by 1%" (10 Expertise rating = 1%)
  if (t:find("dodged") or t:find("parried")) and not t:find("enem") then
    local x = t:match("by (%d+%.?%d*)%%")
    if x then buff.EXP = (buff.EXP or 0) + Num(x) * 10
    else x = t:match("by (%d+)"); if x then buff.EXP = (buff.EXP or 0) + Num(x) end end
  end
  local bv = t:match("block value of your shield by (%d+)")
  if bv then buff.BLOCKVALUE = (buff.BLOCKVALUE or 0) + Num(bv) end
  local thr = t:match("threat[%a ]-by (%d+)%%")
  if thr and not t:find("reduc") then buff.THREAT = Num(thr) end
  if E.Class() == "WARLOCK" then SpellText(t, buff) end
  return inst, buff, dur
end

-- Add the value of the effects (stat points, times how often they're up) into s.
local function Apply(s, inst, buff, uptime, perMin, ctx, isEquip)
  if inst.DMG then s.PDPS = (s.PDPS or 0) + inst.DMG * perMin / 60 end
  if inst.HEAL then s.HPS = (s.HPS or 0) + inst.HEAL * perMin / 60 end
  if inst.ABSORB then s.HPS = (s.HPS or 0) + inst.ABSORB * math.min(perMin, 1) / 60 end
  if inst.HP5 then s.HPS = (s.HPS or 0) + inst.HP5 / 5 end
  if inst.EXTRA then
    s.WDPS = (s.WDPS or 0) + inst.EXTRA * ctx.wdps * ctx.wspeed * perMin / 60
  end
  if inst.CC then s.MIT = (s.MIT or 0) + math.min(1, inst.CC * perMin / 60) * 100 * 0.5 end -- one of ~2 mobs
  if inst.SLOW then
    local up = math.min(1, inst.SLOW[2] * perMin / 60)
    s.MIT = (s.MIT or 0) + inst.SLOW[1] * up * 0.5
  end
  if inst.APDOWN then
    -- 14 mob AP = 1 mob DPS; a same-level mob hits for about (level + 1) DPS
    local up = math.min(1, inst.APDOWN[2] * perMin / 60)
    local lvl = (UnitLevel and UnitLevel("player")) or 30
    s.MIT = (s.MIT or 0) + math.min(50, inst.APDOWN[1] / 14 / (lvl + 1) * 100) * up * 0.5
  end
  if inst.ARPEN then
    local up = math.min(1, inst.ARPEN[2] * perMin / 60)
    -- ~1.5% more physical damage per 100 armor removed at mid levels
    s.PDPS = (s.PDPS or 0) + ctx.wdps * inst.ARPEN[1] / 100 * 0.015 * up
  end
  for bk, v in pairs(buff) do
    -- HASTE is attack speed %; HASTE_RATING is haste rating, scored as HASTE
    local k = (bk == "HASTE_RATING") and "HASTE" or bk
    if bk == "HASTE" then
      s.WDPS = (s.WDPS or 0) + ctx.wdps * v / 100 * uptime
    else
      -- plain Equip stats already read by the game are not added twice
      if isEquip and (s[k] or 0) > 0 then
        -- already in the item's stats. Items from Classic data store "1% crit"
        -- as 1, not Forever's 14 rating: keep the bigger reading.
        if v * uptime > s[k] then s[k] = v * uptime end
      else
        s[k] = (s[k] or 0) + v * uptime
        -- procs and on-use buffs are also kept under X_ so a Pawn scale
        -- (which can't value them) can have them added back
        if uptime < 1 then s["X_" .. k] = (s["X_" .. k] or 0) + v * uptime end
      end
    end
  end
end

-- One line of text (Equip / Chance on hit / Use / Set): what it adds to s.
function E.AddText(s, text, ctx, kind)
  local t = Clean(text):lower()
  kind = kind or (t:find("^use:") and "use") or (t:find("chance on") and "proc") or "equip"
  local inst, buff, dur = Effect(t, ctx)
  if not next(inst) and not next(buff) then return false end
  local perMin, uptime
  local pct = tonumber(t:match("(%d+%.?%d*)%% chance"))
  local struck = t:find("when struck") or t:find("when hit") or t:find("when you are hit")
  if E.Class() == "WARLOCK" and (kind == "proc" or pct) and not struck and not t:find("spell") then return false end
  if kind == "use" then
    local cd = Cooldown(t) or 120
    perMin = 60 / cd * USE_FACTOR
    uptime = math.min(1, (dur or 0) / cd) * USE_FACTOR
  elseif kind == "proc" or pct or struck then
    if struck then perMin = (pct and pct / 100 or 1) * HITS_TAKEN_PM
    elseif pct and E.Class() == "WARLOCK" then perMin = pct / 100 * 20 -- about 20 casts a minute
    elseif pct then perMin = pct / 100 * (60 / ctx.wspeed + InstantsPM())
    else perMin = (ctx.wspeed / 60) * (60 / ctx.wspeed + InstantsPM()) end -- 1 PPM, rolls on instants too
    uptime = dur and math.min(1, perMin * dur / 60) or 0
  else
    perMin, uptime = 0, 1 -- always on (Equip: +X ...)
  end
  Apply(s, inst, buff, uptime, perMin, ctx, kind == "equip" and not (pct or struck))
  return true
end

-- Stable signature for deduplicating tooltip effects against Blizzard's
-- fallback descriptions. This lets us fill missing lines without counting an
-- Equip/Use/proc twice when both sources describe the same effect.
local function EffectSignature(text, ctx)
  local parsed = {}
  if not E.AddText(parsed, text, ctx) then return nil end
  local parts = {}
  for key, value in pairs(parsed) do
    if type(value) == "number" and value ~= 0 then
      parts[#parts + 1] = key .. "=" .. ("%.4f"):format(value)
    end
  end
  table.sort(parts)
  return #parts > 0 and table.concat(parts, ";") or nil
end


-- Your weapon context: main-hand DPS and speed (for haste / extra attack / PPM).
local function MainHand()
  local link = GetInventoryItemLink and GetInventoryItemLink("player", 16)
  local speed, dps = 2.6, 10
  if link then
    for _, l in ipairs(Lines(link)) do
      local sp = l:match("Speed (%d+%.%d+)")
      if sp then speed = tonumber(sp) end
      local d = l:match("%((%d+%.?%d*) damage per second%)")
      if d then dps = tonumber(d) end
    end
  end
  return speed, dps
end

-------------------------------------------------------------------------------
-- Enchants and added stats
-------------------------------------------------------------------------------
-- Enchants that only show their name on the item: what they do (Classic text).
local NAMED = {
  ["crusader"] = "Chance on hit: Heal self for 75 to 125 and Increases Strength by 100 for 15 sec.",
  ["fiery weapon"] = "Chance on hit: Deals 40 Fire damage.",
  ["lifestealing"] = "Chance on hit: Drains 30 health from the target.",
  ["icy chill"] = "Chance on hit: Reduces the target's attack speed by 15% for 5 sec.",
  ["unholy weapon"] = "Chance on hit: Deals 15 Shadow damage.",
  ["iron counterweight"] = "Equip: Increases your attack speed by 3%.",
}
local WORDS = { strength = "STR", agility = "AGI", stamina = "STA", intellect = "INT", spirit = "SPI",
  armor = "ARMOR", defense = "DEFENSE", ["attack power"] = "AP", ["block value"] = "BLOCKVALUE",
  block = "BLOCK", dodge = "DODGE", parry = "PARRY", hit = "HIT", ["critical strike"] = "CRIT", crit = "CRIT",
  expertise = "EXP", haste = "HASTE" }

-- "+7 Stamina", "+1% Dodge", "+3 Weapon Damage", "+4 All Stats", "+50 Health",
-- "+10 Fire Resistance". Adds to t, returns true if it read the line.
local function PlusLine(t, low, ctx, isWeapon)
  if E.Class() == "WARLOCK" then
    local sp = {}
    SpellText(low, sp)
    if next(sp) then for k, v in pairs(sp) do t[k] = (t[k] or 0) + v end return true end
  end
  low = low:gsub("^enchanted: ", ""):gsub("^%a[%a ]- %((.-)%)$", "%1") -- "Reinforced (+24 Armor)" -> "+24 armor"
  local n, pct, word = low:match("^%+(%d+%.?%d*)(%%?) ([%a ]+)%.?$")
  n = tonumber(n)
  if not n then return false end
  word = word:gsub("%s+$", ""):gsub(" rating$", "")
  if word == "weapon damage" or word == "damage" then
    if isWeapon then t.DPS = (t.DPS or 0) + n / ctx.wspeed end
    return true
  elseif word == "all stats" or word == "to all stats" then
    for _, k in ipairs({ "STR", "AGI", "STA", "INT", "SPI" }) do t[k] = (t[k] or 0) + n end
    return true
  elseif word == "health" or word == "hit points" or word == "hp" then
    -- Forever Dec 1 2026 hotfix: 1 Stamina = 15 health (was 10)
    t.STA = (t.STA or 0) + n / 15
    return true
  elseif word == "attack speed" and pct == "%" then
    if isWeapon then t.WDPS = (t.WDPS or 0) + ctx.wdps * n / 100 end
    return true
  elseif word:find("resistance") then
    t.RES = (t.RES or 0) + n * (word:find("all") and 5 or 1)
    return true
  end
  local key = WORDS[word]
  if not key then return false end
  if pct == "%" then n = n * (PCT_TO_RATING[key] or 1) end
  t[key] = (t[key] or 0) + n
  return true
end

local function BaseLink(link)
  return (link:gsub("(item:%-?%d+):%-?%d*", "%1:", 1))
end
local function EnchantID(link) return tonumber(link and link:match("item:%-?%d+:(%-?%d+)")) or 0 end

-- Tooltip lines that come from the enchant: lines the enchanted link has and
-- the bare item doesn't.
local enchCache = {}
function E.EnchantLines(link)
  if not link or EnchantID(link) == 0 then return {} end
  if enchCache[link] then return enchCache[link] end
  local with, base = Lines(link), Lines(BaseLink(link))
  if #with <= 1 or #base <= 1 then return {} end
  local count = {}
  for _, l in ipairs(base) do count[l] = (count[l] or 0) + 1 end
  local out = {}
  for _, l in ipairs(with) do
    if (count[l] or 0) > 0 then count[l] = count[l] - 1 else out[#out + 1] = Clean(l) end
  end
  enchCache[link] = out
  return out
end

-- Add every effect of an item (link) into stats table s: Equip/Use/Chance on
-- hit lines, the enchant on it, and any "+X Stat" line the stat data missed
-- (random "of the Bear" suffixes). Returns the texts it counted.
function E.Add(s, link, isWeapon)
  local wmDone = false
  local B = AskAHBlizzAPI
  local g = B and B.Gear and B.Gear(tonumber(link:match("item:(%d+)")))
  if isWeapon then
    -- weapon speed for Arms (slow two-handers hit harder with Mortal Strike/Slam)
    if g and g.speed and g.speed > 0 then s.SPEED = g.speed end
    if g and g.speed and g.speed > 0 and g.dps and g.dps > 0 then
      wmDone = E.Weaponmaster(s, link, { wspeed = g.speed, wdps = g.dps })
    end
  end
  local lines = Lines(link)
  if #lines == 0 then lines = {} end
  local wspeed, wdps = MainHand()
  if isWeapon then
    -- the new weapon's own speed and DPS drive its procs (Blizzard data first,
    -- then what the tooltip prints)
    if g and g.speed and g.speed > 0 then wspeed = g.speed end
    if g and g.dps and g.dps > 0 then wdps = g.dps end
    for _, l in ipairs(lines) do
      local sp = l:match("Speed (%d+%.%d+)"); if sp then wspeed = tonumber(sp) end
      local d = l:match("%((%d+%.?%d*) damage per second%)"); if d then wdps = tonumber(d) end
    end
  end
  local ctx = { wspeed = wspeed, wdps = wdps }
  if isWeapon then s.SPEED = wspeed end
  local used = {}
  if isWeapon and (wmDone or E.Weaponmaster(s, link, ctx)) then used[#used + 1] = "Weaponmaster (your talent)" end
  -- Merge effects per parsed stat signature. A tooltip may expose one effect
  -- while omitting another; use Blizzard's item response to fill those gaps.
  local tooltipEffects = {}
  for _, l in ipairs(lines) do
    local low = Clean(l):lower()
    if low:find("^chance on hit:") or low:find("^use:") or low:find("^equip:") then
      local sig = EffectSignature(l, ctx)
      if sig then tooltipEffects[sig] = true end
    end
  end
  if g and g.effects then
    for _, text in ipairs(g.effects) do
      local sig = EffectSignature(text, ctx)
      if not sig or not tooltipEffects[sig] then
        if E.AddText(s, text, ctx) then used[#used + 1] = text end
      end
    end
  end
  local ench = {}
  for _, l in ipairs(E.EnchantLines(link)) do ench[l] = true end
  local tip, enchStats = {}, {}
  for _, l in ipairs(lines) do
    local c = Clean(l)
    local low = c:lower()
    if ench[c] then
      -- the enchant: added on top of the item's own stats
      local e = {}
      local name = low:gsub("^enchanted: ", "")
      -- Forever Dec 8 2026 hotfix: Lesser Arcanum of Constitution health +50%
      -- (tooltip still says +100 until Blizzard updates it)
      if EnchantID(link) == 1503 and low:find("^%+100 h") then low = "+150 health" end
      if NAMED[name] then E.AddText(s, NAMED[name], ctx, NAMED[name]:find("^Equip") and "equip" or "proc"); used[#used + 1] = c
      elseif PlusLine(e, low, ctx, isWeapon) then
        for k, v in pairs(e) do enchStats[k] = (enchStats[k] or 0) + v end
        used[#used + 1] = c
      elseif E.AddText(s, c, ctx) then used[#used + 1] = c end
    elseif not low:find("^%(%d%)") and not low:find("^set:") then
      -- tooltip set lines are counted from the set data instead
      if low:find("^chance on hit:") or low:find("^use:") or low:find("^equip:") then
        if E.AddText(s, c, ctx) then used[#used + 1] = c end
      elseif low:find("^%+%d") then
        PlusLine(tip, low, ctx, false)
      else
        local blk = low:match("^(%d+) block$")       -- a shield's own block value
        if blk then tip.BLOCKVALUE = tonumber(blk) end
      end
    end
  end
  -- Stats printed on the item that the stat data didn't have (random suffixes).
  for k, v in pairs(tip) do
    if k ~= "DPS" and v > (s[k] or 0) then s[k] = v end
  end
  for k, v in pairs(enchStats) do s[k] = (s[k] or 0) + v end
  -- Forever's Valor gloves have a server-side +4 Defense effect.
  if itemID == 16737 and not s.DEFENSE then
    s.DEFENSE = 4
    used[#used + 1] = "Forever Equip: Increased Defense +4"
  end
  return used
end

-- The enchant on an item, as short text ("Crusader", "+7 Stamina"), or nil.
function E.EnchantText(link)
  local l = E.EnchantLines(link)
  if #l == 0 then return nil end
  return (table.concat(l, ", "):gsub("^Enchanted: ", ""))
end

-------------------------------------------------------------------------------
-- Set bonuses: what swapping an item in changes about your active bonuses.
-------------------------------------------------------------------------------
-- Built-in set bonuses for sets that gear points to but Blizzard's Forever
-- API doesn't serve (not in its set index, and a direct lookup is a 404 on
-- both the Forever and the Classic Era data, checked 2026-12-09). The feed's
-- sets win when it has them. Bonus text is Forever's own, from the game
-- client data on outof.games/realms/forever (item-set pages, read
-- 2026-12-09); 1682 from guildorder.com/games/wow_forever. Lines marked
-- "approx" were shortened by the source and keep its numbers.
-- Left out: 1789-1793 (Season of Discovery Leatherworking sets that Forever's
-- recipe list still carries, but whose items aren't in the Forever game data).
local FALLBACK_SETS = {
  [161] = { n = "Defias Leather", i = { 10399, 10400, 10401, 10402, 10403 },
    e = { "2:+5 Arcane Resistance.", "3:+15 Attack Power against Humanoids.",
          "4:Melee attacks which strike from behind have a 5% chance to make the target bleed for 70 to 85 damage over 5 sec.", -- approx
          "5:Increased Daggers +1." } },
  [162] = { n = "Embrace of the Viper", i = { 6473, 10410, 10411, 10412, 10413 },
    e = { "2:+10 Intellect.", "3:+10 Attack Power.",
          "4:Taking damage while at or below 25% health causes you to restore 100 health and mana over 5 sec. This effect can only trigger once every 5 min.",
          "5:Grants your melee attacks a chance to inflict Dream Venom, stunning the target for 1 sec." } },
  [163] = { n = "Chain of the Scarlet Crusade", i = { 10328, 10329, 10330, 10331, 10332, 10333 },
    e = { "2:+10 Shadow Resistance.", "3:+30 Attack Power against Undead.",
          "4:Taking damage has a 15% chance to grant Enraging Light for 10 sec, causing your melee attacks to deal 20 Holy damage.",
          "5:Improves your chance to hit by 1.0%.",
          "6:Taking damage while at or below 20% health grants you a shield, absorbing 480 damage for 10 sec. Can only occur once every 4 min." } },
  [181] = { n = "Magister's Regalia", i = { 16682, 16683, 16684, 16685, 16686, 16687, 16688, 16689 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "4:When struck in combat has a 2% chance of freezing the attacker in place for 3 sec.",
          "5:Your spellcasts have a 5% chance to energize you for 200 mana.", "6:Restores 8 mana per 5 sec." } },
  [182] = { n = "Vestments of the Devout", i = { 16690, 16691, 16692, 16693, 16694, 16695, 16696, 16697 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "4:When struck in combat has a 2% chance of shielding the wearer, absorbing 585 damage. Can only occur once every 60 sec.",
          "5:Your spellcasts have a 5% chance to energize you for 200 mana.", "6:Restores 8 mana per 5 sec." } },
  [183] = { n = "Dreadmist Raiment", i = { 16698, 16699, 16700, 16701, 16702, 16703, 16704, 16705 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "4:When struck in combat has a 2% chance of causing the attacker to flee in terror for 2 sec.",
          "5:Your spellcasts have a 5% chance to heal you for 270 to 330.", "6:Restores 8 mana per 5 sec." } },
  [184] = { n = "Shadowcraft Armor", i = { 16707, 16708, 16709, 16710, 16711, 16712, 16713, 16721 },
    e = { "2:+8 All Resistances.", "3:+30 Attack Power.",
          "4:When struck in combat has a 5% chance to remove a Snare effect from yourself. Can only occur once every 60 sec.", -- approx
          "5:Chance on melee attack to restore 20 energy.", -- approx
          "6:Restores 15 health per 5 sec." } },
  [185] = { n = "Wildheart Raiment", i = { 16706, 16714, 16715, 16716, 16717, 16718, 16719, 16720 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "3:+30 Attack Power.",
          "4:When struck in combat, has a 5% chance to increase your movement speed by 10% for 8 sec. Can only occur once every 60 sec.",
          "5:Your spellcasts have a 5% chance to energize you for 200 mana.", -- approx (also 20 Energy / 10 Rage by form)
          "6:Restores 8 mana per 5 sec." } },
  [186] = { n = "Beaststalker Armor", i = { 16674, 16675, 16676, 16677, 16678, 16679, 16680, 16681 },
    e = { "2:+8 All Resistances.", "3:+30 Attack Power.",
          "4:When struck in combat, has a 8% chance to remove a Root effect from yourself. Can only occur once every 60 sec.",
          "5:Your melee and ranged autoattacks have a 5% chance to energize you for 200 mana.", "6:Restores 8 mana per 5 sec." } },
  [187] = { n = "The Elements", i = { 16666, 16667, 16668, 16669, 16670, 16671, 16672, 16673 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "4:When struck in melee combat, has a 5% chance of Disarming the attacker for 4 sec. Can only occur once every 60 sec.",
          "5:Chance on melee autoattack and spellcast to increase your damage and healing done by magical spells and effects by up to 65 for 10 sec.",
          "6:Restores 8 mana per 5 sec." } },
  [188] = { n = "Lightforge Armor", i = { 16722, 16723, 16724, 16725, 16726, 16727, 16728, 16729 },
    e = { "2:+8 All Resistances.", "3:Increases damage and healing done by magical spells and effects by up to 18.",
          "4:When struck by a harmful spell, has a 7% chance of Silencing the caster for 3 sec. Can only occur once every 60 sec.",
          "5:Chance on melee autoattack and spellcast to increase your damage and healing done by magical spells and effects by up to 65 for 10 sec.",
          "6:Restores 8 mana per 5 sec." } },
  [189] = { n = "Battlegear of Valor", i = { 16730, 16731, 16732, 16733, 16734, 16735, 16736, 16737 },
    e = { "2:+8 All Resistances.", "3:+15 Strength.",
          "4:When struck in combat, has a 10% chance to remove a Disarm effect from yourself. Can only occur once every 60 sec.",
          "5:Chance on melee attack to heal you for 88 to 132 and energize you for 10 Rage.",
          "6:Restores 15 health per 5 sec." } },
  [1682] = { n = "Battlegear of Valor", i = { 226764, 226765, 226766, 226767, 226768, 226769, 226770, 226771 },
    e = { "2:+200 Armor.", "4:+40 Attack Power.",
          "6:Chance on melee attack to heal you for 88 to 132 and energize you for 10 Rage.",
          "8:+8 All Resistances." } },
  -- Forever's crafted Shaman set; only the four pieces in the Forever recipe
  -- list are known by ID (the set has six). The gear data names the set too.
  [2111] = { n = "The Spiritcaller's Storm", i = { 276538, 276539, 276540, 276541 },
    e = { "2:Improves your chance to hit by 1.0%.", "3:Reduces the cooldown of your Earthbind Totem spell by 2 sec.",
          "4:Increases damage done by your spells and effects by up to 21 when fighting Elementals.",
          "5:Reduces the cooldown of your Lava Burst spell by 1 sec." } },
}
local fallbackOf
local function SetData(id)
  local B = AskAHBlizzAPI or (ns.Blizz)
  local sid, set
  if B and B.SetOf then sid, set = B.SetOf(id) end
  if set then return sid, set end
  if not id then return nil end
  if not fallbackOf then
    fallbackOf = {}
    for fsid, fs in pairs(FALLBACK_SETS) do for _, iid in ipairs(fs.i) do fallbackOf[iid] = fsid end end
  end
  local g = B and B.Gear and B.Gear(id)
  local fsid = (g and g.set and FALLBACK_SETS[g.set] and g.set) or fallbackOf[id]
  if fsid then return fsid, FALLBACK_SETS[fsid] end
  return nil
end
E.SetData = SetData

local function IDof(link) return link and tonumber(link:match("item:(%d+)")) end

-- score(stats) -> number. Returns extra score points for wearing newLink
-- instead of oldLink, from set bonuses, and a short text.
function E.SetDelta(newLink, oldLink, score)
  local newID, oldID = IDof(newLink), IDof(oldLink)
  local sid, set = SetData(newID)
  local osid, oset = SetData(oldID)
  if not sid and not osid then return 0 end
  local wspeed, wdps = MainHand()
  local ctx = { wspeed = wspeed, wdps = wdps }
  local function Have(set)
    local n = 0
    for _, iid in ipairs(set.i or {}) do
      for slot = 1, 19 do
        if IDof(GetInventoryItemLink("player", slot)) == iid then n = n + 1; break end
      end
    end
    return n
  end
  local function Value(set, count)
    local s = {}
    for _, e in ipairs(set.e or {}) do
      local n, txt = e:match("^(%d+):(.*)$")
      if n and tonumber(n) <= count then
        local t = txt:gsub("^Set: ", "")
        if not PlusLine(s, t:lower(), ctx, false) then E.AddText(s, t, ctx, t:lower():find("chance on") and "proc" or "set") end
      end
    end
    return score(s)
  end
  local function Next(set, count) -- the next bonus you'd get, counted at 15% per piece toward it
    local best
    for _, e in ipairs(set.e or {}) do
      local n = tonumber(e:match("^(%d+):"))
      if n and n > count and (not best or n < best) then best = n end
    end
    if not best then return 0 end
    return (Value(set, best) - Value(set, count)) * 0.15 * count
  end
  local delta, text = 0, nil
  if sid and sid ~= osid then
    local have = Have(set)
    local gain = Value(set, have + 1) - Value(set, have) + Next(set, have + 1) - Next(set, have)
    delta = delta + gain
    if gain > 0.05 then text = ("set: %d of %d %s"):format(have + 1, #set.i, set.n) end
  end
  if osid and osid ~= sid then
    local have = Have(oset)
    local loss = Value(oset, have) - Value(oset, have - 1) + Next(oset, have) - Next(oset, have - 1)
    delta = delta - loss
    if loss > 0.05 and not text then text = ("breaks set: %d of %d %s"):format(have - 1, #oset.i, oset.n) end
  end
  return delta, text
end

-------------------------------------------------------------------------------
-- Pawn / Ask Mr. Robot. If Pawn is installed and has a scale from Ask Mr.
-- Robot (made by the AMR addon after "Send to Addon" on askmrrobot.com),
-- gear scores use that scale, plus what Pawn can't value: procs, Use effects,
-- set bonuses. /askah pawn picks the scale or turns this off.
-------------------------------------------------------------------------------
local function ScaleList()
  if type(PawnGetAllScalesEx) ~= "function" then return nil end
  local ok, list = pcall(PawnGetAllScalesEx)
  return ok and type(list) == "table" and list or nil
end
E.PawnScales = ScaleList

-- A scale made for another class is never used (Pawn scales are account-wide).
local OTHER_CLASS = {
  WARLOCK = { "prot", "arms", "fury", "warrior", "tank" },
  WARRIOR = { "afflic", "demono", "destruct", "warlock" },
}
local function ScaleFitsClass(sc, label)
  local _, class, classID = UnitClass("player")
  if type(sc.ClassID) == "number" and classID and sc.ClassID ~= classID then return false end
  for _, word in ipairs(OTHER_CLASS[class or ""] or {}) do if label:find(word) then return false end end
  return true
end

function E.PawnScale()
  local want = AskAHDB and AskAHDB.pawnScale
  if want == "off" then return nil end
  local list = ScaleList()
  if not list then return nil end
  local best, bestRank
  for _, sc in ipairs(list) do
    local name = sc.Name or sc.ScaleName
    local label = ((sc.LocalizedName or name or "") .. " " .. (sc.Header or "") .. " " .. (name or "")):lower()
    local rank
    if want and want ~= "auto" then
      if name == want or (sc.LocalizedName or ""):lower() == want:lower() then rank = 100 end
    elseif label:find("amr") or label:find("mr%. ?robot") or label:find("mrrobot") then
      rank = 10
      if label:find("prot") or label:find("tank") then rank = rank + 5 end
      if sc.IsVisible then rank = rank + 2 end
    end
    if rank and not ScaleFitsClass(sc, label) then rank = nil end
    if rank and (not bestRank or rank > bestRank) then best, bestRank = sc, rank end
  end
  if not best then return nil end
  return best.Name or best.ScaleName, best.LocalizedName or best.Name
end

-- Pawn's value of an item on a scale (enchant included), or nil.
function E.PawnValue(link, scale)
  if not (link and scale and type(PawnGetItemData) == "function" and type(PawnGetSingleValueFromItem) == "function") then return nil end
  local ok, item = pcall(PawnGetItemData, link)
  if not ok or not item then return nil end
  local ok2, v = pcall(PawnGetSingleValueFromItem, item, scale)
  if ok2 and type(v) == "number" then return v end
  return nil
end

-- How many Pawn points one Stamina (or Strength) is on that scale, to turn
-- AskAH's extras into the same units.
function E.PawnPer(scale, key)
  local sc = PawnCommon and PawnCommon.Scales and PawnCommon.Scales[scale]
  local v = sc and sc.Values
  if not v then return nil end
  local names = { STA = "Stamina", STR = "Strength", AGI = "Agility" }
  local n = v[names[key] or key]
  return (type(n) == "number" and n > 0) and n or nil
end

-------------------------------------------------------------------------------
-- Stat names from Blizzard's API data that the scorer doesn't know, and
-- Classic-data items whose Equip "%" stats were stored as 1 instead of rating.
-------------------------------------------------------------------------------
local RAW = { EXTRA_ARMOR = "ARMOR", EXPERTISE_RATING = "EXP", HASTE_RATING = "HASTE",
  FIRE_RESISTANCE = "RES", FROST_RESISTANCE = "RES", NATURE_RESISTANCE = "RES",
  SHADOW_RESISTANCE = "RES", ARCANE_RESISTANCE = "RES", HOLY_RESISTANCE = "RES" }
local CLASSIC_PCT = { HIT = 10, CRIT = 14, DODGE = 12, PARRY = 15, BLOCK = 5 }
local RAW_WARLOCK = { BONUS_STAT_SHADOW_DAMAGE_DONE = "SHADOW", BONUS_STAT_FIRE_DAMAGE_DONE = "FIRE", SPELL_PENETRATION = "PIERCE" }
-- The same from the game's own stat list (random-suffix items aren't in Blizzard's data).
function E.RawSpell(raw, s)
  if E.Class() ~= "WARLOCK" then return s end
  for k, v in pairs(raw or {}) do
    if type(k) == "string" and type(v) == "number" and (k:find("DAMAGE") or k:find("POWER")) then
      if k:find("SHADOW") then s.SHADOW = (s.SHADOW or 0) + v elseif k:find("FIRE") then s.FIRE = (s.FIRE or 0) + v end
    end
  end
  return s
end
function E.Normalize(s, link)
  if E.Class() == "WARLOCK" then
    for raw, key in pairs(RAW_WARLOCK) do
      if s[raw] then s[key] = (s[key] or 0) + s[raw]; s[raw] = nil end
    end
  end
  for raw, key in pairs(RAW) do
    if s[raw] then s[key] = (s[key] or 0) + s[raw]; s[raw] = nil end
  end
  if s.HEALTH_REGEN then s.HPS = (s.HPS or 0) + s.HEALTH_REGEN / 5; s.HEALTH_REGEN = nil end
  if s.HP5 then s.HPS = (s.HPS or 0) + s.HP5 / 5; s.HP5 = nil end
  local id = link and tonumber(link:match("item:(%d+)"))
  local B = AskAHBlizzAPI
  local it = id and B and B.Item and B.Item(id)
  if it and it.classic then
    for k, mult in pairs(CLASSIC_PCT) do
      if s[k] and s[k] > 0 and s[k] <= 5 then s[k] = s[k] * mult end
    end
  end
  return s
end

-- Is this item from Blizzard's Classic data (Forever's own list lacks it)?
function E.IsClassicData(link)
  local id = link and tonumber(link:match("item:(%d+)"))
  local B = AskAHBlizzAPI
  local it = id and B and B.Item and B.Item(id)
  return it and it.classic or false
end


-------------------------------------------------------------------------------
-- Talents and dual spec. WoW: Forever: dual spec unlocks at 40 (50g at a
-- class trainer); switching is free out of combat but does NOT swap gear.
-- So AskAH/AskQuest remember what you wear in each spec and compare an item
-- for your other spec against that set.
-------------------------------------------------------------------------------
local TREE = { WARRIOR = { "ARMS", "FURY", "PROT" }, WARLOCK = { "AFFLICTION", "DEMONOLOGY", "DESTRUCTION" } }
local CLASS_TREES = {
  WARRIOR = { arms = "ARMS", fury = "FURY", protection = "PROT" },
  WARLOCK = { affliction = "AFFLICTION", demonology = "DEMONOLOGY", destruction = "DESTRUCTION" },
}
local function TreeName(s) local t = CLASS_TREES[E.Class() or ""]; return t and t[s:lower()] end

function E.NumGroups()
  local n = (GetNumTalentGroups and try(GetNumTalentGroups))
    or (C_SpecializationInfo and C_SpecializationInfo.GetNumSpecGroups and try(C_SpecializationInfo.GetNumSpecGroups))
  n = tonumber(n)
  if n then return n end
  local S = C_SpecializationInfo
  if S and type(S.GetCombatConfigIDForSpecGroup) == "function" then
    local ok, id = pcall(S.GetCombatConfigIDForSpecGroup, 2)
    if ok and type(id) == "number" and id > 0 then return 2 end
  end
  return 1
end
function E.ActiveGroup()
  local g = (GetActiveTalentGroup and try(GetActiveTalentGroup))
    or (C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup and try(C_SpecializationInfo.GetActiveSpecGroup))
  return tonumber(g) or 1
end

local function TabSpec(class, tab)
  local r = { try(GetTalentTabInfo, tab) }
  for i = 1, 6 do
    local v = r[i]
    if type(v) == "string" and TreeName(v) then return TreeName(v) end
  end
  return TREE[class] and TREE[class][tab]
end

local function TraitGroupSpec(g)
  local S, T = C_SpecializationInfo, C_Traits
  if not (S and type(S.GetCombatConfigIDForSpecGroup) == "function" and T
      and type(T.GetConfigInfo) == "function" and type(T.GetTreeNodes) == "function"
      and type(T.GetNodeInfo) == "function" and type(T.GetGroupDisplayInfoByTreeID) == "function") then return nil, 0 end
  local ok, configID = pcall(S.GetCombatConfigIDForSpecGroup, g)
  if not ok or type(configID) ~= "number" or configID <= 0 then return nil, 0 end
  local okConfig, config = pcall(T.GetConfigInfo, configID)
  if not okConfig or type(config) ~= "table" or type(config.treeIDs) ~= "table" then return nil, 0 end
  local _, class = UnitClass("player")
  local totals, names = {}, {}
  for _, treeID in ipairs(config.treeIDs) do
    local okDisplay, displays = pcall(T.GetGroupDisplayInfoByTreeID, treeID)
    if okDisplay and type(displays) == "table" then
      for _, d in ipairs(displays) do
        if type(d) == "table" and type(d.groupID) == "number" then
          local name = type(d.displayName) == "string" and TreeName(d.displayName)
          if not name and TREE[class] then name = TREE[class][(tonumber(d.orderIndex) or 0) + 1] end
          names[d.groupID], totals[d.groupID] = name, totals[d.groupID] or 0
        end
      end
    end
    local okNodes, nodeIDs = pcall(T.GetTreeNodes, treeID)
    if okNodes and type(nodeIDs) == "table" then
      for _, nodeID in ipairs(nodeIDs) do
        local okNode, info = pcall(T.GetNodeInfo, configID, nodeID)
        if okNode and type(info) == "table" and type(info.groupIDs) == "table" then
          local rank = info.ranksPurchased
          if type(rank) ~= "number" or rank <= 0 then rank = info.activeRank or 0 end
          if type(rank) == "number" and (not issecretvalue or not issecretvalue(rank)) then
            for _, groupID in ipairs(info.groupIDs) do if totals[groupID] ~= nil then totals[groupID] = totals[groupID] + rank end end
          end
        end
      end
    end
  end
  local best, bestPts = nil, 0
  for groupID, pts in pairs(totals) do if pts > bestPts then best, bestPts = names[groupID], pts end end
  return best, bestPts
end

-- Forever exposes talent groups through C_Traits; older clients use legacy globals.
function E.GroupSpec(g)
  if not (GetNumTalentTabs and GetNumTalents and GetTalentInfo) then return TraitGroupSpec(g) end
  local _, class = UnitClass("player")
  local best, bestPts = nil, 0
  for tab = 1, (tonumber(try(GetNumTalentTabs)) or 0) do
    local pts = 0
    for i = 1, (tonumber(try(GetNumTalents, tab, false, false)) or 0) do
      pts = pts + (tonumber((select(5, try(GetTalentInfo, tab, i, false, false, g)))) or 0)
    end
    if pts > bestPts then best, bestPts = TabSpec(class, tab), pts end
  end
  return best, bestPts
end

function E.GroupPoints(g)
  if not (GetNumTalentTabs and GetNumTalents and GetTalentInfo) then
    local spec, pts = TraitGroupSpec(g)
    return spec and (spec .. " " .. pts) or nil
  end
  local _, class = UnitClass("player")
  local parts = {}
  for tab = 1, (tonumber(try(GetNumTalentTabs)) or 0) do
    local pts = 0
    for i = 1, (tonumber(try(GetNumTalents, tab, false, false)) or 0) do
      pts = pts + (tonumber((select(5, try(GetTalentInfo, tab, i, false, false, g)))) or 0)
    end
    parts[#parts + 1] = tostring(TabSpec(class, tab) or tab) .. " " .. pts
  end
  return table.concat(parts, " / ")
end

-- Your active spec from your talents (5+ points), or nil.
function E.ActiveSpec()
  local spec, pts = E.GroupSpec(E.ActiveGroup())
  if spec and pts >= 5 then return spec end
end

local function DB() return AskAHDB or AskQuestDB end

-- Your other spec: /askah offspec (or /aq offspec) sets it; "auto" uses your
-- second talent group, or for a warrior without dual spec yet, Arms <-> Prot.
function E.OffSpec(main, known)
  local db = DB()
  local forced = db and db.offspec
  if forced == "off" then return nil end
  if forced and forced ~= "auto" and not E.SpecOK(forced) then forced = nil end -- set on another class
  -- A saved manual choice can outlive a talent change (for example, a former
  -- Fury selection after the second group was changed to Arms). Read the
  -- actual inactive talent group first; only use the manual preference when
  -- the client cannot identify that group.
  if E.NumGroups() >= 2 then
    local g = (E.ActiveGroup() == 1) and 2 or 1
    local spec, pts = E.GroupSpec(g)
    if spec and pts >= 5 and spec ~= main then
      if spec == "FURY" and db and (db.furyPvP or db.spec == "FURY_PVP") then return "FURY_PVP" end
      return spec
    end
  end
  if forced and forced ~= "auto" and (not known or known[forced]) then return forced end
  local _, class = UnitClass("player")
  if class == "WARRIOR" then
    if main == "PROT" then
      -- The owner's intended second spec is Fury PvP. Prefer that profile
      -- when talent-group inspection is unavailable, rather than assuming
      -- every Protection Warrior's other spec is Arms.
      if db and (db.furyPvP or db.spec == "FURY_PVP") then return "FURY_PVP" end
      return "ARMS"
    elseif main == "ARMS" or main == "FURY" or main == "FURY_PVP" then return "PROT" end
  end
end

local function CharKey() return (UnitName("player") or "?") .. "-" .. ((GetRealmName and GetRealmName()) or "?") end
local function GearDB()
  local db = DB()
  if not db then return nil end
  db.specGear = db.specGear or {}
  local k = CharKey()
  db.specGear[k] = db.specGear[k] or {}
  return db.specGear[k]
end
-- The gear you last wore in a spec (slot -> link), or nil if never seen.
function E.SpecGear(spec)
  local g = GearDB()
  if not (g and spec) then return nil end
  -- Fury PvP changes the comparison profile, not the actual talent set or gear.
  return g[spec] or (spec == "FURY_PVP" and g.FURY) or (spec == "FURY" and g.FURY_PVP)
end
function E.SaveSpecGear(spec)
  local g = GearDB()
  if not (g and spec) then return end
  local t = {}
  for slot = 1, 18 do
    local l = GetInventoryItemLink("player", slot)
    if l and not (issecretvalue and issecretvalue(l)) then t[slot] = l end
  end
  g[spec] = t
end

-- Talent rank by name in your active talents (cached 10 sec): rank, max.
local rankCache, rankTime = {}, -100
function E.TalentRank(name)
  local now = (GetTime and GetTime()) or 0
  if now - rankTime > 10 then rankCache, rankTime = {}, now end
  local c = rankCache[name]
  if c then return c[1], c[2] end
  local rank, max = 0, 0
  if GetNumTalentTabs and GetNumTalents and GetTalentInfo then
    local g = E.ActiveGroup()
    for tab = 1, (tonumber(try(GetNumTalentTabs)) or 0) do
      for i = 1, (tonumber(try(GetNumTalents, tab, false, false)) or 0) do
        local n, _, _, _, r, m = try(GetTalentInfo, tab, i, false, false, g)
        if n == name then rank, max = tonumber(r) or 0, tonumber(m) or 0 end
      end
    end
  end
  rankCache[name] = { rank, max }
  return rank, max
end

-- Weaponmaster (Forever Arms talent, Icy Veins numbers at 5/5): axes and
-- polearms +5% crit, maces and staves ignore 15% of armor, swords 5% chance
-- for an extra attack. Counted only if you have the talent.
local WM = { [0] = "crit", [1] = "crit", [6] = "crit", [4] = "armor", [5] = "armor", [10] = "armor", [7] = "extra", [8] = "extra" }
function E.Weaponmaster(s, link, ctx)
  local rank, max = E.TalentRank("Weaponmaster")
  if not rank or rank <= 0 then return false end
  local f = rank / ((max and max > 0) and max or 5)
  local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local sub = inst and select(7, try(inst, link))
  if sub == nil then
    local B = AskAHBlizzAPI
    local it = B and B.Item and B.Item(tonumber(link:match("item:(%d+)")))
    sub = it and it.subID
  end
  local kind = WM[sub]
  if kind == "crit" then
    s.CRIT = (s.CRIT or 0) + 5 * f * PCT_TO_RATING.CRIT
  elseif kind == "armor" then
    -- same-level mob armor ~45 x level: ignoring 15% of it is this much more damage
    local L = (UnitLevel and UnitLevel("player")) or 30
    local A, K = 45 * L, 400 + 85 * L
    local a2 = A * (1 - 0.15 * f)
    local mult = (1 - a2 / (a2 + K)) / (1 - A / (A + K))
    s.WDPS = (s.WDPS or 0) + ctx.wdps * (mult - 1)
  elseif kind == "extra" then
    s.WDPS = (s.WDPS or 0) + 0.05 * f * ctx.wdps * (1 + ctx.wspeed * InstantsPM() / 60)
  else
    return false
  end
  return true
end

-- Remember your gear per spec: on login, gear changes and spec changes.
if CreateFrame then
  local f = CreateFrame("Frame")
  local pending = false
  local function save()
    pending = false
    if InCombatLockdown and InCombatLockdown() then return end
    local spec = E.ActiveSpec()
    if spec then E.SaveSpecGear(spec) end
  end
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
  pcall(f.RegisterEvent, f, "ACTIVE_TALENT_GROUP_CHANGED")
  pcall(f.RegisterEvent, f, "PLAYER_REGEN_ENABLED")
  f:SetScript("OnEvent", function(_, ev)
    if ev == "ACTIVE_TALENT_GROUP_CHANGED" then rankTime = -100 end
    if pending then return end
    pending = true
    -- wait a moment: after a spec swap you usually change gear right away
    local delay = (ev == "ACTIVE_TALENT_GROUP_CHANGED") and 20 or 2
    if C_Timer and C_Timer.After then C_Timer.After(delay, save) else save() end
  end)
end
