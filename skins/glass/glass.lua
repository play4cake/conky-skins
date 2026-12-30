-- EN: glass.lua: the Conky skin "Glass" (glassmorphism), 2026-12-23.
--   Behind the card there are three blurred colour spots (radial gradients), the card itself is frosted
--   glass: translucent white, a light edge and a highlight. CPU/RAM/GPU rings with a gradient,
--   "pills" for the VPN, gradient disk bars. Font Cantarell. Data: p4c-data.lua next to it.
-- RU: glass.lua: скин Conky «Стекло» (glassmorphism), 2026-12-23.
--   За карточкой три размытых цветных пятна (радиальные градиенты), сама карточка: матовое
--   стекло, полупрозрачный белый, светлая кромка и блик. Кольца ЦП/ОЗУ/ГП с градиентом,
--   «пилюли» для VPN, градиентные полосы дисков. Шрифт Cantarell. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Cantarell'
local P = 26
local C = {
  pink = M.hex('#ff6ec7'), violet = M.hex('#7b61ff'), teal = M.hex('#2ee6c5'),
  white = {1, 1, 1, 1}, soft = {1, 1, 1, 0.72}, faint = {1, 1, 1, 0.16},
}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c or C.white, al = al, b = bold, sh = 0.18})
end

local function blob(cr, x, y, r, c, a)
  local g = cairo_pattern_create_radial(x, y, 0, x, y, r)
  cairo_pattern_add_color_stop_rgba(g, 0, c[1], c[2], c[3], a)
  cairo_pattern_add_color_stop_rgba(g, 1, c[1], c[2], c[3], 0)
  cairo_set_source(cr, g)
  cairo_arc(cr, x, y, r, 0, 2 * math.pi)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

local function glass(cr, x, y, w, h, r, a)
  M.rounded(cr, x, y, w, h, r)
  local g = cairo_pattern_create_linear(x, y, x + w * 0.4, y + h)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, (a or 0.16) + 0.08)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, (a or 0.16) - 0.06)
  cairo_set_source(cr, g)
  cairo_fill_preserve(cr)
  cairo_pattern_destroy(g)
  g = cairo_pattern_create_linear(x, y, x + w, y + h)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.55)
  cairo_pattern_add_color_stop_rgba(g, 0.5, 1, 1, 1, 0.12)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0.35)
  cairo_set_source(cr, g)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  cairo_pattern_destroy(g)
end

local function grad(x1, y1, x2, y2, c1, c2)
  local g = cairo_pattern_create_linear(x1, y1, x2, y2)
  cairo_pattern_add_color_stop_rgba(g, 0, c1[1], c1[2], c1[3], 1)
  cairo_pattern_add_color_stop_rgba(g, 1, c2[1], c2[2], c2[3], 1)
  return g
end

local function ring(cr, cx, cy, r, v, c1, c2, label, sub)
  v = math.max(0, math.min(100, v or 0))
  cairo_set_line_width(cr, 7)
  M.rgba(cr, C.faint)
  cairo_arc(cr, cx, cy, r, 0, 2 * math.pi)
  cairo_stroke(cr)
  if v > 0.5 then
    local g = grad(cx - r, cy - r, cx + r, cy + r, c1, c2)
    cairo_set_source(cr, g)
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
    cairo_arc(cr, cx, cy, r, -math.pi / 2, -math.pi / 2 + 2 * math.pi * v / 100)
    cairo_stroke(cr)
    cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
    cairo_pattern_destroy(g)
  end
  T(cr, string.format('%d%%', math.floor(v + 0.5)), cx, cy + 6, 16, C.white, 'c', true)
  T(cr, label, cx, cy + r + 22, 12.5, C.white, 'c', true)
  if sub then T(cr, sub, cx, cy + r + 38, 10.5, C.soft, 'c') end
end

local function pill(cr, x_right, y, s, strong)
  M.font(cr, F, 11, strong)
  local w = M.text_w(cr, s) + 22
  glass(cr, x_right - w, y - 14, w, 21, 10.5, strong and 0.30 or 0.12)
  T(cr, s, x_right - 11, y + 1, 11, strong and C.white or C.soft, 'r', strong)
end

function conky_glass_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 392 + 36 * nd + 14

  -- EN: colour spots behind the glass (clipped to the card so that the window has no hard edges)
  -- RU: цветные пятна за стеклом (обрезаны по карточке, чтобы у окна не было резких краёв)
  cairo_save(cr)
  M.rounded(cr, 8.5, 8.5, w - 17, H - 17, 26)
  cairo_clip(cr)
  M.rgba(cr, M.hex('#1c1530'), 0.55)
  cairo_paint(cr)
  blob(cr, 70, 80, 140, C.pink, 0.55)
  blob(cr, w - 40, 260, 170, C.violet, 0.60)
  blob(cr, 80, H - 70, 150, C.teal, 0.45)
  cairo_restore(cr)
  glass(cr, 8.5, 8.5, w - 17, H - 17, 26, 0.14)

  -- --- clock and date · часы и дата ---
  local wt = T(cr, os.date('%H:%M'), P - 2, 84, 58, C.white, nil, true)
  T(cr, os.date('%S'), P + wt + 6, 84, 22, C.soft)
  T(cr, M.DAYS[S.t.wday] .. ', ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month], P, 110, 14, C.soft)

  -- --- rings · кольца ---
  local cy, r = 168, 30
  ring(cr, w * 0.2 + 6, cy, r, S.cpu, C.pink, C.violet, 'ЦП', M.ru_num('%.1f', S.freq) .. ' ГГц')
  ring(cr, w * 0.5, cy, r, S.mem_p, C.violet, C.teal, 'ОЗУ', M.ru_num('%.1f', S.mem_u) .. ' ГБ')
  ring(cr, w * 0.8 - 6, cy, r, S.gu or 0, C.teal, C.pink, 'ГП',
    S.gt and string.format('%d °C', math.floor(S.gt + 0.5)) or nil)

  -- --- network in a glass inset · сеть в стеклянной вставке ---
  local nx, ny, nw, nh = P - 8, 254, w - 2 * P + 16, 82
  glass(cr, nx, ny, nw, nh, 18, 0.10)
  T(cr, 'Сеть', nx + 14, ny + 24, 13, C.white, nil, true)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), nx + nw - 14, ny + 24, {f = F, s = 11.5, c = C.soft})
  M.arrow_text(cr, '↓', M.speed(S.down), nx + nw - 14 - wu - 12, ny + 24, {f = F, s = 11.5, c = C.white})
  local gx, gy, gw, gh = nx + 14, ny + 34, nw - 28, 38
  if #M.hist_d > 1 then
    local m = M.spark_max()
    local x0 = M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, x0, gy + gh)
    cairo_close_path(cr)
    local g = cairo_pattern_create_linear(0, gy, 0, gy + gh)
    cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.35)
    cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0)
    cairo_set_source(cr, g)
    cairo_fill(cr)
    cairo_pattern_destroy(g)
    cairo_set_line_width(cr, 1.8)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.white, 0.95)
    cairo_stroke(cr)
    cairo_set_line_width(cr, 1.2)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    M.rgba(cr, C.pink, 0.95)
    cairo_stroke(cr)
  end

  -- --- IP and VPN · IP и VPN ---
  local y = 364
  local wip = T(cr, S.ip ~= '' and S.ip or 'нет связи', P, y, 12.5, C.white)
  local k = S.vpn_kind
  local vs = k == 'on' and M.fit(cr, S.vpn_alts, {f = F, s = 11, b = true}, w - 2 * P - wip - 34,
    function(a) return 'VPN · ' .. a end) or k == 'check' and 'VPN · проверка' or 'VPN выкл'
  pill(cr, w - P, y, vs, k == 'on')

  -- --- disks · диски ---
  for i, d in ipairs(S.disks) do
    local yy = 392 + 36 * (i - 1) + 10
    T(cr, d.label, P, yy, 12.5, C.white, nil, true)
    T(cr, M.ru_size(d.free) .. ' свободно', w - P, yy, 11, C.soft, 'r')
    M.rounded(cr, P, yy + 8, w - 2 * P, 6, 3)
    M.rgba(cr, C.faint)
    cairo_fill(cr)
    local fw = math.max(6, (w - 2 * P) * d.used / 100)
    M.rounded(cr, P, yy + 8, fw, 6, 3)
    local g = grad(P, 0, P + w - 2 * P, 0, C.teal, d.used >= 90 and C.pink or C.violet)
    cairo_set_source(cr, g)
    cairo_fill(cr)
    cairo_pattern_destroy(g)
  end

  M.done(cr, cs)
end
