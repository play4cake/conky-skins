-- EN: p4c-data.lua: the shared part of the conky-skins skins (2026-12-23): reading the data and drawing helpers.
--   The data set is the same as in p4c-clock: clock, CPU (load, frequency, temperature), memory, GPU
--   (NVIDIA through nvidia-smi every 5 s), network, public IP and VPN from the file
--   $XDG_RUNTIME_DIR/p4c-netinfo, free space on /, /home and the disks in /mnt and /media.
--   A skin loads it with dofile(DIR .. 'p4c-data.lua'), which returns the table M.
--   External programs: nvidia-smi every 5 s and lspci once at the start, nothing else.
-- RU: p4c-data.lua: общая часть скинов conky-skins (2026-12-23): чтение данных и мелочи рисования.
--   Набор данных как у p4c-clock: часы, ЦП (загрузка, частота, температура), память, видеокарта
--   (NVIDIA через nvidia-smi раз в 5 с), сеть, внешний IP и VPN из файла
--   $XDG_RUNTIME_DIR/p4c-netinfo, свободное место на /, /home и дисках в /mnt и /media.
--   Скин подключает её через dofile(DIR .. 'p4c-data.lua'), возвращается таблица M.
--   Внешние программы: nvidia-smi раз в 5 с и lspci один раз при старте, больше ничего.
--
-- EN: Demo mode for screenshots: P4C_CONKY_DEMO=1 in the environment of conky. It replaces everything that identifies
--   the machine: IP 203.0.113.42 (a documentation address), VPN "on · Germany", host name "desktop",
--   interface "eth0", an additional disk is labelled "data". The other numbers are real.
-- RU: Демо-режим для снимков: P4C_CONKY_DEMO=1 в окружении conky. Подменяет всё, что выдаёт
--   машину: IP 203.0.113.42 (адрес из документации), VPN «вкл · Германия», имя хоста «desktop»,
--   интерфейс «eth0», дополнительный диск подписан «data». Остальные цифры настоящие.

require 'cairo'
-- EN: in new conky versions the xlib part of cairo is a separate module
-- RU: в новых conky xlib-часть cairo вынесена в отдельный модуль
pcall(require, 'cairo_xlib')

local M = {}

M.DAYS = {'Воскресенье', 'Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота'}
M.DAYS_SHORT = {'Вс', 'Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб'}
M.MONTHS = {'января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля',
            'августа', 'сентября', 'октября', 'ноября', 'декабря'}

-- --- helpers · вспомогательное ---

local function read_line(path)
  local f = io.open(path)
  if not f then return nil end
  local s = f:read('*l')
  f:close()
  return s
end
M.read_line = read_line

-- EN: "1.5G" from Conky → "1,5 GB" with the unit in Russian (with a Russian locale Conky prints either a comma or a dot)
-- RU: «1.5G» от Conky → «1,5 ГБ» (Conky в русской локали печатает то запятую, то точку)
local UNITS = {K = 'КБ', M = 'МБ', G = 'ГБ', T = 'ТБ'}
function M.ru_size(s)
  s = (s or ''):gsub('%s', '')
  local num, u = s:match('^([%d%.,]+)([KMGT])')
  if not num then return s end
  return (num:gsub('%.', ',')) .. ' ' .. UNITS[u]
end
-- EN: the same, but the number and the unit are separate (for large digits)
-- RU: то же, но число и единица отдельно (для крупных цифр)
function M.ru_size2(s)
  s = (s or ''):gsub('%s', '')
  local num, u = s:match('^([%d%.,]+)([KMGT])')
  if not num then return s, '' end
  return (num:gsub('%.', ',')), UNITS[u]
end

function M.ru_num(fmt, v) return (string.format(fmt, v):gsub('%.', ',')) end
function M.cnum(expr) return tonumber((conky_parse(expr):gsub(',', '.'))) end

function M.speed(k)   -- KiB/s → string · КиБ/с → строка
  if k >= 1024 then return M.ru_num('%.1f', k / 1024) .. ' МБ/с' end
  return string.format('%.0f', k) .. ' КБ/с'
end
function M.speed2(k)  -- number and unit separately · число и единица отдельно
  if k >= 1024 then return M.ru_num('%.1f', k / 1024), 'МБ/с' end
  return string.format('%.0f', k), 'КБ/с'
end

-- --- sensors · датчики ---

-- EN: hwmon name → directory, looked up again every minute
-- RU: имя hwmon → каталог, раз в минуту заново
local hw, hw_checked = {}, -1000
local function hwmon(name)
  local now = os.time()
  if now - hw_checked > 60 then
    hw, hw_checked = {}, now
    for i = 0, 31 do
      local d = '/sys/class/hwmon/hwmon' .. i
      local n = read_line(d .. '/name')
      if n and not hw[n] then hw[n] = d end
    end
  end
  return hw[name]
end

local function max_temp(name)
  local d = hwmon(name)
  if not d then return nil end
  local best
  for i = 1, 16 do
    local v = tonumber(read_line(d .. '/temp' .. i .. '_input') or '')
    if v and (not best or v > best) then best = v end
  end
  return best and best / 1000
end
M.max_temp = max_temp

local function mem_info()
  local total, avail
  for line in io.lines('/proc/meminfo') do
    local k, v = line:match('^(%w+):%s+(%d+)')
    if k == 'MemTotal' then total = tonumber(v) elseif k == 'MemAvailable' then avail = tonumber(v) end
    if total and avail then break end
  end
  if not total then return 0, 0, 0 end
  local used = total - (avail or 0)
  return used / total * 100, used / 1048576, total / 1048576   -- %, GB, GB · %, ГБ, ГБ
end

local iface, iface_checked = nil, -1000
local function default_iface()
  local now = os.time()
  if now - iface_checked > 30 then
    iface, iface_checked = nil, now
    for line in io.lines('/proc/net/route') do
      local name, dest = line:match('^(%S+)%s+(%x+)')
      -- EN: the name goes into conky_parse (${downspeedf …}): names with $ { } or \ are not taken, same as mount points
      -- RU: имя уходит в conky_parse (${downspeedf …}): с $ { } или \ не берём, как и точки монтирования
      if dest == '00000000' and not name:find('[%$%{%}\\]') then iface = name break end
    end
  end
  return iface
end

M.DEMO = os.getenv('P4C_CONKY_DEMO') == '1'

-- EN: Disks: / and /home (if /home is a separate partition), plus up to MAX_EXTRA disks mounted in /mnt
--   or /media (only block devices /dev/*). The label is the folder name. Your own list can be
--   set in M.EXTRA_DISKS: { {'/mnt/games', 'games'}, … }, then the automatic search is off.
-- RU: Диски: / и /home (если /home свой раздел), плюс до MAX_EXTRA дисков, смонтированных в /mnt
--   или /media (только блочные устройства /dev/*). Подпись: имя папки. Свой список можно
--   задать в M.EXTRA_DISKS: { {'/mnt/games', 'игры'}, … }, тогда автопоиск не работает.
M.EXTRA_DISKS = nil
M.MAX_EXTRA = 2
local rows, rows_checked = {}, -1000
local function disk_list()
  local now = os.time()
  if now - rows_checked > 60 then
    rows_checked = now
    local m, auto = {}, {}
    for line in io.lines('/proc/mounts') do
      local dev, mnt = line:match('^(%S+)%s+(%S+)')
      if mnt then
        m[mnt] = true
        -- EN: the path goes into conky_parse: mount points with $ { } or \ (including \040 = space) are skipped
        -- RU: путь уходит в conky_parse: точки монтирования с $ { } или \ (в т.ч. \040 = пробел) пропускаем
        if dev:match('^/dev/') and (mnt:match('^/mnt/[^/]+$') or mnt:match('^/media/.+')) and #auto < M.MAX_EXTRA
           and not mnt:find('[%$%{%}\\]') then
          auto[#auto + 1] = {mnt, mnt:match('([^/]+)$')}
        end
      end
    end
    rows = {}
    if m['/home'] then
      rows[#rows + 1] = {'/', '/'}
      rows[#rows + 1] = {'/home', '/home'}
    else
      rows[#rows + 1] = {'/', '/ и /home'}
    end
    for i, d in ipairs(M.EXTRA_DISKS or auto) do
      if m[d[1]] then
        rows[#rows + 1] = M.DEMO and {d[1], i == 1 and 'data' or 'data' .. i} or d
      end
    end
  end
  return rows
end

-- EN: IP and VPN: a key=value file (ip, vpn=on|off, exit, updated=HH:MM) from the user timer p4c-netinfo,
--   read every 5 s.
-- RU: IP и VPN: файл key=value (ip, vpn=on|off, exit, updated=ЧЧ:ММ) от user-таймера p4c-netinfo,
--   читается раз в 5 с.
local function runtime_dir()
  local d = os.getenv('XDG_RUNTIME_DIR')
  if d and d ~= '' then return d end
  for line in io.lines('/proc/self/status') do
    local uid = line:match('^Uid:%s+(%d+)')
    if uid then return '/run/user/' .. uid end
  end
  return '/tmp'
end
local NETINFO = runtime_dir() .. '/p4c-netinfo'
local ni, ni_checked = nil, -1000
local function netinfo()
  if M.DEMO then
    return {ip = '203.0.113.42', vpn = 'on', exit = 'Германия', city = 'Frankfurt', cc = 'DE',
            updated = os.date('%H:%M')}
  end
  local now = os.time()
  if now - ni_checked >= 5 then
    ni, ni_checked = nil, now
    local f = io.open(NETINFO)
    if f then
      local t = {}
      for line in f:lines() do
        local k, v = line:match('^([%w_]+)=(.*)$')
        if k then t[k] = v end
      end
      f:close()
      ni = t
    end
  end
  return ni
end

local function netinfo_stale(t)
  local h, m = (t.updated or ''):match('^(%d+):(%d+)')
  if not h then return true end
  local now = os.date('*t')
  return ((now.hour * 60 + now.min) - (tonumber(h) * 60 + tonumber(m))) % 1440 > 3
end

-- EN: VPN state in one line: kind = on | check | off | stale | none
-- RU: Состояние VPN одной строкой: kind = on | check | off | stale | none
function M.vpn(t)
  if not t then return 'none', 'нет данных' end
  if netinfo_stale(t) then return 'stale', 'данные от ' .. (t.updated or '?') end
  if t.vpn == 'on' then
    -- EN: "Germany (node-2)" → "Germany"
    -- RU: «Германия (узел-2)» → «Германия»
    local ex = ((t.exit or ''):gsub('%s*%(.*%)%s*$', ''))
    if ex == '' then return 'check', 'проверка' end
    return 'on', ex
  end
  return 'off', 'выкл'
end

-- EN: NVIDIA: temperature, load and video memory from nvidia-smi every 5 s (in one call)
-- RU: NVIDIA: температура, загрузка и видеопамять из nvidia-smi раз в 5 с (одним вызовом)
local nv, nv_checked = {}, -1000
local function nvidia()
  local now = os.time()
  if now - nv_checked >= 5 then
    nv_checked, nv = now, {}
    -- EN: without the NVIDIA driver (nouveau) nvidia-smi hangs in nvidia-modprobe, so it must not be called
    -- RU: без драйвера NVIDIA (nouveau) nvidia-smi зависает в nvidia-modprobe, поэтому не вызывать
    local drv = io.open('/proc/driver/nvidia/version')
    if not drv then return nv end
    drv:close()
    local p = io.popen('timeout 3 nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null')
    local s = p and p:read('*l') or ''
    if p then p:close() end
    local t, u, mu, mt = s:match('^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)')
    nv = {t = tonumber(t), u = tonumber(u), mu = tonumber(mu), mt = tonumber(mt)}
  end
  return nv
end

local gpu_name
function M.gpu_title()
  if gpu_name == nil then
    gpu_name = 'видеокарта'
    local p = io.popen('lspci -mm -d ::0300 2>/dev/null')
    if p then
      local s = p:read('*l') or ''
      p:close()
      gpu_name = s:match('%[([^%]]+)%]"') or s:match('"[^"]*" "[^"]*" "([^"]+)"') or gpu_name
    end
    gpu_name = gpu_name:gsub('^GeForce ', '')
  end
  return gpu_name
end

-- EN: Type of the default route interface: eth | wifi | tun (AWG, WireGuard, IPsec and other tunnels)
-- RU: Тип интерфейса маршрута по умолчанию: eth | wifi | tun (AWG, WireGuard, IPsec и прочие туннели)
function M.iface_kind(ifc)
  if not ifc then return nil end
  if ifc:match('^e') then return 'eth' end
  if ifc:match('^wl') or ifc:match('^wifi') then return 'wifi' end
  return 'tun'
end

-- EN: Uptime from /proc/uptime, shown in Russian: "2 h 15 min", "3 d 4 h"
-- RU: Время работы из /proc/uptime, выводится по-русски: «2 ч 15 мин», «3 дн 4 ч»
function M.uptime()
  local sec = tonumber((read_line('/proc/uptime') or ''):match('^(%d+)')) or 0
  local d, h, m = sec // 86400, sec % 86400 // 3600, sec % 3600 // 60
  if d > 0 then return d .. ' дн ' .. h .. ' ч' end
  if h > 0 then return h .. ' ч ' .. m .. ' мин' end
  return m .. ' мин'
end

-- EN: Network history for the last N seconds (each skin has its own, the conky processes are separate)
-- RU: История сети за последние N секунд (у каждого скина своя, процессы conky отдельные)
M.NET_N = 60
M.hist_d, M.hist_u = {}, {}
local function push(t, v)
  t[#t + 1] = v
  if #t > M.NET_N then table.remove(t, 1) end
end

-- EN: All data of a frame in one table
-- RU: Все данные кадра одной таблицей
function M.sample()
  local S = {}
  S.t = os.date('*t')
  S.cpu = M.cnum('${cpu cpu0}') or 0
  S.freq = M.cnum('${freq_g}') or 0
  S.ctemp = max_temp('coretemp') or max_temp('k10temp') or max_temp('zenpower')
  S.mem_p, S.mem_u, S.mem_t = mem_info()
  local g = nvidia()
  S.gt = g.t or max_temp('nouveau') or max_temp('amdgpu') or max_temp('radeon')
  S.gu, S.gmu, S.gmt = g.u, g.mu, g.mt
  S.gpu = M.gpu_title()
  S.ifc = default_iface()
  local ifc_real = S.ifc
  if M.DEMO and S.ifc then S.ifc = 'eth0' end
  S.down = ifc_real and M.cnum('${downspeedf ' .. ifc_real .. '}') or 0
  S.up = ifc_real and M.cnum('${upspeedf ' .. ifc_real .. '}') or 0
  push(M.hist_d, S.down)
  push(M.hist_u, S.up)
  S.net = netinfo()
  S.ip = S.net and S.net.ip or ''
  S.vpn_kind, S.vpn_text = M.vpn(S.net)
  -- EN: variants of the VPN exit label from long to short: "Frankfurt am Main, DE" → city → country code
  -- RU: варианты подписи выхода VPN от длинного к короткому: «Frankfurt am Main, DE» → город → код страны
  S.vpn_alts = {S.vpn_text}
  if S.vpn_kind == 'on' then
    if (S.net.city or '') ~= '' then S.vpn_alts[#S.vpn_alts + 1] = S.net.city end
    if (S.net.cc or '') ~= '' then S.vpn_alts[#S.vpn_alts + 1] = S.net.cc end
  end
  S.disks = {}
  for _, d in ipairs(disk_list()) do
    S.disks[#S.disks + 1] = {
      mnt = d[1], label = d[2],
      free = conky_parse('${fs_free ' .. d[1] .. '}'),
      size = conky_parse('${fs_size ' .. d[1] .. '}'),
      used = M.cnum('${fs_used_perc ' .. d[1] .. '}') or 0,
    }
  end
  S.host = M.DEMO and 'desktop' or conky_parse('${nodename}')
  S.uptime = M.uptime()
  return S
end

-- --- drawing · рисование ---

function M.hex(s, a)
  s = s:gsub('#', '')
  return {tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255, a or 1}
end

function M.rgba(cr, c, a) cairo_set_source_rgba(cr, c[1], c[2], c[3], a or c[4] or 1) end

function M.font(cr, family, size, bold)
  cairo_select_font_face(cr, family, CAIRO_FONT_SLANT_NORMAL,
    bold and CAIRO_FONT_WEIGHT_BOLD or CAIRO_FONT_WEIGHT_NORMAL)
  cairo_set_font_size(cr, size)
end

function M.text_w(cr, s)
  local ext = cairo_text_extents_t:create()
  tolua.takeownership(ext)
  cairo_text_extents(cr, s, ext)
  return ext.x_advance
end

-- EN: Text. o = {f=family, s=size, c=colour, a=opacity, al=nil|'c'|'r', b=bold,
--   sh=shadow opacity (0/nil: no shadow), ls=letter spacing in px}. Returns the width.
-- RU: Текст. o = {f=семейство, s=размер, c=цвет, a=непрозрачность, al=nil|'c'|'r', b=жирный,
--   sh=непрозрачность тени (0/nil: без тени), ls=разрядка в px}. Возвращает ширину.
local CHP = (utf8 and utf8.charpattern) or '[\1-\127\194-\244][\128-\191]*'   -- one UTF-8 character · один символ UTF-8
-- EN: Text width with the letter spacing o.ls
-- RU: Ширина текста с учётом разрядки o.ls
function M.measure(cr, str, o)
  M.font(cr, o.f, o.s, o.b)
  if not o.ls then return M.text_w(cr, str) end
  local w = 0
  for ch in str:gmatch(CHP) do w = w + M.text_w(cr, ch) + o.ls end
  return w - o.ls
end

-- EN: The first variant from alts that (after fmt) fits into maxw; otherwise the last one
-- RU: Первый вариант из alts, который (после fmt) влезает в maxw; иначе последний
function M.fit(cr, alts, o, maxw, fmt)
  local s
  for _, a in ipairs(alts) do
    s = fmt and fmt(a) or a
    if M.measure(cr, s, o) <= maxw then return s end
  end
  return s
end

function M.text(cr, str, x, y, o)
  M.font(cr, o.f, o.s, o.b)
  local w
  if o.ls then
    w = 0
    for ch in str:gmatch(CHP) do w = w + M.text_w(cr, ch) + o.ls end
    w = w - o.ls
  else
    w = M.text_w(cr, str)
  end
  if o.al == 'c' then x = x - w / 2 elseif o.al == 'r' then x = x - w end
  local function draw(dx, dy)
    if o.ls then
      local cx = x + dx
      for ch in str:gmatch(CHP) do
        cairo_move_to(cr, cx, y + dy)
        cairo_show_text(cr, ch)
        cx = cx + M.text_w(cr, ch) + o.ls
      end
    else
      cairo_move_to(cr, x + dx, y + dy)
      cairo_show_text(cr, str)
    end
  end
  if o.sh and o.sh > 0 then
    cairo_set_source_rgba(cr, 0, 0, 0, o.sh)
    draw(1, 1.2)
  end
  M.rgba(cr, o.c, o.a)
  draw(0, 0)
  -- EN: show_text leaves the current point: without a reset the next arc draws a line from it
  -- RU: show_text оставляет текущую точку: без сброса следующий arc потянет от неё линию
  cairo_new_path(cr)
  return w
end

-- EN: Upper case with Cyrillic (string.upper in Lua changes only Latin letters)
-- RU: Заглавные с кириллицей (string.upper в Lua трогает только латиницу)
function M.upper(s)
  local out = {}
  for _, c in utf8.codes(s) do
    if c >= 0x430 and c <= 0x44F then c = c - 0x20 elseif c >= 0x450 and c <= 0x45F then c = c - 0x50
    elseif c >= 0x61 and c <= 0x7A then c = c - 0x20
    elseif c >= 0xE0 and c <= 0xFE and c ~= 0xF7 then c = c - 0x20                 -- á é í ö …
    elseif ((c >= 0x100 and c <= 0x137) or (c >= 0x14A and c <= 0x177)) and c % 2 == 1 then c = c - 1
    elseif ((c >= 0x139 and c <= 0x148) or (c >= 0x179 and c <= 0x17E)) and c % 2 == 0 then c = c - 1   -- č ř š ž …
    end
    out[#out + 1] = utf8.char(c)
  end
  return table.concat(out)
end

-- EN: Not every font has the arrows ↓↑ (Ubuntu and Cantarell do not): the arrow is drawn
--   in the font AF (DejaVu Sans), the text in the font of the skin. Aligned to the right edge x.
-- RU: Стрелки ↓↑ есть не во всех шрифтах (в Ubuntu и Cantarell их нет): стрелку рисуем
--   шрифтом AF (DejaVu Sans), текст шрифтом скина. Выравнивание по правому краю x.
M.AF = 'DejaVu Sans'
function M.arrow_text(cr, arrow, str, x, y, o)
  local ow = M.text(cr, str, x, y, {f = o.f, s = o.s, c = o.c, a = o.a, b = o.b, al = 'r', sh = o.sh})
  local aw = M.text(cr, arrow, x - ow - 3, y, {f = M.AF, s = o.s * 0.9, c = o.ac or o.c, a = o.a, al = 'r', sh = o.sh})
  return ow + aw + 3
end

function M.rounded(cr, x, y, w, h, r)
  r = math.min(r, w / 2, h / 2)
  cairo_new_sub_path(cr)
  cairo_arc(cr, x + w - r, y + r, r, -math.pi / 2, 0)
  cairo_arc(cr, x + w - r, y + h - r, r, 0, math.pi / 2)
  cairo_arc(cr, x + r, y + h - r, r, math.pi / 2, math.pi)
  cairo_arc(cr, x + r, y + r, r, math.pi, 3 * math.pi / 2)
  cairo_close_path(cr)
end

-- EN: Progress bar: track tc, fill c at p percent
-- RU: Полоса-индикатор: дорожка tc, заполнение c на p процентов
function M.bar(cr, x, y, w, h, p, c, tc, r)
  r = r or h / 2
  M.rounded(cr, x, y, w, h, r)
  M.rgba(cr, tc)
  cairo_fill(cr)
  p = math.max(0, math.min(100, p or 0))
  if p > 0 then
    M.rounded(cr, x, y, math.max(h, w * p / 100), h, r)
    M.rgba(cr, c)
    cairo_fill(cr)
  end
end

-- EN: Path of the network graph over the history t (scale m), right to left from the newest values
-- RU: Путь графика сети по истории t (шкала m), справа налево от свежих значений
function M.spark_path(cr, t, x, y, w, h, m)
  local n = #t
  local step = w / (M.NET_N - 1)
  local x0 = x + w - (n - 1) * step
  for i = 1, n do
    local px, py = x0 + (i - 1) * step, y + h - 1 - (t[i] / m) * (h - 3)
    if i == 1 then cairo_move_to(cr, px, py) else cairo_line_to(cr, px, py) end
  end
  return x0
end

function M.spark_max()
  -- EN: at least 64 KB/s, otherwise noise looks like mountains
  -- RU: не меньше 64 КБ/с, иначе шум рисуется горами
  local m = 64
  for i = 1, #M.hist_d do m = math.max(m, M.hist_d[i], M.hist_u[i]) end
  return m
end

-- EN: Text with a glow: the outline in a wide translucent stroke in several passes, then the fill.
--   o is the same as in M.text plus o.gw, the glow width (s * 0.25 by default), and o.gc, the glow colour.
-- RU: Текст со свечением: контур широким полупрозрачным штрихом в несколько проходов, затем заливка.
--   o как у M.text плюс o.gw, ширина свечения (по умолчанию s * 0.25), и o.gc, цвет свечения.
function M.glow(cr, str, x, y, o)
  M.font(cr, o.f, o.s, o.b)
  local w = M.text_w(cr, str)
  if o.al == 'c' then x = x - w / 2 elseif o.al == 'r' then x = x - w end
  local gw, gc = o.gw or o.s * 0.25, o.gc or o.c
  cairo_set_line_join(cr, CAIRO_LINE_JOIN_ROUND)
  for _, k in ipairs({1.0, 0.6, 0.3}) do
    cairo_move_to(cr, x, y)
    cairo_text_path(cr, str)
    cairo_set_line_width(cr, gw * k)
    M.rgba(cr, gc, 0.12)
    cairo_stroke(cr)
  end
  cairo_move_to(cr, x, y)
  cairo_text_path(cr, str)
  M.rgba(cr, o.c, o.a)
  cairo_fill(cr)
  return w
end

-- EN: System details, read once: OS, kernel, CPU model (they do not identify the machine)
-- RU: Сведения о системе, читаются один раз: ОС, ядро, модель процессора (не выдают машину)
local sysinfo
function M.sysinfo()
  if not sysinfo then
    sysinfo = {os = 'Linux', kernel = M.read_line('/proc/sys/kernel/osrelease') or '', cpu = ''}
    local f = io.open('/etc/os-release')
    if f then
      for line in f:lines() do
        local v = line:match('^PRETTY_NAME="?([^"]*)"?')
        if v then sysinfo.os = v end
      end
      f:close()
    end
    for line in io.lines('/proc/cpuinfo') do
      local v = line:match('^model name%s*:%s*(.+)$')
      if v then
        sysinfo.cpu = v:gsub('%s+', ' '):gsub(' Processor', ''):gsub('%(R%)', ''):gsub('%(TM%)', ''):gsub('%s*@.*', '')
        break
      end
    end
  end
  return sysinfo
end

-- EN: The top n processes by CPU (the ${top} variables work only if they are present in conky.text,
--   so the conkyrc of such skins has a hidden ${if_match}…${top name 1}…${endif})
-- RU: Верхние n процессов по ЦП (переменные ${top} работают, только если они есть в conky.text,
--   поэтому в conkyrc таких скинов стоит скрытый ${if_match}…${top name 1}…${endif})
function M.top(n)
  local t = {}
  for i = 1, n do
    local name = (conky_parse('${top name ' .. i .. '}') or ''):gsub('%s+$', '')
    if name ~= '' then
      t[#t + 1] = {name = name, cpu = M.cnum('${top cpu ' .. i .. '}') or 0,
                   mem = (conky_parse('${top mem_res ' .. i .. '}') or ''):gsub('%s', '')}
    end
  end
  return t
end

-- EN: Start of a frame: a cairo context on the conky window; the caller frees it with M.done
-- RU: Начало кадра: cairo-контекст на окне conky; вызывающий освобождает через M.done
function M.begin()
  if conky_window == nil then return nil end
  local w, h = conky_window.width, conky_window.height
  local cs = cairo_xlib_surface_create(conky_window.display, conky_window.drawable,
    conky_window.visual, w, h)
  return cairo_create(cs), cs, w, h
end

function M.done(cr, cs)
  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end

return M
