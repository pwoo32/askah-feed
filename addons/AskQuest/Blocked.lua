-- Blocked.lua
-- Names the addon behind "Interface action failed because of an AddOn".
-- The game only prints that generic line; the ADDON_ACTION_BLOCKED and
-- ADDON_ACTION_FORBIDDEN events carry the addon's name and the function it
-- was stopped from calling. This records them (AskQuestDB.blocked, last 30)
-- and prints one line per addon + function per session.
--   /aq blocked        list what was recorded
--   /aq blocked clear  forget the list
local _, ns = ...

local MAX = 30
local seen = {}

local function Say(text)
  if ns.Print then ns.Print(text) else print("|cff33ccffAskQuest|r " .. text) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_ACTION_BLOCKED")
ev:RegisterEvent("ADDON_ACTION_FORBIDDEN")
ev:SetScript("OnEvent", function(_, event, addon, func)
  addon, func = tostring(addon or "?"), tostring(func or "?")
  AskQuestDB = AskQuestDB or {}
  AskQuestDB.blocked = AskQuestDB.blocked or {}
  local list = AskQuestDB.blocked
  local zone = GetRealZoneText and GetRealZoneText() or ""
  local fight = InCombatLockdown and InCombatLockdown() or false
  table.insert(list, 1, { t = time(), kind = (event == "ADDON_ACTION_FORBIDDEN") and "forbidden" or "blocked",
    addon = addon, func = func, zone = zone, combat = fight })
  while #list > MAX do table.remove(list) end
  local key = addon .. "|" .. func
  if not seen[key] then
    seen[key] = true
    Say(("|cffff8040%s|r was blocked from |cffffd200%s|r%s. That is the \"Interface action failed\" line. /aq blocked lists them.")
      :format(addon, func, fight and " (in combat)" or ""))
  end
end)

local function List(clear)
  AskQuestDB.blocked = AskQuestDB.blocked or {}
  if clear then AskQuestDB.blocked = {} wipe(seen) Say("blocked-action list cleared.") return end
  local list = AskQuestDB.blocked
  if #list == 0 then Say("no addon has been blocked since this list started.") return end
  Say(("last %d blocked actions (newest first):"):format(#list))
  for i, b in ipairs(list) do
    print(("  %s  |cffff8040%s|r -> %s  %s%s%s"):format(date("%b %d %H:%M", b.t or 0), b.addon or "?", b.func or "?",
      b.zone or "", b.combat and ", in combat" or "", b.kind == "forbidden" and ", forbidden" or ""))
    if i >= 15 then break end
  end
end

local orig = SlashCmdList.ASKQUEST
SlashCmdList.ASKQUEST = function(msg)
  local lower = strtrim(msg or ""):lower()
  if lower == "blocked" then return List(false) end
  if lower == "blocked clear" then return List(true) end
  if orig then return orig(msg) end
end
