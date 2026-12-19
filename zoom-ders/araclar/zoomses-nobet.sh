#!/bin/bash
# Zoom sesini 15 dakikalık CAF parçalarıyla kaydeder; yenisi başlar, sonra eskisi kapanır (kayıp yok, ~1 sn tekrar).
# Zoom kapanınca (zoom.us süreci yok) durur. Ctrl-C ile çıkış.
K="${ZOOM_KAYIT_KLASOR:-$HOME/Movies/Zoom-Kayit}"; mkdir -p "$K"; B="$(dirname "$0")/zoomses"; printf '\e]1;Zoom ses kaydı\a'
eski=""; trap '[ -n "$eski" ] && kill -INT $eski; exit 0' INT TERM
while pgrep -x zoom.us >/dev/null; do
  f="$K/ses_$(date +%Y-%m-%d_%H%M%S).caf"; "$B" "$f" & yeni=$!
  sleep 2; [ -n "$eski" ] && kill -INT $eski; eski=$yeni
  for i in $(seq 1 90); do sleep 10; kill -0 $eski 2>/dev/null || break; pgrep -x zoom.us >/dev/null || break; done
done
[ -n "$eski" ] && kill -INT $eski; echo "ZOOM KAPANDI, SES NOBETI BITTI"
