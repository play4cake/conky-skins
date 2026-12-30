-- EN: crt.lua: the Conky skin "CRT terminal", 2026-12-23.
--   Green phosphor on a black screen in a plastic bezel: scan lines, darker edges,
--   glowing letters, all laid out as a terminal session: date, p4c-top, df, a blinking cursor.
--   Bars and the network graph are made of the characters █ ░ ▁▂▃▄▅▆▇█. Font DejaVu Sans Mono. Data: p4c-data.lua.
-- RU: crt.lua: скин Conky «CRT-терминал», 2026-12-23.
--   Зелёный люминофор на чёрном экране в пластиковой рамке: строки-развёртки, затемнение к краям,
--   свечение букв, всё как сеанс в терминале: date, p4c-top, df, мигающий курсор.
--   Шкалы и график сети символами █ ░ ▁▂▃▄▅▆▇█. Шрифт DejaVu Sans Mono. Данные: p4c-data.lua.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local F = 'DejaVu Sans Mono'
local SZ, LH = 12.5, 19        -- font size and line step · размер шрифта и шаг строк
local X0 = 26                   -- left edge of the text on the "screen" · левый край текста на «экране»
local C = {
  bezel = M.hex('#1b1d1b'), screen = M.hex('#020d05'), ph = M.hex('#3dff7a'),
  dim = M.hex('#1f9e4a'), hot = M.hex('#ffd23d'), red = M.hex('#ff5f4a'),
}

local function L(cr, s, x, y, c, size, al)
  return M.glow(cr, s, x, y, {f = F, s = size or SZ, c = c or C.ph, al = al, gw = 3.5, gc = c or C.ph})
end

-- EN: a bar of 16 characters: █ used, ░ free
-- RU: шкала из 16 символов: █ занято, ░ свободно
local function bar(p, n)
  n = n or 16
  local k = math.floor(math.max(0, math.min(100, p or 0)) / 100 * n + 0.5)
  return '[' .. string.rep('█', k) .. string.rep('░', n - k) .. ']'
end

local BLOCKS = {'▁', '▂', '▃', '▄', '▅', '▆', '▇', '█'}
local function spark(t, n, m)
  local out, first = {}, math.max(1, #t - n + 1)
  for i = first, #t do
    local k = math.floor(t[i] / m * 7 + 0.5) + 1
    out[#out + 1] = BLOCKS[math.max(1, math.min(8, k))]
  end
  return string.rep(' ', n - #out) .. table.concat(out)
end

local function pad(s, n)   -- pad with spaces to n characters (UTF-8) · дополнить пробелами до n символов (UTF-8)
  local len = utf8.len(s) or #s
  return len < n and s .. string.rep(' ', n - len) or s
end

local function screen(cr, w, h)
  -- --- monitor bezel · рамка монитора ---
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 20)
  local g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.17, 0.18, 0.17, 0.97)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.08, 0.09, 0.08, 0.97)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  -- --- screen · экран ---
  M.rounded(cr, 10, 10, w - 20, h - 20, 16)
  M.rgba(cr, C.screen, 1)
  cairo_fill(cr)
  cairo_save(cr)
  M.rounded(cr, 10, 10, w - 20, h - 20, 16)
  cairo_clip(cr)
  -- EN: a faint green glow in the centre and darkening towards the edges
  -- RU: лёгкое зелёное свечение в центре и затемнение к краям
  g = cairo_pattern_create_radial(w / 2, h / 2, 10, w / 2, h / 2, math.max(w, h) * 0.7)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.10, 0.35, 0.16, 0.22)
  cairo_pattern_add_color_stop_rgba(g, 0.6, 0, 0.05, 0.02, 0)
  cairo_pattern_add_color_stop_rgba(g, 1, 0, 0, 0, 0.75)
  cairo_set_source(cr, g)
  cairo_paint(cr)
  cairo_pattern_destroy(g)
  cairo_restore(cr)
end

local function scanlines(cr, w, h)
  cairo_save(cr)
  M.rounded(cr, 10, 10, w - 20, h - 20, 16)
  cairo_clip(cr)
  cairo_set_line_width(cr, 1)
  for y = 11, h, 3 do
    cairo_move_to(cr, 0, y + 0.5)
    cairo_line_to(cr, w, y + 0.5)
  end
  cairo_set_source_rgba(cr, 0, 0, 0, 0.30)
  cairo_stroke(cr)
  -- --- glass highlight at the top · блик стекла сверху ---
  local g = cairo_pattern_create_linear(0, 10, 0, h * 0.35)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.06)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0)
  cairo_set_source(cr, g)
  cairo_paint(cr)
  cairo_pattern_destroy(g)
  cairo_restore(cr)
end

function conky_crt_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local host = (S.host:gsub('^desktop%-', ''))
  local prompt = host .. ':~$ '
  local H = 30 + LH * (13 + nd) + 22
  screen(cr, w, H)

  local y = 38
  L(cr, prompt .. 'date', X0, y, C.dim)
  y = y + 38
  local wt = L(cr, os.date('%H:%M:%S'), X0, y, C.ph, 32)
  L(cr, M.DAYS_SHORT[S.t.wday] .. ' ' .. S.t.day .. ' ' .. M.MONTHS[S.t.month], X0 + wt + 14, y - 4, C.dim)
  y = y + LH + 8
  L(cr, prompt .. 'p4c-top', X0, y, C.dim)

  y = y + LH
  local cpu = math.floor(S.cpu + 0.5)
  L(cr, 'ЦП   ' .. bar(cpu) .. string.format(' %3d%%  ', cpu) .. M.ru_num('%.1f', S.freq) .. 'ГГц' ..
    (S.ctemp and string.format(' %d°', math.floor(S.ctemp + 0.5)) or ''), X0, y, cpu >= 85 and C.hot or C.ph)
  y = y + LH
  local mem = math.floor(S.mem_p + 0.5)
  L(cr, 'ОЗУ  ' .. bar(mem) .. string.format(' %3d%%  ', mem) .. M.ru_num('%.1f', S.mem_u) .. '/' ..
    M.ru_num('%.0f', S.mem_t) .. 'Г', X0, y, mem >= 85 and C.hot or C.ph)
  y = y + LH
  L(cr, 'ГП   ' .. bar(S.gu or 0) .. string.format(' %3s%%  ', S.gu and tostring(S.gu) or '-') ..
    (S.gt and string.format('%d°C', math.floor(S.gt + 0.5)) or ''), X0, y, S.gt and S.gt >= 80 and C.hot or C.ph)
  y = y + LH
  L(cr, 'СЕТЬ ↓ ' .. pad(M.speed(S.down), 11) .. '↑ ' .. pad(M.speed(S.up), 11) .. (S.ifc or ''), X0, y)
  y = y + LH
  L(cr, '     ' .. spark(M.hist_d, 40, M.spark_max()), X0, y, C.dim)
  y = y + LH
  local k = S.vpn_kind
  local vpn = k == 'check' and 'VPN: ...' or 'VPN: OFF'
  -- EN: the longest exit label that fits into 16 characters
  -- RU: самая длинная подпись выхода, что влезает в 16 знаков
  if k == 'on' then
    local a = S.vpn_alts[#S.vpn_alts]
    for _, v in ipairs(S.vpn_alts) do
      if (utf8.len(v) or 99) <= 16 then a = v break end
    end
    vpn = 'VPN: ' .. M.upper(a)
  end
  L(cr, 'IP   ' .. pad(S.ip ~= '' and S.ip or 'нет связи', 17) .. vpn, X0, y, k == 'on' and C.ph or C.dim)

  y = y + LH + 8
  L(cr, prompt .. 'df -h', X0, y, C.dim)
  for _, d in ipairs(S.disks) do
    y = y + LH
    L(cr, pad(d.label, 11) .. bar(d.used, 10) .. ' ' .. M.ru_size(d.free) .. ' своб.', X0, y,
      d.used >= 90 and C.red or C.ph)
  end
  y = y + LH + 6
  local wp = L(cr, prompt, X0, y, C.dim)
  if S.t.sec % 2 == 0 then
    cairo_rectangle(cr, X0 + wp + 1, y - SZ + 2, SZ * 0.6, SZ + 1)
    M.rgba(cr, C.ph, 0.9)
    cairo_fill(cr)
  end

  scanlines(cr, w, H)
  M.done(cr, cs)
end
