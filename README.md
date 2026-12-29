<p align="center"><img src="docs/banner.png" alt="conky-skins: desktop widgets drawn with Lua and cairo; real previews of neon, receiver, deco and horizon" width="100%"></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/play4cake/conky-skins?style=flat-square&amp;color=a99be0&amp;labelColor=231b4a" alt="License: MIT"></a>
  <img src="docs/badges/skins.svg" alt="21 skins">
  <img src="docs/badges/conky.svg" alt="Conky">
  <img src="docs/badges/lua-cairo.svg" alt="Lua and cairo">
  <img src="docs/badges/x11-window.svg" alt="X11 window">
  <img src="docs/badges/no-root.svg" alt="No root needed">
</p>

<p align="center"><a href="#english">🇬🇧 English</a> · <a href="#russian">🇷🇺 Русский</a> · <a href="#previews">🖼️ Previews · Превью</a></p>

<a id="russian"></a>

# conky-skins

Скины [Conky](https://github.com/brndnmtthws/conky): 19 своих (Lua + cairo) и 2 темы MX Linux.
Почти все показывают часы, процессор, память, видеокарту и свободное место на дисках,
многие — ещё сеть, внешний IP и состояние VPN. Один conky занимает 12–30 МБ памяти (RSS).

![все скины](previews/all.png)

**Какой скин что показывает** (часы есть у всех):

<p align="center"><img src="docs/which-skin.png" alt="Таблица: какие скины показывают процессор, его температуру, память, видеокарту, диски, скорость и график сети, IP и VPN, время работы" width="100%"></p>

## Свои скины (MIT)

Всё рисует `<скин>.lua` через cairo, данные собирает общий модуль `skins/common/p4c-data.lua`.
Картинок и внешних скриптов в каждом кадре нет.

| Скин | Стиль | Шрифты (пакет Debian) |
|---|---|---|
| `ubuntu` | Ubuntu / Yaru-dark, кольца ЦП и памяти | Ubuntu (`fonts-ubuntu`) |
| `gnome` | GNOME 50 / libadwaita: списки-карточки, переключатель VPN | Adwaita Sans или Cantarell (`fonts-cantarell`) |
| `steamdeck` | Меню быстрого доступа SteamOS и оверлей производительности | Noto Sans (`fonts-noto-core`) |
| `receiver` | Передняя панель hi-fi ресивера: янтарный VFD, стрелочные VU-индикаторы, шкала настройки | Ubuntu Mono, Ubuntu Condensed |
| `p4c-clock` | Tokyo Night: цифровые и стрелочные часы, «тёмное стекло» | DejaVu Sans (`fonts-dejavu`) |
| `neon` | Киберпанк: скошенная рамка, неоновое свечение, «глитч» часов, сегментные шкалы | Ubuntu Mono |
| `eink` | Электронная бумага: бумажный фон, засечки, штрихованные шкалы, «обновлено ЧЧ:ММ» | P052, Nimbus Sans (`fonts-urw-base35`) |
| `crt` | Ретро-терминал: зелёный люминофор, строки развёртки, `█░`-шкалы, мигающий курсор | DejaVu Sans Mono |
| `glass` | Glassmorphism: матовая карточка с цветными пятнами, кольца, плашка VPN | Cantarell |
| `dash` | Приборная панель авто: тахометр ЦП, спидометр сети, указатели температуры и «топлива» диска, ЖК-экран, лампы | Ubuntu Condensed, Ubuntu Mono |
| `macos` | Виджеты в духе macOS: часы, календарь, кольца активности, плитки сети и хранилища | Ubuntu Sans |
| `duo` | Огромные часы: контурные часы и сплошные коралловые минуты внахлёст, «таблетки» с данными | URW Gothic (`fonts-urw-base35`) |
| `horizon` | Широкая строка: тонкие часы, золотая черта, день и дата, две строки данных | Ubuntu, Ubuntu Thin |
| `ink` | Чернила: рукописные часы и дата, курсивные подписи | Z003, P052 (`fonts-urw-base35`) |
| `deco` | Ар-деко: тёмно-синяя карточка, золотые рамки и веера, часы и минуты по диагонали, римский месяц | URW Gothic |
| `tall` | Высокие вытянутые цифры, красный день недели, тонкие шкалы | Ubuntu Condensed |
| `smooth` | Тонкие геометрические часы, столбик даты за чертой, точечные шкалы, версия ядра | URW Gothic |
| `metro` | Схема линии метро: волнистая линия со «станциями»-значками (часы, ЦП, память, видеокарта, диски, сеть) | Ubuntu |
| `report` | Подробная сводка: разделы с заголовками, градиентные шкалы, 5 самых активных процессов, график сети | Noto Sans |

`duo`, `horizon`, `ink`, `deco`, `tall`, `smooth`, `metro`, `report` — свои скины по мотивам тем из пакета
`mx-conky-data-themes` (Cowon, Gotham, Emays, Hermoso, Semplice, SmoothInfo, Futuriste, MySysInfoConky):
общая идея раскладки, но свой код, свои цвета и свободные шрифты, без кода и картинок исходных тем.

## Темы MX Linux (LGPL-3+)

Из пакета `mx-conky-data-themes` (MX Linux, https://github.com/MX-Linux/mx-conky-data, «Copyright 2017 MX Authors,
LGPL v3 or later»). Переименованы в `mx-*` и подогнаны: интерфейс сети определяется сам, диски `/`, `/home`,
`/mnt/data` (поменяйте на свой), видеокарта NVIDIA через `nvidia-smi` раз в 5 с, русские подписи
(`p4c-ru.lua`), окно справа сверху со своим классом. Что изменено — в шапке `.conkyrc`, автор и лицензия —
в `SOURCE.txt`, тексты лицензий — `COPYING.LESSER` и `COPYING` в папке темы.

| Скин | Исходная тема | Автор |
|---|---|---|
| `mx-comfort-sysinfo` | MX-Comfort-Sysinfo | Melber (MX Linux), при участии Ceeslans |
| `mx-modulus-clock` | MX-Modulus-Clock | asqwerth (MX Art Team), скрипт часов `clock_conky_110.lua` — damo (BunsenLabs) |

<a id="previews"></a>
## Превью

Сняты в демо-режиме на ровном фоне `#3b4046`, только окно скина.

| | | | |
|---|---|---|---|
| ![ubuntu](previews/ubuntu.png) `ubuntu` | ![gnome](previews/gnome.png) `gnome` | ![steamdeck](previews/steamdeck.png) `steamdeck` | ![receiver](previews/receiver.png) `receiver` |
| ![p4c-clock](previews/p4c-clock.png) `p4c-clock` | ![neon](previews/neon.png) `neon` | ![eink](previews/eink.png) `eink` | ![crt](previews/crt.png) `crt` |
| ![glass](previews/glass.png) `glass` | ![macos](previews/macos.png) `macos` | ![duo](previews/duo.png) `duo` | ![deco](previews/deco.png) `deco` |
| ![tall](previews/tall.png) `tall` | ![metro](previews/metro.png) `metro` | ![report](previews/report.png) `report` | ![mx-comfort-sysinfo](previews/mx-comfort-sysinfo.png) `mx-comfort-sysinfo` |

![dash](previews/dash.png) `dash`

![horizon](previews/horizon.png) `horizon`

![smooth](previews/smooth.png) `smooth`

![ink](previews/ink.png) `ink`

![mx-modulus-clock](previews/mx-modulus-clock.png) `mx-modulus-clock`

## Установка

Нужен `conky-all` (Conky с Lua и cairo) и шрифты из таблицы. Root не нужен.

```sh
./install.sh                 # список скинов
./install.sh neon            # копирует в ~/.conky/neon/ и запускает
./install.sh neon --no-start
./install.sh neon --stop
```

<p align="center"><img src="docs/terminal-install.svg" alt="Терминал: список скинов, установка и запуск neon, остановка, установка receiver без запуска, демо-режим" width="90%"></p>

Автозапуск скрипт не настраивает: добавьте команду `conky -c ~/.conky/<скин>/<скин>.conkyrc`
в автозапуск сеанса. Окно встаёт справа сверху (`gap_x 40`, `gap_y 56`), размеры — в `<скин>.conkyrc`.

## Данные (свои скины)

<p align="center"><img src="docs/how-it-works.png" alt="Как устроен скин: переменные Conky, /proc, hwmon, nvidia-smi, lspci и файл p4c-netinfo, общий модуль p4c-data.lua, рисование через cairo, окно справа сверху" width="100%"></p>

- ЦП, частота, сеть, диски — переменные Conky; память — `/proc/meminfo`; температуры — `/sys/class/hwmon`
  (coretemp, k10temp, zenpower, nouveau, amdgpu, radeon).
- NVIDIA с проприетарным драйвером: температура, загрузка и видеопамять — `nvidia-smi` раз в 5 с.
- Имя видеокарты — `lspci` один раз при запуске; ОС, ядро и модель процессора — `/etc/os-release` и `/proc` один раз.
- `report` берёт процессы из `${top}`: поэтому в его `conkyrc` есть скрытый блок `${if_match}…${endif}`.
- Диски: `/`, `/home` (если это отдельный раздел) и блочные устройства, смонтированные в `/mnt/<имя>`
  или `/media/…` (пути с пробелом или символами `$ { } \` пропускаются). Свой список — `M.EXTRA_DISKS` в `skins/common/p4c-data.lua` (в `p4c-clock` — `EXTRA_DISKS`).
- Внешний IP и VPN — файл `$XDG_RUNTIME_DIR/p4c-netinfo`, строки `ключ=значение`, читается раз в 5 с:

  ```text
  ip=203.0.113.42
  vpn=on            # on | off
  exit=Германия     # подпись выхода VPN
  city=Frankfurt    # необязательно: короткие подписи, если длинная не влезает
  cc=DE
  updated=17:50     # ЧЧ:ММ; старше 3 минут — данные считаются устаревшими
  ```

  Файл пишет ваш собственный таймер или скрипт (в репозиторий не входит). Нет файла — вместо IP прочерк.

## Демо-режим

`P4C_CONKY_DEMO=1` в окружении conky подменяет IP на `203.0.113.42` (адрес из документации), VPN — на «Германия»,
имя хоста — на `desktop`, интерфейс — на `eth0`, подпись дополнительного диска — на `data`. Остальное настоящее:
модель процессора и видеокарты, ОС, ядро, объём памяти и дисков, процессы. В этом режиме сняты превью в `previews/`.

```sh
P4C_CONKY_DEMO=1 conky -c ~/.conky/receiver/receiver.conkyrc
```

## Заметки

- У каждого скина свой класс окна (`P4CConkyNeon`, `P4CConkyMXComfortSysinfo` и т. д.); у `p4c-clock` — `Conky`.
  Если композитор (например, picom) рисует тени и скругления всем окнам, добавьте эти классы в его
  правило-исключение (у picom: `class_g ^= 'P4CConky'`).
- Прозрачность (`own_window_argb_visual`) работает только с композитором; без него углы окна чёрные.
- В Conky 1.22 при `own_window_argb_value = 0` не рисуются шкалы и линии (`${membar}`, `${hr}`), поэтому
  в темах MX стоит 255 при `own_window_transparent = true`: фон остаётся прозрачным.

---

<a id="english"></a>
## English

Conky skins: 19 original Lua + cairo skins (MIT) and 2 MX Linux themes (LGPL-3+).

| | |
|---|---|
| 📊 What they show | almost all: clock, CPU, memory, GPU and disks; many also network, public IP and VPN state |
| 🪶 Cost | one conky process per skin, 12–30 MB of memory (RSS), one frame a second |
| 🔤 Labels | in Russian |
| 🚀 Install | one command, into `~/.conky/<skin>/`, no root |

All of them on one picture: [`previews/all.png`](previews/all.png), one by one: [previews](#previews). Every skin has a clock, the rest is here:

<p align="center"><img src="docs/which-skin.png" alt="Table: which skins show CPU, CPU temperature, RAM, GPU, disks, network speed and graph, IP and VPN, uptime" width="100%"></p>

Original skins: `ubuntu` (Yaru-dark), `gnome` (libadwaita), `steamdeck` (SteamOS overlay), `receiver` (hi-fi receiver
front panel), `p4c-clock` (Tokyo Night), `neon` (cyberpunk), `eink` (e-paper), `crt` (retro terminal), `glass`
(glassmorphism), `dash` (car dashboard), `macos` (macOS-like widgets), and eight skins inspired by MX Linux themes —
own code, colours and free fonts, no code or images from the originals: `duo` (Cowon), `horizon` (Gotham), `ink` (Emays),
`deco` (Hermoso), `tall` (Semplice), `smooth` (SmoothInfo), `metro` (Futuriste), `report` (MySysInfoConky).

MX Linux themes from `mx-conky-data-themes` (LGPL-3+, see `SOURCE.txt`, `COPYING.LESSER`, `COPYING` in each folder):
`mx-comfort-sysinfo` by Melber (with Ceeslans) and `mx-modulus-clock` by asqwerth (clock script by damo, BunsenLabs),
adapted: auto-detected network interface, NVIDIA via `nvidia-smi`, Russian labels, extra disk `/mnt/data`.

Install: `./install.sh <skin>` copies the skin into `~/.conky/<skin>/` and starts it (no root; `--no-start`, `--stop`).
Requires `conky-all` (Conky built with Lua and cairo).

<p align="center"><img src="docs/terminal-install.svg" alt="Terminal: list of the skins, install and start neon, stop it, install receiver without starting, demo mode (the script prints in Russian)" width="90%"></p>

<p align="center"><img src="docs/how-it-works.png" alt="How a skin works: Conky variables, /proc, hwmon, nvidia-smi, lspci and the p4c-netinfo file, the common p4c-data.lua module, cairo drawing, a window at the top right" width="100%"></p>

Data sources: Conky variables, `/proc`, `/sys/class/hwmon`, `nvidia-smi` every 5 s (NVIDIA only), `lspci` once.
Public IP / VPN come from `$XDG_RUNTIME_DIR/p4c-netinfo` (`key=value`: `ip`, `vpn=on|off`, `exit`, `city`, `cc`, `updated=HH:MM`),
written by your own timer; without it the IP line shows a dash.

Demo mode: `P4C_CONKY_DEMO=1` replaces the IP (`203.0.113.42`), VPN exit, host name, interface and extra disk names;
the rest (CPU and GPU model, OS, kernel, memory and disk sizes, processes) stays real. The previews were taken in this mode.

License: MIT for the original skins (`LICENSE`); `mx-*` themes keep LGPL-3+ and their authors' credits.
