-- EN: metro.lua: the Conky skin "Metro line", 2026-12-23. Our own version inspired by a vertical
--   ribbon with icons (as in the Futuriste theme): on the left a wavy line with "stations", each with
--   an icon drawn with cairo (clock, monitor, chip, memory module, graphics card, disk, network),
--   on the right the section. A translucent dark card. Font Ubuntu. Data: p4c-data.lua next to it.
-- RU: metro.lua: скин Conky «Линия метро», 2026-12-23. Свой вариант по мотивам вертикальной
--   ленты со значками (как в теме Futuriste): слева волнистая линия со «станциями», в каждой
--   значок, нарисованный cairo (часы, монитор, чип, планка памяти, видеокарта, диск, сеть),
--   справа раздел. Полупрозрачная тёмная подложка. Шрифт Ubuntu. Данные: p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Ubuntu'
local TX = 66                      -- left edge of the text · левый край текста
local C = {
  bg = M.hex('#0b1020'), teal = M.hex('#2dd4bf'), indigo = M.hex('#818cf8'), white = M.hex('#eef2ff'),
  dim = M.hex('#94a3b8'), track = {1, 1, 1, 0.12}, warn = M.hex('#fb7185'),
}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c or C.white, al = al, b = bold})
end
local function lx(y) return 34 + 7 * math.sin(y / 55) end

local function icon(cr, kind, cx, cy)
  cairo_set_line_width(cr, 1.6)
  M.rgba(cr, C.white)
  if kind == 'clock' then
    cairo_arc(cr, cx, cy, 7, 0, 2 * math.pi)
    cairo_move_to(cr, cx, cy) cairo_line_to(cr, cx, cy - 5)
    cairo_move_to(cr, cx, cy) cairo_line_to(cr, cx + 4, cy + 1)
  elseif kind == 'sys' then
    cairo_rectangle(cr, cx - 7, cy - 6, 14, 10)
    cairo_move_to(cr, cx - 4, cy + 7) cairo_line_to(cr, cx + 4, cy + 7)
  elseif kind == 'cpu' then
    cairo_rectangle(cr, cx - 5, cy - 5, 10, 10)
    for i = -1, 1 do
      cairo_move_to(cr, cx + i * 3, cy - 5) cairo_line_to(cr, cx + i * 3, cy - 8)
      cairo_move_to(cr, cx + i * 3, cy + 5) cairo_line_to(cr, cx + i * 3, cy + 8)
      cairo_move_to(cr, cx - 5, cy + i * 3) cairo_line_to(cr, cx - 8, cy + i * 3)
      cairo_move_to(cr, cx + 5, cy + i * 3) cairo_line_to(cr, cx + 8, cy + i * 3)
    end
  elseif kind == 'mem' then
    cairo_rectangle(cr, cx - 8, cy - 4, 16, 8)
    for i = -1, 1 do cairo_rectangle(cr, cx + i * 5 - 1.5, cy - 2, 3, 4) end
  elseif kind == 'gpu' then
    cairo_rectangle(cr, cx - 8, cy - 5, 16, 10)
    cairo_new_sub_path(cr)
    cairo_arc(cr, cx + 2, cy, 3.2, 0, 2 * math.pi)
  elseif kind == 'disk' then
    cairo_save(cr) cairo_translate(cr, cx, cy - 4) cairo_scale(cr, 7, 2.5)
    cairo_arc(cr, 0, 0, 1, 0, 2 * math.pi) cairo_restore(cr)
    cairo_move_to(cr, cx - 7, cy - 4) cairo_line_to(cr, cx - 7, cy + 4)
    cairo_move_to(cr, cx + 7, cy - 4) cairo_line_to(cr, cx + 7, cy + 4)
    cairo_save(cr) cairo_translate(cr, cx, cy + 4) cairo_scale(cr, 7, 2.5)
    cairo_arc(cr, 0, 0, 1, 0, math.pi) cairo_restore(cr)
  elseif kind == 'net' then
    for i = 1, 3 do
      cairo_new_sub_path(cr)
      cairo_arc(cr, cx, cy + 5, i * 3.3, math.rad(225), math.rad(315))
    end
  end
  cairo_stroke(cr)
end

local function station(cr, y, kind, title)
  local x = lx(y)
  cairo_arc(cr, x, y, 15, 0, 2 * math.pi)
  M.rgba(cr, C.bg, 1)
  cairo_fill_preserve(cr)
  local g = cairo_pattern_create_linear(x - 15, y - 15, x + 15, y + 15)
  cairo_pattern_add_color_stop_rgba(g, 0, C.teal[1], C.teal[2], C.teal[3], 1)
  cairo_pattern_add_color_stop_rgba(g, 1, C.indigo[1], C.indigo[2], C.indigo[3], 1)
  cairo_set_source(cr, g)
  cairo_set_line_width(cr, 2.5)
  cairo_stroke(cr)
  cairo_pattern_destroy(g)
  icon(cr, kind, x, y)
  if title then T(cr, M.upper(title), TX, y - 6, 10, C.teal, nil, true) end
end

local function bar(cr, y, p)
  M.bar(cr, TX, y, conky_window.width - TX - 18, 4, p, (p or 0) >= 90 and C.warn or C.indigo, C.track, 2)
end

function conky_metro_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local si = M.sysinfo()
  local nd = #S.disks
  local YS = {44, 128, 206, 290, 352, 424, 424 + 26 * nd + 40}
  local H = YS[7] + 96

  M.rounded(cr, 0, 0, w, H, 18)
  M.rgba(cr, C.bg, 0.78)
  cairo_fill(cr)
  -- --- wavy line with a gradient · волнистая линия с градиентом ---
  local g = cairo_pattern_create_linear(0, 20, 0, H - 30)
  cairo_pattern_add_color_stop_rgba(g, 0, C.teal[1], C.teal[2], C.teal[3], 0.9)
  cairo_pattern_add_color_stop_rgba(g, 1, C.indigo[1], C.indigo[2], C.indigo[3], 0.9)
  cairo_set_source(cr, g)
  cairo_set_line_width(cr, 4)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
  cairo_move_to(cr, lx(YS[1]), YS[1])
  for y = YS[1], YS[7], 4 do cairo_line_to(cr, lx(y), y) end
  cairo_stroke(cr)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  cairo_pattern_destroy(g)

  -- --- time · время ---
  station(cr, YS[1], 'clock')
  local wt = T(cr, os.date('%H:%M'), TX - 2, YS[1] + 14, 40, C.white, nil, true)
  T(cr, os.date('%S'), TX + wt + 4, YS[1] + 14, 16, C.teal)
  T(cr, M.DAYS[S.t.wday] .. ', ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month], TX, YS[1] + 34, 13, C.dim)

  -- --- system · система ---
  station(cr, YS[2], 'sys', 'Система')
  T(cr, M.fit(cr, {si.os, (si.os:gsub(' %b()', ''))}, {f = F, s = 12.5}, w - TX - 16), TX, YS[2] + 12, 12.5)
  T(cr, 'ядро ' .. si.kernel, TX, YS[2] + 29, 11, C.dim)
  T(cr, 'в работе ' .. S.uptime, TX, YS[2] + 45, 11, C.dim)

  -- --- CPU · процессор ---
  station(cr, YS[3], 'cpu', 'Процессор')
  T(cr, M.fit(cr, {si.cpu, (si.cpu:gsub('%s*%d+%-Core', ''))}, {f = F, s = 12.5}, w - TX - 16), TX, YS[3] + 12, 12.5)
  T(cr, string.format('%d%%  ·  ', math.floor(S.cpu + 0.5)) .. M.ru_num('%.1f', S.freq) .. ' ГГц' ..
    (S.ctemp and string.format('  ·  %d °C', math.floor(S.ctemp + 0.5)) or ''), TX, YS[3] + 29, 11, C.dim)
  bar(cr, YS[3] + 38, S.cpu)

  -- --- memory · память ---
  station(cr, YS[4], 'mem', 'Память')
  T(cr, M.ru_num('%.1f', S.mem_u) .. ' из ' .. M.ru_num('%.1f', S.mem_t) .. ' ГБ', TX, YS[4] + 12, 12.5)
  T(cr, string.format('%d%%', math.floor(S.mem_p + 0.5)), w - 18, YS[4] + 12, 12.5, C.dim, 'r')
  bar(cr, YS[4] + 20, S.mem_p)

  -- --- GPU · видеокарта ---
  station(cr, YS[5], 'gpu', 'Видеокарта')
  T(cr, S.gpu, TX, YS[5] + 12, 12.5)
  T(cr, (S.gu and (S.gu .. '%') or '—') .. (S.gt and string.format('  ·  %d °C', math.floor(S.gt + 0.5)) or ''),
    w - 18, YS[5] + 12, 12, C.dim, 'r')
  bar(cr, YS[5] + 20, S.gu or 0)

  -- --- disks · диски ---
  station(cr, YS[6], 'disk', 'Диски')
  for i, d in ipairs(S.disks) do
    local y = YS[6] + 12 + 26 * (i - 1)
    T(cr, d.label, TX, y, 12)
    T(cr, M.ru_size(d.free) .. ' своб.', w - 18, y, 11, C.dim, 'r')
    bar(cr, y + 7, d.used)
  end

  -- --- network · сеть ---
  station(cr, YS[7], 'net', 'Сеть')
  local y = YS[7] + 12
  T(cr, S.ifc or 'нет сети', TX, y, 12)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), w - 18, y, {f = F, s = 11, c = C.indigo})
  M.arrow_text(cr, '↓', M.speed(S.down), w - 18 - wu - 10, y, {f = F, s = 11, c = C.teal})
  local gx, gy, gw, gh = TX, y + 8, w - TX - 18, 28
  if #M.hist_d > 1 then
    local m = M.spark_max()
    cairo_set_line_width(cr, 1.5)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.teal)
    cairo_stroke(cr)
    cairo_set_line_width(cr, 1.1)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    M.rgba(cr, C.indigo)
    cairo_stroke(cr)
  end
  local k = S.vpn_kind
  local wip = T(cr, S.ip ~= '' and S.ip or 'нет связи', TX, y + 56, 11.5)
  local vs = k == 'on' and M.fit(cr, S.vpn_alts, {f = F, s = 11.5, b = true}, w - TX - wip - 34,
    function(a) return 'VPN · ' .. a end) or k == 'check' and 'VPN · проверка' or 'VPN выкл'
  T(cr, vs, w - 18, y + 56, 11.5, k == 'on' and C.teal or C.dim, 'r', k == 'on')

  M.done(cr, cs)
end
