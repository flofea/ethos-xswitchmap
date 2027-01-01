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
-- vor 26.2.2 bleibt das Feld leer, der Grund steht dann einmal unten
local NOTHING = CAN_READ_MIXES and "@i18n(state.nothing)@" or ""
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
local RANK = { motor = 5, phase = 4, mix = 3, timer = 2, logic = 1 }

-- Wichtigste Art gewinnt, sie bestimmt die Farbe des Bedienelements
local function addKind(scan, id, kind)
  local old = scan.kinds[id]
  if not old or RANK[kind] > RANK[old] then scan.kinds[id] = kind end
end

local function addUse(scan, id, pos, subject, detail)
  addKind(scan, id, scan.kind)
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
    if not l.kind or RANK[scan.kind] > RANK[l.kind] then l.kind = scan.kind end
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

local MOTOR_WORDS = { "motor", "throttle", "gas", "impeller", "engine" }
local function isMotor(key, name)
  if key == "throttle" then return true end
  name = string.lower(name)
  for _, word in ipairs(MOTOR_WORDS) do if string.find(name, word, 1, true) then return true end end
  return false
end

local scanSteps = {
  mixes = function(scan)
    local mix = CAN_READ_MIXES and model.getMix(scan.i) or nil
    if not mix then return "phases" end
    local subject = mix.name
    if not subject or subject == "" then subject = MIX_KEYS[mix.key] or mix.key or "@i18n(mix.other)@" end
    scan.kind = isMotor(mix.key, subject) and "motor" or "mix"
    walkMix(scan, mix, subject, nil, 0)
  end,
  phases = function(scan)
    local fm = model.getFlightMode and scan.i < 100 and model.getFlightMode(scan.i) or nil
    if not fm then return "timers" end
    scan.kind = "phase"
    if scan.i > 0 then
      local n = fm:name()
      addRef(scan, fm:activeCondition(), (n and n ~= "") and n or ("@i18n(use.phase)@" .. scan.i), "@i18n(use.active)@")
    end
  end,
  timers = function(scan)
    local t = scan.i < 8 and model.getTimer(scan.i) or nil
    if not t then return "logic" end
    scan.kind = "timer"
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
    scan.kind = used and used.kind or "logic"
    local detail = used and ("> " .. table.concat(used, ", ")) or "@i18n(use.logic)@"
    addRef(scan, ls:activeCondition(), n, detail)
    for _, v in pairs(ls:values() or {}) do addRef(scan, v, n, detail) end
  end,
}

local function startScan(w)
  w.scan = { step = "mixes", i = 0, uses = {}, kinds = {}, logic = {}, kind = "mix" }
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
    if detail then
      if single then out[#out + 1] = detail
      elseif detail == "@i18n(use.active)@" then out[#out + 1] = u.subject     -- Flugphase: der Name genügt
      else out[#out + 1] = u.subject .. " " .. detail end
    end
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
    c.whole = c.kind == "analog" and c.own and c.autoName and ("@i18n(use.controls)@ " .. c.autoName) or nil
    c.note = d.note[c.id]
    if not c.used then free = free + 1 end
    c.color = c.found or (c.used and "own") or "none"
  end
  w.free = free
  w.cache, w.cacheSize, w.blocks = {}, 0, {}
  w.info = CAN_READ_MIXES and (free .. "@i18n(view.empty)@") or "@i18n(view.oldFirmware)@"
end

local function stepScan(w)
  local scan = w.scan
  if not scan then return end
  local ok, nextStep = pcall(scanSteps[scan.step], scan)
  if not ok then print("[schalter] " .. scan.step .. " " .. scan.i .. ": " .. tostring(nextStep)) end
  if ok and nextStep then
    scan.step, scan.i = nextStep, 0
    if nextStep == STEPS_IDLE then
      for _, c in ipairs(w.controls) do c.uses, c.found = scan.uses[c.id] or {}, scan.kinds[c.id] end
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
  local big = W >= 640
  local L = { W = W, H = H, big = big }
  -- Rahmen für Bearbeiten und Punkte setzen
  L.gap = big and 5 or 3
  L.head = big and 36 or 24
  L.foot = big and 42 or 32
  L.top = L.head + L.gap
  L.bottom = H - L.foot - L.gap
  -- Übersicht: Foto in der Mitte, Beschriftung links und rechts, unten der gewählte Schalter
  L.pad = big and 12 or 6
  L.band = math.min(big and 112 or 76, math.floor(H * 0.3))
  L.area = H - L.band
  local mw = big and 340 or 200
  L.photo = fitPhoto(w, (W - mw) // 2, big and 8 or 5, mw, L.area - (big and 16 or 10))
  L.side = L.photo.x - (big and 8 or 4)
  L.badge = big and 50 or 31                            -- Breite der Kennung
  L.cap = big and 27 or 16
  L.capHero = L.band >= (big and 100 or 70) and (big and 50 or 31) or (big and 27 or 16)
  for p = 1, 2 do
    local rows = math.max(5, #w.pages[p][1], #w.pages[p][2])
    for side = 1, 2 do
      for i, c in ipairs(w.pages[p][side]) do
        local y = (i - 1) * L.area // rows
        c.box = { x = side == 1 and 0 or W - L.side, y = y, w = L.side, h = i * L.area // rows - y, side = side }
      end
    end
  end
  local bw, half = big and 132 or 88, L.band // 2
  L.hero = { x = 0, y = L.area, w = big and 170 or 98, h = L.band }
  L.note = { x = L.hero.w, y = H - (big and 30 or 20), w = W - L.hero.w - bw, h = big and 30 or 20 }
  L.segments = { x = L.hero.w, y = L.area, w = L.note.w, h = L.band - L.note.h }
  L.buttons = {
    { id = "page", x = W - bw, y = L.area, w = bw, h = half },
    { id = "edit", text = "@i18n(button.edit)@", x = W - bw, y = L.area + half, w = bw, h = L.band - half, font = not big and FONT_XS or nil },
  }
  -- Punkte setzen: großes Foto, daneben alle Bedienelemente als Kacheln
  local g, cw, bar = big and 4 or 3, big and 74 or 45, big and 52 or 34
  local ah = H - bar
  L.chipMarks = true
  for p = 1, 2 do
    for side = 1, 2 do
      local list = w.pages[p][side]
      local x = (p - 1) * (cw + g) + g
      if side == 2 then x = W - x - cw end
      for i, c in ipairs(list) do
        local y0, y1 = (i - 1) * (ah - g) // #list, i * (ah - g) // #list
        c.chip = { x = x, y = y0 + g, w = cw, h = y1 - y0 - g }
        -- Häkchen nur, wenn sie in alle Kacheln passen
        if c.chip.h < L.cap + (big and 24 or 16) then L.chipMarks = false end
      end
    end
  end
  local inner, edge = 2 * (cw + g) + g, big and 6 or 4
  L.place = fitPhoto(w, inner + edge, edge, W - 2 * (inner + edge), ah - 2 * edge)
  L.bar = { y = ah, h = bar }
  local dw, aw = big and 108 or 72, bar - (big and 12 or 8)
  local ax = W - dw - 4 * (aw + g) - g
  L.done = { text = "@i18n(button.done)@", x = W - dw, y = ah, w = dw, h = bar }
  L.arrows = {}
  for i, d in ipairs({ { -1, 0 }, { 0, -1 }, { 0, 1 }, { 1, 0 } }) do
    L.arrows[i] = { dx = d[1], dy = d[2], x = ax + (i - 1) * (aw + g), y = ah + (bar - aw) // 2, w = aw, h = aw }
  end
  L.hintRight = ax - g
  w.L = L
end

---------------------------------------------------------------------------------------------------
-- Zeichnen
---------------------------------------------------------------------------------------------------
-- Palette wie im Motorsegler-Widget. fill = Fläche, text = lesbar auf dem Hintergrund
local PALETTE = {
  dark = { bg = { 7, 27, 34 }, card = { 14, 42, 51 }, tile = { 12, 50, 60 }, active = { 27, 72, 83 }, line = { 36, 70, 80 },
    text = { 239, 250, 247 }, dim = { 143, 176, 179 }, ink = { 4, 21, 26 },
    fill = { motor = { 255, 193, 59 }, phase = { 92, 211, 242 }, mix = { 182, 242, 60 }, timer = { 190, 150, 255 },
      logic = { 190, 150, 255 }, own = { 239, 159, 192 }, none = { 76, 127, 134 } } },
  light = { bg = { 255, 255, 255 }, card = { 230, 239, 239 }, tile = { 213, 228, 229 }, active = { 190, 211, 213 }, line = { 195, 211, 212 },
    text = { 7, 27, 34 }, dim = { 68, 97, 106 }, ink = { 4, 21, 26 },
    fill = { motor = { 255, 193, 59 }, phase = { 92, 211, 242 }, mix = { 160, 224, 50 }, timer = { 190, 150, 255 },
      logic = { 190, 150, 255 }, own = { 239, 159, 192 }, none = { 160, 182, 186 } },
    strong = { motor = { 143, 86, 0 }, phase = { 0, 108, 140 }, mix = { 56, 110, 0 }, timer = { 108, 62, 190 },
      logic = { 108, 62, 190 }, own = { 170, 44, 104 }, none = { 104, 128, 134 } } },
}
local C = { fill = {}, strong = {} }

local function colors()
  local dark = not lcd.darkMode or lcd.darkMode()
  if C.dark == dark then return end
  C.dark = dark
  local p = dark and PALETTE.dark or PALETTE.light
  for k, v in pairs(p) do
    if k ~= "fill" and k ~= "strong" then C[k] = lcd.RGB(v[1], v[2], v[3]) end
  end
  for k, v in pairs(p.fill) do C.fill[k] = lcd.RGB(v[1], v[2], v[3]) end
  for k, v in pairs(p.strong or p.fill) do C.strong[k] = lcd.RGB(v[1], v[2], v[3]) end
  C.hi, C.hiText = C.fill.motor, C.ink
end

-- Kennungen (SA, S1, F1 ...) liegen als Masken im Ordner kennung/ und werden bei Bedarf geladen
local masks = {}
local function drawLabel(label, x, y, cap, right, center)
  local set = masks[cap]
  if not set then set = {}; masks[cap] = set end
  local m = set[label]
  if m == nil then
    local path = BASE .. "kennung/" .. cap .. "_" .. label .. ".png"
    m = os.stat(path) and lcd.loadMask(path) or false
    set[label] = m
  end
  if m then
    lcd.drawMask(right and x - m:width() or center and x - m:width() // 2 or x, y, m)
  else                                                  -- Ordner fehlt: Systemschrift
    lcd.font(cap > 20 and FONT_L or FONT_S)
    lcd.drawText(x, y - 4, label, right and TEXT_RIGHT or center and TEXT_CENTERED or TEXT_LEFT)
  end
end

-- Text auf Breite kürzen (UTF-8-sicher), Ergebnis merken
local function fit(w, text, font, maxW)
  lcd.font(font)
  local key, set = font * 10000 + maxW, w.cache[text]
  if set and set[key] then return set[key] end
  local out = text
  if lcd.getTextSize(text) > maxW then
    local n = #text
    repeat
      -- ganze Zeichen entfernen: Folgebytes (0x80-0xBF) gehören zum vorigen Zeichen
      while n > 1 and string.byte(text, n) >= 0x80 and string.byte(text, n) < 0xC0 do n = n - 1 end
      n = n - 1
      -- angeschnittene Zahlen ganz weglassen, "10..." wäre sonst irreführend
      out = string.gsub(string.sub(text, 1, n), "[%s,>%+%-%d]+$", "") .. "..."
    until n <= 1 or lcd.getTextSize(out) <= maxW
  end
  if w.cacheSize > 250 then w.cache, w.cacheSize = {}, 0 end
  set = w.cache[text]
  if not set then set = {}; w.cache[text] = set end
  set[key] = out
  w.cacheSize = w.cacheSize + 1
  return out
end

-- Text in ein Feld einpassen: größte Schrift, in der er auf eine Zeile passt,
-- sonst mehrere Zeilen in der kleinsten. Das Ergebnis wird je Text und Breite gemerkt.
local SIZES_BIG, SIZES_SMALL = { FONT_L, FONT_M, FONT_S, FONT_XS }, { FONT_M, FONT_S, FONT_XS, FONT_XXS }

local function wrap(w, text, font, maxW, maxLines, out)
  local line = ""
  text = string.gsub(text, "(%d) %%", "%1%%")            -- "100 %" nicht auseinanderreißen
  for part in string.gmatch(text, "[^,]+") do            -- am liebsten nach einem Komma umbrechen
    part = string.gsub(part, "^%s+", "")
    local try = line == "" and part or line .. ", " .. part
    if line ~= "" and lcd.getTextSize(try) > maxW then
      out[#out + 1] = line .. ","
      line = part
    else
      line = try
    end
  end
  out[#out + 1] = line
  local i = 1
  while i <= #out and #out < maxLines do                 -- zu lange Zeilen am Leerzeichen teilen
    if lcd.getTextSize(out[i]) > maxW then
      local first = ""
      for word in string.gmatch(out[i], "%S+") do
        local try = first == "" and word or first .. " " .. word
        if first ~= "" and lcd.getTextSize(try) > maxW then break end
        first = try
      end
      local rest = string.gsub(string.sub(out[i], #first + 1), "^%s+", "")
      if rest ~= "" then out[i] = first; table.insert(out, i + 1, rest) end
    end
    i = i + 1
  end
  if #out > maxLines then out[maxLines] = table.concat(out, " ", maxLines) end
  for k = #out, maxLines + 1, -1 do out[k] = nil end
  for k = 1, #out do out[k] = fit(w, out[k], font, maxW) end
end

local function fitBlock(w, text, maxW, big, start, maxLines)
  local set = w.blocks[text]
  if not set then set = {}; w.blocks[text] = set end
  local key = maxW * 100 + start * 10 + maxLines
  local hit = set[key]
  if hit then return hit end
  local sizes = big and SIZES_BIG or SIZES_SMALL
  for i = start, #sizes do
    lcd.font(sizes[i])
    if lcd.getTextSize(text) <= maxW then
      hit = { font = sizes[i], text }
      break
    end
  end
  if not hit then
    hit = { font = sizes[#sizes] }
    lcd.font(hit.font)
    wrap(w, text, hit.font, maxW, maxLines, hit)
  end
  set[key] = hit
  return hit
end

-- Stellungssymbol: Dreieck hoch, Balken, Dreieck runter
local function drawPos(x, y, s, pos)
  if pos == UP then lcd.drawFilledTriangle(x, y + s, x + s, y + s, x + s // 2, y)
  elseif pos == DOWN then lcd.drawFilledTriangle(x, y, x + s, y, x + s // 2, y + s)
  else lcd.drawFilledRectangle(x, y + s // 2 - 1, s, 3) end
end

local function currentText(c)
  if c.kind == "analog" then return c.valueText or "" end
  local t = c.pos and c.text[c.pos]
  if t then return t end
  return "-"
end

-- Eine Zeile links oder rechts vom Foto: Kennung, Name, aktuelle Stellung
local function drawCard(w, c, selected, first)
  local L, b = w.L, c.box
  local right = b.side == 2
  if selected then
    lcd.color(C.active)
    lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  elseif not first then
    lcd.color(C.line)
    lcd.drawFilledRectangle(b.x, b.y, b.w, 1)
  end
  lcd.color(C.strong[c.color])
  drawLabel(c.label, right and L.W - L.pad or L.pad, b.y + (b.h - L.cap - 2) // 2, L.cap, right)

  local f1, f2 = L.big and FONT_XS or FONT_XXS, L.big and FONT_M or FONT_S
  local flags = right and TEXT_RIGHT or TEXT_LEFT
  local x = right and L.W - L.pad - L.badge or L.pad + L.badge
  local tw = b.w - L.pad - L.badge - (L.big and 6 or 3)
  lcd.font(f1)
  local _, h1 = lcd.getTextSize("A")
  lcd.font(f2)
  local _, h2 = lcd.getTextSize("A")
  if not c.used and c.kind ~= "analog" then
    lcd.color(C.dim)
    lcd.drawText(x, b.y + (b.h - h1) // 2, fit(w, NOTHING, f1, tw), flags)
    return
  end
  local both = c.title ~= "" and h1 + h2 <= b.h + 6     -- sonst nur die Stellung
  local y = b.y + (b.h - (both and h1 + h2 or h2)) // 2
  if both then
    lcd.color(C.dim)
    lcd.drawText(x, y, fit(w, c.title, f1, tw), flags)
    y = y + h1
  end
  if c.kind ~= "analog" and c.pos then
    local s = L.big and 10 or 7
    lcd.color(C.strong[c.color])
    drawPos(right and x - s or x, y + (h2 - s) // 2, s, c.pos)
    x, tw = right and x - s - 6 or x + s + 6, tw - s - 6
  end
  lcd.color(C.text)
  local block = fitBlock(w, currentText(c), tw, L.big, 2, 1)
  lcd.font(block.font)
  local _, h = lcd.getTextSize("A")
  lcd.drawText(x, y + (h2 - h) // 2, block[1], flags)
end

local function drawButton(b, active)
  lcd.color(active and C.hi or C.tile)
  lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  lcd.font(b.font or FONT_S)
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

local function drawSpot(w, c, r, strong, fill)
  local s = w.spots[c.id]
  if not s then return end
  local x, y = math.floor(r.x + s[1] * r.w), math.floor(r.y + s[2] * r.h)
  local rad = w.L.big and 6 or 4
  local color = fill or C.fill[c.color]
  if strong then
    lcd.color(C.ink)
    lcd.drawFilledCircle(x, y, rad * 2 + 4)
    lcd.color(color)
    lcd.drawFilledCircle(x, y, rad * 2 + 2)
    lcd.color(C.ink)
    lcd.drawFilledCircle(x, y, rad * 2 - 1)
    lcd.color(color)
    lcd.drawFilledCircle(x, y, rad)
  else
    lcd.color(C.ink)
    lcd.drawFilledCircle(x, y, rad)
    lcd.color(color)
    lcd.drawFilledCircle(x, y, rad - 1)
  end
  return x, y
end

-- Ein Feld im unteren Band: Stellung mit Text
local function drawSegment(w, c, pos, x, width)
  local L, s = w.L, w.L.segments
  local active, big = c.pos == pos, L.big
  lcd.color(active and C.active or C.tile)
  lcd.drawFilledRectangle(x + 1, s.y, width - 1, s.h)
  if active then
    lcd.color(C.fill[c.color])
    lcd.drawFilledRectangle(x + 1, s.y, width - 1, big and 5 or 3)
  end
  local z, pad = big and 14 or 9, big and 12 or 6
  lcd.color(active and C.strong[c.color] or C.dim)
  drawPos(x + pad, s.y + (s.h - z) // 2 + 1, z, pos)
  local tx = x + pad + z + (big and 10 or 5)
  local block = fitBlock(w, c.text[pos] or "-", x + width - tx - (big and 6 or 3), big, 1, s.h > (big and 70 or 50) and (big and 4 or 3) or 2)
  lcd.font(block.font)
  local _, h = lcd.getTextSize("A")
  local y = s.y + (s.h - h * #block) // 2 + 1
  lcd.color(active and C.text or C.dim)
  for i = 1, #block do lcd.drawText(tx, y + (i - 1) * h, block[i]) end
end

local function drawBand(w, c)
  local L, big = w.L, w.L.big
  local hero, seg, note = L.hero, L.segments, L.note
  lcd.color(C.card)
  lcd.drawFilledRectangle(0, L.area, L.W, L.band)
  if not c then                                         -- noch nichts gewählt: Modell und Hinweis
    local f1, f2 = big and FONT_L or FONT_M, big and FONT_S or FONT_XS
    local tw = L.W - L.buttons[1].w - 2 * L.pad
    lcd.color(C.text)
    lcd.drawText(L.pad, L.area + (big and 14 or 8), fit(w, w.modelName, f1, tw))
    local _, h = lcd.getTextSize("A")
    lcd.color(C.dim)
    lcd.drawText(L.pad, L.area + (big and 18 or 9) + h, fit(w, "@i18n(view.hint)@", f2, tw))
    lcd.drawText(L.W - L.buttons[1].w - L.pad, L.area + (big and 18 or 10), w.scan and "@i18n(view.reading)@" or w.info, TEXT_RIGHT)
    return
  end
  lcd.color(C.fill[c.color])
  lcd.drawFilledRectangle(hero.x, hero.y, hero.w, hero.h)
  lcd.color(C.ink)
  local f = big and FONT_S or FONT_XS
  local title = fit(w, c.title, f, hero.w - 2 * L.pad + 4)
  local _, th = lcd.getTextSize("A")
  local below = title ~= "" and th + (big and 6 or 3) or 0
  local top = hero.y + (hero.h - L.capHero - 2 - below) // 2
  drawLabel(c.label, L.pad, top, L.capHero)
  lcd.font(f)
  lcd.drawText(L.pad, top + L.capHero + (big and 8 or 5), title)

  if c.kind == "analog" then
    local pad, h = big and 16 or 8, big and 16 or 10
    local bw = seg.w - 2 * pad
    lcd.color(C.text)
    lcd.font(big and FONT_L or FONT_M)
    lcd.drawText(seg.x + pad, seg.y + (big and 8 or 4), c.valueText or "")
    lcd.color(C.line)
    lcd.drawFilledRectangle(seg.x + pad, seg.y + seg.h - h - pad // 2, bw, h)
    lcd.color(C.fill[c.color])
    local mid, v = seg.x + pad + bw // 2, (c.value or 0) * (bw // 2) // 100
    lcd.drawFilledRectangle(v < 0 and mid + v or mid, seg.y + seg.h - h - pad // 2, math.max(3, math.abs(v)), h)
  elseif c.two then
    drawSegment(w, c, UP, seg.x, seg.w // 2)
    drawSegment(w, c, DOWN, seg.x + seg.w // 2, seg.w - seg.w // 2)
  else
    local sw = seg.w // 3
    for i = 1, 3 do drawSegment(w, c, POS[i], seg.x + (i - 1) * sw, i == 3 and seg.w - 2 * sw or sw) end
  end

  local text = c.note
  if not text or text == "" then text = c.whole or w.scan and "@i18n(view.reading)@" or w.info end
  lcd.color(C.dim)
  local ft = big and FONT_S or FONT_XS
  text = fit(w, text, ft, note.w - 2 * L.pad)
  local _, nh = lcd.getTextSize("A")
  lcd.drawText(note.x + L.pad, note.y + (note.h - nh) // 2, text)
end

local function paintView(w)
  local L, sel = w.L, w.sel
  local page = w.pages[w.page]
  local shown = sel and sel.page == w.page
  for side = 1, 2 do
    for i = 1, #page[side] do drawCard(w, page[side][i], page[side][i] == sel, i == 1) end
  end
  drawPhoto(w, L.photo)
  if shown and w.spots[sel.id] then
    local s, r, b = w.spots[sel.id], L.photo, sel.box
    local x, y = math.floor(r.x + s[1] * r.w), math.floor(r.y + s[2] * r.h)
    local ex, ey = b.side == 1 and b.x + b.w or b.x, b.y + b.h // 2
    lcd.color(C.fill[sel.color])
    for i = 0, L.big and 2 or 1 do lcd.drawLine(ex, ey + i, x, y + i) end
  end
  for side = 1, 2 do
    for i = 1, #page[side] do
      if page[side][i] ~= sel then drawSpot(w, page[side][i], L.photo, false) end
    end
  end
  if shown then drawSpot(w, sel, L.photo, true) end
  drawBand(w, sel)
  local b = L.buttons[1]
  b.text = w.page == 1 and "@i18n(button.controls)@" or "@i18n(button.switches)@"
  drawButton(b, false)
  if sel then drawButton(L.buttons[2], false) end
  lcd.color(C.line)
  lcd.drawFilledRectangle(b.x, b.y, 1, L.band)
  if sel then lcd.drawFilledRectangle(b.x, b.y + b.h, b.w, 1) end
end

-- Kachel: Kennung, darunter Häkchen (Punkt gesetzt) oder Kreis (fehlt)
local function drawChip(w, c, selected)
  local big, b = w.L.big, c.chip
  local set = w.spots[c.id] ~= nil
  lcd.color(selected and C.hi or C.card)
  lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  if not selected then
    lcd.color(set and C.fill[c.color] or C.line)
    lcd.drawFilledRectangle(b.x, b.y, big and 4 or 3, b.h)
  end
  local cap, z = w.L.cap, big and 12 or 8
  local both = w.L.chipMarks
  local y = b.y + (b.h - cap - (both and z + 6 or 0)) // 2
  lcd.color(selected and C.ink or set and C.text or C.dim)
  drawLabel(c.label, b.x + b.w // 2, y - 1, cap, false, true)
  if not both then return end
  local x = b.x + b.w // 2
  y = y + cap + 6
  if set then
    lcd.color(selected and C.ink or C.strong.mix)
    for i = 0, big and 2 or 1 do
      lcd.drawLine(x - z // 2, y + z // 2 + i, x - z // 8, y + z - 2 + i)
      lcd.drawLine(x - z // 8, y + z - 2 + i, x + z // 2, y + i)
    end
  else
    lcd.drawCircle(x, y + z // 2, z // 2 - 1)
  end
end

-- Pfeil aus einem Dreieck in Richtung dx, dy
local function drawArrow(b)
  lcd.color(C.tile)
  lcd.drawFilledRectangle(b.x, b.y, b.w, b.h)
  lcd.color(C.text)
  local x, y, q = b.x + b.w // 2, b.y + b.h // 2, b.w // 5
  local dx, dy = b.dx * q, b.dy * q
  lcd.drawFilledTriangle(x + dx, y + dy, x - dx + dy, y - dy + dx, x - dx - dy, y - dy - dx)
end

local function paintPlace(w)
  local L, sel = w.L, w.placeSel
  for i = 1, #w.controls do drawChip(w, w.controls[i], w.controls[i] == sel) end
  drawPhoto(w, L.place)
  for i = 1, #w.controls do
    if w.controls[i] ~= sel then drawSpot(w, w.controls[i], L.place, false) end
  end
  if sel then drawSpot(w, sel, L.place, true, C.hi) end
  lcd.color(C.card)
  lcd.drawFilledRectangle(0, L.bar.y, L.W, L.bar.h)
  if sel then
    lcd.color(C.strong.motor)
    drawLabel(sel.label, L.pad, L.bar.y + (L.bar.h - L.cap - 2) // 2, L.cap)
    lcd.color(C.text)
    local x = L.pad + L.badge
    local text = fit(w, "@i18n(place.hint)@", L.big and FONT_M or FONT_XS, L.hintRight - x)
    local _, h = lcd.getTextSize("A")
    lcd.drawText(x, L.bar.y + (L.bar.h - h) // 2, text)
    if w.spots[sel.id] then for i = 1, 4 do drawArrow(L.arrows[i]) end end
  end
  drawButton(L.done, true)
end

-- Gespeichert wird kurz nach der letzten Änderung, damit die Pfeile nicht jedes Mal schreiben
local function saveSpots(w)
  w.spotsChanged = nil
  saveTable(w.spotFile, w.spots)
end

local function setSpot(w, c, x, y)
  w.spots[c.id] = { math.max(0, math.min(1, x)), math.max(0, math.min(1, y)) }
  w.spotsChanged = os.clock()
end

local function startPlace(w)
  w.mode = "place"
  w.placeSel = w.sel or w.controls[1]
  lcd.invalidate()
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
    lcd.color(r.pos and r.pos == c.pos and C.strong[c.color] or C.text)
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
  local w = { mode = "view", page = 1, sel = nil, free = 0, last = 0, cache = {}, cacheSize = 0, blocks = {} }
  local file = modelFile()
  w.modelName = model.name() or ""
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
          c.value, c.valueText, changed = v, string.format("%d %%", v), true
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
  elseif moved and w.mode == "place" and moved ~= w.placeSel then
    w.placeSel, changed = moved, true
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
  if w.spotsChanged and now - w.spotsChanged > 1 then saveSpots(w) end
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
  --DBG print("U", w.mode, system.getInstructionsUsage())
  if w.mode == "edit" then paintEdit(w) elseif w.mode == "place" then paintPlace(w) else paintView(w) end
  --DBG print("U", system.getInstructionsUsage(), system.getMemoryUsage().luaRamAvailable, system.getMemoryUsage().luaBitmapsRamAvailable)
end

local function inside(b, x, y)
  return b.x and x >= b.x and x < b.x + b.w and y >= b.y and y < b.y + b.h
end

local function tap(w, x, y)
  local L = w.L
  if w.mode == "place" then
    if inside(L.done, x, y) then
      if w.spotsChanged then saveSpots(w) end
      w.mode = "view"
      return true
    end
    for _, c in ipairs(w.controls) do
      if inside(c.chip, x, y) then w.placeSel = c; return true end
    end
    local c, r = w.placeSel, L.place
    if not c then return false end
    if inside(r, x, y) then
      setSpot(w, c, (x - r.x) / r.w, (y - r.y) / r.h)
      return true
    end
    local spot = w.spots[c.id]
    for _, b in ipairs(L.arrows) do
      if spot and inside(b, x, y) then
        setSpot(w, c, spot[1] + b.dx / r.w, spot[2] + b.dy / r.h)
        return true
      end
    end
    return false
  end
  for _, b in ipairs(L.buttons) do
    if inside(b, x, y) then
      if b.id == "edit" then startEdit(w) else w.page = 3 - w.page end
      return true
    end
  end
  for side = 1, 2 do
    for _, c in ipairs(w.pages[w.page][side]) do
      if inside(c.box, x, y) then w.sel = c; return true end
    end
  end
  if w.sel and y >= L.area then startEdit(w); return true end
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
    { "@i18n(menu.place)@", function() startPlace(w) end },
    { "@i18n(menu.rescan)@", function() startScan(w) end },
  }
end

local function init()
  system.registerWidget({ key = "schalt", name = "@i18n(project.name)@", create = create, build = build, wakeup = wakeup,
    paint = paint, event = event, menu = menu, title = false })
end

return { init = init }
