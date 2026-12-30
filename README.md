<p align="center"><img src="docs/banner.png" alt="conky-skins: desktop widgets drawn with Lua and cairo; real previews of neon, receiver, deco and horizon" width="100%"></p>

<p align="center"><a href="#english">🇬🇧 English</a> · <a href="#russian">🇷🇺 Русский</a></p>

<p align="center">
  <a href="https://github.com/play4cake/conky-skins/releases"><img src="https://img.shields.io/github/v/release/play4cake/conky-skins?style=flat-square&amp;color=7cc4ff&amp;labelColor=231b4a" alt="Release"></a>
  <a href="https://github.com/play4cake/conky-skins/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/play4cake/conky-skins/ci.yml?branch=main&amp;label=CI&amp;style=flat-square&amp;labelColor=231b4a" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/play4cake/conky-skins?style=flat-square&amp;color=a99be0&amp;labelColor=231b4a" alt="License: MIT"></a>
  <img src="docs/badges/skins.svg" alt="21 skins">
  <img src="docs/badges/conky.svg" alt="Conky">
  <img src="docs/badges/lua-cairo.svg" alt="Lua and cairo">
  <img src="docs/badges/x11-window.svg" alt="X11 window">
  <img src="docs/badges/no-root.svg" alt="No root needed">
</p>

<a id="contents"></a>

## 📖 Contents · Содержание

| 🇬🇧 English | 🇷🇺 Русский |
| --- | --- |
| [🖼️ Previews](#previews) | [🖼️ Превью](#previews) |
| [🎨 Original skins (MIT)](#en-skins) | [🎨 Свои скины (MIT)](#ru-skins) |
| [🐧 MX Linux themes (LGPL-3+)](#en-mx) | [🐧 Темы MX Linux (LGPL-3+)](#ru-mx) |
| [🚀 Install](#en-install) | [🚀 Установка](#ru-install) |
| [📊 Data (original skins)](#en-data) | [📊 Данные (свои скины)](#ru-data) |
| [🎭 Demo mode](#en-demo) | [🎭 Демо-режим](#ru-demo) |
| [📝 Notes](#en-notes) | [📝 Заметки](#ru-notes) |
| [📄 License](#en-license) | [📄 Лицензия](#ru-license) |

<a id="previews"></a>
## 🖼️ Previews · Превью

Demo mode, plain background `#3b4046`, only the window of the skin.<br>
Демо-режим, ровный фон `#3b4046`, только окно скина.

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

<a id="english"></a>

# conky-skins

Skins for [Conky](https://github.com/brndnmtthws/conky): 19 original ones (Lua + cairo) and 2 MX Linux themes.
Almost all show a clock, CPU, memory, GPU and free disk space; many also show the network, the public IP and the VPN
state. One conky process takes 12–30 MB of memory (RSS). The labels on the skins are in Russian.

![all skins](previews/all.png)

**What each skin shows** (all of them have a clock):

<p align="center"><img src="docs/which-skin.png" alt="Table: which skins show CPU, CPU temperature, RAM, GPU, disks, network speed and graph, IP and VPN, uptime" width="100%"></p>

<a id="en-skins"></a>
## 🎨 Original skins (MIT)

Everything is drawn by `<skin>.lua` through cairo; the data comes from the shared module `skins/common/p4c-data.lua`.
There are no pictures, and no external scripts run on every frame.

| Skin | Style | Fonts (Debian package) |
|---|---|---|
| `ubuntu` | Ubuntu / Yaru-dark, CPU and memory rings | Ubuntu (`fonts-ubuntu`) |
| `gnome` | GNOME 50 / libadwaita: card lists, a VPN switch | Adwaita Sans or Cantarell (`fonts-cantarell`) |
| `steamdeck` | SteamOS quick access menu and performance overlay | Noto Sans (`fonts-noto-core`) |
| `receiver` | Hi-fi receiver front panel: amber VFD, needle VU meters, tuning scale | Ubuntu Mono, Ubuntu Condensed |
| `p4c-clock` | Tokyo Night: digital and analog clocks, dark glass | DejaVu Sans (`fonts-dejavu`) |
| `neon` | Cyberpunk: cut-corner frame, neon glow, glitching clock, segmented bars | Ubuntu Mono |
| `eink` | E-paper: paper background, serif type, hatched bars, “updated HH:MM” | P052, Nimbus Sans (`fonts-urw-base35`) |
| `crt` | Retro terminal: green phosphor, scan lines, `█░` bars, a blinking cursor | DejaVu Sans Mono |
| `glass` | Glassmorphism: a frosted card with colour spots, rings, a VPN badge | Cantarell |
| `dash` | Car dashboard: CPU tachometer, network speedometer, temperature and disk “fuel” gauges, LCD, warning lights | Ubuntu Condensed, Ubuntu Mono |
| `macos` | macOS-like widgets: clock, calendar, activity rings, network and storage tiles | Ubuntu Sans |
| `duo` | Huge clock: outlined hours over solid coral minutes, data in pills | URW Gothic (`fonts-urw-base35`) |
| `horizon` | A wide line: thin clock, gold rule, day and date, two rows of data | Ubuntu, Ubuntu Thin |
| `ink` | Ink: handwritten clock and date, italic labels | Z003, P052 (`fonts-urw-base35`) |
| `deco` | Art deco: dark blue card, gold frames and fans, hours and minutes on a diagonal, Roman month | URW Gothic |
| `tall` | Tall narrow digits, red weekday, thin bars | Ubuntu Condensed |
| `smooth` | Thin geometric clock, date column behind a rule, dotted bars, kernel version | URW Gothic |
| `metro` | Metro line map: a wavy line with station icons (clock, CPU, memory, GPU, disks, network) | Ubuntu |
| `report` | Detailed summary: titled sections, gradient bars, the 5 busiest processes, network graph | Noto Sans |

`duo`, `horizon`, `ink`, `deco`, `tall`, `smooth`, `metro` and `report` are original skins inspired by themes from the
package `mx-conky-data-themes` (Cowon, Gotham, Emays, Hermoso, Semplice, SmoothInfo, Futuriste, MySysInfoConky).
They share the layout idea, but have their own code, colours and free fonts, with no code or pictures from the originals.

<a id="en-mx"></a>
## 🐧 MX Linux themes (LGPL-3+)

From the package `mx-conky-data-themes` (MX Linux, https://github.com/MX-Linux/mx-conky-data, «Copyright 2017 MX Authors,
LGPL v3 or later»). They are renamed to `mx-*` and adapted:

- the network interface is found automatically;
- disks are `/`, `/home` and `/mnt/data` (change it to your own);
- an NVIDIA card is read through `nvidia-smi` every 5 s;
- the labels are in Russian (`p4c-ru.lua`);
- the window sits at the top right and has its own class.

The changes are listed at the top of each `.conkyrc`, the author and license in `SOURCE.txt`, the license texts in
`COPYING.LESSER` and `COPYING` in the theme folder.

| Skin | Original theme | Author |
|---|---|---|
| `mx-comfort-sysinfo` | MX-Comfort-Sysinfo | Melber (MX Linux), with Ceeslans |
| `mx-modulus-clock` | MX-Modulus-Clock | asqwerth (MX Art Team), clock script `clock_conky_110.lua` by damo (BunsenLabs) |

<a id="en-install"></a>
## 🚀 Install

You need `conky-all` (Conky with Lua and cairo) and the fonts from the table. No root.

Get the repository:

```sh
git clone https://github.com/play4cake/conky-skins.git
cd conky-skins
```

Or unpack `conky-skins-<version>.zip` from the [latest release](https://github.com/play4cake/conky-skins/releases/latest): it has the skins
and the installer, without the pictures.

List the skins:

```sh
./install.sh
```

Copy a skin to `~/.conky/neon/` and start it:

```sh
./install.sh neon
```

Only copy, without starting:

```sh
./install.sh neon --no-start
```

Stop it:

```sh
./install.sh neon --stop
```

<p align="center"><img src="docs/terminal-install.svg" alt="Terminal: list of the skins, install and start neon, stop it, install receiver without starting, demo mode (the script prints in Russian)" width="90%"></p>

The script does not set up autostart: add `conky -c ~/.conky/<skin>/<skin>.conkyrc` to the autostart of your session.
The window appears at the top right (`gap_x 40`, `gap_y 56`); the sizes are in `<skin>.conkyrc`.

<a id="en-data"></a>
## 📊 Data (original skins)

<p align="center"><img src="docs/how-it-works.png" alt="How a skin works: Conky variables, /proc, hwmon, nvidia-smi, lspci and the p4c-netinfo file, the common p4c-data.lua module, cairo drawing, a window at the top right" width="100%"></p>

- CPU, frequency, network and disks: Conky variables. Memory: `/proc/meminfo`. Temperatures: `/sys/class/hwmon`
  (coretemp, k10temp, zenpower, nouveau, amdgpu, radeon).
- NVIDIA with the proprietary driver: temperature, load and video memory from `nvidia-smi` every 5 s.
- GPU name: `lspci`, once at start. OS, kernel and CPU model: `/etc/os-release` and `/proc`, once.
- `report` takes the processes from `${top}`, so its `conkyrc` has a hidden block `${if_match}…${endif}`.
- Disks: `/`, `/home` (if it is a separate partition) and block devices mounted at `/mnt/<name>` or `/media/…`.
  Paths with a space or the characters `$ { } \` are skipped. Your own list goes to `M.EXTRA_DISKS` in
  `skins/common/p4c-data.lua` (in `p4c-clock` it is `EXTRA_DISKS`).
- Public IP and VPN: the file `$XDG_RUNTIME_DIR/p4c-netinfo`, read every 5 s.

An example of this file, one `key=value` per line:

```text
ip=203.0.113.42
vpn=on
exit=Country
city=City
cc=XX
updated=17:50
```

- `vpn`: `on` or `off`.
- `exit`: the label of the VPN exit.
- `city`, `cc`: optional short labels, used when the long one does not fit.
- `updated`: time as `HH:MM`. Data older than 3 minutes counts as stale.

Your own timer or script writes this file; it is not part of the repository. Without the file the skin shows a dash
instead of the IP.

<a id="en-demo"></a>
## 🎭 Demo mode

```sh
P4C_CONKY_DEMO=1 conky -c ~/.conky/receiver/receiver.conkyrc
```

`P4C_CONKY_DEMO=1` replaces the IP with `203.0.113.42` (a documentation address), the VPN exit with Germany («Германия»),
the host name with `desktop`, the interface with `eth0` and the name of the extra disk with `data`.

The rest is real: CPU and GPU model, OS, kernel, memory and disk sizes, processes. The pictures in `previews/` were
taken in this mode.

<a id="en-notes"></a>
## 📝 Notes

- Every skin has its own window class (`P4CConkyNeon`, `P4CConkyMXComfortSysinfo` and so on); `p4c-clock` uses `Conky`.
  If your compositor (for example picom) draws shadows and rounded corners on all windows, add these classes to its
  exclude rule (picom: `class_g ^= 'P4CConky'`).
- Transparency (`own_window_argb_visual`) needs a compositor; without one the window corners are black.
- Conky 1.22 does not draw bars and lines (`${membar}`, `${hr}`) with `own_window_argb_value = 0`. That is why the MX
  themes use 255 with `own_window_transparent = true`: the background stays transparent.

<a id="en-license"></a>
## 📄 License

The original skins are under [MIT](LICENSE). The `mx-*` themes stay under LGPL-3+ with the names of their authors.

---

<a id="russian"></a>

# conky-skins

Скины [Conky](https://github.com/brndnmtthws/conky): 19 своих (Lua + cairo) и 2 темы MX Linux.
Почти все показывают часы, процессор, память, видеокарту и свободное место на дисках, многие ещё сеть, внешний IP и
состояние VPN. Один процесс conky занимает 12–30 МБ памяти (RSS). Подписи на скинах русские.

![все скины](previews/all.png)

**Что показывает каждый скин** (часы есть у всех):

<p align="center"><img src="docs/which-skin.png" alt="Таблица: какие скины показывают процессор, его температуру, память, видеокарту, диски, скорость и график сети, IP и VPN, время работы" width="100%"></p>

<a id="ru-skins"></a>
## 🎨 Свои скины (MIT)

Всё рисует `<скин>.lua` через cairo, данные собирает общий модуль `skins/common/p4c-data.lua`.
Картинок нет, внешние скрипты в каждом кадре не запускаются.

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

`duo`, `horizon`, `ink`, `deco`, `tall`, `smooth`, `metro` и `report` сделаны по мотивам тем из пакета
`mx-conky-data-themes` (Cowon, Gotham, Emays, Hermoso, Semplice, SmoothInfo, Futuriste, MySysInfoConky).
Общая у них идея раскладки, а код, цвета и свободные шрифты свои, без кода и картинок исходных тем.

<a id="ru-mx"></a>
## 🐧 Темы MX Linux (LGPL-3+)

Из пакета `mx-conky-data-themes` (MX Linux, https://github.com/MX-Linux/mx-conky-data, «Copyright 2017 MX Authors,
LGPL v3 or later»). Они переименованы в `mx-*` и подогнаны:

- интерфейс сети определяется сам;
- диски `/`, `/home` и `/mnt/data` (поменяйте на свой);
- видеокарта NVIDIA читается через `nvidia-smi` раз в 5 с;
- подписи русские (`p4c-ru.lua`);
- окно стоит справа сверху и имеет свой класс.

Что изменено, написано в шапке `.conkyrc`, автор и лицензия в `SOURCE.txt`, тексты лицензий в `COPYING.LESSER` и
`COPYING` в папке темы.

| Скин | Исходная тема | Автор |
|---|---|---|
| `mx-comfort-sysinfo` | MX-Comfort-Sysinfo | Melber (MX Linux), при участии Ceeslans |
| `mx-modulus-clock` | MX-Modulus-Clock | asqwerth (MX Art Team), скрипт часов `clock_conky_110.lua` от damo (BunsenLabs) |

<a id="ru-install"></a>
## 🚀 Установка

Нужен `conky-all` (Conky с Lua и cairo) и шрифты из таблицы. Root не нужен.

Скачайте репозиторий:

```sh
git clone https://github.com/play4cake/conky-skins.git
cd conky-skins
```

Или распакуйте `conky-skins-<версия>.zip` из [последнего релиза](https://github.com/play4cake/conky-skins/releases/latest): в нём скины и
установщик, без картинок.

Список скинов:

```sh
./install.sh
```

Скопировать скин в `~/.conky/neon/` и запустить:

```sh
./install.sh neon
```

Только скопировать, без запуска:

```sh
./install.sh neon --no-start
```

Остановить:

```sh
./install.sh neon --stop
```

<p align="center"><img src="docs/terminal-install.svg" alt="Терминал: список скинов, установка и запуск neon, остановка, установка receiver без запуска, демо-режим" width="90%"></p>

Автозапуск скрипт не настраивает: добавьте `conky -c ~/.conky/<скин>/<скин>.conkyrc` в автозапуск сеанса.
Окно встаёт справа сверху (`gap_x 40`, `gap_y 56`), размеры лежат в `<скин>.conkyrc`.

<a id="ru-data"></a>
## 📊 Данные (свои скины)

<p align="center"><img src="docs/how-it-works.png" alt="Как устроен скин: переменные Conky, /proc, hwmon, nvidia-smi, lspci и файл p4c-netinfo, общий модуль p4c-data.lua, рисование через cairo, окно справа сверху" width="100%"></p>

- ЦП, частота, сеть и диски: переменные Conky. Память: `/proc/meminfo`. Температуры: `/sys/class/hwmon`
  (coretemp, k10temp, zenpower, nouveau, amdgpu, radeon).
- NVIDIA с проприетарным драйвером: температура, загрузка и видеопамять из `nvidia-smi` раз в 5 с.
- Имя видеокарты: `lspci`, один раз при запуске. ОС, ядро и модель процессора: `/etc/os-release` и `/proc`, один раз.
- `report` берёт процессы из `${top}`, поэтому в его `conkyrc` есть скрытый блок `${if_match}…${endif}`.
- Диски: `/`, `/home` (если это отдельный раздел) и блочные устройства, смонтированные в `/mnt/<имя>` или `/media/…`.
  Пути с пробелом или символами `$ { } \` пропускаются. Свой список задаётся в `M.EXTRA_DISKS` в
  `skins/common/p4c-data.lua` (в `p4c-clock` это `EXTRA_DISKS`).
- Внешний IP и VPN: файл `$XDG_RUNTIME_DIR/p4c-netinfo`, читается раз в 5 с.

Пример этого файла, по одной строке `ключ=значение`:

```text
ip=203.0.113.42
vpn=on
exit=Country
city=City
cc=XX
updated=17:50
```

- `vpn`: `on` или `off`.
- `exit`: подпись выхода VPN.
- `city`, `cc`: необязательные короткие подписи на случай, если длинная не влезает.
- `updated`: время в виде `ЧЧ:ММ`. Данные старше 3 минут считаются устаревшими.

Файл пишет ваш собственный таймер или скрипт, в репозиторий он не входит. Если файла нет, вместо IP стоит прочерк.

<a id="ru-demo"></a>
## 🎭 Демо-режим

```sh
P4C_CONKY_DEMO=1 conky -c ~/.conky/receiver/receiver.conkyrc
```

`P4C_CONKY_DEMO=1` подменяет IP на `203.0.113.42` (адрес из документации), выход VPN на «Германия», имя хоста на
`desktop`, интерфейс на `eth0`, подпись дополнительного диска на `data`.

Остальное настоящее: модель процессора и видеокарты, ОС, ядро, объём памяти и дисков, процессы. В этом режиме сняты
превью в `previews/`.

<a id="ru-notes"></a>
## 📝 Заметки

- У каждого скина свой класс окна (`P4CConkyNeon`, `P4CConkyMXComfortSysinfo` и т. д.), у `p4c-clock` класс `Conky`.
  Если композитор (например, picom) рисует тени и скругления всем окнам, добавьте эти классы в его
  правило-исключение (у picom: `class_g ^= 'P4CConky'`).
- Прозрачность (`own_window_argb_visual`) работает только с композитором; без него углы окна чёрные.
- Conky 1.22 при `own_window_argb_value = 0` не рисует шкалы и линии (`${membar}`, `${hr}`). Поэтому в темах MX
  стоит 255 при `own_window_transparent = true`: фон остаётся прозрачным.

<a id="ru-license"></a>
## 📄 Лицензия

Свои скины под [MIT](LICENSE). Темы `mx-*` остаются под LGPL-3+ с указанием авторов.
