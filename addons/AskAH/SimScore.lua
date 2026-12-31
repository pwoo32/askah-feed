-- SimScore.lua
-- Gear weights from WoWSims Forever runs instead of guide numbers.
-- SimData.lua (generated from the sim runs) holds, per profile:
--   w      stat weights, Strength = 1 (sim stat weights, DPS metric)
--   hit    DPS at total melee hit % points (sweep), for the hit cap curve
--   crit   DPS at extra crit rating (sweep)
--   skill  DPS at main-hand weapon skill below max (sweep)
--   dps    the profile's DPS, perStr = DPS from 1 Strength
-- Profiles: ARMS/FURY/FURY2H x PVE (lvl 63 boss, raid buffs) or PVP (lvl 60
-- plate target, 4000 armor, 30 s fights, no raid buffs).
-- What the sim can't see is added here and says so:
--   PvP Stamina and armor: "damage you deal before you die". 1 Stamina
--   adds 15 health (Forever, Dec 1 2026), which keeps you alive (15 / health)
--   longer, so it's worth that share of your whole damage score, counted
--   at half (PVP_SURVIVE).
local _, ns = ...
local S = {}
ns.SimScore = S

local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, f2, g = pcall(f, ...)
  if ok then return a, b, c, d, e, f2, g end
end
local function secret(v) return issecretvalue and issecretvalue(v) end

local HP_PER_STA = 15
-- weights table -> { profile, mode, P } (kept out of the weights so code that
-- walks them only sees numbers)
S.info = setmetatable({}, { __mode = "k" })
local PVP_SURVIVE = 0.5
local PVP_PHYS_SHARE = 0.75 -- share of damage you take in PvP that armor reduces (melee/hunters); judgment call

-- Which sim profile fits AskAH's spec and the gear mode.
function S.Profile(spec, mode)
  local D = ns.SimData
  if not D then return nil end
  local pvp = mode == "pvp"
  local key
  if spec == "ARMS" then key = pvp and "ARMS_PVP" or "ARMS_PVE"
  elseif spec == "FURY" or spec == "FURY_PVP" then
    local mh = GetInventoryItemLink and GetInventoryItemLink("player", 16)
    local loc = mh and GetItemInfoInstant and select(4, try(GetItemInfoInstant, mh))
    local twoH = loc == "INVTYPE_2HWEAPON"
    if spec == "FURY_PVP" then pvp = true end
    key = (twoH and "FURY2H" or "FURY") .. (pvp and "_PVP" or "_PVE")
  end
  return key and D.P[key] and key or nil, D.P[key]
end

-- Gear mode: /askah mode pvp|pve|auto. Auto = PvP inside a battleground or
-- arena, or when you've marked Fury as PvP; else what you set last.
function S.Mode()
  local m = AskAHDB and AskAHDB.gearMode
  if m == "pvp" or m == "pve" then return m end
  local inInst, kind = try(IsInInstance)
  if inInst and (kind == "pvp" or kind == "arena") then return "pvp" end
  return "pve"
end

-- Linear interpolation over sorted {x, y} pairs, clamped at the ends.
local function interp(pts, x)
  if not pts or #pts == 0 then return nil end
  if x <= pts[1][1] then return pts[1][2] end
  for i = 2, #pts do
    local a, b = pts[i - 1], pts[i]
    if x <= b[1] then return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) end
  end
  return pts[#pts][2]
end
S.interp = interp

-- Your melee hit % now (gear, talents, ratings), or nil if it can't be read.
function S.HitPct()
  local mod = try(GetHitModifier)
  local rb = (GetCombatRatingBonus and CR_HIT_MELEE) and try(GetCombatRatingBonus, CR_HIT_MELEE) or 0
  if mod == nil and rb == 0 then return nil end
  if secret(mod) or secret(rb) then return nil end
  return (mod or 0) + (rb or 0)
end

-- Value of 1 hit rating at your current hit %, in Strength points: the sim's
-- DPS slope over the 2% around where you are (items carry ~5-20 hit), so it
-- falls smoothly to ~0 past the cap instead of a cliff.
function S.HitWeight(P, hitPct)
  if not (P and P.hit and hitPct) then return nil end
  local lo, hi = hitPct - 1, hitPct + 1
  local d = (interp(P.hit, hi) - interp(P.hit, lo)) * (P.scale or 1)
  return math.max(0, d / 20 / P.perStr) -- 2% = 20 rating
end

-- DPS lost to weapon skill below max, in Strength points (positive number).
function S.SkillLoss(P, deficit)
  if not (P and P.skill) or not deficit or deficit <= 0 then return 0 end
  local full = interp(P.skill, 0)
  local now = interp(P.skill, -deficit)
  local frac = math.max(0, 1 - now / full)
  return frac * P.dps / P.perStr, frac
end

-------------------------------------------------------------------------------
-- Weapon skill: read live from the Skills list (never expands headers).
-------------------------------------------------------------------------------
local SKILL_NAME = { [0] = "Axes", [1] = "Two-Handed Axes", [4] = "Maces", [5] = "Two-Handed Maces",
  [6] = "Polearms", [7] = "Swords", [8] = "Two-Handed Swords", [10] = "Staves", [13] = "Fist Weapons",
  [15] = "Daggers", [2] = "Bows", [3] = "Guns", [18] = "Crossbows", [16] = "Thrown" }
S.SKILL_NAME = SKILL_NAME
local skillCache, skillT = nil, 0
local function Skills()
  local now = (GetTime and GetTime()) or 0
  if skillCache and now - skillT < 5 then return skillCache end
  local out = {}
  if GetNumSkillLines and GetSkillLineInfo then
    for i = 1, (try(GetNumSkillLines) or 0) do
      local ok, name, isHeader, _, rank, temp, mod, max = pcall(GetSkillLineInfo, i)
      if ok and name and not isHeader and type(rank) == "number" and not secret(rank) then
        out[name] = { rank = rank + (temp or 0) + (mod or 0), max = max }
      end
    end
  end
  -- also what Data.lua saved (skills under a collapsed header are missing live)
  local c = ns.Data and ns.Data.Char and try(ns.Data.Char)
  for name, v in pairs((c and c.skills) or {}) do
    if not out[name] and type(v) == "table" and v.rank then out[name] = { rank = v.rank + (v.temp or 0) + (v.mod or 0), max = v.max } end
  end
  skillCache, skillT = out, now
  return out
end

-- Skill name, your skill, the max for your level, and how far short you are.
function S.WeaponSkill(link)
  if not link then return nil end
  local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local classID, subID = select(6, try(inst, link))
  if classID ~= 2 or subID == nil then return nil end
  local name = SKILL_NAME[subID]
  local s = name and Skills()[name]
  if not s then return name end
  local cap = 5 * ((UnitLevel and UnitLevel("player")) or 60)
  return name, s.rank, cap, math.max(0, cap - s.rank)
end

-------------------------------------------------------------------------------
-- Gear tiers. Each profile was simmed at 2-3 gear levels (your gear on Dec 16,
-- pre-BiS, BiS). Your gear level = 2 x Strength + attack power on the items
-- you wear right now; the weights, DPS and DPS per Strength are blended
-- between the two nearest tiers, so they follow your gear as it improves.
-------------------------------------------------------------------------------
local INV = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }
local gkCache, gkT = nil, -10
function S.GearKey()
  local now = (GetTime and GetTime()) or 0
  if gkCache and now - gkT < 2 then return gkCache end
  local stats = (C_Item and C_Item.GetItemStats) or GetItemStats
  if not (stats and GetInventoryItemLink) then return nil end
  local k, any = 0, false
  for _, slot in ipairs(INV) do
    local link = GetInventoryItemLink("player", slot)
    local st = link and try(stats, link)
    if st then
      any = true
      k = k + 2 * (st.ITEM_MOD_STRENGTH_SHORT or 0) + (st.ITEM_MOD_ATTACK_POWER_SHORT or 0)
    end
  end
  gkCache, gkT = any and k or nil, now
  return gkCache
end

-- The profile at your gear level: a copy of P with dps, perStr and w blended.
local function AtTier(P, key)
  local T = P.tiers
  if not (T and #T > 0) then return P end
  local a, b, f = T[1], T[1], 0
  if key and key > T[1].key then
    a, b = T[#T], T[#T]
    for i = 2, #T do
      if key <= T[i].key then a, b = T[i - 1], T[i]; f = (key - a.key) / (b.key - a.key); break end
    end
  end
  local function mix(x, y) return x + (y - x) * f end
  local Q = { pvp = P.pvp, speed = P.speed, hit = P.hit, skill = P.skill, w = {} }
  Q.dps, Q.perStr = mix(a.dps, b.dps), mix(a.perStr, b.perStr)
  Q.scale = Q.dps / P.dps -- the hit and skill curves were simmed at P.dps
  for k, v in pairs(P.w) do Q.w[k] = v end -- HIT stays from the curve below
  for k, v in pairs(a.w) do Q.w[k] = mix(v, b.w[k] or v) end
  Q.tierKey, Q.tierA, Q.tierB, Q.tierF = key, a.key, b.key, f
  return Q
end
S.AtTier = AtTier

-------------------------------------------------------------------------------
-- The weights. Returns a fresh table (Strength = 1) or nil when no sim profile
-- fits (AskAH's older weights are used then).
-------------------------------------------------------------------------------
function S.Weights(spec, mode)
  mode = mode or S.Mode()
  local key, P = S.Profile(spec, mode)
  if not P then return nil end
  P = AtTier(P, S.GearKey())
  local w = {}
  for k, v in pairs(P.w) do w[k] = v end
  local hw = S.HitWeight(P, S.HitPct())
  if hw then w.HIT = hw end
  -- crit: the sweep's average slope (crit has no cap you can reach)
  local hp = UnitHealthMax and UnitHealthMax("player")
  local _, armor = try(UnitArmor, "player")
  if secret(hp) or secret(armor) then hp, armor = nil, nil end
  local total = P.dps / P.perStr -- your whole damage score in Strength points
  if P.pvp then
    -- Half of PvP value is staying alive, half is raw damage (judgment: a
    -- pure 1v1 trade would make survival worth all of it, healers and
    -- burst windows less).
    total = total * PVP_SURVIVE
    if hp and hp > 0 then
      w.STA = total * HP_PER_STA / hp
      if armor then
        local L = (UnitLevel and UnitLevel("player")) or 60
        local K = (L < 60) and (400 + 85 * L) or (467.5 * L - 22167.5)
        local m = 1 - PVP_PHYS_SHARE * armor / (armor + K)
        w.ARMOR = total * PVP_PHYS_SHARE * K / ((armor + K) ^ 2) / m
      end
    else
      w.STA, w.ARMOR = 0.9, 0.03
    end
    w.RES = w.STA * 0.15
  else
    -- PvE: raids don't reward Stamina for DPS; questing at 59-60 a little.
    w.STA = 0.15
    w.ARMOR = 0.005
  end
  w.SPI, w.DODGE, w.PARRY = 0.02, 0.03, 0.03
  -- 1 damage per second is exactly 1 / perStr Strength points (the sim's
  -- DPS per Strength). Extra white swings also give rage: +30% (judgment).
  w.PDPS = 1 / P.perStr
  w.WDPS = 1.3 / P.perStr
  S.info[w] = { profile = key, mode = mode, P = P }
  return w
end

function S.Meta() return ns.SimData and ns.SimData.meta end
