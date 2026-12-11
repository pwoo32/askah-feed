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
