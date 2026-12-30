-- EN: deco.lua: the Conky skin "Art deco", 2026-12-23. Our own version inspired by hours and minutes
--   set apart (as in the Hermoso theme): large hours at the top left, minutes at the bottom right, between them
--   the letter-spaced weekday and the date with a Roman month. A dark blue card with a double gold frame
--   and fans in the corners. Font URW Gothic. Data: p4c-data.lua next to it.
-- RU: deco.lua: скин Conky «Ар-деко», 2026-12-23. Свой вариант по мотивам разнесённых часов
--   и минут (как в теме Hermoso): часы крупно слева сверху, минуты справа снизу, между ними день
--   недели разрядкой и дата с римским месяцем. Тёмно-синяя карточка с двойной золотой рамкой
--   и веерами по углам. Шрифт URW Gothic. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'URW Gothic'
local C = {navy = M.hex('#0f1730'), gold = M.hex('#d4af37'), gold2 = M.hex('#8c7426'), cream = M.hex('#f1e6c8')}
local ROMAN = {'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'}

local function T(cr, s, x, y, size, c, al, ls, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, al = al, ls = ls, b = bold})
end

-- EN: a corner fan: a quarter circle with rays; sx, sy are the direction (±1)
-- RU: веер в углу: четверть круга с лучами; sx, sy: направление (±1)
local function fan(cr, x, y, sx, sy)
  cairo_set_line_width(cr, 1)
  M.rgba(cr, C.gold, 0.85)
  for i = 0, 6 do
    local a = math.rad(90 * i / 6)
    cairo_move_to(cr, x, y)
    cairo_line_to(cr, x + sx * 30 * math.cos(a), y + sy * 30 * math.sin(a))
  end
  cairo_stroke(cr)
  for _, r in ipairs({12, 30}) do
    cairo_new_path(cr)
    local a1, a2 = 0, math.pi / 2
    if sx < 0 and sy > 0 then a1, a2 = math.pi / 2, math.pi
    elseif sx < 0 and sy < 0 then a1, a2 = math.pi, 1.5 * math.pi
    elseif sx > 0 and sy < 0 then a1, a2 = 1.5 * math.pi, 2 * math.pi end
    cairo_arc(cr, x, y, r, a1, a2)
    cairo_stroke(cr)
  end
end

function conky_deco_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  M.rounded(cr, 2, 2, w - 4, h - 4, 6)
  M.rgba(cr, C.navy, 0.9)
  cairo_fill(cr)
  cairo_set_line_width(cr, 1.5)
  M.rgba(cr, C.gold)
  cairo_rectangle(cr, 8.5, 8.5, w - 17, h - 17)
  cairo_stroke(cr)
  cairo_set_line_width(cr, 0.8)
  cairo_rectangle(cr, 13.5, 13.5, w - 27, h - 27)
  cairo_stroke(cr)
  fan(cr, 14, 14, 1, 1); fan(cr, w - 14, 14, -1, 1); fan(cr, 14, h - 14, 1, -1); fan(cr, w - 14, h - 14, -1, -1)

  T(cr, os.date('%H'), 34, 140, 128, C.gold)
  T(cr, os.date('%M'), w - 30, h - 74, 128, C.cream, 'r')

  -- EN: the weekday and the date between them, with short gold lines
  -- RU: день недели и дата между ними, с короткими золотыми чертами
  local y = 172
  T(cr, M.upper(M.DAYS[S.t.wday]), w / 2, y, 15, C.cream, 'c', 5)
  T(cr, S.t.day .. '  ·  ' .. ROMAN[S.t.month] .. '  ·  ' .. S.t.year, w / 2, y + 22, 13, C.gold, 'c', 3)
  cairo_rectangle(cr, 40, y - 5, 40, 1)
  cairo_rectangle(cr, w - 80, y - 5, 40, 1)
  M.rgba(cr, C.gold)
  cairo_fill(cr)

  -- --- row of readings at the bottom · строка показателей внизу ---
  local s = string.format('ЦП %d%%   ОЗУ %d%%   ГП %s', math.floor(S.cpu + 0.5), math.floor(S.mem_p + 0.5),
    S.gu and (S.gu .. '%') or '—')
  T(cr, s, w / 2, h - 46, 11.5, C.gold, 'c', 1.5)
  local ds = {}
  for _, d in ipairs(S.disks) do ds[#ds + 1] = M.upper(d.label) .. ' ' .. d.used .. '%' end
  T(cr, table.concat(ds, '   '), w / 2, h - 28, 10.5, C.gold2, 'c', 1.5)

  M.done(cr, cs)
end
