-- EN: receiver.lua: the Conky skin "Receiver", 2026-12-23.
--   The idea: the front panel of an old hi-fi receiver. Dark metal with screws in the corners,
--   an amber VFD display (clock, IP, ETH/VPN indicators), two backlit needle VU meters
--   (CPU and RAM), a tuning scale as on a radio: the pointers show network download and
--   upload on a logarithmic scale, LED bars for the GPU and the disks.
--   Fonts: Ubuntu Mono (display digits) and Ubuntu Condensed (engraving). No pictures.
--   The data is the same as in p4c-clock: see p4c-data.lua next to it.
-- RU: receiver.lua: скин Conky «Ресивер», 2026-12-23.
--   Идея: передняя панель старого hi-fi ресивера. Тёмный металл с винтами по углам,
--   янтарный VFD-дисплей (часы, IP, индикаторы ETH/VPN), два стрелочных VU-индикатора
--   с подсветкой (ЦП и ОЗУ), шкала настройки как у радио: стрелки показывают приём и
--   отдачу сети по логарифмической шкале, светодиодные линейки для видеокарты и дисков.
--   Шрифты: Ubuntu Mono (цифры дисплея) и Ubuntu Condensed (гравировка). Без картинок.
--   Данные те же, что у p4c-clock: см. p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

local FM, FC = 'Ubuntu Mono', 'Ubuntu Condensed'
local P = 16
local C = {
  amber   = M.hex('#ffb340'), amber_d = M.hex('#ffb340', 0.14),
  engrave = M.hex('#b9ab8f'), cream = M.hex('#efe2c4'),
  red     = M.hex('#ff4b2b'), green = M.hex('#7dff6a'),
  glass   = M.hex('#0b0806'), ink = M.hex('#1d140a'),
}

local function T(cr, s, x, y, size, c, al, bold, fam, ls)
  return M.text(cr, s, x, y, {f = fam or FC, s = size, c = c, al = al, b = bold, ls = ls})
end
-- EN: engraving on metal: letter-spaced capitals with a dark "groove"
-- RU: гравировка на металле: заглавные с разрядкой и тёмной «канавкой»
local function ENG(cr, s, x, y, al, c)
  return M.text(cr, M.upper(s), x, y, {f = FC, s = 10.5, c = c or C.engrave, al = al, ls = 1.6, sh = 0.8})
end

-- EN: amber VFD glow: the text outline in a wide translucent stroke, then the text itself
-- RU: янтарное свечение VFD: контур текста широким полупрозрачным штрихом, затем сам текст
local function glow(cr, s, x, y, size, c, al, bold)
  M.font(cr, FM, size, bold)
  local w = M.text_w(cr, s)
  if al == 'r' then x = x - w elseif al == 'c' then x = x - w / 2 end
  cairo_move_to(cr, x, y)
  cairo_text_path(cr, s)
  cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND)
  cairo_set_line_width(cr, size * 0.16)
  M.rgba(cr, c, 0.16)
  cairo_stroke_preserve(cr)
  M.rgba(cr, c, 1)
  cairo_fill(cr)
  return w
end

local function screw(cr, x, y)
  local g = cairo_pattern_create_radial(x - 1.5, y - 1.5, 0.5, x, y, 5)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.62, 0.60, 0.56, 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.18, 0.17, 0.15, 1)
  cairo_arc(cr, x, y, 4.5, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_set_source_rgba(cr, 0.05, 0.05, 0.04, 0.9)
  cairo_set_line_width(cr, 1.2)
  cairo_move_to(cr, x - 3, y + 1.6)
  cairo_line_to(cr, x + 3, y - 1.6)
  cairo_stroke(cr)
end

-- EN: body: dark "brushed" metal (thin horizontal strokes), a bevel at the top
-- RU: корпус: тёмный «шлифованный» металл (тонкие горизонтальные штрихи), фаска сверху
local function chassis(cr, w, h)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 10)
  local g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.165, 0.153, 0.137, 0.98)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.075, 0.071, 0.063, 0.98)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  cairo_save(cr)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 10)
  cairo_clip(cr)
  cairo_set_line_width(cr, 1)
  for y = 2, h, 3 do
    cairo_set_source_rgba(cr, 1, 1, 1, (y * 7919 % 13) / 13 * 0.025)
    cairo_move_to(cr, 0, y + 0.5)
    cairo_line_to(cr, w, y + 0.5)
    cairo_stroke(cr)
  end
  cairo_restore(cr)
  M.rounded(cr, 0.5, 0.5, w - 1, h - 1, 10)
  g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.22)
  cairo_pattern_add_color_stop_rgba(g, 0.08, 1, 1, 1, 0.05)
  cairo_pattern_add_color_stop_rgba(g, 1, 0, 0, 0, 0.6)
  cairo_set_source(cr, g)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  cairo_pattern_destroy(g)
  screw(cr, 9, 9); screw(cr, w - 9, 9); screw(cr, 9, h - 9); screw(cr, w - 9, h - 9)
end

-- EN: recessed dark glass (display, scale) with an inner shadow at the top
-- RU: утопленное тёмное стекло (дисплей, шкала) с внутренней тенью сверху
local function glass(cr, x, y, w, h, r)
  M.rounded(cr, x, y, w, h, r)
  M.rgba(cr, C.glass, 1)
  cairo_fill_preserve(cr)
  local g = cairo_pattern_create_linear(0, y, 0, y + h)
  cairo_pattern_add_color_stop_rgba(g, 0, 0, 0, 0, 0.7)
  cairo_pattern_add_color_stop_rgba(g, 0.25, 0, 0, 0, 0)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0.04)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  M.rounded(cr, x - 0.5, y - 0.5, w + 1, h + 1, r)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.10)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
end

-- EN: a display indicator: amber when on, barely visible when off
-- RU: индикатор дисплея: горит янтарным, выключенный едва видный
local function annun(cr, s, x, y, on, c)
  local col = on and (c or C.amber) or C.amber_d
  M.font(cr, FM, 11, true)
  local w = M.text_w(cr, s)
  M.rounded(cr, x, y - 10, w + 8, 14, 2)
  M.rgba(cr, col, on and 0.9 or 0.14)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  M.text(cr, s, x + 4, y + 0.5, {f = FM, s = 11, b = true, c = col, a = on and 1 or 0.18})
  return w + 8
end

-- EN: a needle VU meter: a backlit cream scale, the axis is below the window, the red zone is 85–100
-- RU: стрелочный VU-индикатор: подсвеченная кремовая шкала, ось ниже окна, красная зона 85–100
local function vu(cr, x, y, w, h, v, label)
  v = math.max(0, math.min(100, v or 0))
  M.rounded(cr, x, y, w, h, 5)
  local g = cairo_pattern_create_radial(x + w / 2, y + h * 1.1, 4, x + w / 2, y + h * 0.7, w * 0.75)
  cairo_pattern_add_color_stop_rgba(g, 0, 1.00, 0.88, 0.62, 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.80, 0.52, 0.18, 1)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  cairo_save(cr)
  M.rounded(cr, x, y, w, h, 5)
  cairo_clip(cr)
  local cx, cy, R = x + w / 2, y + h + 34, h + 14
  local a0, a1 = math.rad(-90 - 42), math.rad(-90 + 42)
  local function ang(p) return a0 + (a1 - a0) * p / 100 end
  cairo_set_line_width(cr, 1.4)
  M.rgba(cr, C.ink, 0.9)
  cairo_arc(cr, cx, cy, R - 18, a0, ang(85))
  cairo_stroke(cr)
  cairo_set_line_width(cr, 5)
  M.rgba(cr, C.red, 0.95)
  cairo_arc(cr, cx, cy, R - 15.5, ang(85), a1)
  cairo_stroke(cr)
  for i = 0, 10 do
    local a, major = ang(i * 10), i % 2 == 0
    local r1, r2 = R - 18, R - (major and 26 or 23)
    cairo_set_line_width(cr, major and 1.5 or 1)
    M.rgba(cr, i >= 9 and C.red or C.ink, 0.95)
    cairo_move_to(cr, cx + r1 * math.cos(a), cy + r1 * math.sin(a))
    cairo_line_to(cr, cx + r2 * math.cos(a), cy + r2 * math.sin(a))
    cairo_stroke(cr)
    if major then
      local rt = R - 33
      M.text(cr, tostring(i * 10), cx + rt * math.cos(a), cy + rt * math.sin(a) + 3,
        {f = FC, s = 8.5, c = i >= 9 and C.red or C.ink, al = 'c'})
    end
  end
  T(cr, label, x + w / 2, y + h - 9, 13, C.ink, 'c', true)
  -- --- needle with a shadow · стрелка с тенью ---
  local a = ang(v)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
  cairo_set_line_width(cr, 1.6)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.25)
  cairo_move_to(cr, cx + 2, cy + 2)
  cairo_line_to(cr, cx + 2 + (R - 12) * math.cos(a), cy + 3 + (R - 12) * math.sin(a))
  cairo_stroke(cr)
  M.rgba(cr, C.ink, 1)
  cairo_move_to(cr, cx, cy)
  cairo_line_to(cr, cx + (R - 12) * math.cos(a), cy + (R - 12) * math.sin(a))
  cairo_stroke(cr)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  cairo_restore(cr)
  -- EN: glass: a highlight at the top and a dark frame
  -- RU: стекло: блик по верху и тёмная рамка
  M.rounded(cr, x, y, w, h * 0.45, 5)
  g = cairo_pattern_create_linear(0, y, 0, y + h * 0.45)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.22)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  M.rounded(cr, x - 1, y - 1, w + 2, h + 2, 6)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.85)
  cairo_set_line_width(cr, 2)
  cairo_stroke(cr)
end

-- EN: an LED bar: n segments, p % of them lit, the upper segments are red
-- RU: светодиодная линейка: n сегментов, горит по p %, верхние сегменты красные
local function leds(cr, x, y, w, h, p, n, red_from)
  local sw = w / n
  local lit = math.floor((p or 0) / 100 * n + 0.5)
  if (p or 0) > 0 and lit == 0 then lit = 1 end
  for i = 1, n do
    local red = (i / n * 100) > red_from
    local c = red and C.red or C.amber
    cairo_rectangle(cr, x + (i - 1) * sw, y, sw - 2, h)
    M.rgba(cr, c, i <= lit and 0.95 or 0.10)
    cairo_fill(cr)
  end
end

-- EN: tuning scale: logarithmic from 1 KB/s to 100 MB/s; the red pointer is download, the amber one is upload
-- RU: шкала настройки: логарифм от 1 КБ/с до 100 МБ/с; красная стрелка: приём, янтарная: отдача
local function tuner(cr, x, y, w, h, down, up)
  glass(cr, x, y, w, h, 4)
  local x0, x1 = x + 14, x + w - 14
  local function pos(k) return x0 + (x1 - x0) * math.max(0, math.min(1, math.log(math.max(k, 1), 10) / 5)) end
  local marks = {{1, '1К'}, {10, '10К'}, {100, '100К'}, {1024, '1М'}, {10240, '10М'}, {102400, '100М'}}
  for i = 0, 50 do
    local k = 10 ^ (i / 10)
    local px = pos(k)
    local major = i % 10 == 0
    cairo_rectangle(cr, px - 0.5, y + h - (major and 12 or 7), 1, major and 8 or 4)
    M.rgba(cr, C.amber, major and 0.75 or 0.35)
    cairo_fill(cr)
  end
  for _, m in ipairs(marks) do
    M.text(cr, m[2], pos(m[1]), y + 13, {f = FC, s = 9, c = C.amber, a = 0.6, al = 'c'})
  end
  -- EN: upload: short and amber, download: long and red with a glow
  -- RU: отдача: короткая янтарная, приём: длинная красная со свечением
  local pu = pos(up)
  cairo_rectangle(cr, pu - 1, y + h - 16, 2, 13)
  M.rgba(cr, C.amber, 0.95)
  cairo_fill(cr)
  local pd = pos(down)
  cairo_rectangle(cr, pd - 3, y + 3, 6, h - 6)
  M.rgba(cr, C.red, 0.18)
  cairo_fill(cr)
  cairo_rectangle(cr, pd - 1, y + 3, 2, h - 6)
  M.rgba(cr, C.red, 1)
  cairo_fill(cr)
end

function conky_receiver_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 370 + 34 * nd
  chassis(cr, w, H)

  -- --- labels on the panel · надписи на панели ---
  ENG(cr, (S.host:gsub('^desktop%-', '')), P + 8, 22)
  ENG(cr, 'стерео-монитор · P4C', w - P - 8, 22, 'r')

  -- EN: VFD display: clock, date, IP and indicators
  -- RU: VFD-дисплей: часы, дата, IP и индикаторы
  local dx, dy, dw, dh = P, 32, w - 2 * P, 86
  glass(cr, dx, dy, dw, dh, 5)
  local wt = glow(cr, os.date('%H:%M'), dx + 14, dy + 50, 46, C.amber, nil, true)
  glow(cr, os.date('%S'), dx + 18 + wt, dy + 50, 22, C.amber, nil, true)
  glow(cr, M.DAYS_SHORT[S.t.wday]:upper(), dx + dw - 14, dy + 26, 14, C.amber, 'r', true)
  glow(cr, os.date('%d.%m'), dx + dw - 14, dy + 48, 18, C.amber, 'r', true)
  local k = S.vpn_kind
  local wip = M.text(cr, S.ip ~= '' and S.ip or '---.---.---.---', dx + 14, dy + 74, {f = FM, s = 12, b = true, c = C.amber, a = 0.85})
  local ax = dx + dw - 14
  -- EN: room for the VPN exit: the display minus the IP and two indicators (~ 40 + 40 px)
  -- RU: место под выход VPN: дисплей минус IP и два индикатора (~ 40 + 40 px)
  local ex = k == 'on' and M.fit(cr, S.vpn_alts, {f = FM, s = 11, b = true}, dw - 28 - wip - 96, M.upper) or nil
  if ex then
    M.font(cr, FM, 11, true)
    ax = ax - M.text_w(cr, ex)
    M.text(cr, ex, ax, dy + 74.5, {f = FM, s = 11, b = true, c = C.amber})
    ax = ax - 6
  end
  M.font(cr, FM, 11, true)
  ax = ax - (M.text_w(cr, 'VPN') + 8)
  annun(cr, 'VPN', ax, dy + 74, k == 'on' or k == 'check', k == 'check' and C.red)
  local kind = M.iface_kind(S.ifc)
  local an = kind == 'wifi' and 'WLAN' or kind == 'tun' and 'TUN' or 'ETH'
  M.font(cr, FM, 11, true)
  ax = ax - (M.text_w(cr, an) + 8) - 6
  annun(cr, an, ax, dy + 74, S.ifc ~= nil)

  -- --- VU meters: CPU and RAM · VU-индикаторы: ЦП и ОЗУ ---
  local vy, vw, vh = 132, (w - 2 * P - 12) / 2, 92
  vu(cr, P, vy, vw, vh, S.cpu, 'ЦП')
  vu(cr, P + vw + 12, vy, vw, vh, S.mem_p, 'ОЗУ')
  ENG(cr, string.format('%d %% · ', math.floor(S.cpu + 0.5)) .. M.ru_num('%.1f', S.freq) .. ' ГГц' ..
    (S.ctemp and string.format(' · %d°', math.floor(S.ctemp + 0.5)) or ''), P + vw / 2, vy + vh + 18, 'c')
  ENG(cr, string.format('%d %% · ', math.floor(S.mem_p + 0.5)) .. M.ru_num('%.1f', S.mem_u) .. ' из ' ..
    M.ru_num('%.0f', S.mem_t) .. ' ГБ', P + vw * 1.5 + 12, vy + vh + 18, 'c')

  -- --- network: tuning scale · сеть: шкала настройки ---
  local y = vy + vh + 44
  ENG(cr, 'сеть · ' .. (S.ifc or 'нет'), P, y)
  local wu = M.arrow_text(cr, '▲', M.speed(S.up), w - P, y, {f = FC, s = 11.5, c = C.amber, ac = C.amber})
  M.arrow_text(cr, '▼', M.speed(S.down), w - P - wu - 12, y, {f = FC, s = 11.5, c = C.cream, ac = C.red})
  tuner(cr, P, y + 8, w - 2 * P, 34, S.down, S.up)

  -- --- GPU · видеокарта ---
  y = y + 66
  ENG(cr, S.gpu, P, y)
  T(cr, (S.gu and string.format('%d %%', S.gu) or '—') .. '  ·  ' .. (S.gt and string.format('%d °C', math.floor(S.gt + 0.5)) or '—'),
    w - P, y, 11.5, S.gt and S.gt >= 80 and C.red or C.cream, 'r')
  leds(cr, P, y + 7, w - 2 * P, 7, S.gu or 0, 30, 85)

  -- --- disks: bars of the used space · диски: линейки занятого места ---
  for i, d in ipairs(S.disks) do
    local yy = y + 34 * i
    ENG(cr, d.label, P, yy)
    T(cr, 'свободно ' .. M.ru_size(d.free) .. ' из ' .. M.ru_size(d.size), w - P, yy, 11.5, C.cream, 'r')
    leds(cr, P, yy + 7, w - 2 * P, 7, d.used, 30, 90)
  end

  M.done(cr, cs)
end
