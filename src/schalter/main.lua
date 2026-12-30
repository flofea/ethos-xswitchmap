-- Schalterplan: zeigt, was auf welchem Schalter liegt (FrSky Ethos, X18 / X20RS)
-- Liest Mischer, Flugphasen, logische Schalter und Timer automatisch aus.
-- Eigene Namen und Beschreibungen haben immer Vorrang.
-- Skript: SCRIPTS:/schalter/   Eigene Daten: LOGS:/schalterplan/

local BASE = "SCRIPTS:/schalter/"
-- Eigene Daten liegen getrennt, weil Updates und Deploys den Skriptordner leeren
local DATA = "LOGS:/schalterplan/"
local SYS = system.getVersion()
local BOARD = string.lower(SYS.board or "")
local CAN_READ_MIXES = model.getMix ~= nil          -- ab Ethos 26.2.2

local AUTO, UP, MID, DOWN = 0, 1, 2, 3
local POS = { UP, MID, DOWN }

-- Anordnung wie am Sender, von oben nach unten (Schalterindex: SA = 0, SB = 1, ...)
local LEFT_SWITCHES  = { 5, 4, 1, 0, 8 }             -- SF SE SB SA SI
local RIGHT_SWITCHES = { 7, 6, 2, 3, 9 }             -- SH SG SC SD SJ
local TWO_POS = { [5] = true, [7] = true, [8] = true, [9] = true }

local MIX_KEYS = { throttle = "@i18n(mix.throttle)@", butterfly = "@i18n(mix.butterfly)@", airbrake = "@i18n(mix.airbrake)@", camber = "@i18n(mix.camber)@",
  ailerons = "@i18n(mix.ailerons)@", elevators = "@i18n(mix.elevators)@", rudders = "@i18n(mix.rudders)@", flaps = "@i18n(mix.flaps)@", snaproll = "@i18n(mix.snaproll)@" }
local ACTIONS = { weight = "@i18n(action.weight)@", offset = "@i18n(action.offset)@", curve = "@i18n(action.curve)@", differential = "@i18n(action.differential)@", slow = "@i18n(action.slow)@", trim = "@i18n(action.trim)@" }

local WHOLE = { [UP] = "@i18n(input.up)@", [MID] = "@i18n(input.mid)@", [DOWN] = "@i18n(input.down)@" }
-- bewusst nicht "frei": Spezialfunktionen und Variablen kann ein Widget nicht lesen
local NOTHING = CAN_READ_MIXES and "@i18n(state.nothing)@" or "@i18n(state.unreadable)@"
local STEPS_IDLE = "fertig"

---------------------------------------------------------------------------------------------------
-- Dateien
---------------------------------------------------------------------------------------------------
local function modelFile()
  local n = model.name() or ""
  if n == "" then n = "ohne_name" end
  return "modelle/" .. string.gsub(n, "[^%w_-]", "_") .. ".lua"
end

local function makeFolders()                         -- os.mkdir legt nur eine Ebene an
  for _, dir in ipairs({ "LOGS:", "LOGS:/schalterplan", "LOGS:/schalterplan/modelle", "LOGS:/schalterplan/foto" }) do
    if not os.stat(dir) then os.mkdir(dir) end
  end
end

local function loadTable(path)
  if not os.stat(path) then return nil end
  local chunk = loadfile(path)
  if not chunk then return nil end
  local ok, t = pcall(chunk)
  if ok and type(t) == "table" then return t end
  return nil
end

local function writeValue(f, v, indent)
  if type(v) == "table" then
    f:write("{\n")
    for k, x in pairs(v) do
      f:write(indent, "  [", type(k) == "string" and string.format("%q", k) or tostring(k), "] = ")
      writeValue(f, x, indent .. "  ")
      f:write(",\n")
    end
    f:write(indent, "}")
  elseif type(v) == "string" then
    f:write(string.format("%q", v))
  else
    f:write(tostring(v))
  end
end

local function saveTable(path, t)
  makeFolders()
  local f = io.open(path, "w")
  if not f then
    print("[schalter] kann nicht schreiben: " .. path)
    return false
  end
  f:write("return ")
  writeValue(f, t, "")
  f:write("\n")
  f:close()
  return true
end

---------------------------------------------------------------------------------------------------
-- Bedienelemente
---------------------------------------------------------------------------------------------------
local function newControl(id, label, kind, source, member)
  return { id = id, label = label, kind = kind, source = source, member = member,
    two = kind ~= "switch" or TWO_POS[member] or false, pos = nil, value = nil, uses = {}, box = {} }
end

local function getSource(category, member)
  local s = system.getSource({ category = category, member = member })
  if not s then return nil end
  local n = s:name()
  if not n or n == "" or n == "---" then return nil end
  return s, n
end

local function buildControls(w)
  w.controls, w.byId = {}, {}
  w.pages = { { {}, {} }, { {}, {} } }
  local function add(list, id, label, kind, category, member)
    if w.byId[id] then return end
    local s = getSource(category, member)
    if not s then return end
    local c = newControl(id, label, kind, s, member)
    w.controls[#w.controls + 1] = c
    w.byId[id] = c
    list[#list + 1] = c
  end
  for _, m in ipairs(LEFT_SWITCHES) do add(w.pages[1][1], "SW" .. m, "S" .. string.char(65 + m), "switch", CATEGORY_SWITCH, m) end
  for _, m in ipairs(RIGHT_SWITCHES) do add(w.pages[1][2], "SW" .. m, "S" .. string.char(65 + m), "switch", CATEGORY_SWITCH, m) end
  -- Potis und Schieber: die Nummern haben Lücken (X20RS: S1, S2, dann S3), daher die Liste von Ethos nehmen
  local analogs = {}
  local list = system.getSources and system.getSources(CATEGORY_ANALOG)
  if type(list) == "table" then
    for _, s in ipairs(list) do if s:member() >= 4 then analogs[#analogs + 1] = s:member() end end
  else
    for _, m in ipairs(SYS.lcdWidth > 480 and { 4, 5, 8, 9, 10 } or { 4, 5, 6, 7 }) do
      if getSource(CATEGORY_ANALOG, m) then analogs[#analogs + 1] = m end
    end
  end
  local n = #analogs
  if n >= 2 then
    add(w.pages[2][1], "AN" .. analogs[n - 1], "LS", "analog", CATEGORY_ANALOG, analogs[n - 1])
    add(w.pages[2][2], "AN" .. analogs[n], "RS", "analog", CATEGORY_ANALOG, analogs[n])
  end
  for i = 1, n - 2 do
    add(w.pages[2][i == 1 and 1 or 2], "AN" .. analogs[i], "S" .. i, "analog", CATEGORY_ANALOG, analogs[i])
  end
  for m = 0, 2 do add(w.pages[2][1], "FS" .. m, "F" .. (m + 1), "fs", CATEGORY_FUNCTION_SWITCH, m) end
  for m = 3, 5 do add(w.pages[2][2], "FS" .. m, "F" .. (m + 1), "fs", CATEGORY_FUNCTION_SWITCH, m) end
end

---------------------------------------------------------------------------------------------------
-- Modell auslesen (ein Eintrag je wakeup, damit nichts ruckelt)
---------------------------------------------------------------------------------------------------
local function addUse(scan, id, pos, subject, detail)
  local list = scan.uses[id]
  if not list then list = {}; scan.uses[id] = list end
  for i = 1, #list do
    local u = list[i]
    if u.pos == pos and u.subject == subject and u.detail == detail then return end
  end
  list[#list + 1] = { pos = pos, subject = subject, detail = detail }
end

local function inverted(s)
  local o = s:options()
  return type(o) == "number" and o % 2 == 1
end

local function addRef(scan, s, subject, detail)
  if type(s) ~= "userdata" then return end
  local cat, m = s:category(), s:member()
  if cat == CATEGORY_SWITCH_POSITION then
    local id, p = "SW" .. (m // 3), m % 3 + 1
    if inverted(s) then
      for i = 1, 3 do if i ~= p then addUse(scan, id, i, subject, detail) end end
    else
      addUse(scan, id, p, subject, detail)
    end
  elseif cat == CATEGORY_SWITCH then
    addUse(scan, "SW" .. m, AUTO, subject, detail)
  elseif cat == CATEGORY_ANALOG then
    addUse(scan, "AN" .. m, AUTO, subject, detail)
  elseif cat == CATEGORY_FUNCTION_SWITCH then
    addUse(scan, "FS" .. m, detail == "@i18n(use.controls)@" and AUTO or (inverted(s) and UP or DOWN), subject, detail)
  elseif cat == CATEGORY_LOGIC_SWITCH then
    local l = scan.logic[m]
    if not l then l = {}; scan.logic[m] = l end
    for i = 1, #l do if l[i] == subject then return end end
    l[#l + 1] = subject
  end
end

local function valueText(v)
  if type(v) == "number" then
    if v == math.floor(v) then return string.format("%d %%", v) end
    return string.format("%.1f %%", v)
  elseif type(v) == "userdata" then
    return v:name()
  end
  return nil
end

-- Mischer sind verschachtelte Tabellen; jede Quelle darin ist ein möglicher Schalter
-- Bei Raten auch den Grundwert zeigen, der in den übrigen Stellungen gilt
local function addDefaultRate(scan, t, subject)
  local switch, seen = nil, {}
  for _, r in pairs(t.rates) do
    local s = r.condition
    if type(s) ~= "userdata" or s:category() ~= CATEGORY_SWITCH_POSITION or inverted(s) then return end
    local m = s:member()
    if switch and switch ~= m // 3 then return end
    switch = m // 3
    seen[m % 3 + 1] = true
  end
  local text = switch and valueText(t.defaultValue)
  if not text then return end
  for i = 1, 3 do if not seen[i] then addUse(scan, "SW" .. switch, i, subject, text) end end
end

local function walkMix(scan, t, subject, context, depth)
  if depth > 6 then return end
  if type(t.rates) == "table" and context == "@i18n(action.weight)@" then addDefaultRate(scan, t, subject) end
  for k, v in pairs(t) do
    if type(v) == "userdata" then
      local detail = context
      if k == "input" then
        detail = "@i18n(use.controls)@"
      elseif k == "condition" and t.value ~= nil then
        detail = valueText(t.value)
        if context and context ~= "@i18n(action.weight)@" then detail = context .. " " .. (detail or "") end
      elseif k == "activeCondition" and t.key == "offset" then
        detail = "@i18n(action.offsetValue)@" .. (valueText(t.offsetActive) or "")
      elseif k == "activeCondition" and t.key == "weight" and type(t.weight) == "table" then
        detail = valueText(t.weight.defaultValue)
      elseif k == "activeCondition" and depth == 0 then
        detail = "@i18n(use.on)@"
      end
      addRef(scan, v, subject, detail or "@i18n(use.on)@")
    elseif type(v) == "table" and k ~= "channels" and k ~= "activeFlightModes" then
      local c = context
      if type(k) == "string" then
        if k == "cut" then c = "@i18n(mix.cut)@" elseif k == "hold" then c = "@i18n(mix.hold)@"
        elseif k ~= "rates" and k ~= "actions" and k ~= "multiCurves" then c = ACTIONS[k] or k end
      elseif v.key then
        c = ACTIONS[v.key] or v.key
      end
      walkMix(scan, v, subject, c, depth + 1)
    end
  end
end

local scanSteps = {
  mixes = function(scan)
    local mix = CAN_READ_MIXES and model.getMix(scan.i) or nil
    if not mix then return "phases" end
    local subject = mix.name
    if not subject or subject == "" then subject = MIX_KEYS[mix.key] or mix.key or "@i18n(mix.other)@" end
    walkMix(scan, mix, subject, nil, 0)
  end,
  phases = function(scan)
    local fm = model.getFlightMode and scan.i < 100 and model.getFlightMode(scan.i) or nil
    if not fm then return "timers" end
    if scan.i > 0 then
      local n = fm:name()
      addRef(scan, fm:activeCondition(), (n and n ~= "") and n or ("@i18n(use.phase)@" .. scan.i), "@i18n(use.active)@")
    end
  end,
  timers = function(scan)
    local t = scan.i < 8 and model.getTimer(scan.i) or nil
    if not t then return "logic" end
    local n = t:name()
    if not n or n == "" then n = "@i18n(use.timer)@" .. (scan.i + 1) end
    addRef(scan, t:startCondition(), n, "@i18n(timer.start)@")
    addRef(scan, t:stopCondition(), n, "@i18n(timer.stop)@")
    addRef(scan, t:resetCondition(), n, "@i18n(timer.reset)@")
  end,
  logic = function(scan)
    local ls = model.getLogicSwitch and scan.i < 100 and model.getLogicSwitch(scan.i) or nil
    if not ls then return STEPS_IDLE end
    local n = ls:name()
    if not n or n == "" then n = "@i18n(use.logicNumber)@" .. (scan.i + 1) end
    local used = scan.logic[scan.i]
    local detail = used and ("> " .. table.concat(used, ", ")) or "@i18n(use.logic)@"
    addRef(scan, ls:activeCondition(), n, detail)
    for _, v in pairs(ls:values() or {}) do addRef(scan, v, n, detail) end
  end,
}

local function startScan(w)
  w.scan = { step = "mixes", i = 0, uses = {}, logic = {} }
end

-- Texte je Element vorbereiten, damit paint nichts mehr rechnen muss
local function joinUses(c, pos)
  local out, single = {}, #c.subjects == 1
  for i = 1, #c.uses do
    local u = c.uses[i]
    local detail = u.pos == pos and u.detail or nil
    if u.pos == AUTO and c.kind ~= "analog" then       -- Schalter ist Eingang eines Mischers
      detail = c.kind == "fs" and (pos == UP and "@i18n(fs.off)@" or "@i18n(fs.on)@") or WHOLE[pos]
    end
    if detail then out[#out + 1] = single and detail or (u.subject .. " " .. detail) end
  end
  return #out > 0 and table.concat(out, ", ") or nil
end

local function prepare(w)
  local d, free = w.data, 0
  for _, c in ipairs(w.controls) do
    c.subjects = {}
    local seen = {}
    for i = 1, #c.uses do
      local s = c.uses[i].subject
      if not seen[s] then seen[s] = true; c.subjects[#c.subjects + 1] = s end
    end
    c.autoName = #c.subjects > 0 and table.concat(c.subjects, ", ") or nil
    local own = d.name[c.id]
    c.own = own ~= nil and own ~= ""
    c.title = c.own and own or c.autoName or NOTHING
    c.used = c.own or c.autoName ~= nil
    c.auto, c.text = {}, {}
    for _, p in ipairs(POS) do
      c.auto[p] = joinUses(c, p)
      local t = d.pos[c.id .. "_" .. p]
      if t and t ~= "" then c.text[p] = t; c.used = true else c.text[p] = c.auto[p] end
    end
    c.whole = c.kind == "analog" and joinUses(c, AUTO) or nil
    c.note = d.note[c.id]
    if not c.used then free = free + 1 end
  end
  w.free = free
  w.cache, w.cacheSize = {}, 0
end

local function stepScan(w)
  local scan = w.scan
  if not scan then return end
  local ok, nextStep = pcall(scanSteps[scan.step], scan)
  if not ok then print("[schalter] " .. scan.step .. " " .. scan.i .. ": " .. tostring(nextStep)) end
  if ok and nextStep then
    scan.step, scan.i = nextStep, 0
    if nextStep == STEPS_IDLE then
      for _, c in ipairs(w.controls) do c.uses = scan.uses[c.id] or {} end
      w.scan = nil
      prepare(w)
      lcd.invalidate()
    end
  else
    scan.i = scan.i + 1
  end
end

---------------------------------------------------------------------------------------------------
-- Layout und Foto
---------------------------------------------------------------------------------------------------
local function loadPhoto(w)
  local family = SYS.lcdWidth <= 480 and "x18" or "x20rs"      -- z. B. X18SE nutzt die X18-Dateien
  local file, points = nil, nil
  for _, root in ipairs({ DATA, BASE }) do                     -- eigenes Foto vor mitgelieferter Zeichnung
    for _, base in ipairs({ BOARD, family }) do
      for _, ext in ipairs({ ".jpg", ".png", ".bmp" }) do
        local path = root .. "foto/" .. base .. ext
        if not file and os.stat(path) then file = path end
      end
      points = points or loadTable(root .. "foto/punkte_" .. base .. ".lua")
    end
  end
  w.photo = file and lcd.loadBitmap(file) or nil
  w.spotFile = DATA .. "foto/punkte_" .. BOARD .. ".lua"
  w.spots = points or {}
end

local function fitPhoto(w, x, y, bw, bh)
  local iw, ih = 1, 1
  if w.photo then iw, ih = w.photo:width(), w.photo:height() end
  if not iw or iw < 1 or not ih or ih < 1 then iw, ih = 11, 10 end
  local s = math.min(bw / iw, bh / ih)
  local pw, ph = math.floor(iw * s), math.floor(ih * s)
  return { x = x + (bw - pw) // 2, y = y + (bh - ph) // 2, w = pw, h = ph }
end

local function layout(w, W, H)
  local L = { W = W, H = H, big = W >= 640 }
  L.head = L.big and 36 or 24
  L.foot = L.big and 42 or 32
  L.gap = L.big and 5 or 3
  L.col = math.floor(W * (L.big and 0.285 or 0.295))
  L.top = L.head + L.gap
  L.bottom = H - L.foot - L.gap
  L.badge = L.big and 42 or 27
  local cx = L.gap + L.col + L.gap * 2
  L.mid = { x = cx, w = W - 2 * cx }
  local area = L.bottom - L.top
  local ph = math.floor(area * (L.big and 0.65 or 0.58))
  L.photo = fitPhoto(w, L.mid.x, L.top, L.mid.w, ph)
  L.panel = { x = L.mid.x, y = L.top + ph + L.gap, w = L.mid.w, h = area - ph - L.gap }
  for p = 1, 2 do
    for side = 1, 2 do
      local list = w.pages[p][side]
      local rows = math.max(5, #w.pages[p][1], #w.pages[p][2])
      local h = (area - (rows - 1) * L.gap) / rows
      for i, c in ipairs(list) do
        c.box = { x = side == 1 and L.gap or W - L.gap - L.col, y = math.floor(L.top + (i - 1) * (h + L.gap)), w = L.col, h = math.floor(h), side = side }
      end
    end
  end
  local bw, y, h = L.big and 150 or 96, H - L.foot, L.foot - L.gap
  L.buttons = {
    { id = "page1", text = "@i18n(button.switches)@", x = L.gap, y = y, w = bw, h = h },
    { id = "page2", text = "@i18n(button.controls)@", x = L.gap * 2 + bw, y = y, w = bw, h = h },
    { id = "edit", text = "@i18n(button.edit)@", x = W - L.gap - bw, y = y, w = bw, h = h },
  }
  L.place = fitPhoto(w, L.gap, L.top, W - 2 * L.gap, L.bottom - L.top)
  L.placeButtons = {
    { id = "skip", text = "@i18n(button.next)@", x = W - L.gap - bw, y = y, w = bw, h = h },
    { id = "done", text = "@i18n(button.done)@", x = L.gap, y = y, w = bw, h = h },
  }
  w.L = L
end

---------------------------------------------------------------------------------------------------
-- Zeichnen
---------------------------------------------------------------------------------------------------
local C = {}
local function colors()
  C.bg = lcd.themeColor(THEME_PAGE_BGCOLOR or THEME_DEFAULT_BGCOLOR)
  C.card = lcd.themeColor(THEME_PRIMARY_BGCOLOR or THEME_DEFAULT_BGCOLOR)
  C.text = lcd.themeColor(THEME_PRIMARY_COLOR or THEME_DEFAULT_COLOR)
  C.dim = lcd.themeColor(THEME_SECONDARY_COLOR or THEME_DEFAULT_COLOR)
  C.hi = lcd.themeColor(THEME_HIGHLIGHT_COLOR or THEME_FOCUS_COLOR)
  C.hiText = lcd.themeColor(THEME_HIGHLIGHT_CONTRASTING_COLOR or THEME_FOCUS_BGCOLOR)
end

-- Text auf Breite kürzen (UTF-8-sicher), Ergebnis merken
local function fit(w, text, font, maxW)
  lcd.font(font)
  local key = font .. "|" .. maxW .. "|" .. text
  local hit = w.cache[key]
  if hit then return hit end
  local out = text
  if lcd.getTextSize(text) > maxW then
    local n = #text
    repeat
      -- ganze Zeichen entfernen: Folgebytes (0x80-0xBF) gehören zum vorigen Zeichen
      while n > 1 and string.byte(text, n) >= 0x80 and string.byte(text, n) < 0xC0 do n = n - 1 end
      n = n - 1
      out = string.gsub(string.sub(text, 1, n), "[%s,>]+$", "") .. "..."
    until n <= 1 or lcd.getTextSize(out) <= maxW
  end
  if w.cacheSize > 250 then w.cache, w.cacheSize = {}, 0 end
  w.cache[key] = out
  w.cacheSize = w.cacheSize + 1
  return out
end

-- An Kommas umbrechen, höchstens maxLines Zeilen
local function wrap(w, text, font, maxW, maxLines)
  lcd.font(font)
  local out, line = {}, ""
  for part in string.gmatch(text, "[^,]+") do
    part = string.gsub(part, "^%s+", "")
    local try = line == "" and part or (line .. ", " .. part)
    if line ~= "" and lcd.getTextSize(try) > maxW and #out + 1 < maxLines then
      out[#out + 1] = line .. ","
      line = part
    else
      line = try
    end
  end
  out[#out + 1] = line
  for i = 1, #out do out[i] = fit(w, out[i], font, maxW) end
  return out
end

-- Stellungssymbol: Dreieck hoch, Balken, Dreieck runter
local function drawPos(x, y, s, pos)
  if pos == UP then lcd.drawFilledTriangle(x, y + s, x + s, y + s, x + s // 2, y)
  elseif pos == DOWN then lcd.drawFilledTriangle(x, y, x + s, y, x + s // 2, y + s)
  else lcd.drawFilledRectangle(x, y + s // 2 - 1, s, 3) end
end

local function currentText(c)
  if c.kind == "analog" then return c.value and string.format("%d %%", c.value) or "" end
  local t = c.pos and c.text[c.pos]
  if t then return t end
  return "-"
end

local function drawCard(w, c, selected)
  local L, b = w.L, c.box
  lcd.color(C.card)
  lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  -- Kennung mit Stellungsanzeige
  lcd.color(selected and C.hi or C.bg)
  lcd.drawFilledRectangle(b.x + 2, b.y + 2, L.badge, b.h - 4)
  lcd.font(L.big and FONT_M or FONT_S)
  local _, th = lcd.getTextSize("SA")
  lcd.color(selected and C.hiText or (c.used and C.text or C.dim))
  local pip = L.big and 9 or 6
  local ty = b.y + (b.h - th - pip - 2) // 2
  lcd.drawText(b.x + 2 + L.badge // 2, ty, c.label, TEXT_CENTERED)
  local py, on = ty + th + 1, selected and C.hiText or C.hi
  if c.kind == "analog" then
    local bw = L.badge - 8
    lcd.drawRectangle(b.x + 6, py, bw, pip - 2)
    lcd.color(on)
    lcd.drawFilledRectangle(b.x + 6, py, math.floor(bw * ((c.value or 0) + 100) / 200), pip - 2)
  else
    local n = c.two and 2 or 3
    local step = pip + 3
    local px = b.x + 2 + (L.badge - n * step + 3) // 2
    for i = 1, n do
      local p = c.two and (i == 1 and UP or DOWN) or i
      if c.pos == p then
        lcd.color(on)
        lcd.drawFilledRectangle(px, py, pip, pip)
      else
        lcd.color(selected and C.hiText or C.dim)
        lcd.drawRectangle(px, py, pip, pip)
      end
      px = px + step
    end
  end
  -- Name und aktuelle Stellung
  local x = b.x + L.badge + (L.big and 10 or 6)
  local tw = b.x + b.w - x - 3
  local f1, f2 = L.big and FONT_S or FONT_XS, L.big and FONT_XS or FONT_XXS
  if not c.used then
    lcd.color(C.dim)
    lcd.font(f1)
    local _, h = lcd.getTextSize("A")
    lcd.drawText(x, b.y + (b.h - h) // 2, fit(w, NOTHING, f1, tw))
    return
  end
  local title = fit(w, c.title, f1, tw)
  local _, h1 = lcd.getTextSize("A")
  lcd.font(f2)
  local _, h2 = lcd.getTextSize("A")
  local y = b.y + (b.h - h1 - h2) // 2
  lcd.font(f1)
  lcd.color(C.text)
  lcd.drawText(x, y, title)
  local s = L.big and 9 or 7
  lcd.color(C.hi)
  if c.kind ~= "analog" and c.pos then
    drawPos(x, y + h1 + (h2 - s) // 2, s, c.pos)
    x, tw = x + s + 5, tw - s - 5
  end
  local cur = fit(w, currentText(c), f2, tw)
  lcd.color(C.dim)
  lcd.drawText(x, y + h1, cur)
end

local function drawButton(b, active)
  lcd.color(active and C.hi or C.card)
  lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  lcd.font(FONT_S)
  local _, th = lcd.getTextSize("A")
  lcd.color(active and C.hiText or C.text)
  lcd.drawText(b.x + b.w // 2, b.y + (b.h - th) // 2, b.text, TEXT_CENTERED)
end

local function drawPhoto(w, r)
  if w.photo then
    lcd.drawBitmap(r.x, r.y, w.photo, r.w, r.h)
  else
    lcd.color(C.dim)
    lcd.drawRectangle(r.x, r.y, r.w, r.h)
    lcd.font(FONT_XS)
    lcd.drawText(r.x + r.w // 2, r.y + r.h // 2, "@i18n(view.noPhoto)@", TEXT_CENTERED)
  end
end

local function drawSpot(w, c, r, strong)
  local s = w.spots[c.id]
  if not s then return end
  local x, y = math.floor(r.x + s[1] * r.w), math.floor(r.y + s[2] * r.h)
  local rad = w.L.big and 6 or 4
  if strong then
    lcd.color(C.hiText)
    lcd.drawFilledCircle(x, y, rad + 4)
    lcd.color(C.hi)
    lcd.drawFilledCircle(x, y, rad + 2)
  else
    lcd.color(C.bg)
    lcd.drawFilledCircle(x, y, rad)
    lcd.color(c.used and C.hi or C.dim)
    lcd.drawFilledCircle(x, y, rad - 2)
  end
  return x, y
end

local function drawPanel(w, c)
  local L, p = w.L, w.L.panel
  lcd.color(C.card)
  lcd.drawFilledRectangle(p.x, p.y, p.w, p.h)
  local pad = L.big and 8 or 5
  local x, y, tw = p.x + pad, p.y + (L.big and 5 or 3), p.w - 2 * pad
  if not c then
    lcd.color(C.dim)
    lcd.drawText(x, y, fit(w, "@i18n(view.hint)@", L.big and FONT_S or FONT_XS, tw))
    return
  end
  local f1, f2 = L.big and FONT_M or FONT_S, L.big and FONT_S or FONT_XS
  local title = fit(w, c.label .. "  " .. c.title, f1, tw)
  local _, h1 = lcd.getTextSize("A")
  lcd.color(C.text)
  lcd.drawText(x, y, title)
  y = y + h1 + (L.big and 4 or 1)
  lcd.font(f2)
  local _, h2 = lcd.getTextSize("A")
  -- Die aktive Stellung darf über mehrere Zeilen laufen, solange unten Platz bleibt
  local function row(pos, text, spare)
    if y + h2 > p.y + p.h then return end
    local rx, active, lines = x, pos and c.pos == pos, 1
    local s = L.big and 10 or 7
    if pos then rx = rx + s + 7 end
    if active then
      local parts = wrap(w, text, f2, x + tw - rx, math.max(1, math.floor((p.y + p.h - y) / h2) - (spare or 0)))
      lines = #parts
      lcd.color(C.hi)
      lcd.drawFilledRectangle(p.x + 2, y, p.w - 4, h2 * lines)
      lcd.color(C.hiText)
      for i = 1, lines do lcd.drawText(rx, y + (i - 1) * h2, parts[i]) end
    else
      lcd.color(C.dim)
      lcd.drawText(rx, y, fit(w, text, f2, x + tw - rx))
    end
    if pos then drawPos(x, y + (h2 - s) // 2, s, pos) end
    y = y + h2 * lines
  end
  if c.kind == "analog" then
    row(nil, currentText(c))
    if c.whole and c.own then row(nil, c.whole) end
  else
    local spare = (c.two and 1 or 2) + ((c.note and c.note ~= "") and 1 or 0)
    local onlyActive = math.floor((p.y + p.h - y) / h2) < (c.two and 2 or 3)   -- zu wenig Platz
    for _, pos in ipairs(POS) do
      if not (c.two and pos == MID) and not (onlyActive and c.pos ~= pos) then
        row(pos, c.text[pos] or "-", onlyActive and 0 or spare)
        spare = spare - 1
      end
    end
  end
  if c.note and c.note ~= "" then row(nil, c.note) end
end

local function paintView(w)
  local L = w.L
  lcd.color(C.text)
  lcd.drawText(L.gap + 2, 2, fit(w, model.name() or "", L.big and FONT_L or FONT_M, L.W // 2 - 10))
  local info = CAN_READ_MIXES and (w.free .. "@i18n(view.empty)@") or "@i18n(view.oldFirmware)@"
  if w.scan then info = "@i18n(view.reading)@" end
  lcd.color(C.dim)
  lcd.font(L.big and FONT_S or FONT_XS)
  local _, th = lcd.getTextSize("A")
  lcd.drawText(L.W - L.gap - 2, (L.head - th) // 2, info, TEXT_RIGHT)

  local sel = w.sel
  local page = w.pages[w.page]
  drawPhoto(w, L.photo)
  for side = 1, 2 do
    for _, c in ipairs(page[side]) do
      if c ~= sel then drawSpot(w, c, L.photo, false) end
      drawCard(w, c, c == sel)
    end
  end
  if sel and w.spots[sel.id] and sel.box.x and sel.page == w.page then
    local s, r, b = w.spots[sel.id], L.photo, sel.box
    local x, y = math.floor(r.x + s[1] * r.w), math.floor(r.y + s[2] * r.h)
    local ex = b.side == 1 and b.x + b.w or b.x
    local ey = b.y + b.h // 2
    lcd.color(C.hi)
    lcd.drawLine(ex, ey, x, y)
    lcd.drawLine(ex, ey + 1, x, y + 1)
    drawSpot(w, sel, r, true)
  end
  drawPanel(w, sel)
  for _, b in ipairs(L.buttons) do
    if b.id ~= "edit" or sel then drawButton(b, b.id == "page" .. w.page) end
  end
end

local function paintPlace(w)
  local L, c = w.L, w.controls[w.placeIndex]
  drawPhoto(w, L.place)
  for i, o in ipairs(w.controls) do if i ~= w.placeIndex then drawSpot(w, o, L.place, false) end end
  if c then
    drawSpot(w, c, L.place, true)
    lcd.color(C.text)
    lcd.drawText(L.gap + 2, 2, fit(w, "@i18n(place.title)@" .. c.label .. "  (" .. w.placeIndex .. "/" .. #w.controls .. ")", L.big and FONT_L or FONT_S, L.W - 12))
  end
  for _, b in ipairs(L.placeButtons) do drawButton(b, false) end
end

---------------------------------------------------------------------------------------------------
-- Bearbeiten
---------------------------------------------------------------------------------------------------
local startEdit

local function saveModel(w)
  saveTable(w.file, w.data)
end

local function stopEdit(w)
  form.clear()
  w.mode = "view"
  prepare(w)
  lcd.invalidate()
end

local function editRows(c)
  local rows = { { label = "@i18n(edit.name)@", auto = c.autoName, store = "name", key = c.id } }
  if c.kind ~= "analog" then
    for _, p in ipairs(POS) do
      if not (c.two and p == MID) then
        rows[#rows + 1] = { label = c.kind == "fs" and (p == UP and "@i18n(fs.offTitle)@" or "@i18n(fs.onTitle)@") or nil, pos = p, auto = c.auto[p], store = "pos", key = c.id .. "_" .. p }
      end
    end
  end
  rows[#rows + 1] = { label = "@i18n(edit.note)@", store = "note", key = c.id }
  return rows
end

startEdit = function(w)
  local L, c = w.L, w.sel
  if not c or not L then return end
  form.clear()
  w.mode = "edit"
  w.rows = editRows(c)
  local n = #w.rows
  local step = (L.bottom - L.top) // 5
  local fh = math.min(L.big and 48 or 34, step - 4)
  local fx = math.floor(L.W * 0.42)
  for i, r in ipairs(w.rows) do
    r.y, r.h = L.top + (i - 1) * step, step
    form.addTextField(nil, { x = fx, y = r.y + (step - fh) // 2, w = L.W - fx - L.gap - 4, h = fh },
      function() return w.data[r.store][r.key] or "" end,
      function(v)
        if v == "" then v = nil end
        w.data[r.store][r.key] = v
        saveModel(w)
      end)
  end
  local bw = L.big and 150 or 96
  form.addButton(nil, { x = L.W - L.gap - bw, y = L.H - L.foot, w = bw, h = L.foot - L.gap }, { text = "@i18n(button.done)@", press = function() stopEdit(w) end })
  lcd.invalidate()
end

local function paintEdit(w)
  local L, c = w.L, w.sel
  lcd.color(C.text)
  lcd.drawText(L.gap + 2, 2, fit(w, c.label .. "@i18n(edit.title)@", L.big and FONT_L or FONT_M, L.W // 2))
  lcd.color(C.dim)
  lcd.font(FONT_XS)
  local _, th = lcd.getTextSize("A")
  lcd.drawText(L.W - L.gap - 2, (L.head - th) // 2, "@i18n(edit.empty)@", TEXT_RIGHT)
  local fx = math.floor(L.W * 0.42)
  for _, r in ipairs(w.rows) do
    local x = L.gap + 4
    lcd.font(L.big and FONT_M or FONT_S)
    local _, h1 = lcd.getTextSize("A")
    local _, h2 = 0, th
    local y = r.y + (r.h - h1 - (r.auto and h2 or 0)) // 2
    lcd.color(r.pos and r.pos == c.pos and C.hi or C.text)
    if r.label then lcd.drawText(x, y, r.label) else drawPos(x, y + h1 // 2 - 6, 13, r.pos); lcd.drawText(x + 22, y, r.pos == UP and "@i18n(edit.up)@" or r.pos == MID and "@i18n(edit.mid)@" or "@i18n(edit.down)@") end
    if r.auto then
      lcd.color(C.dim)
      lcd.drawText(x, y + h1, fit(w, r.auto, FONT_XS, fx - x - 8))
    end
  end
end

---------------------------------------------------------------------------------------------------
-- Handler
---------------------------------------------------------------------------------------------------
local function create()
  local w = { mode = "view", page = 1, sel = nil, free = 0, last = 0, cache = {}, cacheSize = 0 }
  local file = modelFile()
  w.file = DATA .. file
  local d = loadTable(w.file) or loadTable(BASE .. file) or {}   -- zweiter Pfad: Daten aus Version 0.1/0.2
  w.data = { name = d.name or {}, pos = d.pos or {}, note = d.note or {} }
  buildControls(w)
  for p = 1, 2 do for s = 1, 2 do for _, c in ipairs(w.pages[p][s]) do c.page = p end end end
  loadPhoto(w)
  prepare(w)
  startScan(w)
  return w
end

local function build(w)
  if not w then return end
  startScan(w)
  if w.mode == "edit" and w.L then startEdit(w) end
end

local function poll(w)
  local moved, changed = nil, false
  for _, c in ipairs(w.controls) do
    local v = c.source:value()
    if type(v) == "number" then
      if c.kind == "analog" then
        v = math.floor(v * 100 / 1024 + 0.5)
        if c.value == nil or math.abs(v - c.value) >= 2 then
          if c.value ~= nil then moved = c end
          c.value, changed = v, true
        end
      else
        local p = v > 30 and DOWN or (v < -30 and UP or (c.kind == "fs" and UP or MID))
        if p == MID and c.two then c.two = false end   -- Schalter hat doch eine Mitte
        if p ~= c.pos then
          if c.pos ~= nil then moved = c end
          c.pos, changed = p, true
        end
      end
    end
  end
  if moved and w.mode == "view" then
    w.sel, w.page = moved, moved.page
  end
  if changed then lcd.invalidate() end
end

-- "w" fehlt, wenn Ethos nur die Skripte neu lädt (Entwicklermodus)
local function wakeup(w)
  if not w then return end
  if lcd.isVisible and not lcd.isVisible() then return end
  local now = os.clock()
  if now - w.last > 2 and not w.scan then startScan(w) end   -- zurück aus einem Menü: neu einlesen
  w.last = now
  if w.scan then stepScan(w) end
  poll(w)
end

local function paint(w)
  if not w then return end
  local W, H = lcd.getWindowSize()
  colors()
  lcd.color(C.bg)
  lcd.drawFilledRectangle(0, 0, W, H)
  if W < 440 or H < 200 then
    lcd.color(C.text)
    lcd.font(FONT_S)
    lcd.drawText(W // 2, H // 2 - 10, "@i18n(view.tooSmall)@", TEXT_CENTERED)
    return
  end
  if not w.L or w.L.W ~= W or w.L.H ~= H then layout(w, W, H) end
  if w.mode == "edit" then paintEdit(w) elseif w.mode == "place" then paintPlace(w) else paintView(w) end
  --DBG print("U", system.getInstructionsUsage(), system.getMemoryUsage().luaRamAvailable, system.getMemoryUsage().luaBitmapsRamAvailable)
end

local function inside(b, x, y)
  return b.x and x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h
end

local function tap(w, x, y)
  local L = w.L
  if w.mode == "place" then
    for _, b in ipairs(L.placeButtons) do
      if inside(b, x, y) then
        w.placeIndex = w.placeIndex + 1
        if b.id == "done" or w.placeIndex > #w.controls then w.mode = "view" end
        return true
      end
    end
    local c = w.controls[w.placeIndex]
    if c and inside(L.place, x, y) then
      w.spots[c.id] = { (x - L.place.x) / L.place.w, (y - L.place.y) / L.place.h }
      saveTable(w.spotFile, w.spots)
      return true
    end
    return false
  end
  for _, b in ipairs(L.buttons) do
    if inside(b, x, y) then
      if b.id == "edit" then startEdit(w) else w.page = b.id == "page1" and 1 or 2 end
      return true
    end
  end
  for side = 1, 2 do
    for _, c in ipairs(w.pages[w.page][side]) do
      if inside(c.box, x, y) then w.sel = c; return true end
    end
  end
  if w.sel and inside(L.panel, x, y) then startEdit(w); return true end
  return false
end

local function event(w, category, value, x, y)
  if not w or category ~= EVT_TOUCH or w.mode == "edit" or not w.L or not x then return false end
  if value == TOUCH_START then
    w.tx, w.ty = x, y
  elseif value == TOUCH_END and w.tx then
    local far = math.abs(x - w.tx) > 20 or math.abs(y - w.ty) > 20
    w.tx = nil
    if not far and tap(w, x, y) then
      lcd.invalidate()
      return true
    end
  end
  return false
end

local function menu(w)
  if not w then return {} end
  return {
    { "@i18n(menu.place)@", function() w.mode, w.placeIndex = "place", 1; lcd.invalidate() end },
    { "@i18n(menu.rescan)@", function() startScan(w) end },
  }
end

local function init()
  system.registerWidget({ key = "schalt", name = "@i18n(project.name)@", create = create, build = build, wakeup = wakeup,
    paint = paint, event = event, menu = menu, title = false })
end

return { init = init }
