-- EN: p4c-clock.lua: the Conky skin "p4c-clock" (2026-12-23): a clock and system monitor in the Tokyo Night palette,
--   it grew out of a widget in the Windows Vista style; NVIDIA card: temperature and load through
--   nvidia-smi every 5 s.
-- RU: p4c-clock.lua: скин Conky «p4c-clock» (2026-12-23): часы и монитор системы в палитре Tokyo Night,
--   вырос из виджета в стиле Windows Vista; видеокарта NVIDIA: температура и загрузка через
--   nvidia-smi раз в 5 с.
--
-- EN: At the top the time HH:MM:SS in one line and one font, below it the weekday and the date; a large
--   analog clock; round mem and cpu dials; then the GPU, the network with a graph, the public IP
--   and the VPN state, free space on / and /home (if /home is not a separate partition, one
--   row "/ и /home") and on one disk from /mnt or /media (or from EXTRA_DISKS).
--   Temperatures: an Intel (coretemp) or AMD (k10temp, zenpower) CPU; a nouveau,
--   nvidia, amdgpu or radeon GPU. If there is no sensor, a dash is shown instead of the number.
--   Everything is drawn with cairo on a transparent Conky window (conky.text is empty).
-- RU: Сверху часы ЧЧ:ММ:СС в одну строку одним шрифтом, под ними день недели и дата; большие
--   стрелочные часы; круглые циферблаты mem и cpu; ниже видеокарта, сеть с графиком, внешний IP
--   и состояние VPN, свободное место на / и /home (если /home не на отдельном разделе, одна
--   строка «/ и /home») и на одном диске из /mnt или /media (или из EXTRA_DISKS).
--   Температуры: процессор Intel (coretemp) или AMD (k10temp, zenpower); видеокарта nouveau,
--   nvidia, amdgpu или radeon. Нет датчика: вместо числа прочерк.
--   Всё рисуется cairo на прозрачном окне Conky (conky.text пустой).
--
-- EN: Data: Conky (cpu, frequency, network, disks) + /proc/meminfo, /proc/net/route,
--   /sys/class/hwmon (temperatures) and the file $XDG_RUNTIME_DIR/p4c-netinfo (IP and VPN, see netinfo()).
--   External programs: nvidia-smi every 5 s (NVIDIA only) and one lspci at the start (the name of the GPU).
--   For a GeForce 210 on nouveau the driver does not report the GPU load, so for the GPU
--   only the temperature is shown.
-- RU: Данные: Conky (cpu, частота, сеть, диски) + /proc/meminfo, /proc/net/route,
--   /sys/class/hwmon (температуры) и файл $XDG_RUNTIME_DIR/p4c-netinfo (IP и VPN, см. netinfo()).
--   Внешние программы: nvidia-smi раз в 5 с (только NVIDIA) и один lspci при старте (имя видеокарты).
--   У GeForce 210 на nouveau загрузку GPU драйвер не отдаёт, поэтому для видеокарты
--   показывается только температура.
--
-- EN: Demo mode for screenshots: P4C_CONKY_DEMO=1 in the environment of conky: IP 203.0.113.42, VPN
--   "Germany", interface "eth0", the additional disk is labelled "data"; the rest is real.
-- RU: Демо-режим для снимков: P4C_CONKY_DEMO=1 в окружении conky: IP 203.0.113.42, VPN
--   «Германия», интерфейс «eth0», дополнительный диск подписан «data»; остальное настоящее.

require 'cairo'
-- EN: in new conky versions the xlib part of cairo is a separate module
-- RU: в новых conky xlib-часть cairo вынесена в отдельный модуль
pcall(require, 'cairo_xlib')

-- EN: the "dark glass" card; false: no background, as in MX-Infinity
-- RU: подложка «тёмное стекло»; false: без фона, как в MX-Infinity
local SHOW_CARD = true
local FONT = 'DejaVu Sans'
local PAD = 16                 -- left and right margins · поля слева и справа

local COL = {                   -- Tokyo Night palette · палитра Tokyo Night
  hour = {0.478, 0.635, 0.969},  -- #7aa2f7 blue · голубой
  min  = {1.000, 0.620, 0.392},  -- #ff9e64 orange · оранжевый
  sec  = {0.620, 0.808, 0.416},  -- #9ece6a green: seconds and the second hand · зелёный: секунды и секундная стрелка
  text = {0.753, 0.792, 0.961},  -- #c0caf5 text · текст
  dim  = {0.451, 0.478, 0.635},  -- #737aa2 dim text · приглушённый текст
  blue = {0.490, 0.812, 1.000},  -- #7dcfff cpu arc, download graph · дуга cpu, график приёма
  orng = {1.000, 0.620, 0.392},  -- #ff9e64 mem arc, upload graph · дуга mem, график отдачи
  hot  = {0.969, 0.463, 0.557},  -- #f7768e above 85 % · больше 85 %
}

local DAYS = {'Воскресенье', 'Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота'}
local MONTHS = {'января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля',
                'августа', 'сентября', 'октября', 'ноября', 'декабря'}

-- --- helpers · вспомогательное ---

local function rgba(cr, c, a) cairo_set_source_rgba(cr, c[1], c[2], c[3], a or 1) end

local function font(cr, size, bold)
  cairo_select_font_face(cr, FONT, CAIRO_FONT_SLANT_NORMAL,
    bold and CAIRO_FONT_WEIGHT_BOLD or CAIRO_FONT_WEIGHT_NORMAL)
  cairo_set_font_size(cr, size)
end

local function text_w(cr, s)
  local ext = cairo_text_extents_t:create()
  tolua.takeownership(ext)
  cairo_text_extents(cr, s, ext)
  return ext.x_advance
end

-- EN: Text with a soft shadow (readable on any wallpaper). align: nil = left, 'c' = centre, 'r' = right.
-- RU: Текст с мягкой тенью (читается на любых обоях). align: nil = слева, 'c' = центр, 'r' = справа.
local function txt(cr, s, x, y, size, c, a, align, bold)
  font(cr, size, bold)
  local w = text_w(cr, s)
  if align == 'c' then x = x - w / 2 elseif align == 'r' then x = x - w end
  cairo_move_to(cr, x + 1, y + 1.2)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.5)
  cairo_show_text(cr, s)
  cairo_move_to(cr, x, y)
  rgba(cr, c, a)
  cairo_show_text(cr, s)
  return w
end

local function rounded(cr, x, y, w, h, r)
  cairo_new_sub_path(cr)
  cairo_arc(cr, x + w - r, y + r, r, -math.pi / 2, 0)
  cairo_arc(cr, x + w - r, y + h - r, r, 0, math.pi / 2)
  cairo_arc(cr, x + r, y + h - r, r, math.pi / 2, math.pi)
  cairo_arc(cr, x + r, y + r, r, math.pi, 3 * math.pi / 2)
  cairo_close_path(cr)
end

local function read_line(path)
  local f = io.open(path)
  if not f then return nil end
  local s = f:read('*l')
  f:close()
  return s
end

-- EN: "1.5G" from Conky → "1,5 GB" with the unit in Russian
-- RU: «1.5G» от Conky → «1,5 ГБ»
local UNITS = {K = 'КБ', M = 'МБ', G = 'ГБ', T = 'ТБ'}
-- EN: Conky prints some numbers with a comma (Russian locale) and some with a dot, both forms are accepted.
-- RU: Conky печатает часть чисел с запятой (русская локаль), часть с точкой, принимаем оба вида.
local function ru_size(s)
  s = (s or ''):gsub('%s', '')
  local num, u = s:match('^([%d%.,]+)([KMGT])')
  if not num then return s end
  return (num:gsub('%.', ',')) .. ' ' .. UNITS[u]
end

local function ru_num(fmt, v) return (string.format(fmt, v):gsub('%.', ',')) end

-- EN: a number from the Conky output (comma or dot)
-- RU: число из вывода Conky (запятая или точка)
local function cnum(expr) return tonumber((conky_parse(expr):gsub(',', '.'))) end

-- --- sensors · датчики ---

-- EN: hwmon name → directory, looked up again every minute (the numbers change between boots)
-- RU: имя hwmon → каталог, ищется заново раз в минуту (номера меняются между загрузками)
local hw = {}
local hw_checked = -1000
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

local DEMO = os.getenv('P4C_CONKY_DEMO') == '1'

-- EN: Disk rows. /home gets its own row only if it is a separate partition (otherwise it would repeat
--   the "/" row). The third row is the first disk from /dev/* mounted in /mnt/<name> or
--   /media/…; your own choice: EXTRA_DISKS = { {'/mnt/games', 'games', COL.sec} } (then no automatic search).
-- RU: Строки дисков. /home отдельной строкой, только если это свой раздел (иначе она повторяла
--   бы строку «/»). Третья строка: первый диск из /dev/*, смонтированный в /mnt/<имя> или
--   /media/…; свой выбор: EXTRA_DISKS = { {'/mnt/games', 'игры', COL.sec} } (тогда без автопоиска).
local EXTRA_DISKS = nil
-- EN: the window height in p4c-clock.conkyrc is meant for three rows
-- RU: высота окна в p4c-clock.conkyrc рассчитана на три строки
local MAX_DISK_ROWS = 3
local rows, rows_checked = {}, -1000
local function disk_rows()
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
        if #auto == 0 and dev:match('^/dev/') and (mnt:match('^/mnt/[^/]+$') or mnt:match('^/media/.+'))
           and not mnt:find('[%$%{%}\\]') then
          auto[1] = {mnt, mnt:match('([^/]+)$'), COL.sec}
        end
      end
    end
    rows = {}
    if m['/home'] then
      rows[#rows + 1] = {'/', '/', COL.blue}
      rows[#rows + 1] = {'/home', '/home', COL.orng}
    else
      rows[#rows + 1] = {'/', '/ и /home', COL.blue}
    end
    for _, d in ipairs(EXTRA_DISKS or auto) do
      if m[d[1]] and #rows < MAX_DISK_ROWS then
        rows[#rows + 1] = DEMO and {d[1], 'data', d[3]} or d
      end
    end
  end
  return rows
end

-- EN: Public IP and VPN. A key=value file (ip, vpn=on|off, exit, city, cc, updated=HH:MM) is written once
--   a minute by a separate user timer (not part of this repository, the format is in the README).
--   No file: a row with a dash.
--   The file is written atomically and read every 5 s, not on every frame.
-- RU: Внешний IP и VPN. Файл key=value (ip, vpn=on|off, exit, city, cc, updated=ЧЧ:ММ) раз в
--   минуту пишет отдельный user-таймер (в этот репозиторий не входит, формат в README).
--   Нет файла: строка с прочерком.
--   Файл пишется атомарно, читается раз в 5 с, а не каждый кадр.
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
  if DEMO then
    return {ip = '203.0.113.42', vpn = 'on', exit = 'Германия', updated = os.date('%H:%M')}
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

-- EN: Is the data older than 3 minutes (the timer has stopped)? updated is HH:MM in local time.
-- RU: Данным больше 3 минут (таймер встал)? updated: ЧЧ:ММ по местному времени.
local function netinfo_stale(t)
  local h, m = (t.updated or ''):match('^(%d+):(%d+)')
  if not h then return true end
  local now = os.date('*t')
  return ((now.hour * 60 + now.min) - (tonumber(h) * 60 + tonumber(m))) % 1440 > 3
end

-- EN: NVIDIA (proprietary driver): there is no sensor in hwmon, temperature and load come from nvidia-smi every 5 s
-- RU: NVIDIA (проприетарный драйвер): датчика в hwmon нет, температура и загрузка из nvidia-smi раз в 5 с
local nv_t, nv_u, nv_checked = nil, nil, -1000
local function nvidia()
  local now = os.time()
  if now - nv_checked >= 5 then
    nv_checked = now
    -- EN: without a loaded NVIDIA driver (nouveau) nvidia-smi hangs in nvidia-modprobe, so it must not be called
    -- RU: без загруженного драйвера NVIDIA (nouveau) nvidia-smi зависает в nvidia-modprobe, поэтому не вызывать
    local drv = io.open('/proc/driver/nvidia/version')
    if not drv then nv_t, nv_u = nil, nil return nv_t, nv_u end
    drv:close()
    local p = io.popen('timeout 3 nvidia-smi --query-gpu=temperature.gpu,utilization.gpu --format=csv,noheader,nounits 2>/dev/null')
    local s = p and p:read('*l') or ''
    if p then p:close() end
    local t, u = s:match('^%s*(%d+)%s*,%s*(%d+)')
    nv_t, nv_u = tonumber(t), tonumber(u)
  end
  return nv_t, nv_u
end

local gpu_name
local function gpu_title()
  if gpu_name == nil then
    gpu_name = 'видеокарта'
    local p = io.popen('lspci -mm -d ::0300 2>/dev/null')
    if p then
      local s = p:read('*l') or ''
      p:close()
      gpu_name = s:match('%[([^%]]+)%]"') or s:match('"[^"]*" "[^"]*" "([^"]+)"') or gpu_name
    end
  end
  return gpu_name
end

-- --- elements · элементы ---

local function card(cr, w, h)
  rounded(cr, 0.5, 0.5, w - 1, h - 1, 14)
  local g = cairo_pattern_create_linear(0, 0, 0, h)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.102, 0.106, 0.149, 0.78)   -- #1a1b26
  cairo_pattern_add_color_stop_rgba(g, 1, 0.086, 0.086, 0.118, 0.70)   -- #16161e
  cairo_set_source(cr, g)
  cairo_fill_preserve(cr)
  cairo_pattern_destroy(g)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.16)
  cairo_set_line_width(cr, 1)
  cairo_stroke(cr)
  -- EN: glass highlight on the upper part
  -- RU: блик стекла по верхней части
  rounded(cr, 1.5, 1.5, w - 3, 120, 13)
  g = cairo_pattern_create_linear(0, 0, 0, 120)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.10)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0.0)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

-- EN: HH:MM:SS in one size; 64 no longer fits into 300 px
-- RU: ЧЧ:ММ:СС одним размером; 64 в 300 px уже не помещается
local CLOCK_SIZE = 56

local function clock(cr, w)
  -- EN: hours, minutes and seconds in one font: hours and minutes are light blue, seconds are green
  --   (the digits of DejaVu Sans have the same width, so the line does not jump)
  -- RU: часы, минуты и секунды одним шрифтом: часы и минуты голубые, секунды выделены зелёным
  --   (цифры в DejaVu Sans одной ширины, поэтому строка не дёргается)
  local S = CLOCK_SIZE
  local parts = {os.date('%H'), ':', os.date('%M'), ':', os.date('%S')}
  local cols = {COL.hour, COL.text, COL.hour, COL.text, COL.sec}
  font(cr, S, false)
  local ws, total = {}, 0
  for i, p in ipairs(parts) do ws[i] = text_w(cr, p); total = total + ws[i] end
  local x, y = (w - total) / 2, 78
  for i, p in ipairs(parts) do
    if p == ':' then
      -- EN: the colon is a little higher, at the middle of the digits
      -- RU: двоеточие чуть выше, по центру цифр
      txt(cr, p, x, y - S * 0.08, S, cols[i], 0.85)
    else
      txt(cr, p, x, y, S, cols[i])
    end
    x = x + ws[i]
  end
  -- --- weekday and date · день недели и дата ---
  local t = os.date('*t')
  local day, date = DAYS[t.wday] .. '  ·  ', t.day .. ' ' .. MONTHS[t.month]
  font(cr, 14, false)
  local wd, wt = text_w(cr, day), text_w(cr, date)
  local x2 = (w - wd - wt) / 2
  txt(cr, day, x2, y + 30, 14, COL.text)
  txt(cr, date, x2 + wd, y + 30, 14, COL.hour)
end

local A0, A1 = math.rad(135), math.rad(405)   -- a 270° scale, zero at the bottom left · шкала на 270°, ноль слева снизу

-- EN: Shared by all round dials: the "dark glass" body with a chrome rim,
--   the cap of the hand and the glass highlight.
-- RU: Общее у всех круглых приборов: корпус «тёмное стекло» с хромированным ободком,
--   колпачок стрелки и блик стекла.
local function dial_body(cr, cx, cy, r)
  local g = cairo_pattern_create_radial(cx, cy - r * 0.35, r * 0.05, cx, cy, r)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.20, 0.27, 0.36, 0.92)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.03, 0.05, 0.09, 0.92)
  cairo_arc(cr, cx, cy, r, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
  -- --- chrome rim · хромированный ободок ---
  g = cairo_pattern_create_linear(cx, cy - r, cx, cy + r)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.92, 0.95, 1.00, 0.85)
  cairo_pattern_add_color_stop_rgba(g, 0.5, 0.30, 0.34, 0.40, 0.85)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.80, 0.84, 0.90, 0.85)
  cairo_set_line_width(cr, 2.5)
  cairo_arc(cr, cx, cy, r - 1.25, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_stroke(cr)
  cairo_pattern_destroy(g)
end

local function dial_cap(cr, cx, cy, rad)
  local g = cairo_pattern_create_radial(cx - 1.5, cy - 1.5, 0.5, cx, cy, rad + 0.5)
  cairo_pattern_add_color_stop_rgba(g, 0, 0.95, 0.97, 1.00, 1)
  cairo_pattern_add_color_stop_rgba(g, 1, 0.35, 0.40, 0.48, 1)
  cairo_arc(cr, cx, cy, rad, 0, 2 * math.pi)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

local function dial_gloss(cr, cx, cy, r)
  cairo_save(cr)
  cairo_translate(cr, cx, cy - r * 0.42)
  cairo_scale(cr, r * 0.80, r * 0.45)
  cairo_arc(cr, 0, 0, 1, 0, 2 * math.pi)
  cairo_restore(cr)
  local g = cairo_pattern_create_linear(cx, cy - r * 0.87, cx, cy + r * 0.03)
  cairo_pattern_add_color_stop_rgba(g, 0, 1, 1, 1, 0.28)
  cairo_pattern_add_color_stop_rgba(g, 1, 1, 1, 1, 0.0)
  cairo_set_source(cr, g)
  cairo_fill(cr)
  cairo_pattern_destroy(g)
end

local function dial(cr, cx, cy, r, v, label, c)
  v = math.max(0, math.min(100, v or 0))
  local col = v >= 85 and COL.hot or c
  dial_body(cr, cx, cy, r)
  -- EN: the track and the fill by value
  -- RU: дорожка и заполнение по значению
  local rr = r - 11
  cairo_set_line_width(cr, 6)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.10)
  cairo_arc(cr, cx, cy, rr, A0, A1)
  cairo_stroke(cr)
  if v > 0.5 then
    rgba(cr, col, 0.95)
    cairo_arc(cr, cx, cy, rr, A0, A0 + (A1 - A0) * v / 100)
    cairo_stroke(cr)
  end
  -- EN: ticks every 10 %, large ones at 0 / 50 / 100
  -- RU: риски через 10 %, крупные на 0 / 50 / 100
  for i = 0, 10 do
    local a = A0 + (A1 - A0) * i / 10
    local major = (i % 5 == 0)
    local r1, r2 = r - (major and 22 or 19), r - 16
    cairo_set_line_width(cr, major and 1.8 or 1)
    cairo_set_source_rgba(cr, 1, 1, 1, major and 0.75 or 0.45)
    cairo_move_to(cr, cx + r1 * math.cos(a), cy + r1 * math.sin(a))
    cairo_line_to(cr, cx + r2 * math.cos(a), cy + r2 * math.sin(a))
    cairo_stroke(cr)
  end
  -- --- needle and cap · стрелка и колпачок ---
  local a, len = A0 + (A1 - A0) * v / 100, r - 15
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
  cairo_set_line_width(cr, 2.4)
  cairo_set_source_rgba(cr, 1, 0.42, 0.30, 0.95)
  cairo_move_to(cr, cx - 7 * math.cos(a), cy - 7 * math.sin(a))
  cairo_line_to(cr, cx + len * math.cos(a), cy + len * math.sin(a))
  cairo_stroke(cr)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
  dial_cap(cr, cx, cy, 4.5)
  dial_gloss(cr, cx, cy, r)
  -- --- digits · цифры ---
  txt(cr, string.format('%d%%', math.floor(v + 0.5)), cx, cy + r * 0.38, 14, COL.text, 1, 'c', true)
  txt(cr, label, cx, cy + r * 0.68, 10, COL.dim, 1, 'c')
end

-- EN: Clock hand: angle theta clockwise from "12", a tail behind the centre, a soft shadow.
-- RU: Стрелка часов: угол theta от «12» по часовой, хвост за центром, мягкая тень.
local function hand(cr, cx, cy, theta, len, width, tail, c)
  local a = theta - math.pi / 2
  local dx, dy = math.cos(a), math.sin(a)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_ROUND)
  cairo_set_line_width(cr, width)
  cairo_set_source_rgba(cr, 0, 0, 0, 0.45)
  cairo_move_to(cr, cx - tail * dx + 1, cy - tail * dy + 1.5)
  cairo_line_to(cr, cx + len * dx + 1, cy + len * dy + 1.5)
  cairo_stroke(cr)
  rgba(cr, c, 0.95)
  cairo_move_to(cr, cx - tail * dx, cy - tail * dy)
  cairo_line_to(cr, cx + len * dx, cy + len * dy)
  cairo_stroke(cr)
  cairo_set_line_cap(cr, CAIRO_LINE_CAP_BUTT)
end

-- EN: The large analog clock below the digits (numerals 1–12): the body is the same as in the mem/cpu dials,
--   the hands have the colours of the digits (hour and minute light blue, second COL.sec).
-- RU: Большие стрелочные часы под цифрами (цифры 1–12): корпус как у циферблатов mem/cpu,
--   стрелки цветами цифр (часовая и минутная голубые, секундная COL.sec).
local function analog(cr, cx, cy, r)
  local t = os.date('*t')
  dial_body(cr, cx, cy, r)
  -- EN: numerals 1–12 instead of ticks
  -- RU: цифры 1–12 вместо рисок
  for n = 1, 12 do
    local a, rn = n * math.pi / 6 - math.pi / 2, r - 17
    txt(cr, tostring(n), cx + rn * math.cos(a), cy + rn * math.sin(a) + 5, 14, COL.text, 0.9, 'c')
  end
  local m = t.min + t.sec / 60
  local hh = t.hour % 12 + m / 60
  hand(cr, cx, cy, hh * math.pi / 6, r * 0.46, 6, 6, COL.hour)
  hand(cr, cx, cy, m * math.pi / 30, r * 0.66, 4, 8, COL.hour)
  hand(cr, cx, cy, t.sec * math.pi / 30, r * 0.76, 1.6, 16, COL.sec)
  dial_cap(cr, cx, cy, 5.5)
  dial_gloss(cr, cx, cy, r)
end

local function bar(cr, x, y, w, h, p, c)
  rounded(cr, x, y, w, h, h / 2)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.10)
  cairo_fill(cr)
  p = math.max(0, math.min(100, p or 0))
  if p > 0 then
    rounded(cr, x, y, math.max(h, w * p / 100), h, h / 2)
    local g = cairo_pattern_create_linear(0, y, 0, y + h)
    cairo_pattern_add_color_stop_rgba(g, 0, math.min(1, c[1] + 0.25), math.min(1, c[2] + 0.25), math.min(1, c[3] + 0.25), 0.95)
    cairo_pattern_add_color_stop_rgba(g, 1, c[1], c[2], c[3], 0.95)
    cairo_set_source(cr, g)
    cairo_fill(cr)
    cairo_pattern_destroy(g)
  end
end

-- EN: network graph: the last NET_N seconds, download is a light blue fill, upload is an orange line
-- RU: график сети: последние NET_N секунд, приём голубой заливкой, отдача оранжевой линией
local NET_N = 60
local hist_d, hist_u = {}, {}
local function push(t, v)
  t[#t + 1] = v
  if #t > NET_N then table.remove(t, 1) end
end

local function spark(cr, x, y, w, h)
  rounded(cr, x, y, w, h, 3)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.05)
  cairo_fill(cr)
  local n = #hist_d
  if n < 2 then return end
  -- EN: the scale is at least 64 KB/s, otherwise noise looks like mountains
  -- RU: шкала не меньше 64 КБ/с, иначе шум рисуется горами
  local m = 64
  for i = 1, n do m = math.max(m, hist_d[i], hist_u[i]) end
  local step = w / (NET_N - 1)
  local x0 = x + w - (n - 1) * step
  local function path(t)
    for i = 1, n do
      local px, py = x0 + (i - 1) * step, y + h - 1 - (t[i] / m) * (h - 3)
      if i == 1 then cairo_move_to(cr, px, py) else cairo_line_to(cr, px, py) end
    end
  end
  path(hist_d)
  cairo_line_to(cr, x + w, y + h)
  cairo_line_to(cr, x0, y + h)
  cairo_close_path(cr)
  rgba(cr, COL.blue, 0.28)
  cairo_fill(cr)
  cairo_set_line_width(cr, 1.2)
  path(hist_d)
  rgba(cr, COL.blue, 0.9)
  cairo_stroke(cr)
  path(hist_u)
  rgba(cr, COL.orng, 0.9)
  cairo_stroke(cr)
end

local function speed(k)   -- KiB/s · КиБ/с
  if k >= 1024 then return ru_num('%.1f', k / 1024) .. ' МБ/с' end
  return string.format('%.0f', k) .. ' КБ/с'
end

-- EN: The row "IP 203.0.113.42 … VPN · Germany": green if the VPN is on and the exit is known; orange "checking"
--   if it is on but the traffic does not go through it yet (the first seconds); grey if it is off.
-- RU: Строка «IP 203.0.113.42 … VPN · Германия»: зелёным, если VPN включён и выход известен; оранжевым «проверка»,
--   если включён, но трафик ещё не через него (первые секунды); серым, если выключен.
local function ip_row(cr, w, y)
  local t = netinfo()
  txt(cr, 'IP', PAD, y, 11, COL.dim)
  if not t then
    txt(cr, '—', PAD + 42, y, 11, COL.text)
    return
  end
  local stale = netinfo_stale(t)
  local wl
  if (t.ip or '') ~= '' then
    wl = txt(cr, t.ip, PAD + 42, y, 11, stale and COL.dim or COL.text)
  else
    wl = txt(cr, 'нет связи', PAD + 42, y, 11, COL.hot)
  end
  local s, c
  if stale then
    s, c = 'данные от ' .. (t.updated or '?'), COL.dim
  elseif t.vpn == 'on' then
    -- EN: "Germany (node-2)" → "Germany"
    -- RU: «Германия (узел-2)» → «Германия»
    local ex = ((t.exit or ''):gsub('%s*%(.*%)%s*$', ''))
    if ex == '' then s, c = 'VPN · проверка', COL.orng else s, c = 'VPN · ' .. ex, COL.sec end
  else
    s, c = 'VPN выкл', COL.dim
  end
  font(cr, 11, false)
  -- EN: does not fit next to the address
  -- RU: не влезает рядом с адресом
  if PAD + 42 + wl + 12 > w - PAD - text_w(cr, s) then
    s = (s:gsub('^VPN · ', ''))
  end
  txt(cr, s, w - PAD, y, 11, c, 1, 'r')
end

local function disk_row(cr, w, y, mnt, label, c)
  local free, size = ru_size(conky_parse('${fs_free ' .. mnt .. '}')), ru_size(conky_parse('${fs_size ' .. mnt .. '}'))
  local used = cnum('${fs_used_perc ' .. mnt .. '}') or 0
  txt(cr, label, PAD, y, 11, COL.dim)
  txt(cr, 'свободно ' .. free .. ' из ' .. size, w - PAD, y, 11, COL.text, 1, 'r')
  bar(cr, PAD, y + 6, w - 2 * PAD, 5, used, used >= 90 and COL.hot or c)
end

local function divider(cr, w, y)
  cairo_set_source_rgba(cr, 1, 1, 1, 0.12)
  cairo_set_line_width(cr, 1)
  cairo_move_to(cr, PAD, y + 0.5)
  cairo_line_to(cr, w - PAD, y + 0.5)
  cairo_stroke(cr)
end

-- --- main loop · главный цикл ---

function conky_vista_main()
  if conky_window == nil then return end
  local w, h = conky_window.width, conky_window.height
  local cs = cairo_xlib_surface_create(conky_window.display, conky_window.drawable,
    conky_window.visual, w, h)
  local cr = cairo_create(cs)

  local dr = disk_rows()
  -- EN: for each missing disk row the card is 30 shorter (the window is the same, the bottom is transparent)
  -- RU: на каждую недостающую строку дисков подложка короче на 30 (окно прежнее, низ прозрачный)
  if SHOW_CARD then card(cr, w, h - 30 * (MAX_DISK_ROWS - #dr)) end
  clock(cr, w)   -- digits (baseline 78) and date (108) · цифры (линия 78) и дата (108)

  -- EN: the large analog clock below the digits; everything lower is shifted by D
  --   (window height in p4c-clock.conkyrc: 442 + D + 30 for the third disk row)
  -- RU: большие стрелочные часы под цифрами; всё ниже сдвинуто на D
  --   (высота окна в p4c-clock.conkyrc: 442 + D + 30 на третью строку дисков)
  local R = 74
  local D = 2 * R + 16
  analog(cr, w / 2, 128 + R, R)

  -- EN: dials: mem on the left, cpu on the right (as it was in MX-Infinity)
  -- RU: циферблаты: mem слева, cpu справа (как было в MX-Infinity)
  local mp, mu, mt = mem_info()
  local cpu = cnum('${cpu cpu0}') or 0
  local cy, r = 178 + D, 46
  dial(cr, w * 0.27, cy, r, mp, 'mem', COL.orng)
  dial(cr, w * 0.73, cy, r, cpu, 'cpu', COL.blue)
  txt(cr, ru_num('%.1f', mu) .. ' из ' .. ru_num('%.1f', mt) .. ' ГБ', w * 0.27, cy + r + 18, 11, COL.text, 1, 'c')
  local freq = cnum('${freq_g}') or 0
  local ct = max_temp('coretemp') or max_temp('k10temp') or max_temp('zenpower')   -- Intel, then AMD · Intel, затем AMD
  txt(cr, ru_num('%.1f', freq) .. ' ГГц' .. (ct and string.format('  ·  %d°', math.floor(ct + 0.5)) or ''),
    w * 0.73, cy + r + 18, 11, COL.text, 1, 'c')

  divider(cr, w, 258 + D)

  -- --- GPU · видеокарта ---
  local gt, gu = nvidia()
  gt = gt or max_temp('nouveau') or max_temp('amdgpu') or max_temp('radeon')
  local yg = 280 + D
  txt(cr, 'GPU', PAD, yg, 11, COL.dim)
  txt(cr, (gpu_title():gsub('^GeForce ', '')), PAD + 42, yg, 11, COL.text)
  local gs = (gu and string.format('%d %%  ·  ', gu) or '') .. (gt and string.format('%d °C', math.floor(gt + 0.5)) or '—')
  txt(cr, gs, w - PAD, yg, 11, gt and gt >= 80 and COL.hot or COL.text, 1, 'r')

  -- --- network · сеть ---
  local ifc = default_iface()
  local down = ifc and cnum('${downspeedf ' .. ifc .. '}') or 0
  local up = ifc and cnum('${upspeedf ' .. ifc .. '}') or 0
  push(hist_d, down)
  push(hist_u, up)
  local yn = 304 + D
  txt(cr, 'Сеть', PAD, yn, 11, COL.dim)
  txt(cr, ifc and (DEMO and 'eth0' or ifc) or 'нет сети', PAD + 42, yn, 10, COL.dim)
  local wu = txt(cr, '↑ ' .. speed(up), w - PAD, yn, 11, COL.orng, 1, 'r')
  txt(cr, '↓ ' .. speed(down), w - PAD - wu - 12, yn, 11, COL.blue, 1, 'r')
  spark(cr, PAD, 312 + D, w - 2 * PAD, 26)
  ip_row(cr, w, 356 + D)

  -- --- disks · диски ---
  for i, d in ipairs(dr) do
    disk_row(cr, w, 356 + 30 * i + D, d[1], d[2], d[3])
  end

  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end
