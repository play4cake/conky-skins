-- EN: duo.lua: the Conky skin "Duo", 2026-12-23. Our own version inspired by large overlapping
--   digits (as in the Cowon theme): the hours are outlined, the minutes are a translucent fill on top, shifted
--   diagonally; below them the letter-spaced date and a row of "pills" with the load and the disks. No card,
--   only a soft shadow. Font URW Gothic (a free geometric sans serif). Data: p4c-data.lua.
-- RU: duo.lua: скин Conky «Дуэт», 2026-12-23. Свой вариант по мотивам больших накладывающихся
--   цифр (как в теме Cowon): часы контуром, минуты полупрозрачной заливкой поверх, со сдвигом
--   по диагонали; ниже дата разрядкой и строка «пилюль» с загрузкой и дисками. Без подложки,
--   только мягкая тень. Шрифт URW Gothic (свободный геометрический гротеск). Данные: p4c-data.lua.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'URW Gothic'
local C = {cream = M.hex('#efe6d2'), coral = M.hex('#ff6f59'), dim = M.hex('#cfc6b4')}

-- EN: outlined digits: the shadow, then the stroke
-- RU: цифры контуром: тень, затем обводка
local function outline(cr, s, x, y, size, c, lw)
  M.font(cr, F, size)
  for _, o in ipairs({{2, 3, 0, 0, 0, 0.35}, {0, 0, c[1], c[2], c[3], 1}}) do
    cairo_move_to(cr, x + o[1], y + o[2])
    cairo_text_path(cr, s)
    cairo_set_source_rgba(cr, o[3], o[4], o[5], o[6])
    cairo_set_line_width(cr, lw)
    cairo_stroke(cr)
  end
end

local function fill(cr, s, x, y, size, c, a)
  M.font(cr, F, size)
  cairo_move_to(cr, x + 2, y + 3)
  cairo_text_path(cr, s)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.25)
  cairo_fill(cr)
  cairo_move_to(cr, x, y)
  cairo_text_path(cr, s)
  M.rgba(cr, c, a)
  cairo_fill(cr)
end

local function chip(cr, x, y, label, value, hot)
  local o1, o2 = {f = F, s = 12, c = C.dim, sh = 0.4}, {f = F, s = 12, b = true, c = hot and C.coral or C.cream, sh = 0.4}
  local w1, w2 = M.measure(cr, label, o1), M.measure(cr, value, o2)
  local w = w1 + w2 + 26
  M.rounded(cr, x + 0.5, y - 14.5, w, 21, 10.5)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.22)
  cairo_fill_preserve(cr)
  M.rgba(cr, C.cream, 0.45)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  M.text(cr, label, x + 11, y + 1, o1)
  M.text(cr, value, x + 16 + w1, y + 1, o2)
  return w
end

function conky_duo_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  outline(cr, os.date('%H'), 6, 176, 200, C.cream, 2.6)
  fill(cr, os.date('%M'), 116, 330, 200, C.coral, 0.82)

  M.text(cr, M.upper(M.DAYS[S.t.wday] .. ' · ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month]), 14, 368,
    {f = F, s = 14, c = C.cream, ls = 3, sh = 0.5})

  -- EN: pills: two rows, wrapped at the window width
  -- RU: пилюли: две строки, перенос по ширине окна
  local items = {
    {'ЦП', string.format('%d%%', math.floor(S.cpu + 0.5)), S.cpu >= 85},
    {'ОЗУ', string.format('%d%%', math.floor(S.mem_p + 0.5)), S.mem_p >= 85},
    {'ГП', S.gu and (S.gu .. '%') or '—', (S.gt or 0) >= 80},
  }
  for _, d in ipairs(S.disks) do items[#items + 1] = {d.label, string.format('%d%%', d.used), d.used >= 90} end
  local x, y = 14, 402
  for _, it in ipairs(items) do
    local o1, o2 = {f = F, s = 12}, {f = F, s = 12, b = true}
    local need = M.measure(cr, it[1], o1) + M.measure(cr, it[2], o2) + 26
    if x + need > w - 10 then x, y = 14, y + 30 end
    x = x + chip(cr, x, y, it[1], it[2], it[3]) + 8
  end

  M.done(cr, cs)
end
