-- EN: macos.lua: the Conky skin "Widgets" in the spirit of macOS (dark theme), 2026-12-23.
--   Tiles with 24 px rounded corners: an analog clock, a month calendar with today marked,
--   activity rings (CPU, RAM, GPU), temperatures, wide "Network" and "Storage" tiles.
--   Font Ubuntu Sans (instead of SF Pro). Data: p4c-data.lua next to it.
-- RU: macos.lua: скин Conky «Виджеты» в духе macOS (тёмная тема), 2026-12-23.
--   Плитки со скруглением 24 px: стрелочные часы, календарь месяца с отмеченным сегодняшним днём,
--   кольца активности (ЦП, ОЗУ, ГП), температуры, широкие плитки «Сеть» и «Хранилище».
--   Шрифт Ubuntu Sans (вместо SF Pro). Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Ubuntu Sans'
local G, TS = 12, 152          -- gap and side of a small tile · зазор и сторона малой плитки
local C = {
  tile = M.hex('#1c1c1e'), tile2 = M.hex('#2c2c2e'), white = M.hex('#ffffff'), grey = M.hex('#98989d'),
  red = M.hex('#ff453a'), orange = M.hex('#ff9f0a'), ring1 = M.hex('#fa114f'), ring2 = M.hex('#92e82a'),
  ring3 = M.hex('#1eeaef'), blue = M.hex('#0a84ff'), green = M.hex('#30d158'), track = {1, 1, 1, 0.10},
}
local WD = {'П', 'В', 'С', 'Ч', 'П', 'С', 'В'}
local MONTHS_NOM = {'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль',
                    'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c or C.white, al = al, b = bold})
end

local function tile(cr, x, y, w, h)
  M.rounded(cr, x, y + 2, w, h, 24)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.28)
  cairo_fill(cr)
  M.rounded(cr, x, y, w, h, 24)
  local g = cairo_pattern_create_linear(0, y, 0, y + h)
  cairo_pattern_add_color_stop_rgba(g, 0, C.tile2[1], C.tile2[2], C.tile2[3], 0.96)
  cairo_pattern_add_color_stop_rgba(g, 1, C.tile[1], C.tile[2], C.tile[3], 0.96)
  cairo_set_source(cr, g)
  cairo_fill_preserve(cr)
  cairo_pattern_destroy(g)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.08)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
end

local function clock_tile(cr, x, y, t)
  tile(cr, x, y, TS, TS)
  local cx, cy, r = x + TS / 2, y + TS / 2, TS / 2 - 14
  cairo_arc(cr, cx, cy, r, 0, 2 * math.pi)
  M.rgba(cr, M.hex('#0d0d0f'))
  cairo_fill(cr)
  for n = 1, 12 do
    local a = n * math.pi / 6 - math.pi / 2
    T(cr, tostring(n), cx + (r - 13) * math.cos(a), cy + (r - 13) * math.sin(a) + 4.5, 12,
      n % 3 == 0 and C.white or C.grey, 'c', n % 3 == 0)
  end
  local function hand(theta, len, wd, c)
    local a = theta - math.pi / 2
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
    cairo_set_line_width(cr, wd)
    M.rgba(cr, c)
    cairo_move_to(cr, cx, cy)
    cairo_line_to(cr, cx + len * math.cos(a), cy + len * math.sin(a))
    cairo_stroke(cr)
  end
  local m = t.min + t.sec / 60
  hand((t.hour % 12 + m / 60) * math.pi / 6, r * 0.5, 5, C.white)
  hand(m * math.pi / 30, r * 0.78, 3.5, C.white)
  hand(t.sec * math.pi / 30, r * 0.86, 1.5, C.orange)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  cairo_arc(cr, cx, cy, 3.5, 0, 2 * math.pi)
  M.rgba(cr, C.orange)
  cairo_fill(cr)
end

local function calendar_tile(cr, x, y, t)
  tile(cr, x, y, TS, TS)
  T(cr, M.upper(MONTHS_NOM[t.month]), x + 16, y + 26, 11.5, C.red, nil, true)
  local cw, x0, y0 = 18.5, x + 12, y + 46
  for i, d in ipairs(WD) do T(cr, d, x0 + (i - 0.5) * cw, y0, 9, C.grey, 'c', true) end
  local first = os.time({year = t.year, month = t.month, day = 1, hour = 12})
  local wday1 = (tonumber(os.date('%w', first)) + 6) % 7          -- 0 = Monday · 0 = понедельник
  local days = tonumber(os.date('%d', os.time({year = t.year, month = t.month + 1, day = 0, hour = 12})))
  for d = 1, days do
    local idx = wday1 + d - 1
    local col, row = idx % 7, idx // 7
    local cx, cy = x0 + (col + 0.5) * cw, y0 + 17 + row * 16
    if d == t.day then
      cairo_arc(cr, cx, cy - 3.5, 8, 0, 2 * math.pi)
      M.rgba(cr, C.red)
      cairo_fill(cr)
    end
    T(cr, tostring(d), cx, cy, 9.5, d == t.day and C.white or (col >= 5 and C.grey or C.white), 'c', d == t.day)
  end
end

local function rings_tile(cr, x, y, S)
  tile(cr, x, y, TS, TS)
  local cx, cy = x + 50, y + TS / 2
  local list = {{S.cpu, C.ring1}, {S.mem_p, C.ring2}, {S.gu or 0, C.ring3}}
  for i, it in ipairs(list) do
    local r = 40 - (i - 1) * 12
    cairo_set_line_width(cr, 10)
    M.rgba(cr, it[2], 0.22)
    cairo_arc(cr, cx, cy, r, 0, 2 * math.pi)
    cairo_stroke(cr)
    local v = math.max(0, math.min(100, it[1] or 0))
    if v > 0.5 then
      cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
      M.rgba(cr, it[2])
      cairo_arc(cr, cx, cy, r, -math.pi / 2, -math.pi / 2 + 2 * math.pi * v / 100)
      cairo_stroke(cr)
      cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
    end
  end
  local lx = x + 100
  local names = {'ЦП', 'ОЗУ', 'ГП'}
  for i, it in ipairs(list) do
    local yy = y + 46 + (i - 1) * 34
    T(cr, names[i], lx, yy, 10, C.grey, nil, true)
    T(cr, string.format('%d%%', math.floor((it[1] or 0) + 0.5)), lx, yy + 16, 15, it[2], nil, true)
  end
end

local function temp_tile(cr, x, y, S)
  tile(cr, x, y, TS, TS)
  T(cr, 'Процессор', x + 16, y + 28, 12, C.white, nil, true)
  T(cr, S.ctemp and string.format('%d°', math.floor(S.ctemp + 0.5)) or '—', x + 14, y + 80, 46, C.white)
  T(cr, M.ru_num('%.1f', S.freq) .. ' ГГц', x + 16, y + 102, 11.5, C.grey)
  T(cr, 'ГП ' .. (S.gt and string.format('%d°', math.floor(S.gt + 0.5)) or '—') ..
    '  ·  ' .. M.ru_num('%.1f', S.mem_u) .. ' ГБ ОЗУ', x + 16, y + 122, 11, C.white)
  T(cr, 'в работе ' .. S.uptime, x + 16, y + 138, 10, C.grey)
end

function conky_macos_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local t = S.t
  local x1, x2 = G, G * 2 + TS
  local WW = TS * 2 + G

  clock_tile(cr, x1, G, t)
  calendar_tile(cr, x2, G, t)
  local y = G * 2 + TS
  rings_tile(cr, x1, y, S)
  temp_tile(cr, x2, y, S)

  -- --- wide tile "Network" · широкая плитка «Сеть» ---
  y = y + TS + G
  local nh = 132
  tile(cr, x1, y, WW, nh)
  T(cr, 'Сеть', x1 + 18, y + 28, 13, C.white, nil, true)
  local k = S.vpn_kind
  local vs = k == 'on' and M.fit(cr, S.vpn_alts, {f = F, s = 11, b = true}, 150, function(a) return 'VPN · ' .. a end)
    or k == 'check' and 'VPN · проверка' or 'VPN выключен'
  M.font(cr, F, 11, true)
  local pw = M.text_w(cr, vs) + 18
  M.rounded(cr, x1 + WW - 16 - pw, y + 13, pw, 21, 10.5)
  M.rgba(cr, k == 'on' and C.green or {1, 1, 1}, k == 'on' and 0.9 or 0.12)
  cairo_fill(cr)
  T(cr, vs, x1 + WW - 16 - pw / 2, y + 28, 11, k == 'on' and M.hex('#06280f') or C.grey, 'c', true)
  T(cr, (S.ip ~= '' and S.ip or 'нет связи') .. '  ·  ' .. (S.ifc or ''), x1 + 18, y + 48, 11, C.grey)
  local gx, gy, gw, gh = x1 + 18, y + 58, WW - 36, 44
  if #M.hist_d > 1 then
    local m = M.spark_max()
    local x0 = M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, x0, gy + gh)
    cairo_close_path(cr)
    local g = cairo_pattern_create_linear(0, gy, 0, gy + gh)
    cairo_pattern_add_color_stop_rgba(g, 0, C.blue[1], C.blue[2], C.blue[3], 0.5)
    cairo_pattern_add_color_stop_rgba(g, 1, C.blue[1], C.blue[2], C.blue[3], 0)
    cairo_set_source(cr, g)
    cairo_fill(cr)
    cairo_pattern_destroy(g)
    cairo_set_line_width(cr, 2)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.blue)
    cairo_stroke(cr)
    cairo_set_line_width(cr, 1.3)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    M.rgba(cr, C.orange)
    cairo_stroke(cr)
  end
  M.arrow_text(cr, '↓', M.speed(S.down), x1 + WW / 2 - 8, y + nh - 12, {f = F, s = 11.5, c = C.blue, b = true})
  -- EN: ↑ is drawn with arrow_text (Ubuntu Sans has no arrow); arrow_text aligns to the right, so x is shifted
  -- RU: ↑ рисуем через arrow_text (в Ubuntu Sans нет стрелки); arrow_text выравнивает вправо, поэтому сдвигаем
  local us = M.speed(S.up)
  local ux = x1 + WW / 2 + 8 + M.measure(cr, '↑', {f = M.AF, s = 11.5 * 0.9}) + 3 + M.measure(cr, us, {f = F, s = 11.5, b = true})
  M.arrow_text(cr, '↑', us, ux, y + nh - 12, {f = F, s = 11.5, c = C.orange, b = true})

  -- --- wide tile "Storage" · широкая плитка «Хранилище» ---
  y = y + nh + G
  local sh = 40 + 34 * #S.disks
  tile(cr, x1, y, WW, sh)
  T(cr, 'Хранилище', x1 + 18, y + 28, 13, C.white, nil, true)
  local cols = {C.blue, C.orange, C.green, C.ring1}
  for i, d in ipairs(S.disks) do
    local yy = y + 52 + 34 * (i - 1)
    T(cr, d.label, x1 + 18, yy, 11.5, C.white, nil, true)
    T(cr, M.ru_size(d.free) .. ' из ' .. M.ru_size(d.size) .. ' свободно', x1 + WW - 18, yy, 10.5, C.grey, 'r')
    M.bar(cr, x1 + 18, yy + 7, WW - 36, 7, d.used, d.used >= 90 and C.red or cols[(i - 1) % 4 + 1], C.track, 3.5)
  end

  M.done(cr, cs)
end
