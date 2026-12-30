-- EN: tall.lua: the Conky skin "Tall digits", 2026-12-23. Our own version inspired by stretched
--   digits (as in the Semplice theme): the time in the narrow Ubuntu Condensed, stretched 2.6 times in height,
--   a red colon; the weekday is stretched too; below them thin CPU/RAM/GPU and disk bars.
--   No card, with a shadow. Data: p4c-data.lua next to it.
-- RU: tall.lua: скин Conky «Высокие цифры», 2026-12-23. Свой вариант по мотивам вытянутых
--   цифр (как в теме Semplice): время узким Ubuntu Condensed, растянутым по высоте в 2,6 раза,
--   двоеточие красным; день недели тоже вытянут; ниже тонкие шкалы ЦП/ОЗУ/ГП и дисков.
--   Без подложки, с тенью. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Ubuntu Condensed'
local C = {pale = M.hex('#dfe2e0'), red = M.hex('#e05a5a'), grey = M.hex('#a7aba9'), track = {1, 1, 1, 0.15}}

-- EN: text stretched vertically k times; y is the baseline after stretching
-- RU: текст, растянутый по вертикали в k раз; y: базовая линия после растяжения
local function stretched(cr, s, x, y, size, k, c, al)
  M.font(cr, F, size)
  local w = M.text_w(cr, s)
  if al == 'c' then x = x - w / 2 elseif al == 'r' then x = x - w end
  for _, o in ipairs({{2, 3, {0, 0, 0}, 0.4}, {0, 0, c, 1}}) do
    cairo_save(cr)
    cairo_translate(cr, x + o[1], y + o[2])
    cairo_scale(cr, 1, k)
    cairo_move_to(cr, 0, 0)
    M.rgba(cr, o[3], o[4])
    cairo_show_text(cr, s)
    cairo_restore(cr)
  end
  cairo_new_path(cr)
  return w
end

local function meter(cr, x, y, w, label, value, p)
  M.text(cr, M.upper(label), x, y, {f = F, s = 13, c = C.grey, ls = 1.5, sh = 0.4})
  M.text(cr, value, x + w, y, {f = F, s = 14, c = C.pale, al = 'r', sh = 0.4})
  cairo_rectangle(cr, x, y + 6, w, 2)
  M.rgba(cr, C.track)
  cairo_fill(cr)
  cairo_rectangle(cr, x, y + 6, w * math.max(0, math.min(100, p or 0)) / 100, 2)
  M.rgba(cr, (p or 0) >= 90 and C.red or C.pale)
  cairo_fill(cr)
end

function conky_tall_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()

  local hh, mm = os.date('%H'), os.date('%M')
  M.font(cr, F, 84)
  local wh, wc, wm = M.text_w(cr, hh), M.text_w(cr, ':'), M.text_w(cr, mm)
  local x = (w - wh - wc - wm) / 2
  stretched(cr, hh, x, 200, 84, 2.6, C.pale)
  stretched(cr, ':', x + wh, 190, 84, 2.0, C.red)
  stretched(cr, mm, x + wh + wc, 200, 84, 2.6, C.pale)

  stretched(cr, M.upper(M.DAYS[S.t.wday]), w / 2, 262, 30, 1.8, C.red, 'c')
  M.text(cr, string.format('%02d.%02d.%d', S.t.day, S.t.month, S.t.year), w / 2, 290,
    {f = F, s = 17, c = C.grey, al = 'c', ls = 3, sh = 0.4})

  local y, mw = 330, w - 40
  meter(cr, 20, y, mw, 'цп', string.format('%d%%', math.floor(S.cpu + 0.5)), S.cpu)
  meter(cr, 20, y + 30, mw, 'озу', string.format('%d%%', math.floor(S.mem_p + 0.5)), S.mem_p)
  meter(cr, 20, y + 60, mw, 'гп', S.gu and (S.gu .. '%') or '—', S.gu or 0)
  for i, d in ipairs(S.disks) do
    meter(cr, 20, y + 60 + 30 * i, mw, d.label, M.ru_size(d.free), d.used)
  end

  M.done(cr, cs)
end
