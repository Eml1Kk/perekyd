#!/bin/bash
# Встановлює або оновлює «Перекид» на Mac: завантажує гру, кладе в «Програми» й відкриває.
# Лежить у публічному Eml1Kk/perekyd. Запуск одним рядком у Терміналі:
#   curl -fsSL https://raw.githubusercontent.com/Eml1Kk/perekyd/main/mac.sh | bash
main() {
  set -e
  local url=https://github.com/Eml1Kk/perekyd/releases/latest/download/Perekyd.dmg
  stop() { echo; echo "Не вийшло: $1"; exit 1; }
  [ "$(uname -s)" = Darwin ] || stop "це лише для Mac."
  [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ] || stop "потрібен Mac із чипом M1 або новішим, а тут Intel."
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || stop "потрібна macOS 13 або новіша, а тут $(sw_vers -productVersion)."
  if pgrep -f 'Perekyd\.pck' >/dev/null; then stop "гра зараз відкрита. Закрий її й запусти рядок ще раз."; fi
  tmp="$(mktemp -d)"
  trap 'hdiutil detach "$tmp/disk" -quiet 2>/dev/null || true; rm -rf "$tmp"' EXIT
  echo "Завантажую гру, близько 500 МБ..."
  curl -fL --retry 3 --progress-bar -o "$tmp/Perekyd.dmg" "$url" || stop "гра не завантажилася. Перевір інтернет і місце на диску."
  mkdir "$tmp/disk"
  hdiutil attach "$tmp/Perekyd.dmg" -mountpoint "$tmp/disk" -nobrowse -readonly -quiet || stop "образ гри не відкрився."
  [ -s "$tmp/disk/Perekyd.app/Contents/Resources/Perekyd.pck" ] || stop "в образі немає гри."
  local to=/Applications; [ -w "$to" ] || { to="$HOME/Applications"; mkdir -p "$to"; }
  echo "Встановлюю в $to..."
  rm -rf "$to/Perekyd.app.new"
  ditto "$tmp/disk/Perekyd.app" "$to/Perekyd.app.new" || stop "не вистачило місця або прав на $to."
  if ! rm -rf "$to/Perekyd.app" || ! mv "$to/Perekyd.app.new" "$to/Perekyd.app"; then
    rm -rf "$to/Perekyd.app.new"; stop "Mac не дав замінити стару гру. Перетягни Perekyd із «Програм» у Смітник і запусти рядок ще раз."
  fi
  open "$to/Perekyd.app" || stop "гра встановилася, але не відкрилася."
  echo "Готово! Далі відкривай Perekyd із «Програм» подвійним клацанням. Перший запуск може тривати до хвилини."
}
main
