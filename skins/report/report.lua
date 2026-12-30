-- EN: report.lua: the Conky skin "Report", 2026-12-23. Our own version inspired by a detailed system
--   summary (as in the MySysInfoConky theme): sections with titles in capitals and a thin line,
--   gradient bars, a table of the five busiest processes, network graphs. IP and VPN
--   in one row. Font Noto Sans, a translucent graphite card. Data: p4c-data.lua.
--   The processes come from ${top}: the conkyrc has a hidden block ${if_match}…${endif} for that.
-- RU: report.lua: скин Conky «Сводка», 2026-12-23. Свой вариант по мотивам подробной сводки
--   о системе (как в теме MySysInfoConky): разделы с заголовками капсом и тонкой чертой,
--   градиентные полоски, таблица из пяти самых активных процессов, графики сети. IP и VPN
--   в одну строку. Шрифт Noto Sans, полупрозрачная графитовая подложка. Данные: p4c-data.lua.
--   Процессы берутся через ${top}: в conkyrc для этого есть скрытый блок ${if_match}…${endif}.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'Noto Sans'
local X0, X1 = 18, 342             -- margins · поля
local C = {
  bg = M.hex('#16181d'), head = M.hex('#7dd3fc'), text = M.hex('#e5e7eb'), dim = M.hex('#9ca3af'),
  rule = {1, 1, 1, 0.16}, a = M.hex('#38bdf8'), b = M.hex('#a78bfa'), warn = M.hex('#f87171'),
  up = M.hex('#fbbf24'),
}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c or C.text, al = al, b = bold})
end

local function head(cr, y, title)
  local tw = T(cr, M.upper(title), X0, y, 10, C.head, nil, true)
  cairo_set_line_width(cr, 1)
  M.rgba(cr, C.rule)
  cairo_move_to(cr, X0 + tw + 8, y - 3.5)
  cairo_line_to(cr, X1, y - 3.5)
  cairo_stroke(cr)
end

-- EN: a bar with a gradient from light blue to purple (red at ≥ 90 %)
-- RU: полоска с градиентом голубой → фиолетовый (красный при ≥ 90 %)
local function gbar(cr, x, y, w, p)
  p = math.max(0, math.min(100, p or 0))
  M.rounded(cr, x, y, w, 5, 2.5)
  M.rgba(cr, {1, 1, 1, 0.1})
  cairo_fill(cr)
  if p <= 0 then return end
  local fw = math.max(5, w * p / 100)
  local g = cairo_pattern_create_linear(x, 0, x + w, 0)
  local e = p >= 90 and C.warn or C.b
  cairo_pattern_add_color_stop_rgba(g, 0, C.a[1], C.a[2], C.a[3], 1)
  cairo_pattern_add_color_stop_rgba(g, 1, e[1], e[2], e[3], 1)
  M.rounded(cr, x, y, fw, 5, 2.5)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

-- EN: a row "label … value" with a bar below it
-- RU: строка «подпись … значение» с полоской под ней
local function row(cr, y, label, value, p)
  T(cr, label, X0, y, 12)
  T(cr, value, X1, y, 11.5, C.dim, 'r')
  if p then gbar(cr, X0, y + 6, X1 - X0, p) end
end

function conky_report_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local si = M.sysinfo()
  local top = M.top(5)
  local nd = #S.disks

  local yS, yC = 22, 124
  local yP = yC + 128
  local yD = yP + 22 + 17 * 5 + 22
  local yN = yD + 22 + 28 * nd + 6
  local H = yN + 104

  M.rounded(cr, 0, 0, w, H, 14)
  M.rgba(cr, C.bg, 0.8)
  cairo_fill(cr)

  -- --- system · система ---
  head(cr, yS, 'Система')
  T(cr, os.date('%H:%M'), X0, yS + 36, 30, C.text, nil, true)
  T(cr, M.DAYS[S.t.wday], X1, yS + 21, 12, C.text, 'r')
  T(cr, S.t.day .. ' ' .. M.MONTHS[S.t.month] .. ' ' .. S.t.year, X1, yS + 37, 11.5, C.dim, 'r')
  T(cr, M.fit(cr, {si.os, (si.os:gsub(' %b()', ''))}, {f = F, s = 11.5}, 190), X0, yS + 58, 11.5)
  T(cr, 'в работе ' .. S.uptime, X1, yS + 58, 11.5, C.dim, 'r')
  T(cr, 'ядро ' .. si.kernel, X0, yS + 75, 11, C.dim)

  -- --- resources · ресурсы ---
  head(cr, yC, 'Ресурсы')
  T(cr, M.fit(cr, {si.cpu, (si.cpu:gsub('%s*%d+%-Core', ''))}, {f = F, s = 11}, X1 - X0), X0, yC + 19, 11, C.dim)
  row(cr, yC + 38, 'Процессор', string.format('%d%%  ·  ', math.floor(S.cpu + 0.5)) .. M.ru_num('%.1f', S.freq) ..
    ' ГГц' .. (S.ctemp and string.format('  ·  %d °C', math.floor(S.ctemp + 0.5)) or ''), S.cpu)
  row(cr, yC + 66, 'Память', M.ru_num('%.1f', S.mem_u) .. ' / ' .. M.ru_num('%.1f', S.mem_t) .. ' ГБ  ·  ' ..
    math.floor(S.mem_p + 0.5) .. '%', S.mem_p)
  local gv = (S.gu and (S.gu .. '%') or '—') .. (S.gt and string.format('  ·  %d °C', math.floor(S.gt + 0.5)) or '')
  if S.gmu and S.gmt then gv = gv .. '  ·  ' .. M.ru_num('%.1f', S.gmu / 1024) .. ' ГБ' end
  row(cr, yC + 94, M.fit(cr, {S.gpu, 'Видеокарта'}, {f = F, s = 12}, 120), gv, S.gu or 0)

  -- --- processes · процессы ---
  head(cr, yP, 'Процессы')
  T(cr, 'ЦП', X1 - 70, yP + 18, 10, C.dim, 'r')
  T(cr, 'ОЗУ', X1, yP + 18, 10, C.dim, 'r')
  for i = 1, 5 do
    local p = top[i]
    local y = yP + 18 + 17 * i
    if p then
      local nm = #p.name > 22 and p.name:sub(1, 21) .. '…' or p.name
      T(cr, i .. '', X0, y, 11, C.dim)
      T(cr, nm, X0 + 16, y, 11.5)
      T(cr, M.ru_num('%.1f', p.cpu) .. '%', X1 - 70, y, 11.5, i == 1 and C.up or C.text, 'r')
      T(cr, p.mem, X1, y, 11, C.dim, 'r')
    end
  end

  -- --- disks · диски ---
  head(cr, yD, 'Диски')
  for i, d in ipairs(S.disks) do
    row(cr, yD + 20 + 28 * (i - 1), d.label, M.ru_size(d.free) .. ' свободно из ' .. M.ru_size(d.size), d.used)
  end

  -- --- network · сеть ---
  head(cr, yN, 'Сеть')
  local y = yN + 20
  T(cr, S.ifc or 'нет сети', X0, y, 12)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), X1, y, {f = F, s = 11.5, c = C.b})
  M.arrow_text(cr, '↓', M.speed(S.down), X1 - wu - 12, y, {f = F, s = 11.5, c = C.a})
  local gx, gy, gw, gh = X0, y + 8, X1 - X0, 30
  M.rounded(cr, gx, gy, gw, gh, 4)
  M.rgba(cr, {1, 1, 1, 0.05})
  cairo_fill(cr)
  if #M.hist_d > 1 then
    local m = M.spark_max()
    M.spark_path(cr, M.hist_d, gx, gy + 2, gw, gh - 4, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, gx, gy + gh)
    cairo_close_path(cr)
    M.rgba(cr, C.a, 0.3)
    cairo_fill(cr)
    cairo_set_line_width(cr, 1.4)
    M.spark_path(cr, M.hist_d, gx, gy + 2, gw, gh - 4, m)
    M.rgba(cr, C.a)
    cairo_stroke(cr)
    cairo_set_line_width(cr, 1.1)
    M.spark_path(cr, M.hist_u, gx, gy + 2, gw, gh - 4, m)
    M.rgba(cr, C.b)
    cairo_stroke(cr)
  end
  local k = S.vpn_kind
  local wip = T(cr, 'IP ' .. (S.ip ~= '' and S.ip or '—'), X0, y + 60, 11.5)
  local vs = k == 'on' and M.fit(cr, S.vpn_alts, {f = F, s = 11.5, b = true}, X1 - X0 - wip - 30,
    function(a) return 'VPN · ' .. a end) or k == 'check' and 'VPN · проверка' or 'VPN выключен'
  T(cr, vs, X1, y + 60, 11.5, k == 'on' and C.head or C.dim, 'r', k == 'on')

  M.done(cr, cs)
end
