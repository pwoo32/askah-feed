-- !QuietErrors: catches Lua errors and keeps them in a list instead of
-- popping up the error window. It only replaces the game's error handler;
-- it never touches any Blizzard frame (so AH posting etc. is unaffected).
-- /errors        show the list (text is selectable, Ctrl+C to copy)
-- /errors clear  empty the list
-- /errors popup  let errors pop up again for this session (to check one)

local MAX = 60
local db
local session = { new = 0, seen = {} }
local pending = {}       -- errors caught before saved variables load
local inHandler = false
local passThrough = false
local blizzHandler       -- the handler that was set before ours
local lastNotice = 0

local function Notice()
  local now = GetTime and GetTime() or 0
  if now - lastNotice < 10 then return end
  lastNotice = now
  if DEFAULT_CHAT_FRAME then
    DEFAULT_CHAT_FRAME:AddMessage(("|cff33ff99QuietErrors|r: %d Lua error%s caught this session. Type /errors to see them.")
      :format(session.new, session.new == 1 and "" or "s"))
  end
end

local function Store(e)
  if not db then pending[#pending + 1] = e; return end
  for i, old in ipairs(db.list) do
    if old.msg == e.msg then
      old.count = (old.count or 1) + 1
      old.time = e.time
      table.remove(db.list, i)
      table.insert(db.list, 1, old)
      return
    end
  end
  table.insert(db.list, 1, e)
  while #db.list > MAX do table.remove(db.list) end
end

local function Handler(msg, ...)
  if inHandler then return end
  inHandler = true
  pcall(function()
    msg = tostring(msg)
    local stack = debugstack and debugstack(3) or ""
    Store({ msg = msg, stack = stack, time = date("%Y-%m-%d %H:%M:%S"), count = 1 })
    if not session.seen[msg] then
      session.seen[msg] = true
      session.new = session.new + 1
      if C_Timer and C_Timer.After then C_Timer.After(0, Notice) else Notice() end
    end
  end)
  inHandler = false
  if passThrough and blizzHandler then return blizzHandler(msg, ...) end
end

local function Install()
  local cur = geterrorhandler()
  if cur ~= Handler then
    blizzHandler = cur
    seterrorhandler(Handler)
  end
end
Install()

-- the list window
local win
local function Show()
  if not win then
    win = CreateFrame("Frame", "QuietErrorsFrame", UIParent, "BasicFrameTemplateWithInset")
    win:SetSize(720, 440)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetMovable(true); win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    tinsert(UISpecialFrames, "QuietErrorsFrame")
    win.title = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    win.title:SetPoint("TOP", 0, -5)
    win.title:SetText("Lua errors (newest first)")
    local sf = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 12, -30); sf:SetPoint("BOTTOMRIGHT", -32, 12)
    local eb = CreateFrame("EditBox", nil, sf)
    eb:SetMultiLine(true); eb:SetAutoFocus(false)
    eb:SetFontObject(ChatFontNormal); eb:SetWidth(660)
    eb:SetScript("OnEscapePressed", function() win:Hide() end)
    sf:SetScrollChild(eb)
    win.eb = eb
  end
  local out = {}
  if #db.list == 0 then out[1] = "No errors caught." end
  for i, e in ipairs(db.list) do
    out[#out + 1] = ("|cffffd100%d. %s  (x%d)|r\n%s\n%s\n"):format(i, e.time or "?", e.count or 1, e.msg or "", e.stack or "")
  end
  win.eb:SetText(table.concat(out, "\n"))
  win.eb:SetCursorPosition(0)
  win:Show()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name == "!QuietErrors" then
    QuietErrorsDB = QuietErrorsDB or {}
    db = QuietErrorsDB
    db.list = db.list or {}
    for _, e in ipairs(pending) do Store(e) end
    pending = {}
  end
  -- some addons (and Blizzard's debug tools) set their own handler; take it back
  Install()
end)

SLASH_QUIETERRORS1 = "/errors"
SlashCmdList.QUIETERRORS = function(arg)
  arg = (arg or ""):lower()
  if not db then return end
  if arg == "clear" then
    wipe(db.list); session.new = 0; wipe(session.seen)
    print("|cff33ff99QuietErrors|r: list cleared.")
  elseif arg == "popup" then
    passThrough = not passThrough
    print("|cff33ff99QuietErrors|r: error popups " .. (passThrough and "ON for this session." or "OFF."))
  else
    Show()
  end
end
