-- EN: ink.lua: the Conky skin "Ink", 2026-12-23. Our own version inspired by a handwritten clock
--   (as in the Emays theme): the time in the calligraphic Z003 (a free clone of Zapf Chancery), on the right
--   the day and month and the weekday; at the bottom a row of readings in the serif P052. No card, with a shadow.
--   Data: p4c-data.lua next to it.
-- RU: ink.lua: скин Conky «Чернила», 2026-12-23. Свой вариант по мотивам рукописных часов
--   (как в теме Emays): время каллиграфическим Z003 (свободный клон Zapf Chancery), справа
--   число и месяц, день недели; внизу строка показателей антиквой P052. Без подложки, с тенью.
--   Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local FZ, FS = 'Z003', 'P052'
local C = {white = M.hex('#f6f1e7'), gold = M.hex('#f3cf7a'), soft = M.hex('#d9d1c3'), dim = M.hex('#a89f90')}

local function T(cr, s, x, y, size, c, fam, al, bold)
  return M.text(cr, s, x, y, {f = fam or FS, s = size, c = c, al = al, b = bold, sh = 0.55})
end

function conky_ink_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  local wt = T(cr, os.date('%H:%M'), 10, 112, 112, C.white, FZ)
  local x = 10 + wt + 18
  local wd = T(cr, tostring(S.t.day), x, 64, 48, C.gold, FS)
  T(cr, M.MONTHS[S.t.month], x + wd + 10, 60, 28, C.soft, FZ)
  T(cr, M.DAYS[S.t.wday], x, 104, 34, C.white, FZ)

  -- --- row of readings · строка показателей ---
  local items = {
    {'процессор', string.format('%d%%', math.floor(S.cpu + 0.5))},
    {'память', M.ru_num('%.1f', S.mem_u) .. ' из ' .. M.ru_num('%.0f', S.mem_t) .. ' ГБ'},
    {'видеокарта', (S.gu and (S.gu .. '%') or '—') .. (S.gt and string.format(', %d°', math.floor(S.gt + 0.5)) or '')},
  }
  local xx, y = 16, 154
  for _, it in ipairs(items) do
    xx = xx + T(cr, it[1] .. ' ', xx, y, 15, C.dim, FZ)
    xx = xx + T(cr, it[2], xx, y, 13.5, C.white) + 20
  end
  xx = 16
  for _, d in ipairs(S.disks) do
    xx = xx + T(cr, d.label .. ' ', xx, y + 26, 15, C.dim, FZ)
    xx = xx + T(cr, M.ru_size(d.free), xx, y + 26, 13.5, C.white) + 20
  end

  M.done(cr, cs)
end
