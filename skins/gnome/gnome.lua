-- EN: gnome.lua: the Conky skin "GNOME 50 / libadwaita", 2026-12-23.
--   A dark window #242424, card lists #303030 with 12 px rounded corners (like boxed-list in
--   GNOME Settings), accent #3584e4, progress bars and a VPN switch like AdwSwitch.
--   Font: Adwaita Sans (the font of GNOME 48+) if it is installed, otherwise Cantarell.
--   The data is the same as in p4c-clock: see p4c-data.lua next to it.
-- RU: gnome.lua: скин Conky «GNOME 50 / libadwaita», 2026-12-23.
--   Тёмное окно #242424, списки-карточки #303030 со скруглением 12 px (как boxed-list в
--   «Настройках» GNOME), акцент #3584e4, индикаторы-полоски и переключатель VPN как AdwSwitch.
--   Шрифт: Adwaita Sans (шрифт GNOME 48+), если стоит, иначе Cantarell.
--   Данные те же, что у p4c-clock: см. p4c-data.lua рядом.

local DIR = debug.getinfo(1, 'S').source:match('^@(.*/)') or './'
local M = dofile(DIR .. 'p4c-data.lua')

-- EN: Adwaita Sans if it is installed (fc-list), otherwise Cantarell
-- RU: Adwaita Sans, если установлен (fc-list), иначе Cantarell
local F = 'Cantarell'
do
  local p = io.popen('fc-list -q "Adwaita Sans" && echo y')
  if p then
    if (p:read('*l') or '') == 'y' then F = 'Adwaita Sans' end
    p:close()
  end
end

local P = 14              -- window margins · поля окна
local RP = 14             -- margins inside a list row · поля внутри строки списка
local ROW = 52            -- row height · высота строки
local C = {
  win    = M.hex('#242424'), card = M.hex('#303030'),
  accent = M.hex('#3584e4'), accent_fg = M.hex('#78aeed'),
  white  = {1, 1, 1, 1}, dim = {1, 1, 1, 0.55}, faint = {1, 1, 1, 0.08},
  sep    = {0, 0, 0, 0.30}, track = {1, 1, 1, 0.12},
  green  = M.hex('#26a269'), warn = M.hex('#e66100'), err = M.hex('#e01b24'),
  yellow = M.hex('#e5a50a'),
}

local function T(cr, s, x, y, size, c, al, bold)
  return M.text(cr, s, x, y, {f = F, s = size, c = c, al = al, b = bold})
end

local function level_col(p) return p >= 95 and C.err or p >= 85 and C.warn or C.accent end

-- EN: window: a fill, a thin light outline and a soft shadow at the bottom
-- RU: окно: заливка, тонкая светлая обводка и мягкая тень снизу
local function window(cr, w, h)
  for i = 3, 1, -1 do
    M.rounded(cr, 4 - i, 6 - i, w - 8 + 2 * i, h - 8 + 2 * i, 16 + i)
    cairo_set_source_rgba(cr, 0, 0, 0, 0.10)
    cairo_fill(cr)
  end
  M.rounded(cr, 4.5, 2.5, w - 9, h - 9, 16)
  M.rgba(cr, C.win, 0.97)
  cairo_fill_preserve(cr)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.07)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
end

-- EN: boxed-list: a card with n rows of the given heights and separators
-- RU: boxed-list: карточка с n строками заданной высоты и разделителями
local function list(cr, x, y, w, heights)
  local h = 0
  for _, v in ipairs(heights) do h = h + v end
  M.rounded(cr, x, y, w, h, 12)
  M.rgba(cr, C.card)
  cairo_fill(cr)
  local yy = y
  for i = 1, #heights - 1 do
    yy = yy + heights[i]
    M.rgba(cr, C.sep)
    cairo_rectangle(cr, x, yy, w, 1)
    cairo_fill(cr)
  end
  return y + h
end

local function group_title(cr, s, x, y) T(cr, s, x + 4, y, 11.5, C.dim, nil, true) end

-- EN: a row: title + subtitle on the left, value and bar on the right
-- RU: строка: заголовок + подзаголовок слева, значение и полоска справа
local function row(cr, x, y, w, title, sub, value, p, vcol)
  T(cr, title, x + RP, y + 22, 12.5, C.white)
  if sub then T(cr, sub, x + RP, y + 39, 10.5, C.dim) end
  if value then T(cr, value, x + w - RP, y + 22, 12.5, vcol or C.white, 'r', true) end
  if p then
    M.bar(cr, x + w - RP - 96, y + 32, 96, 6, p, level_col(p), C.track, 3)
  end
end

-- EN: a switch like AdwSwitch: 44×24, when on: the accent colour and the knob on the right
-- RU: переключатель как AdwSwitch: 44×24, когда включён: акцент и ручка справа
local function switch(cr, x, y, on, warn)
  M.rounded(cr, x, y, 44, 24, 12)
  M.rgba(cr, on and (warn and C.yellow or C.accent) or {1, 1, 1, 0.20})
  cairo_fill(cr)
  local kx = on and x + 32 or x + 12
  cairo_arc(cr, kx, y + 12, 9, 0, 2 * math.pi)
  cairo_set_source_rgba(cr, 1, 1, 1, 1)
  cairo_fill(cr)
end

function conky_gnome_main()
  local cr, cs, w, h = M.begin()
  if not cr then return end
  local S = M.sample()
  local nd = #S.disks
  local H = 480 + ROW * nd + P + 8
  window(cr, w, H)
  local x, lw = P, w - 2 * P

  -- EN: header: a clock as in GNOME Clocks, the weekday and the date on the right
  -- RU: шапка: часы как в GNOME Clocks, справа день недели и дата
  local wt = T(cr, os.date('%H:%M'), x + 6, 70, 54, C.white, nil, true)
  T(cr, os.date('%S'), x + 10 + wt, 70, 20, C.accent_fg)
  T(cr, M.DAYS[S.t.wday], w - P - 6, 46, 14, C.white, 'r', true)
  T(cr, S.t.day .. ' ' .. M.MONTHS[S.t.month], w - P - 6, 66, 12.5, C.dim, 'r')

  -- --- system · система ---
  local y = 102
  group_title(cr, 'Система', x, y)
  y = y + 10
  list(cr, x, y, lw, {ROW, ROW, ROW})
  row(cr, x, y, lw, 'Процессор',
    M.ru_num('%.1f', S.freq) .. ' ГГц' .. (S.ctemp and string.format('  ·  %d °C', math.floor(S.ctemp + 0.5)) or ''),
    string.format('%d %%', math.floor(S.cpu + 0.5)), S.cpu)
  row(cr, x, y + ROW, lw, 'Память',
    M.ru_num('%.1f', S.mem_u) .. ' из ' .. M.ru_num('%.1f', S.mem_t) .. ' ГБ',
    string.format('%d %%', math.floor(S.mem_p + 0.5)), S.mem_p)
  row(cr, x, y + 2 * ROW, lw, S.gpu,
    (S.gt and string.format('%d °C', math.floor(S.gt + 0.5)) or '—') ..
    (S.gmu and S.gmt and ('  ·  ' .. M.ru_num('%.1f', S.gmu / 1024) .. ' из ' .. M.ru_num('%.0f', S.gmt / 1024) .. ' ГБ') or ''),
    S.gu and string.format('%d %%', S.gu) or '—', S.gu or 0, S.gt and S.gt >= 80 and C.warn)

  -- EN: network: a row with a graph, the public IP, a VPN switch
  -- RU: сеть: строка с графиком, внешний IP, VPN-переключатель
  y = y + 3 * ROW + 26
  group_title(cr, 'Сеть', x, y)
  y = y + 10
  local NETH = 88
  list(cr, x, y, lw, {NETH, ROW})
  local kind = M.iface_kind(S.ifc)
  local wi = T(cr, kind == 'wifi' and 'Wi-Fi' or kind == 'tun' and 'Туннель' or 'Ethernet', x + RP, y + 22, 12.5, C.white)
  T(cr, S.ifc or 'нет сети', x + RP + wi + 8, y + 22, 10.5, C.dim)
  local wu = M.arrow_text(cr, '↑', M.speed(S.up), x + lw - RP, y + 22, {f = F, s = 11.5, c = C.dim, ac = C.dim})
  M.arrow_text(cr, '↓', M.speed(S.down), x + lw - RP - wu - 14, y + 22, {f = F, s = 11.5, c = C.white, ac = C.accent_fg})
  local gx, gy, gw, gh = x + RP, y + 32, lw - 2 * RP, 44
  M.rounded(cr, gx, gy, gw, gh, 8)
  M.rgba(cr, C.faint)
  cairo_fill(cr)
  if #M.hist_d > 1 then
    local m = M.spark_max()
    cairo_save(cr)
    M.rounded(cr, gx, gy, gw, gh, 8)
    cairo_clip(cr)
    local x0 = M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    cairo_line_to(cr, gx + gw, gy + gh)
    cairo_line_to(cr, x0, gy + gh)
    cairo_close_path(cr)
    M.rgba(cr, C.accent, 0.30)
    cairo_fill(cr)
    cairo_set_line_width(cr, 1.6)
    M.spark_path(cr, M.hist_d, gx, gy, gw, gh, m)
    M.rgba(cr, C.accent)
    cairo_stroke(cr)
    cairo_set_line_width(cr, 1.2)
    M.spark_path(cr, M.hist_u, gx, gy, gw, gh, m)
    cairo_set_source_rgba(cr, 1, 1, 1, 0.55)
    cairo_stroke(cr)
    cairo_restore(cr)
  end
  local yr = y + NETH
  local k = S.vpn_kind
  T(cr, 'VPN', x + RP, yr + 22, 12.5, C.white)
  local sub = (S.ip ~= '' and S.ip or 'нет связи') .. '  ·  ' ..
              (k == 'on' and S.vpn_text or k == 'check' and 'проверка' or k == 'off' and 'выключен' or S.vpn_text)
  T(cr, sub, x + RP, yr + 39, 10.5, k == 'on' and C.accent_fg or C.dim)
  switch(cr, x + lw - RP - 44, yr + 14, k == 'on' or k == 'check', k == 'check')

  -- --- disks · диски ---
  y = yr + ROW + 26
  group_title(cr, 'Диски', x, y)
  y = y + 10
  local hs = {}
  for i = 1, nd do hs[i] = ROW end
  list(cr, x, y, lw, hs)
  for i, d in ipairs(S.disks) do
    row(cr, x, y + ROW * (i - 1), lw, d.label,
      'свободно ' .. M.ru_size(d.free) .. ' из ' .. M.ru_size(d.size),
      string.format('%d %%', d.used), d.used)
  end

  M.done(cr, cs)
end
