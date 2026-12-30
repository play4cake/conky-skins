-- EN: eink.lua: the Conky skin "E-ink" (electronic paper minimalism), 2026-12-23.
--   A paper card #f3efe6, only black "ink", the serif font P052 (a free clone of
--   Palatino from URW base35) for the clock and labels, Nimbus Sans for numbers, hatched bars
--   instead of a fill, "updated HH:MM" at the bottom, as on e-ink signs. Data: p4c-data.lua next to it.
-- RU: eink.lua: скин Conky «E-ink» (минимализм электронной бумаги), 2026-12-23.
--   Бумажная карточка #f3efe6, только чёрная «краска», шрифт с засечками P052 (свободный клон
--   Palatino из URW base35) для часов и подписей, Nimbus Sans для цифр, штрихованные полосы
--   вместо заливки, внизу «обновлено ЧЧ:ММ», как у e-ink табличек. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local FS, FN = 'P052', 'Nimbus Sans'
local P = 20
local C = {paper = M.hex('#f3efe6'), ink = M.hex('#1a1a1a'), grey = M.hex('#6b6760'), light = M.hex('#b8b2a6')}

local function T(cr, s, x, y, size, c, al, fam, bold, ls)
  return M.text(cr, s, x, y, {f = fam or FS, s = size, c = c or C.ink, al = al, b = bold, ls = ls})
end

local function hair(cr, w, y)
  cairo_rectangle(cr, P, y, w - 2 * P, 1)
  M.rgba(cr, C.ink, 0.8)
  cairo_fill(cr)
end

-- EN: a hatched bar: a thin frame, the filled part is slanted lines every 3 px
-- RU: штрихованная полоса: тонкая рамка, заполненная часть из косых линий через 3 px
local function hatch(cr, x, y, w, h, p)
  cairo_rectangle(cr, x + 0.5, y + 0.5, w - 1, h - 1)
  M.rgba(cr, C.ink, 0.55)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  p = math.max(0, math.min(100, p or 0))
  local fw = (w - 2) * p / 100
  if fw < 1 then return end
  cairo_save(cr)
  cairo_rectangle(cr, x + 1, y + 1, fw, h - 2)
  cairo_clip(cr)
  cairo_set_line_width(cr, 1.1)
  for xx = x - h, x + fw + h, 3 do
    cairo_move_to(cr, xx, y + h)
    cairo_line_to(cr, xx + h, y)
  end
  M.rgba(cr, C.ink, p >= 90 and 1 or 0.85)
  cairo_stroke(cr)
  cairo_restore(cr)
end

local function row(cr, w, y, label, value, p)
  T(cr, label, P, y, 14)
  T(cr, value, w - P, y, 12.5, C.ink, 'r', FN)
  hatch(cr, P, y + 7, w - 2 * P, 7, p)
end

function conky_eink_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 360 + 36 * (nd - 1) + 44

  -- EN: paper: almost opaque, a thin shadow at the bottom
  -- RU: бумага: почти непрозрачная, тонкая тень снизу
  M.rounded(cr, 2, 4, w - 4, H - 4, 4)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.18)
  cairo_fill(cr)
  M.rounded(cr, 1, 1, w - 3, H - 4, 4)
  M.rgba(cr, C.paper, 0.98)
  cairo_fill(cr)

  -- EN: header: the weekday in capitals, the date on the right
  -- RU: шапка: день недели заглавными, дата справа
  T(cr, M.upper(M.DAYS[S.t.wday]), P, 32, 10.5, C.grey, nil, FN, true, 2.2)
  T(cr, S.t.day .. ' ' .. M.MONTHS[S.t.month] .. ' ' .. S.t.year, w - P, 32, 12, C.grey, 'r')

  -- EN: clock: large serif digits, the seconds small and light
  -- RU: часы: крупные цифры с засечками, секунды мелко и светло
  local wt = T(cr, os.date('%H:%M'), P - 2, 100, 74)
  T(cr, os.date('%S'), P + wt + 4, 100, 20, C.light)
  hair(cr, w, 118)

  local y = 146
  row(cr, w, y, 'Процессор', M.ru_num('%.1f', S.freq) .. ' ГГц' ..
    (S.ctemp and string.format('  ·  %d °C', math.floor(S.ctemp + 0.5)) or '') ..
    string.format('  ·  %d %%', math.floor(S.cpu + 0.5)), S.cpu)
  row(cr, w, y + 36, 'Память', M.ru_num('%.1f', S.mem_u) .. ' из ' .. M.ru_num('%.1f', S.mem_t) .. ' ГБ' ..
    string.format('  ·  %d %%', math.floor(S.mem_p + 0.5)), S.mem_p)
  row(cr, w, y + 72, S.gpu, (S.gt and string.format('%d °C', math.floor(S.gt + 0.5)) or '—') ..
    (S.gu and string.format('  ·  %d %%', S.gu) or ''), S.gu or 0)

  -- EN: network: a thin graph (download is solid, upload is dashed)
  -- RU: сеть: тонкий график (приём сплошной, отдача пунктиром)
  y = 266
  T(cr, 'Сеть', P, y, 14)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), w - P, y, {f = FN, s = 12, c = C.grey})
  M.arrow_text(cr, '↓', M.speed(S.down), w - P - wu - 14, y, {f = FN, s = 12, c = C.ink})
  local gx, gy, gw, gh = P, y + 8, w - 2 * P, 30
  cairo_rectangle(cr, gx, gy + gh, gw, 1)
  M.rgba(cr, C.ink, 0.5)
  cairo_fill(cr)
  if #M.hist_d > 1 then
    local m = M.spark_max()
    cairo_set_line_width(cr, 1.2)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.ink, 1)
    cairo_stroke(cr)
    cairo_set_dash(cr, {2, 2}, 2, 0)
    cairo_set_line_width(cr, 1)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    M.rgba(cr, C.grey, 1)
    cairo_stroke(cr)
    cairo_set_dash(cr, {}, 0, 0)
  end

  -- --- IP and VPN · IP и VPN ---
  y = 328
  local wi = T(cr, 'IP', P, y, 12.5, C.grey, nil, FN)
  local wip = T(cr, S.ip ~= '' and S.ip or 'нет связи', P + wi + 8, y, 12.5, C.ink, nil, FN)
  local k = S.vpn_kind
  local vs = k == 'on' and M.fit(cr, S.vpn_alts, {f = FS, s = 13}, w - 2 * P - wi - wip - 20,
    function(a) return 'VPN: ' .. a end) or k == 'check' and 'VPN: проверка' or 'VPN выключен'
  T(cr, vs, w - P, y, 13, k == 'on' and C.ink or C.grey, 'r')
  hair(cr, w, 340)

  -- --- disks · диски ---
  for i, d in ipairs(S.disks) do
    local yy = 364 + 36 * (i - 1)
    T(cr, d.label, P, yy, 13.5)
    T(cr, 'свободно ' .. M.ru_size(d.free) .. ' из ' .. M.ru_size(d.size), w - P, yy, 12, C.ink, 'r', FN)
    hatch(cr, P, yy + 7, w - 2 * P, 6, d.used)
  end

  T(cr, 'обновлено ' .. os.date('%H:%M'), w - P, H - 14, 9.5, C.grey, 'r', FN, false, 0.5)
  M.done(cr, cs)
end
