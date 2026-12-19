#!/bin/bash
# indirilenler-kopya.sh [--kuru]   İndirilenler'deki "ad (1).uzantı" kopyalarını Çöp'e atar.
# Kopya ancak şu koşullarda gider: asıl dosya (adından " (N)" çıkarılmış olan) var, ikisi de yerelde
# (iCloud'da yalnız bulutta değil), ikisi de bağlantı (symlink) değil, boyut ve baytlar birebir aynı (cmp).
# Asıl dosya her zaman kalır. Kalıcı silme yok: macOS Çöp'üne gider.
set -u; D="$HOME/Downloads"; KURU=0; [ "${1:-}" = "--kuru" ] && KURU=1; N=0
cop() { osascript -e "tell application \"Finder\" to delete (POSIX file \"$1\" as alias)" >/dev/null; }
bulutta() { ls -lO "$1" 2>/dev/null | grep -q dataless; }
find "$D" -maxdepth 1 -type f -name '* ([0-9]*)*' -print0 | while IFS= read -r -d '' k; do
  a="$(printf '%s' "$k" | sed -E 's/ \([0-9]+\)(\.[^./]*)?$/\1/')"
  [ "$a" != "$k" ] && [ -f "$a" ] || continue
  [ -L "$a" ] || [ -L "$k" ] && continue
  bulutta "$a" || bulutta "$k" && continue
  [ "$(stat -f%z "$a")" = "$(stat -f%z "$k")" ] || continue
  cmp -s "$a" "$k" || continue
  if [ $KURU = 1 ]; then echo "kopya: $(basename "$k")"; else cop "$k" && echo "Çöp'e: $(basename "$k")"; fi
done
