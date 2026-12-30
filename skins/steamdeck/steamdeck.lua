-- EN: steamdeck.lua: the Conky skin "Steam Deck", 2026-12-23.
--   Inspired by the SteamOS quick access menu and the performance overlay: panel #23262e,
--   header #1b2838, tiles with large digits, progress bars with the accent #1a9fff,
--   letter-spaced labels in capitals. The Steam font (Motiva Sans) is not free, so Noto Sans is used here.
--   The data is the same as in p4c-clock (plus video memory from the same nvidia-smi call): p4c-data.lua.
-- RU: steamdeck.lua: скин Conky «Steam Deck», 2026-12-23.
--   По мотивам меню быстрого доступа SteamOS и оверлея производительности: панель #23262e,
--   шапка #1b2838, плитки с крупными цифрами, полосы-индикаторы с акцентом #1a9fff,
--   подписи заглавными с разрядкой. Шрифт Steam (Motiva Sans) не свободный, поэтому здесь Noto Sans.
--   Данные те же, что у p4c-clock (плюс видеопамять из того же вызова nvidia-smi): p4c-data.lua.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Noto Sans'
local P = 14
local C = {
  panel  = M.hex('#23262e'), head = M.hex('#1b2838'), tile = M.hex('#2c313c'),
  track  = M.hex('#3d4450'), accent = M.hex('#1a9fff'), accent2 = M.hex('#67c1f5'),
  white  = M.hex('#ffffff'), text = M.hex('#dcdedf'), grey = M.hex('#8b929a'),
  hot    = M.hex('#ff6b4a'), warm = M.hex('#ffc82c'), green = M.hex('#59bf40'),
}

local function T(cr, s, x, y, size, c, al, bold, ls)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, al = al, b = bold, ls = ls})
end
-- EN: a label in the SteamOS style: capitals, bold, letter-spaced
-- RU: подпись в стиле SteamOS: заглавные, жирный, разрядка
local function CAP(cr, s, x, y, c, al) return T(cr, s, x, y, 10, c or C.grey, al, true, 1.2) end

local function temp_col(t) return not t and C.grey or t >= 80 and C.hot or t >= 65 and C.warm or C.text end
local function bar_col(p) return p >= 90 and C.hot or C.accent end

local function panel(cr, w, h)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 8)
  M.rgba(cr, C.panel, 0.97)
  cairo_fill(cr)
  -- EN: header: a gradient from #1b2838 to the panel colour
  -- RU: шапка: градиент от #1b2838 к цвету панели
  cairo_save(cr)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 8)
  cairo_clip(cr)
  local g = cairo_pattern_create_linear(0, 0, 0, 66)
  cairo_pattern_add_color_stop_rgba(g, 0, C.head[1], C.head[2], C.head[3], 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.137, 0.165, 0.212, 1)
  cairo_rectangle(cr, 0, 0, w, 66)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  -- EN: a light blue line below the header that fades towards the edges (like the highlight of a selected item)
  -- RU: голубая полоска под шапкой, гаснет к краям (как подсветка выбранного пункта)
  g = cairo_pattern_create_linear(0, 0, w, 0)
  cairo_pattern_add_color_stop_rgba(g, 0, C.accent[1], C.accent[2], C.accent[3], 0)
  cairo_pattern_add_color_stop_rgba(g, 0.5, C.accent[1], C.accent[2], C.accent[3], 0.9)
  cairo_pattern_add_color_stop_rgba(g, 1, C.accent[1], C.accent[2], C.accent[3], 0)
  cairo_rectangle(cr, 0, 66, w, 2)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  cairo_restore(cr)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 8)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.06)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
end

-- EN: a tile: label, detail on the right, a large number with a unit, temperature on the right, a bar
-- RU: плитка: подпись, справа деталь, крупное число с единицей, справа температура, полоса
local function tile(cr, x, y, w, h, cap, detail, value, unit, temp, p)
  M.rounded(cr, x, y, w, h, 6)
  M.rgba(cr, C.tile)
  cairo_fill(cr)
  CAP(cr, cap, x + 12, y + 20)
  if detail then T(cr, detail, x + w - 12, y + 20, 10, C.grey, 'r') end
  local wn = T(cr, value, x + 11, y + 56, 30, C.white, nil, true)
  T(cr, unit, x + 13 + wn, y + 56, 13, C.grey, nil, true)
  if temp then
    T(cr, string.format('%d°', math.floor(temp + 0.5)), x + w - 12, y + 56, 17, temp_col(temp), 'r', true)
  end
  M.bar(cr, x + 12, y + h - 16, w - 24, 5, p, bar_col(p or 0), C.track, 2.5)
end

-- --- VPN state chip · чип состояния VPN ---
local function chip(cr, x_right, y, s, on, warn)
  M.font(cr, F, 10, true)
  local w = 0
  for ch in s:gmatch(utf8.charpattern) do w = w + M.text_w(cr, ch) + 1.2 end
  w = w - 1.2 + 18
  local x = x_right - w
  M.rounded(cr, x, y - 14, w, 20, 4)
  M.rgba(cr, on and (warn and C.warm or C.accent) or C.track)
  cairo_fill(cr)
  CAP(cr, s, x + 9, y, on and (warn and C.head or C.white) or C.grey)
end

function conky_steamdeck_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 420 + 42 * nd
  panel(cr, w, H)

  -- EN: header: the section and the machine name on the left, a large clock and the date on the right
  -- RU: шапка: слева раздел и имя машины, справа крупные часы и дата
  CAP(cr, 'ПРОИЗВОДИТЕЛЬНОСТЬ', P, 28, C.accent2)
  T(cr, (S.host:gsub('^desktop%-', '')), P, 50, 15, C.white, nil, true)
  local wt = T(cr, os.date('%H:%M'), w - P, 44, 30, C.white, 'r', true)
  T(cr, M.DAYS_SHORT[S.t.wday] .. ', ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month] .. '  ·  ' .. os.date('%S') .. ' с',
    w - P, 60, 9.5, C.grey, 'r')

  -- EN: 2×2 tiles: CPU, GPU, RAM, video memory
  -- RU: плитки 2×2: ЦП, ГП, ОЗУ, видеопамять
  local tw, th, gap = (w - 2 * P - 10) / 2, 84, 10
  local y = 80
  tile(cr, P, y, tw, th, 'ЦП', M.ru_num('%.1f', S.freq) .. ' ГГц',
    string.format('%d', math.floor(S.cpu + 0.5)), '%', S.ctemp, S.cpu)
  tile(cr, P + tw + gap, y, tw, th, 'ГП', S.gpu:gsub(' %d+GB$', ''),
    S.gu and tostring(S.gu) or '—', '%', S.gt, S.gu or 0)
  y = y + th + gap
  tile(cr, P, y, tw, th, 'ОЗУ', M.ru_num('%.0f', S.mem_t) .. ' ГБ',
    M.ru_num('%.1f', S.mem_u), 'ГБ', nil, S.mem_p)
  local vp = (S.gmu and S.gmt and S.gmt > 0) and S.gmu / S.gmt * 100 or 0
  tile(cr, P + tw + gap, y, tw, th, 'ВИДЕОПАМЯТЬ', S.gmt and (M.ru_num('%.0f', S.gmt / 1024) .. ' ГБ') or nil,
    S.gmu and M.ru_num('%.1f', S.gmu / 1024) or '—', 'ГБ', nil, vp)

  -- EN: network: download bars (light blue) and an upload line (white), like the frame graph in the overlay
  -- RU: сеть: столбики приёма (голубые) и линия отдачи (белая), как график кадров в оверлее
  y = y + th + 28
  local wl = CAP(cr, 'СЕТЬ', P, y)
  CAP(cr, M.upper(S.ifc or 'нет'), P + wl + 8, y, C.track)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), w - P, y, {f = F, s = 11, b = true, c = C.text, ac = C.grey})
  M.arrow_text(cr, '↓', M.speed(S.down), w - P - wu - 14, y, {f = F, s = 11, b = true, c = C.white, ac = C.accent})
  local gx, gy, gw, gh = P, y + 10, w - 2 * P, 46
  M.rounded(cr, gx, gy, gw, gh, 4)
  M.rgba(cr, C.tile)
  cairo_fill(cr)
  local n = #M.hist_d
  if n > 0 then
    local m = M.spark_max()
    local step = gw / M.NET_N
    for i = 1, n do
      local v = M.hist_d[i] / m * (gh - 6)
      if v >= 1 then
        cairo_rectangle(cr, gx + gw - (n - i + 1) * step + 0.5, gy + gh - 3 - v, step - 1.2, v)
      end
    end
    M.rgba(cr, C.accent, 0.85)
    cairo_fill(cr)
    if n > 1 then
      cairo_set_line_width(cr, 1.2)
      M.spark_path(cr, M.hist_u, gx, gy + 2, gw - step / 2, gh - 4, m)
      cairo_set_source_rgba(cr, 1, 1, 1, 0.6)
      cairo_stroke(cr)
    end
  end

  -- --- IP and VPN · IP и VPN ---
  y = gy + gh + 24
  CAP(cr, 'IP', P, y)
  local wip = T(cr, S.ip ~= '' and S.ip or 'нет связи', P + 24, y, 12, S.ip ~= '' and C.white or C.hot, nil, true)
  local k = S.vpn_kind
  local vs = k == 'check' and 'VPN · ПРОВЕРКА' or 'VPN ВЫКЛ'
  if k == 'on' then
    vs = M.fit(cr, S.vpn_alts, {f = F, s = 10, b = true, ls = 1.2}, w - 2 * P - 24 - wip - 12 - 18,
      function(a) return M.upper('VPN · ' .. a) end)
  end
  chip(cr, w - P, y, vs, k == 'on' or k == 'check', k == 'check')

  -- EN: storage: thick bars, as on the "Storage" screen in the SteamOS settings
  -- RU: хранилище: толстые полосы, как экран «Хранилище» в настройках SteamOS
  y = y + 32
  CAP(cr, 'ХРАНИЛИЩЕ', P, y)
  for i, d in ipairs(S.disks) do
    local yy = y + 8 + 42 * i - 18
    T(cr, d.label, P, yy, 12.5, C.white, nil, true)
    local fnum, funit = M.ru_size2(d.free)
    local wu2 = T(cr, ' ' .. funit .. ' свободно из ' .. M.ru_size(d.size), w - P, yy, 10.5, C.grey, 'r')
    T(cr, fnum, w - P - wu2, yy, 12.5, C.text, 'r', true)
    M.bar(cr, P, yy + 8, w - 2 * P, 8, d.used, bar_col(d.used), C.track, 4)
  end

  M.done(cr, cs)
end
