-- EN: neon.lua: the Conky skin "Neon" (cyberpunk), 2026-12-23.
--   A dark purple panel with cut corners and a neon outline, a clock with a "glitch"
--   (shifted cyan and crimson layers), segmented bars going from cyan to crimson,
--   a glowing network graph. Font Ubuntu Mono. Data: p4c-data.lua next to it.
-- RU: neon.lua: скин Conky «Неон» (киберпанк), 2026-12-23.
--   Тёмно-фиолетовая панель со срезанными углами и неоновой обводкой, часы с «глитчем»
--   (сдвинутые голубой и малиновый слои), сегментные шкалы с переходом голубой → малиновый,
--   светящийся график сети. Шрифт Ubuntu Mono. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Ubuntu Mono'
local P = 18
local C = {
  bg1 = M.hex('#0d0221'), bg2 = M.hex('#1d0b45'),
  cyan = M.hex('#05d9e8'), pink = M.hex('#ff2a6d'), white = M.hex('#f5f3ff'),
  green = M.hex('#39ff14'), dim = M.hex('#8a7fb8'), off = {1, 1, 1, 0.07},
}

local function T(cr, s, x, y, size, c, al, bold, ls, a)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, al = al, b = bold, ls = ls, a = a})
end
local function G(cr, s, x, y, size, c, al, bold)
  return M.glow(cr, s, x, y, {f = F, s = size, c = c, al = al, b = bold, gw = size * 0.35})
end

-- EN: a panel with cut corners (top left and bottom right)
-- RU: панель со срезанными углами (слева сверху и справа снизу)
local function shape(cr, x, y, w, h, cut)
  cairo_new_path(cr)
  cairo_move_to(cr, x + cut, y)
  cairo_line_to(cr, x + w, y)
  cairo_line_to(cr, x + w, y + h - cut)
  cairo_line_to(cr, x + w - cut, y + h)
  cairo_line_to(cr, x, y + h)
  cairo_line_to(cr, x, y + cut)
  cairo_close_path(cr)
end

local function panel(cr, w, h)
  shape(cr, 3, 3, w - 6, h - 6, 20)
  local g = cairo_pattern_create_linear(0, 0, w * 0.4, h)
  cairo_pattern_add_color_stop_rgba(g, 0, C.bg1[1], C.bg1[2], C.bg1[3], 0.94)
  cairo_pattern_add_color_stop_rgba(g, 1, C.bg2[1], C.bg2[2], C.bg2[3], 0.94)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  -- EN: thin horizontal lines, as on an old monitor
  -- RU: тонкие горизонтальные линии, как на старом мониторе
  cairo_save(cr)
  shape(cr, 3, 3, w - 6, h - 6, 20)
  cairo_clip(cr)
  cairo_set_line_width(cr, 1)
  for yy = 6, h, 4 do
    cairo_move_to(cr, 0, yy + 0.5)
    cairo_line_to(cr, w, yy + 0.5)
  end
  M.rgba(cr, C.cyan, 0.035)
  cairo_stroke(cr)
  cairo_restore(cr)
  -- EN: neon outline: several strokes from a wide transparent one to a thin bright one
  -- RU: неоновая обводка: несколько штрихов от широкого прозрачного к тонкому яркому
  for _, s in ipairs({{7, 0.10}, {4, 0.22}, {1.4, 1}}) do
    shape(cr, 3, 3, w - 6, h - 6, 20)
    cairo_set_line_width(cr, s[1])
    local lg = cairo_pattern_create_linear(0, 0, w, h)
    cairo_pattern_add_color_stop_rgba(lg, 0, C.cyan[1], C.cyan[2], C.cyan[3], s[2])
    cairo_pattern_add_color_stop_rgba(lg, 1, C.pink[1], C.pink[2], C.pink[3], s[2])
    cairo_set_source(cr, lg)
    cairo_stroke(cr)
    cairo_pattern_destroy(lg)
  end
end

local function neon_line(cr, x1, x2, y)
  local g = cairo_pattern_create_linear(x1, 0, x2, 0)
  cairo_pattern_add_color_stop_rgba(g, 0, C.cyan[1], C.cyan[2], C.cyan[3], 0.9)
  cairo_pattern_add_color_stop_rgba(g, 1, C.pink[1], C.pink[2], C.pink[3], 0.9)
  cairo_set_source(cr, g)
  cairo_rectangle(cr, x1, y, x2 - x1, 1.5)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

-- EN: a segmented bar: the segment colour goes from cyan to crimson by position
-- RU: сегментная шкала: цвет сегмента от голубого к малиновому по положению
local function segbar(cr, x, y, w, h, p, n)
  local sw = w / n
  local lit = math.floor((p or 0) / 100 * n + 0.5)
  if (p or 0) > 0 and lit == 0 then lit = 1 end
  for i = 1, n do
    local k = (i - 1) / (n - 1)
    local c = {C.cyan[1] + (C.pink[1] - C.cyan[1]) * k, C.cyan[2] + (C.pink[2] - C.cyan[2]) * k,
               C.cyan[3] + (C.pink[3] - C.cyan[3]) * k}
    cairo_rectangle(cr, x + (i - 1) * sw, y, sw - 2, h)
    if i <= lit then
      M.rgba(cr, c, 0.95)
      cairo_fill(cr)
      cairo_rectangle(cr, x + (i - 1) * sw - 1, y - 1, sw, h + 2)
      M.rgba(cr, c, 0.18)
      cairo_fill(cr)
    else
      M.rgba(cr, C.off)
      cairo_fill(cr)
    end
  end
end

local function metric(cr, w, y, label, detail, value, p)
  local wl = T(cr, label, P, y, 12, C.cyan, nil, true, 1.5)
  if detail then T(cr, detail, P + wl + 10, y, 11, C.dim) end
  G(cr, value, w - P, y, 15, C.white, 'r', true)
  segbar(cr, P, y + 8, w - 2 * P, 7, p, 24)
end

function conky_neon_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 404 + 34 * (nd - 1) + 34
  panel(cr, w, H)

  -- --- header · шапка ---
  local wl = T(cr, 'SYS://', P + 8, 28, 12, C.cyan, nil, true)
  T(cr, M.upper((S.host:gsub('^desktop%-', ''))), P + 8 + wl, 28, 12, C.pink, nil, true)
  T(cr, 'UP ' .. M.upper(S.uptime), w - P, 28, 11, C.dim, 'r', false, 1)

  -- EN: clock with a glitch: shifted crimson and cyan layers, a glowing white one on top
  -- RU: часы с глитчем: малиновый и голубой слои со сдвигом, сверху светящийся белый
  local hm, x = os.date('%H:%M'), P - 2
  T(cr, hm, x - 2, 92, 64, C.pink, nil, true, nil, 0.75)
  T(cr, hm, x + 2, 92, 64, C.cyan, nil, true, nil, 0.75)
  local wt = G(cr, hm, x, 92, 64, C.white, nil, true)
  G(cr, os.date('%S'), x + wt + 6, 92, 24, C.cyan, nil, true)
  T(cr, M.upper(M.DAYS[S.t.wday] .. ' · ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month]), P, 118, 11, C.pink, nil, true, 2)
  neon_line(cr, P, w - P, 132)

  -- --- CPU, RAM, GPU · ЦП, ОЗУ, ГП ---
  local y = 160
  metric(cr, w, y, 'ЦП', M.ru_num('%.1f', S.freq) .. ' ГГц' .. (S.ctemp and string.format(' · %d°', math.floor(S.ctemp + 0.5)) or ''),
    string.format('%d%%', math.floor(S.cpu + 0.5)), S.cpu)
  metric(cr, w, y + 40, 'ОЗУ', M.ru_num('%.1f', S.mem_u) .. '/' .. M.ru_num('%.0f', S.mem_t) .. ' ГБ',
    string.format('%d%%', math.floor(S.mem_p + 0.5)), S.mem_p)
  metric(cr, w, y + 80, 'ГП', S.gt and string.format('%d°', math.floor(S.gt + 0.5)) or nil,
    S.gu and string.format('%d%%', S.gu) or '—', S.gu or 0)

  -- EN: network: glowing lines of download (cyan) and upload (crimson) on a grid
  -- RU: сеть: светящиеся линии приёма (голубая) и отдачи (малиновая) на сетке
  y = 292
  local wn = T(cr, 'NET', P, y, 12, C.cyan, nil, true, 1.5)
  T(cr, S.ifc or '—', P + wn + 10, y, 11, C.dim)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), w - P, y, {f = F, s = 12, c = C.pink, b = true})
  M.arrow_text(cr, '↓', M.speed(S.down), w - P - wu - 12, y, {f = F, s = 12, c = C.cyan, b = true})
  local gx, gy, gw, gh = P, y + 10, w - 2 * P, 46
  cairo_set_line_width(cr, 1)
  for i = 0, 4 do
    cairo_move_to(cr, gx, gy + gh * i / 4 + 0.5)
    cairo_line_to(cr, gx + gw, gy + gh * i / 4 + 0.5)
  end
  for i = 0, 12 do
    cairo_move_to(cr, gx + gw * i / 12 + 0.5, gy)
    cairo_line_to(cr, gx + gw * i / 12 + 0.5, gy + gh)
  end
  M.rgba(cr, C.cyan, 0.08)
  cairo_stroke(cr)
  if #M.hist_d > 1 then
    local m = M.spark_max()
    local x0 = M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, x0, gy + gh)
    cairo_close_path(cr)
    M.rgba(cr, C.cyan, 0.12)
    cairo_fill(cr)
    for _, s in ipairs({{5, 0.15}, {1.6, 1}}) do
      cairo_set_line_width(cr, s[1])
      M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
      M.rgba(cr, C.cyan, s[2])
      cairo_stroke(cr)
      M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
      M.rgba(cr, C.pink, s[2])
      cairo_stroke(cr)
    end
  end

  -- --- IP and VPN · IP и VPN ---
  y = 378
  local wi = T(cr, 'IP ', P, y, 12, C.dim, nil, true)
  local wip = T(cr, S.ip ~= '' and S.ip or 'OFFLINE', P + wi, y, 12, S.ip ~= '' and C.white or C.pink, nil, true)
  local k = S.vpn_kind
  if k == 'on' then
    local vs = M.fit(cr, S.vpn_alts, {f = F, s = 12, b = true}, w - 2 * P - wi - wip - 16,
      function(a) return 'VPN::' .. M.upper(a) end)
    G(cr, vs, w - P, y, 12, C.green, 'r', true)
  else
    G(cr, k == 'check' and 'VPN::SYNC' or 'VPN::OFF', w - P, y, 12, C.pink, 'r', true)
  end

  -- --- disks · диски ---
  for i, d in ipairs(S.disks) do
    local yy = 404 + 34 * (i - 1) + 6
    T(cr, M.upper(d.label), P, yy, 11, C.cyan, nil, true, 1.2)
    T(cr, M.ru_size(d.free) .. ' своб. / ' .. M.ru_size(d.size), w - P, yy, 11, C.white, 'r')
    local bw = w - 2 * P
    cairo_rectangle(cr, P, yy + 7, bw, 3)
    M.rgba(cr, C.off)
    cairo_fill(cr)
    local fw = math.max(3, bw * d.used / 100)
    cairo_rectangle(cr, P, yy + 6, fw, 5)
    M.rgba(cr, d.used >= 90 and C.pink or C.cyan, 0.2)
    cairo_fill(cr)
    cairo_rectangle(cr, P, yy + 7, fw, 3)
    M.rgba(cr, d.used >= 90 and C.pink or C.cyan, 1)
    cairo_fill(cr)
  end

  M.done(cr, cs)
end
