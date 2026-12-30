-- EN: p4c-ru.lua: Russian weekdays and months for text-only Conky themes (2026-12-23).
--   The system locale may be English, and ${time %A} uses it, so the names are our own.
--   In conkyrc: lua_load = '… ~/.conky/<skin>/p4c-ru.lua', in the text ${lua ru_day}, ${lua ru_date} and so on.
-- RU: p4c-ru.lua: русские дни недели и месяцы для текстовых тем Conky (2026-12-23).
--   Системная локаль может быть английской, а ${time %A} берёт её, поэтому названия свои.
--   В conkyrc: lua_load = '… ~/.conky/<скин>/p4c-ru.lua', в тексте ${lua ru_day}, ${lua ru_date} и т. д.

local DAYS = {'воскресенье', 'понедельник', 'вторник', 'среда', 'четверг', 'пятница', 'суббота'}
local DAYS_SHORT = {'вс', 'пн', 'вт', 'ср', 'чт', 'пт', 'сб'}
local MONTHS = {'января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля',
                'августа', 'сентября', 'октября', 'ноября', 'декабря'}
local MONTHS_NOM = {'январь', 'февраль', 'март', 'апрель', 'май', 'июнь', 'июль',
                    'август', 'сентябрь', 'октябрь', 'ноябрь', 'декабрь'}

-- EN: the first letter in upper case (a Cyrillic letter takes two bytes in UTF-8)
-- RU: первая буква заглавная (кириллица в UTF-8 занимает два байта)
local function cap(s)
  local first = s:sub(1, 2)
  local map = {['в'] = 'В', ['п'] = 'П', ['с'] = 'С', ['ч'] = 'Ч', ['я'] = 'Я', ['ф'] = 'Ф',
               ['м'] = 'М', ['а'] = 'А', ['и'] = 'И', ['о'] = 'О', ['н'] = 'Н', ['д'] = 'Д'}
  return (map[first] or first) .. s:sub(3)
end

local function t() return os.date('*t') end

function conky_ru_day() return cap(DAYS[t().wday]) end
function conky_ru_day_short() return cap(DAYS_SHORT[t().wday]) end
function conky_ru_month() return MONTHS[t().month] end            -- genitive, "of December" · «декабря»
function conky_ru_month_nom() return cap(MONTHS_NOM[t().month]) end -- nominative, "December" · «Декабрь»
function conky_ru_date() local d = t() return d.day .. ' ' .. MONTHS[d.month] end
