#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# The online setup of the Wusel Engine for Linux and macOS: loads the newest version, checks it and
# installs it for this user. No administrator is needed, and nothing else is changed.
#
#   curl -fsSL https://github.com/wusel-engine/setup/releases/latest/download/Wusel-Engine-Online-Setup.sh | sh
#
# Without a window (Linux: further words go to the program's own setup, see its documentation):
#   sh Wusel-Engine-Online-Setup.sh --silent [--to <folder>]
#
# This file stays the same: what may change it learns from the release.
set -eu

main() {
  from=${WUSEL_RELEASES:-https://github.com/wusel-engine/wusel-engine/releases/latest/download}
  words "${WUSEL_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}}"
  case "$(uname -s) $(uname -m)" in
    "Linux x86_64") file=Wusel-Engine-Linux.tar.gz ;;
    "Darwin "*) file=Wusel-Engine-macOS.zip ;;
    *) stop "$no_system ($(uname -s) $(uname -m))" ;;
  esac
  work=$(mktemp -d "${TMPDIR:-/tmp}/wusel-engine-online-XXXXXX")
  trap 'rm -rf "$work"' EXIT
  trap 'exit 1' HUP INT TERM
  echo "$loading"
  # (between the two files there may be a new version: once more)
  get || get || stop "$damaged"
  case $file in
    *.zip) mac "$@" ;;
    *) linux "$@" ;;
  esac
}

# The package and its checksum. False: they do not belong together.
get() {
  load SHA256SUMS quiet || stop "$no_net"
  load "$file" shown || stop "$no_net"
  want=$(sed -n "s/^\([0-9a-f]\{64\}\) [ *]$file\$/\1/p" "$work/SHA256SUMS")
  if command -v sha256sum > /dev/null; then is=$(sha256sum < "$work/$file"); else is=$(shasum -a 256 < "$work/$file"); fi
  [ -n "$want" ] && [ "${is%% *}" = "$want" ]
}

load() {
  if command -v curl > /dev/null; then
    if [ "$2" = shown ] && [ -t 2 ]; then how=-#; else how=-sS; fi
    curl -fL $how --retry 2 -o "$work/$1" "$from/$1"
  elif command -v wget > /dev/null; then
    if [ "$2" = shown ] && [ -t 2 ]; then how=; else how=-nv; fi
    wget $how -O "$work/$1" "$from/$1"
  else
    stop "$no_curl"
  fi
}

# The program installs itself: with its own window, or without one (--silent).
linux() {
  tar -xzf "$work/$file" -C "$work"
  set -- "$work"/wusel-engine-*/wusel-engine-setup "$@"
  "$@" < /dev/null
}

# On a Mac a program is a folder in Applications.
mac() {
  silent=; to=
  while [ $# -gt 0 ]; do
    case $1 in
      --silent) silent=1 ;;
      --to) [ $# -gt 1 ] || stop "--to <folder>"; to=$2; shift ;;
      *) stop "? $1" ;;
    esac
    shift
  done
  if [ -z "$to" ]; then if [ -w /Applications ]; then to=/Applications; else to=$HOME/Applications; fi; fi
  mkdir -p "$to" "$work/new"
  ditto -x -k "$work/$file" "$work/new"
  app="Wusel Engine.app"
  [ -d "$work/new/$app" ] || stop "$damaged"
  # (an older one goes only when the new one is ready beside it)
  rm -rf "$to/.$app.new"
  ditto "$work/new/$app" "$to/.$app.new"
  rm -rf "${to:?}/$app"
  mv "$to/.$app.new" "$to/$app"
  echo "$done_: $to/$app"
  [ -n "$silent" ] || open "$to/$app"
}

stop() {
  echo "$1" >&2
  exit 1
}

words() {
  loading="Loading the newest version of the Wusel Engine …"
  no_net="The newest version could not be loaded. Please check the connection to the internet, or try again in a few minutes."
  damaged="What was loaded is damaged. Please try again."
  no_system="There is no Wusel Engine for this system yet"
  no_curl="Please install curl or wget first."
  done_="Installed"
  case $1 in
    de*)
      loading="Die neueste Version der Wusel Engine wird geladen …"
      no_net="Die neueste Version konnte nicht geladen werden. Bitte die Internetverbindung prüfen oder es in ein paar Minuten noch einmal versuchen."
      damaged="Die geladene Datei ist beschädigt. Bitte noch einmal versuchen."
      no_system="Für dieses System gibt es die Wusel Engine noch nicht"
      no_curl="Bitte zuerst curl oder wget installieren."
      done_="Installiert" ;;
    es*)
      loading="Cargando la versión más reciente de Wusel Engine …"
      no_net="No se pudo cargar la versión más reciente. Comprueba la conexión a internet o inténtalo de nuevo en unos minutos."
      damaged="El archivo cargado está dañado. Inténtalo de nuevo."
      no_system="Todavía no hay Wusel Engine para este sistema"
      no_curl="Instala primero curl o wget."
      done_="Instalado" ;;
    fr*)
      loading="Chargement de la dernière version de Wusel Engine …"
      no_net="La dernière version n’a pas pu être chargée. Vérifiez la connexion à Internet ou réessayez dans quelques minutes."
      damaged="Le fichier chargé est endommagé. Veuillez réessayer."
      no_system="Wusel Engine n’existe pas encore pour ce système"
      no_curl="Veuillez d’abord installer curl ou wget."
      done_="Installé" ;;
    pl*)
      loading="Wczytywanie najnowszej wersji Wusel Engine …"
      no_net="Nie udało się wczytać najnowszej wersji. Sprawdź połączenie z internetem albo spróbuj ponownie za kilka minut."
      damaged="Wczytany plik jest uszkodzony. Spróbuj ponownie."
      no_system="Nie ma jeszcze Wusel Engine dla tego systemu"
      no_curl="Najpierw zainstaluj curl lub wget."
      done_="Zainstalowano" ;;
    ru*)
      loading="Загружается новейшая версия Wusel Engine …"
      no_net="Не удалось загрузить новейшую версию. Проверьте подключение к интернету или попробуйте ещё раз через несколько минут."
      damaged="Загруженный файл повреждён. Попробуйте ещё раз."
      no_system="Для этой системы Wusel Engine пока нет"
      no_curl="Сначала установите curl или wget."
      done_="Установлено" ;;
    zh*)
      loading="正在下载最新版本的 Wusel Engine…"
      no_net="无法下载最新版本。请检查网络连接，或几分钟后再试。"
      damaged="下载的文件已损坏，请重试。"
      no_system="目前还没有适用于此系统的 Wusel Engine"
      no_curl="请先安装 curl 或 wget。"
      done_="已安装" ;;
  esac
}

# (at the end: a file that was cut off on its way does nothing)
main "$@"
