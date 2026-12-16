-- Guide.lua (AskPvP)
-- How each WoW: Forever battleground is won, the Alliance plan, what an Arms warrior
-- should be doing there, and Forever's own changes. Shown in the /pvp window (Guide tab),
-- as the plan during the gate countdown, and as live "what wins" hints in Arathi Basin and
-- Darkspear Islands.
-- Sources (Dec 2026): warcrafttavern.com/forever/guides/pvp, conquestcapped.com Darkspear
-- Islands guide, mmonster.co Darkspear Islands, wowclassicforever.info/pvp (Nov 25 AV hotfix),
-- icy-veins.com/wow-forever/pvp-overview (Rank Points), VoidHonor (capture times, base names).
local _, ns = ...
local G = {}
ns.Guide = G

G.ORDER = { "WSG", "AB", "DI", "AV" }

G.BG = {
  WSG = {
    name = "Warsong Gulch", size = "10 v 10, level 10+",
    win = "First team to capture the enemy flag 3 times. Your own flag must be at home to score. No time limit.",
    plan = {
      Alliance = {
        "2 stay on defense in your flag room; everyone else goes mid together.",
        "Flag carrier plus 2 healers go into their room and come out by the ramp; the rest meet them mid and escort.",
        "Both flags out: kill their carrier first. If they turtle in their base, all 10 go in together.",
      },
    },
    arms = {
      "You are the enemy flag carrier's worst nightmare: Charge/Intercept, Hamstring, then Mortal Strike to cut their healing in half.",
      "Piercing Howl if you have it slows everyone around the carrier; keep Hamstring up the whole way.",
      "Don't carry the flag yourself unless nobody better can; druids, paladins and rogues carry better.",
      "Intimidating Shout peels attackers off your own carrier.",
    },
    tips = {
      "Call where their carrier is going: tunnel, ramp or roof.",
      "Week 2 and 3 Field of Honor quests are here (3 matches, then 25 kills in WSG).",
    },
  },
  AB = {
    name = "Arathi Basin", size = "15 v 15, level 20+",
    win = "First team to 2,000 resources. Five bases; each base you hold scores over time, and more bases score much faster. A base takes 1 minute to capture.",
    bases = "Stables (ST, Alliance side), Farm (Horde side), Blacksmith (BS, middle), Lumber Mill (LM), Gold Mine (GM).",
    plan = {
      Alliance = {
        "One player takes Stables and stays. 5 go to Lumber Mill. Everyone else runs past Blacksmith to the south bridge and fights there.",
        "One player caps Blacksmith behind the fight. Stables + Lumber Mill + Blacksmith wins.",
        "Hold 3 and guard them: one defender per base, call incoming with a count, don't chase on the roads.",
      },
    },
    arms = {
      "Any damage stops someone clicking a flag: hit the capper, or Intimidating Shout a group of them off it.",
      "Defend standing on the flag, not inside the building, so you can stop caps.",
      "In the big fights, Mortal Strike their healers first.",
    },
    tips = {
      "A base being attacked lets the other side respawn next to it; don't fight on their graveyard.",
      "Week 4 Field of Honor quest is here (3 matches).",
    },
  },
  DI = {
    name = "Darkspear Islands", size = "15 v 15, levels 30-39 / 40-49 / 50-59 / 60 (new on Forever)",
    win = "First team to 2,000 points. Four bases score over time; the flag in the middle, carried to a base you hold, gives a burst that grows with how many bases you hold. Taking all 4 sends the enemy back to their start: a fast win. A base takes 1 minute to capture; a dropped flag resets after 10 s and a new flag appears 20 s after a run (game data). Points per tick and per flag aren't published: /pvp rates shows what your matches have measured.",
    bases = "Abandoned Tower and Shipwreck Cove (north island, Alliance side), Ruins and Camp (south island, Horde side).",
    plan = {
      Alliance = {
        "3 guard Shipwreck Cove, 3 guard Abandoned Tower (hold it from the top). The rest cross the east bridge and take Ruins.",
        "Only go for the flag once you hold 2 or more bases, and run it to your nearest safe base.",
        "At 3 bases, hold; don't chase the 4th unless the enemy is broken.",
      },
    },
    arms = {
      "Bridges and walkways are the only routes and the water is deadly (sharks): stay away from edges when enemies can knock you back.",
      "Intimidating Shout and Hamstring on their flag carrier on a bridge is a free kill.",
      "Never leave a base empty: one stealthed rogue can flip it. Two per base is the default.",
    },
    tips = {
      "A druid on top of the Abandoned Tower can hold it against several melee: bring ranged or take another base.",
      "Marks go to Theramore Expeditionary Force quests (reputation), and the Premier Plate boots cost 10 of them.",
    },
  },
  AV = {
    name = "Alterac Valley", size = "40 v 40, level 51-60",
    win = "Kill the Horde General, Drek'Thar. Forever uses the 1.12 version: the General is the only win condition. Towers and graveyards take 5 minutes to capture.",
    plan = {
      Alliance = {
        "Ride south and don't stop in the middle. Burn Iceblood Tower and Tower Point (2-3 stay on each until it burns).",
        "5 kill Captain Galvangar; take Iceblood and Frostwolf graveyards.",
        "Burn East and West Frostwolf Towers, take the Relief Hut, then pull Drek'Thar inside his room with everyone at once.",
      },
    },
    arms = {
      "Clicking a tower flag is a channel: hit anyone capping your towers, and protect your own cappers.",
      "In the middle fights, Mortal Strike healers; at the General, it's a raid boss: stay behind it.",
    },
    tips = {
      "Forever: the Generals and their Warmasters/Marshals start with 4 stacks of a 20-minute buff. Each objective your side captures removes one. Don't pull while stacks remain.",
      "Forever: Warmasters and Marshals reset if pulled out of their rooms, and hit harder than in Classic.",
      "Forever: towers, graveyards and mines give more reputation and a little more honor; the General gives much less than before. The long-match reputation bonus starts at 20 minutes.",
      "Head piece of the Premier Plate set costs 15 AV marks; Stormpike rep unlocks the Stormpike Insignia upgrades.",
    },
  },
}

G.GENERAL = {
  "A win gives 100 Rank Points, a loss 25. Marks: about 3 for a win, 1 for a loss.",
  "Arms basics: Mortal Strike healers, Hamstring anyone who runs, Intercept to close gaps, Berserker Rage to break fears, Pummel heals (Berserker Stance), Overpower dodgers in Battle Stance.",
  "Forever buffed bandages, food, potions and Healthstones by 25%: use them between fights.",
}

function G.Plan(key)
  local b = G.BG[key]
  return b and b.plan.Alliance
end

-- Text lines for the window's Guide tab.
function G.Lines(key)
  local S = ns.Style
  local L = {}
  local function add(s) L[#L + 1] = s or "" end
  local b = G.BG[key]
  if not b then
    add(S.MUTED .. "Pick a battleground above.|r")
    return L
  end
  add(S.GOLD .. b.name .. "|r  " .. S.MUTED .. b.size .. "|r")
  add(" "); add(S.BLUE .. "How to win|r"); add(b.win)
  if b.bases then add(S.MUTED .. b.bases .. "|r") end
  add(" "); add(S.BLUE .. "Plan (Alliance)|r")
  for i, l in ipairs(b.plan.Alliance) do add(("%d. %s"):format(i, l)) end
  add(" "); add(S.BLUE .. "Your job as Arms|r")
  for _, l in ipairs(b.arms) do add("- " .. l) end
  add(" "); add(S.BLUE .. "Good to know|r")
  for _, l in ipairs(b.tips) do add("- " .. l) end
  add(" "); add(S.BLUE .. "Every battleground|r")
  for _, l in ipairs(G.GENERAL) do add("- " .. l) end
  if ns.Timers and ns.Timers.state and ns.Timers.state.key == key then
    local hint = ns.Timers.Hint and ns.Timers.Hint()
    if hint then add(" "); add(S.BLUE .. "Right now|r"); add(hint) end
  end
  return L
end
