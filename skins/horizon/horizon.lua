-- EN: horizon.lua: the Conky skin "Horizon", 2026-12-23. Our own version inspired by a wide line
--   with a large time (as in the Gotham theme): thin digits on the left, a vertical gold line,
--   on the right the weekday, the date and IP/VPN; one row of readings at the bottom. A translucent band
--   keeps it readable on any wallpaper. Font Ubuntu (Thin with an outline for the digits). Data: p4c-data.lua.
-- RU: horizon.lua: скин Conky «Горизонт», 2026-12-23. Свой вариант по мотивам широкой строки
--   с крупным временем (как в теме Gotham): тонкие цифры слева, золотая вертикальная черта,
--   справа день недели, дата и IP/VPN; внизу одна строка показателей. Полупрозрачная лента
--   для читаемости на любых обоях. Шрифт Ubuntu (Thin с обводкой для цифр). Данные: p4c-data.lua.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F, FT = 'Ubuntu', 'Ubuntu Thin'
local C = {white = M.hex('#f4f1ea'), gold = M.hex('#f2b84b'), sand = M.hex('#e8dcc8'), dim = M.hex('#b9b0a2')}

local function thin(cr, s, x, y, size, c, lw)
  M.font(cr, FT, size)
  local w = M.text_w(cr, s)
  cairo_move_to(cr, x + 2, y + 3)
  cairo_text_path(cr, s)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.35)
  cairo_set_line_width(cr, lw)
  cairo_fill_preserve(cr)
  cairo_stroke(cr)
  cairo_move_to(cr, x, y)
  cairo_text_path(cr, s)
  M.rgba(cr, c)
  cairo_fill_preserve(cr)
  cairo_stroke(cr)
  return w
end

local function T(cr, s, x, y, size, c, bold, ls)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, b = bold, ls = ls, sh = 0.45})
end

function conky_horizon_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  -- --- band · лента ---
  M.rounded(cr, 0, 0, w, h, 16)
  local g = cairo_pattern_create_linear(0, 0, w, 0)
  cairo_pattern_add_color_stop_rgba(g, 0, 0, 0, 0, 0.42)
  cairo_pattern_add_color_stop_rgba(g, 1, 0, 0, 0, 0.12)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)

  local wt = thin(cr, os.date('%H:%M'), 18, 130, 128, C.white, 1.6)
  local lx = 18 + wt + 22
  g = cairo_pattern_create_linear(0, 30, 0, 140)
  cairo_pattern_add_color_stop_rgba(g, 0, C.gold[1], C.gold[2], C.gold[3], 0)
  cairo_pattern_add_color_stop_rgba(g, 0.5, C.gold[1], C.gold[2], C.gold[3], 1)
  cairo_pattern_add_color_stop_rgba(g, 1, C.gold[1], C.gold[2], C.gold[3], 0)
  cairo_rectangle(cr, lx, 28, 2, 112)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)

  local rx = lx + 22
  T(cr, M.DAYS[S.t.wday], rx, 72, 40, C.gold)
  T(cr, S.t.day .. ' ' .. M.MONTHS[S.t.month] .. ' ' .. S.t.year, rx, 104, 21, C.sand)
  local k = S.vpn_kind
  local vpn = k == 'on' and ('VPN · ' .. M.fit(cr, S.vpn_alts, {f = F, s = 13}, w - rx - 150)) or
    k == 'check' and 'VPN · проверка' or 'VPN выкл'
  T(cr, (S.ip ~= '' and S.ip or 'нет связи') .. '  ·  ' .. vpn .. '  ·  ' .. os.date('%S') .. ' с', rx, 132, 13,
    k == 'on' and C.sand or C.dim)

  -- EN: row of readings: the label in gold, the value in a light colour, dots as separators
  -- RU: строка показателей: подпись золотом, значение светлым, разделители-точки
  local items = {
    {'ЦП', string.format('%d%% · %s ГГц', math.floor(S.cpu + 0.5), M.ru_num('%.1f', S.freq)) ..
      (S.ctemp and string.format(' · %d°', math.floor(S.ctemp + 0.5)) or '')},
    {'ОЗУ', M.ru_num('%.1f', S.mem_u) .. '/' .. M.ru_num('%.0f', S.mem_t) .. ' ГБ'},
    {'ГП', (S.gu and (S.gu .. '%') or '—') .. (S.gt and string.format(' · %d°', math.floor(S.gt + 0.5)) or '')},
  }
  local function line(list, y)
    local x = 22
    for i, it in ipairs(list) do
      x = x + T(cr, M.upper(it[1]), x, y, 11, C.gold, true, 1.2) + 7
      x = x + T(cr, it[2], x, y, 14, C.white)
      if i < #list then x = x + T(cr, '   ·   ', x, y, 14, C.dim) end
    end
  end
  line(items, 176)
  -- EN: the second row: free space on the disks
  -- RU: вторая строка: свободное место на дисках
  local disks = {}
  for _, d in ipairs(S.disks) do disks[#disks + 1] = {d.label, M.ru_size(d.free) .. ' своб.'} end
  line(disks, 202)

  M.done(cr, cs)
end
