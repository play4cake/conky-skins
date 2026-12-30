-- EN: smooth.lua: the Conky skin "Smooth", 2026-12-23. Our own version inspired by a thin geometric
--   clock (as in the SmoothInfo theme): light hours, purple minutes, on the right behind a thin line
--   a column "weekday / month / day"; below them the kernel version and dotted bars of 10 dots.
--   Font URW Gothic (a free clone of Avant Garde). No card, with a shadow. Data: p4c-data.lua.
-- RU: smooth.lua: скин Conky «Плавный», 2026-12-23. Свой вариант по мотивам тонких геометрических
--   часов (как в теме SmoothInfo): часы светлые, минуты фиолетовые, справа за тонкой чертой
--   столбик «день / месяц / число»; ниже версия ядра и точечные шкалы по 10 точек.
--   Шрифт URW Gothic (свободный клон Avant Garde). Без подложки, с тенью. Данные: p4c-data.lua.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'URW Gothic'
local C = {light = M.hex('#dcdcdc'), violet = M.hex('#8f7cff'), orange = M.hex('#f0953a'), dim = M.hex('#9c9c9c')}
local MON = {'янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, al = al, b = bold, sh = 0.45})
end

-- EN: a dotted bar: 10 dots, filled according to p
-- RU: точечная шкала: 10 точек, закрашено по p
local function dots(cr, x, y, p, c)
  local lit = math.floor((p or 0) / 10 + 0.5)
  if (p or 0) > 0 and lit == 0 then lit = 1 end
  for i = 1, 10 do
    cairo_arc(cr, x + (i - 1) * 9 + 3, y, 3, 0, 2 * math.pi)
    M.rgba(cr, c, i <= lit and 1 or 0.18)
    cairo_fill(cr)
  end
  return 90
end

function conky_smooth_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  local wh = T(cr, os.date('%H'), 14, 118, 110, C.light)
  local wm = T(cr, os.date('%M'), 14 + wh + 14, 118, 110, C.violet)
  local lx = 14 + wh + 14 + wm + 22
  cairo_rectangle(cr, lx, 30, 1.5, 92)
  M.rgba(cr, C.light, 0.5)
  cairo_fill(cr)
  T(cr, M.DAYS_SHORT[S.t.wday], lx + 16, 56, 26, C.light)
  T(cr, MON[S.t.month], lx + 16, 88, 26, C.light)
  T(cr, tostring(S.t.day), lx + 16, 120, 28, C.violet, nil, true)

  local si = M.sysinfo()
  T(cr, 'ядро', 20, 160, 16, C.light)
  T(cr, si.kernel, 72, 160, 16, C.orange)

  local items = {{'цп', S.cpu}, {'озу', S.mem_p}, {'гп', S.gu or 0}}
  for _, d in ipairs(S.disks) do items[#items + 1] = {d.label, d.used} end
  local x, y = 20, 196
  for i, it in ipairs(items) do
    local wl = T(cr, it[1], x, y, 14, C.light)
    dots(cr, x + wl + 8, y - 5, it[2], C.orange)
    x = x + wl + 8 + 90 + 26
    if i == 3 then x, y = 20, y + 28 end
  end

  M.done(cr, cs)
end
