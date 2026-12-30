-- EN: dash.lua: the Conky skin "Dashboard" (like the instrument panel of a car), 2026-12-23.
--   On the left a "tachometer": CPU load (scale 0–10 ×10 %, red zone), inside it a CPU temperature
--   gauge. On the right a "speedometer": network download in MB/s (square root scale up to 100), inside it
--   a "fuel gauge" of the free space on the additional disk. In the centre an LCD with a clock, and warning lamps.
--   Fonts Ubuntu Condensed and Ubuntu Mono. Data: p4c-data.lua next to it.
-- RU: dash.lua: скин Conky «Приборная панель» (как щиток автомобиля), 2026-12-23.
--   Слева «тахометр»: загрузка ЦП (шкала 0–10 ×10 %, красная зона), внутри указатель
--   температуры ЦП. Справа «спидометр»: приём сети в МБ/с (корневая шкала до 100), внутри
--   «бензобак» свободного места на доп. диске. В центре ЖК-экран с часами и контрольные лампы.
--   Шрифты Ubuntu Condensed и Ubuntu Mono. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local FC, FM = 'Ubuntu Condensed', 'Ubuntu Mono'
local C = {
  white = M.hex('#f2f4f7'), dim = M.hex('#8d95a3'), needle = M.hex('#ff5a1f'), red = M.hex('#ff3b30'),
  lcd_bg = M.hex('#07131f'), lcd = M.hex('#9fe7ff'), green = M.hex('#34e07a'), blue = M.hex('#3aa0ff'),
  amber = M.hex('#ffb020'), ring = M.hex('#3a4150'),
}
local A0, SWEEP = math.rad(150), math.rad(240)

local function T(cr, s, x, y, size, c, al, bold, fam, a)
  return M.text(cr, s, x, y, {f = fam or FC, s = size, c = c, al = al, b = bold, a = a})
end

local function hood(cr, w, h)
  M.rounded(cr, 1, 1, w - 2, h - 2, 46)
  local g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.085, 0.095, 0.115, 0.97)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.02, 0.025, 0.035, 0.97)
  cairo_set_source(cr, g)
  cairo_fill_preserve(cr)
  cairo_pattern_destroy(g)
  g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.28)
  cairo_pattern_add_color_stop_rgba(g, 0.5, 1, 1, 1, 0.05)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0.18)
  cairo_set_source(cr, g)
  cairo_set_line_width(cr, 1.5)
  cairo_stroke(cr)
  cairo_pattern_destroy(g)
end

local function ang(f) return A0 + SWEEP * math.max(0, math.min(1, f)) end

-- EN: a glowing needle from the centre
-- RU: стрелка со свечением от центра
local function needle(cr, cx, cy, a, len, tail, c)
  local dx, dy = math.cos(a), math.sin(a)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
  for _, s in ipairs({{9, 0.10}, {5, 0.25}, {2.6, 1}}) do
    cairo_set_line_width(cr, s[1])
    M.rgba(cr, c, s[2])
    cairo_move_to(cr, cx - tail * dx, cy - tail * dy)
    cairo_line_to(cr, cx + len * dx, cy + len * dy)
    cairo_stroke(cr)
  end
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  local g = cairo_pattern_create_radial(cx - 2, cy - 2, 1, cx, cy, 11)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.45, 0.48, 0.55, 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.08, 0.09, 0.11, 1)
  cairo_arc(cr, cx, cy, 10, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

-- EN: a round gauge: marks = { {fraction, label}, … }, red is the fraction where the red zone starts
-- RU: круглый прибор: marks = { {доля, подпись}, … }, red: доля начала красной зоны
local function gauge(cr, cx, cy, R, f, marks, minor, red, title)
  -- EN: body: a dark well with a lit rim
  -- RU: корпус: тёмный колодец с подсвеченным ободом
  local g = cairo_pattern_create_radial(cx, cy, R * 0.2, cx, cy, R + 6)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.07, 0.08, 0.10, 1)
  cairo_pattern_add_color_stop_rgba(g, 0.92, 0.02, 0.02, 0.03, 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.20, 0.22, 0.27, 1)
  cairo_arc(cr, cx, cy, R + 6, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  cairo_set_line_width(cr, 2)
  M.rgba(cr, C.ring)
  cairo_arc(cr, cx, cy, R + 5, 0, 2 * math.pi)
  cairo_stroke(cr)
  -- EN: highlight of the passed part of the scale
  -- RU: подсветка пройденной части шкалы
  cairo_set_line_width(cr, 6)
  M.rgba(cr, C.needle, 0.22)
  cairo_arc(cr, cx, cy, R - 4, A0, ang(f))
  cairo_stroke(cr)
  if red then
    cairo_set_line_width(cr, 5)
    M.rgba(cr, C.red, 0.9)
    cairo_arc(cr, cx, cy, R - 4, ang(red), ang(1))
    cairo_stroke(cr)
  end
  -- --- small ticks · мелкие риски ---
  for i = 0, minor do
    local a = ang(i / minor)
    cairo_set_line_width(cr, 1)
    M.rgba(cr, C.white, 0.5)
    cairo_move_to(cr, cx + (R - 8) * math.cos(a), cy + (R - 8) * math.sin(a))
    cairo_line_to(cr, cx + (R - 14) * math.cos(a), cy + (R - 14) * math.sin(a))
    cairo_stroke(cr)
  end
  -- --- large ticks and digits · крупные риски и цифры ---
  for _, m in ipairs(marks) do
    local a = ang(m[1])
    cairo_set_line_width(cr, 2.4)
    M.rgba(cr, (red and m[1] >= red) and C.red or C.white, 1)
    cairo_move_to(cr, cx + (R - 6) * math.cos(a), cy + (R - 6) * math.sin(a))
    cairo_line_to(cr, cx + (R - 20) * math.cos(a), cy + (R - 20) * math.sin(a))
    cairo_stroke(cr)
    T(cr, m[2], cx + (R - 34) * math.cos(a), cy + (R - 34) * math.sin(a) + 6, 17,
      (red and m[1] >= red) and C.red or C.white, 'c', true)
  end
  T(cr, title, cx, cy - R * 0.36, 12, C.dim, 'c', true)
end

-- EN: a small gauge at the bottom of a dial (temperature, fuel): a 70° arc, two labels at the ends
-- RU: малый указатель внизу прибора (температура, топливо): дуга 70°, две подписи по краям
local function mini(cr, cx, cy, r, f, left, right, c1, c2)
  -- EN: at the bottom, clockwise from right to left
  -- RU: снизу, по часовой стрелке справа налево
  local a1, a2 = math.rad(55), math.rad(125)
  cairo_set_line_width(cr, 4)
  for i = 0, 9 do
    local k = i / 10
    local col = {c1[1] + (c2[1] - c1[1]) * k, c1[2] + (c2[2] - c1[2]) * k, c1[3] + (c2[3] - c1[3]) * k}
    M.rgba(cr, col, 0.85)
    cairo_arc_negative(cr, cx, cy, r, a2 - (a2 - a1) * k, a2 - (a2 - a1) * (k + 0.1))
    cairo_stroke(cr)
  end
  T(cr, left, cx + (r + 10) * math.cos(a2), cy + (r + 10) * math.sin(a2) + 4, 10, C.dim, 'c', true)
  T(cr, right, cx + (r + 10) * math.cos(a1), cy + (r + 10) * math.sin(a1) + 4, 10, C.dim, 'c', true)
  local a = a2 - (a2 - a1) * math.max(0, math.min(1, f))
  cairo_set_line_width(cr, 2)
  M.rgba(cr, C.white, 1)
  cairo_move_to(cr, cx + (r - 9) * math.cos(a), cy + (r - 9) * math.sin(a))
  cairo_line_to(cr, cx + (r + 5) * math.cos(a), cy + (r + 5) * math.sin(a))
  cairo_stroke(cr)
end

-- EN: a warning lamp: a rounded rectangle with a label; when on, it is coloured and glows
-- RU: контрольная лампа: скруглённый прямоугольник с подписью; когда горит, цветная со свечением
local function lamp(cr, x, y, s, on, c)
  M.font(cr, FC, 11, true)
  local w = M.text_w(cr, s) + 14
  M.rounded(cr, x, y, w, 18, 4)
  if on then
    M.rgba(cr, c, 0.18)
    cairo_fill_preserve(cr)
    M.rgba(cr, c, 0.9)
  else
    M.rgba(cr, {1, 1, 1}, 0.04)
    cairo_fill_preserve(cr)
    M.rgba(cr, {1, 1, 1}, 0.15)
  end
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  T(cr, s, x + 7, y + 13, 11, on and c or C.dim, nil, true, nil, on and 1 or 0.6)
  return w
end

function conky_dash_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  hood(cr, w, h)
  local R, cy = 112, 150

  -- --- tachometer: CPU · тахометр: ЦП ---
  local lx = 150
  local tm = {}
  for i = 0, 10 do tm[#tm + 1] = {i / 10, tostring(i)} end
  gauge(cr, lx, cy, R, S.cpu / 100, tm, 50, 0.85, 'ЦП ×10 %')
  T(cr, string.format('%d', math.floor(S.cpu + 0.5)), lx, cy + 40, 30, C.white, 'c', true, FM)
  T(cr, M.ru_num('%.1f', S.freq) .. ' ГГц', lx, cy + 58, 12, C.dim, 'c')
  mini(cr, lx, cy, R - 30, ((S.ctemp or 40) - 30) / 60, 'C', 'H', C.blue, C.red)
  needle(cr, lx, cy, ang(S.cpu / 100), R - 16, 18, C.needle)

  -- EN: speedometer: network download, square root scale up to 100 MB/s
  -- RU: спидометр: приём сети, корневая шкала до 100 МБ/с
  local rx = w - 150
  local mb = S.down / 1024
  local sm = {}
  for _, v in ipairs({0, 1, 5, 10, 25, 50, 100}) do sm[#sm + 1] = {math.sqrt(v / 100), tostring(v)} end
  gauge(cr, rx, cy, R, math.sqrt(math.min(mb, 100) / 100), sm, 40, nil, 'ПРИЁМ, МБ/с')
  local dn, du = M.speed2(S.down)
  T(cr, dn, rx, cy + 40, 30, C.white, 'c', true, FM)
  T(cr, du .. '  ·  отдача ' .. M.speed(S.up), rx, cy + 58, 12, C.dim, 'c')
  local extra = S.disks[#S.disks]
  mini(cr, rx, cy, R - 30, extra and (100 - extra.used) / 100 or 0, 'E', 'F', C.red, C.green)
  needle(cr, rx, cy, ang(math.sqrt(math.min(mb, 100) / 100)), R - 16, 18, C.needle)

  -- --- LCD in the centre · ЖК-экран в центре ---
  local lw, lh = 150, 132
  local x0, y0 = (w - lw) / 2, 46
  M.rounded(cr, x0, y0, lw, lh, 10)
  M.rgba(cr, C.lcd_bg, 1)
  cairo_fill_preserve(cr)
  M.rgba(cr, C.lcd, 0.25)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  local cx = w / 2
  M.glow(cr, os.date('%H:%M'), cx, y0 + 40, {f = FM, s = 34, c = C.lcd, al = 'c', b = true, gw = 6})
  T(cr, M.DAYS_SHORT[S.t.wday] .. ', ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month], cx, y0 + 60, 12, C.lcd, 'c', false, FM, 0.85)
  T(cr, 'ОЗУ ' .. M.ru_num('%.1f', S.mem_u) .. '/' .. M.ru_num('%.0f', S.mem_t) .. ' ГБ', cx, y0 + 82, 12, C.lcd, 'c', false, FM)
  T(cr, 'ГП ' .. (S.gu and (S.gu .. '%') or '—') .. ' · ' .. (S.gt and string.format('%d°C', math.floor(S.gt + 0.5)) or '—'),
    cx, y0 + 100, 12, C.lcd, 'c', false, FM)
  T(cr, 'в пути ' .. S.uptime, cx, y0 + 120, 11, C.lcd, 'c', false, FM, 0.6)

  -- --- warning lamps and IP · контрольные лампы и IP ---
  local k = S.vpn_kind
  local lamps = {{'VPN', k == 'on' or k == 'check', k == 'check' and C.amber or C.green},
                 {'NET', S.ifc ~= nil, C.blue},
                 {'TEMP', (S.ctemp or 0) >= 80 or (S.gt or 0) >= 80, C.red}}
  local tw = 0
  for _, l in ipairs(lamps) do M.font(cr, FC, 11, true) tw = tw + M.text_w(cr, l[1]) + 14 + 6 end
  local lx2 = cx - (tw - 6) / 2
  for _, l in ipairs(lamps) do lx2 = lx2 + lamp(cr, lx2, y0 + lh + 12, l[1], l[2], l[3]) + 6 end
  T(cr, S.ip ~= '' and S.ip or 'нет связи', cx, y0 + lh + 48, 12, C.white, 'c', false, FM)
  if k == 'on' then
    T(cr, M.fit(cr, S.vpn_alts, {f = FC, s = 11}, 150), cx, y0 + lh + 64, 11, C.green, 'c')
  end

  M.done(cr, cs)
end
