#!/usr/bin/env bash
# EN: install.sh: puts a Conky skin from this repository into ~/.conky/<skin>/ and starts it. No root.
#   ./install.sh                    list of skins
#   ./install.sh <skin>             copy and start (a running conky of this skin is restarted)
#   ./install.sh <skin> --no-start  only copy
#   ./install.sh <skin> --stop      stop the conky of this skin
#   The configs use paths with ~ (conky expands it in lua_load and image itself), so no editing is needed.
#   Fonts from the fonts/ folder of a skin (the MX themes have one) go to ~/.local/share/fonts/conky-skins/<skin>/.
#   Autostart is not set up: add the command from the output to the autostart of your session.
# RU: install.sh: ставит скин Conky из этого репозитория в ~/.conky/<скин>/ и запускает его. Без root.
#   ./install.sh                    список скинов
#   ./install.sh <скин>             скопировать и запустить (прежний conky этого скина перезапускается)
#   ./install.sh <скин> --no-start  только скопировать
#   ./install.sh <скин> --stop      остановить conky этого скина
#   Пути в конфигах через ~ (conky раскрывает его в lua_load и image сам), поэтому правка не нужна.
#   Шрифты из папки fonts/ скина (есть у тем MX) кладутся в ~/.local/share/fonts/conky-skins/<скин>/.
#   Автозапуск не настраивается: добавьте команду из вывода в автозапуск сеанса.
set -euo pipefail
cd "$(dirname "$0")"

skins() { for d in skins/*/; do d=${d%/}; d=${d#skins/}; [ "$d" = common ] || echo "$d"; done; }

if [ $# -lt 1 ]; then
  echo "использование: $0 <скин> [--no-start | --stop]"
  echo "скины: $(skins | tr '\n' ' ')"
  exit 1
fi

name=$1
mode=${2:-start}
[[ $name =~ ^[a-z0-9-]+$ ]] || { echo "некорректное имя скина: только a-z, 0-9 и -"; exit 1; }
case $mode in start|--no-start|--stop) ;; *) echo "неизвестный режим «$mode»: --no-start или --stop"; exit 1 ;; esac
src=skins/$name
dst=$HOME/.conky/$name
rc=$dst/$name.conkyrc

[ -f "$src/$name.conkyrc" ] || { echo "нет скина «$name». Есть: $(skins | tr '\n' ' ')"; exit 1; }

if [ "$mode" = --stop ]; then
  pkill -u "$(id -u)" -f "conky -c $rc" && echo "остановлен: $name" || echo "$name не запущен"
  exit 0
fi

command -v conky >/dev/null || { echo "conky не найден: поставьте пакет conky-all (нужны Lua и cairo)"; exit 1; }

mkdir -p "$dst"
cp -r "$src"/. "$dst"/
# EN: the shared part (reading the data) is needed by the skins that load p4c-data.lua
# RU: общая часть (чтение данных) нужна скинам, которые подключают p4c-data.lua
if [ -f "$src/$name.lua" ] && grep -q "p4c-data.lua" "$src/$name.lua"; then cp skins/common/p4c-data.lua "$dst"/; fi
echo "скопировано в $dst"
# EN: fonts that come with a theme (the MX themes) go to ~/.local/share/fonts/conky-skins/<skin>/
# RU: шрифты, которые идут с темой (у тем MX), кладутся в ~/.local/share/fonts/conky-skins/<скин>/
if [ -d "$src/fonts" ]; then
  fdir=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/conky-skins/$name
  mkdir -p "$fdir"
  cp "$src"/fonts/* "$fdir"/
  command -v fc-cache >/dev/null && fc-cache -f "$fdir" >/dev/null 2>&1 || true
  echo "шрифты темы: $fdir"
fi

if [ "$mode" != --no-start ]; then
  pkill -u "$(id -u)" -f "conky -c $rc" 2>/dev/null && sleep 1 || true
  setsid conky -c "$rc" >/dev/null 2>&1 </dev/null &
  echo "запущен: conky -c $rc"
fi
echo "для автозапуска добавьте команду: conky -c $rc"
