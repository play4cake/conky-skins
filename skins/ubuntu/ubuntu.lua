-- EN: ubuntu.lua: the Conky skin "Ubuntu" (Yaru), 2026-12-23.
--   2026-12-23: the card is grey like Yaru-dark windows (#353535 → #2c2c2c → #272727, translucent),
--   no logo, the time HH:MM:SS in one font, smaller rings. Orange accent #E95420, font Ubuntu
--   (the large digits are Ubuntu Thin with an outline, which looks like Ubuntu Light).
--   The data is the same as in p4c-clock: see p4c-data.lua next to it.
-- RU: ubuntu.lua: скин Conky «Ubuntu» (Yaru), 2026-12-23.
--   2026-12-23: подложка серая, как окна Yaru-dark (#353535 → #2c2c2c → #272727, полупрозрачная),
--   без логотипа, часы ЧЧ:ММ:СС одним шрифтом, кольца меньше. Акцент оранжевый #E95420, шрифт Ubuntu
--   (крупные цифры: Ubuntu Thin с обводкой, на вид как Ubuntu Light).
--   Данные те же, что у p4c-clock: см. p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

-- EN: For the family name "Ubuntu Light" fontconfig returns Medium (Ubuntu-M.ttf has the same family),
--   and cairo-toy has only normal/bold. So the large digits are Ubuntu Thin with an outline ≈ Light.
-- RU: «Ubuntu Light» по имени семейства fontconfig отдаёт Medium (у Ubuntu-M.ttf то же семейство),
--   а у cairo-toy только normal/bold. Поэтому крупные цифры: Ubuntu Thin с обводкой ≈ Light.
local F, FL = 'Ubuntu', 'Ubuntu Thin'
local PAD = 20
local C = {
  -- EN: Yaru-dark window colours: theme_base_color, theme_bg_color, window title bar (wm_bg_a)
  -- RU: цвета окна Yaru-dark: theme_base_color, theme_bg_color, заголовок окна (wm_bg_a)
  dark  = M.hex('#272727'), mid = M.hex('#2C2C2C'), light = M.hex('#353535'),
  orng  = M.hex('#E95420'), white = M.hex('#FFFFFF'), grey = M.hex('#AEA79F'),
  red   = M.hex('#C7162B'), green = M.hex('#0E8420'),
  dim   = {1, 1, 1, 0.62}, track = {1, 1, 1, 0.12}, line = {1, 1, 1, 0.10},
}
local ALPHA = 0.84 -- card opacity: 1 is opaque · непрозрачность подложки: 1 = непрозрачная
-- EN: shift of everything below the rings (the rings became smaller)
-- RU: сдвиг всего, что ниже колец (кольца стали меньше)
local DY = -10

local function T(cr, s, x, y, size, c, al, bold, fam, ls)
  return M.text(cr, s, x, y, {f = fam or F, s = size, c = c, al = al, b = bold, ls = ls})
end

-- EN: a thin font "thickened" with an outline: lw is the outline width in px
-- RU: тонкий шрифт, «утолщённый» обводкой: lw, толщина обводки в px
local function THIN(cr, s, x, y, size, c, lw)
  M.font(cr, FL, size)
  local w = M.text_w(cr, s)
  cairo_move_to(cr, x, y)
  cairo_text_path(cr, s)
  M.rgba(cr, c)
  cairo_fill_preserve(cr)
  cairo_set_line_width(cr, lw)
  cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND)
  cairo_stroke(cr)
  return w
end

-- EN: card: the grey gradient of a Yaru-dark window from top to bottom (lighter at the "title bar"), translucent,
--   the frame is like wm_borders_edge in Yaru
-- RU: подложка: серый градиент окна Yaru-dark сверху вниз (светлее у «заголовка»), полупрозрачная,
--   рамка как wm_borders_edge у Yaru
local function card(cr, w, h)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 12)
  local g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, C.light[1], C.light[2], C.light[3], ALPHA)
  cairo_pattern_add_color_stop_rgba(g, 0.35, C.mid[1], C.mid[2], C.mid[3], ALPHA)
  cairo_pattern_add_color_stop_rgba(g, 1, C.dark[1], C.dark[2], C.dark[3], ALPHA)
  cairo_set_source(cr, g)
  cairo_fill_preserve(cr)
  cairo_pattern_destroy(g)
  cairo_set_source_rgba(cr, 247 / 255, 247 / 255, 247 / 255, 0.09)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
end

local function divider(cr, w, y)
  M.rgba(cr, C.line)
  cairo_set_line_width(cr, 1)
  cairo_move_to(cr, PAD, y + 0.5)
  cairo_line_to(cr, w - PAD, y + 0.5)
  cairo_stroke(cr)
end

-- EN: a ring in the Yaru style: a thick track, round ends, the number in the centre
-- RU: кольцо в стиле Yaru: толстая дорожка, скруглённые концы, число в центре
local function ring(cr, cx, cy, r, v, c, title, sub)
  v = math.max(0, math.min(100, v or 0))
  local col = v >= 85 and C.red or c
  local a0 = -math.pi / 2
  cairo_set_line_width(cr, 7)
  M.rgba(cr, C.track)
  cairo_arc(cr, cx, cy, r, 0, 2 * math.pi)
  cairo_stroke(cr)
  if v > 0.5 then
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
    M.rgba(cr, col)
    cairo_arc(cr, cx, cy, r, a0, a0 + 2 * math.pi * v / 100)
    cairo_stroke(cr)
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  end
  local n = string.format('%d', math.floor(v + 0.5))
  M.font(cr, FL, 26)
  local wn = M.text_w(cr, n)
  M.font(cr, F, 12)
  local wp = M.text_w(cr, '%')
  local x = cx - (wn + wp + 2) / 2
  THIN(cr, n, x, cy + 9, 26, C.white, 1.0)
  T(cr, '%', x + wn + 2, cy + 9, 12, C.dim)
  T(cr, title, cx, cy + r + 24, 13, C.white, 'c', true)
  T(cr, sub, cx, cy + r + 41, 11, C.dim, 'c')
end

local function pill(cr, x_right, y, s, on, warn)
  M.font(cr, F, 11, on)
  local w = M.text_w(cr, s) + 20
  local x = x_right - w
  M.rounded(cr, x, y - 13, w, 19, 9.5)
  if on then
    M.rgba(cr, warn and C.grey or C.orng)
    cairo_fill(cr)
    T(cr, s, x + 10, y + 1, 11, C.white, nil, true)
  else
    cairo_set_source_rgba(cr, 1, 1, 1, 0.30)
    cairo_set_line_width(cr, 1)
    cairo_stroke(cr)
    T(cr, s, x + 10, y + 1, 11, C.dim)
  end
end

function conky_ubuntu_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local H = 500 + DY + 36 * #S.disks
  card(cr, w, H)

  -- EN: header: the machine name (no icon), the uptime on the right
  -- RU: шапка: имя машины (без значка), справа время работы
  T(cr, (S.host:gsub('^desktop%-', '')), PAD, 35, 14, C.white, nil, true)
  T(cr, 'в работе ' .. S.uptime, w - PAD, 35, 12, C.dim, 'r')

  -- EN: clock: HH:MM:SS in one light Ubuntu Light (the seconds in the same font and size)
  -- RU: часы: ЧЧ:ММ:СС одним светлым Ubuntu Light (секунды тем же шрифтом и размером)
  THIN(cr, os.date('%H:%M:%S'), PAD - 3, 108, 60, C.white, 1.9)
  T(cr, M.DAYS[S.t.wday] .. ', ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month], PAD, 138, 15, C.dim)

  divider(cr, w, 156)

  -- --- rings: CPU and memory · кольца: процессор и память ---
  local cy, r = 208, 36
  ring(cr, w * 0.27, cy, r, S.cpu, C.orng, 'Процессор',
    M.ru_num('%.1f', S.freq) .. ' ГГц' .. (S.ctemp and string.format(' · %d°', math.floor(S.ctemp + 0.5)) or ''))
  ring(cr, w * 0.73, cy, r, S.mem_p, C.white, 'Память',
    M.ru_num('%.1f', S.mem_u) .. ' из ' .. M.ru_num('%.1f', S.mem_t) .. ' ГБ')

  divider(cr, w, 316 + DY)

  -- --- GPU · видеокарта ---
  local y = 342 + DY
  T(cr, S.gpu, PAD, y, 13, C.white, nil, true)
  local gs = (S.gu and string.format('%d %%', S.gu) or '—') .. '   ' ..
             (S.gt and string.format('%d °C', math.floor(S.gt + 0.5)) or '—')
  T(cr, gs, w - PAD, y, 13, S.gt and S.gt >= 80 and C.red or C.white, 'r')
  M.bar(cr, PAD, y + 9, w - 2 * PAD, 4, S.gu or 0, C.orng, C.track)

  -- EN: network: download is white, upload is orange, the graph fill is orange
  -- RU: сеть: приём белым, отдача оранжевым, заливка графика оранжевая
  y = 384 + DY
  local wl = T(cr, 'Сеть', PAD, y, 13, C.white, nil, true)
  T(cr, S.ifc or 'нет сети', PAD + wl + 8, y, 11, C.dim)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), w - PAD, y, {f = F, s = 12, c = C.orng})
  M.arrow_text(cr, '↓', M.speed(S.down), w - PAD - wu - 14, y, {f = F, s = 12, c = C.white})
  local gx, gy, gw, gh = PAD, y + 10, w - 2 * PAD, 38
  M.rounded(cr, gx, gy, gw, gh, 6)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.18)
  cairo_fill(cr)
  if #M.hist_d > 1 then
    local m = M.spark_max()
    local x0 = M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, x0, gy + gh)
    cairo_close_path(cr)
    M.rgba(cr, C.orng, 0.35)
    cairo_fill(cr)
    cairo_set_line_width(cr, 1.4)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.orng)
    cairo_stroke(cr)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    M.rgba(cr, C.white, 0.85)
    cairo_stroke(cr)
  end

  -- --- IP and the VPN "pill" · IP и VPN-«пилюля» ---
  y = 466 + DY
  T(cr, 'IP', PAD, y, 12, C.dim)
  local wip = T(cr, S.ip ~= '' and S.ip or 'нет связи', PAD + 24, y, 12, S.ip ~= '' and C.white or C.red)
  local k = S.vpn_kind
  local vs = M.fit(cr, S.vpn_alts, {f = F, s = 11, b = true}, w - 2 * PAD - 24 - wip - 12 - 20,
    function(a) return 'VPN · ' .. a end)
  pill(cr, w - PAD, y, vs, k == 'on' or k == 'check', k == 'check')

  divider(cr, w, 484 + DY)

  -- --- disks · диски ---
  for i, d in ipairs(S.disks) do
    y = 476 + DY + 36 * i
    T(cr, d.label, PAD, y, 12, C.white)
    T(cr, 'свободно ' .. M.ru_size(d.free) .. ' из ' .. M.ru_size(d.size), w - PAD, y, 11, C.dim, 'r')
    M.bar(cr, PAD, y + 8, w - 2 * PAD, 6, d.used, d.used >= 90 and C.red or C.orng, C.track)
  end

  M.done(cr, cs)
end
