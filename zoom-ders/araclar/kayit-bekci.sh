#!/bin/bash
# 10 dakikada bir kaydı yoklar; sorun görünce açıklamayla çıkar (Claude'a bildirim düşer). Zoom kapanınca "BITTI" ile çıkar.
K="${ZOOM_KAYIT_KLASOR:-$HOME/Movies/Zoom-Kayit}"; F="${FFMPEG:-ffmpeg}"; GUN=$(date +%Y-%m-%d)
boyut() { stat -f%z "$1" 2>/dev/null || echo 0; }
while true; do
  v=$(ls -t "$K"/${GUN}_*_parca*.mp4 2>/dev/null | head -1); s=$(ls -t "$K"/ses_*.caf 2>/dev/null | head -1)
  v1=$(boyut "$v"); s1=$(boyut "$s"); sleep 600
  pgrep -x zoom.us >/dev/null || { echo "BITTI: Zoom kapandi $(date +%T)"; exit 0; }
  v2=$(ls -t "$K"/${GUN}_*_parca*.mp4 | head -1); s2=$(ls -t "$K"/ses_*.caf 2>/dev/null | head -1)
  sorun=""
  pgrep -f "/zoomkayit " >/dev/null || sorun+=" goruntu-kaydedici-yok"
  pgrep -f zoomses-nobet.sh >/dev/null || sorun+=" ses-nobeti-yok"
  [ "$v2" = "$v" ] && [ "$(boyut "$v2")" -le "$v1" ] && sorun+=" goruntu-buyumuyor"
  [ "$s2" = "$s" ] && [ "$(boyut "$s2")" -le "$s1" ] && sorun+=" ses-buyumuyor"
  m=$(ls -t "$K"/ses_*.m4a 2>/dev/null | head -1)
  if [ -n "$m" ]; then mv=$("$F" -nostdin -hide_banner -i "$m" -af volumedetect -f null - 2>&1 | awk '/mean_volume/{print $5}'); else mv=NA; fi
  [ "$mv" != NA ] && python3 -c "import sys; sys.exit(0 if float('$mv')>-55 else 1)" || [ "$mv" = NA ] || sorun+=" son-ses-parcasi-sessiz($mv)"
  bos=$(df -g / | awk 'NR==2{print $4}'); [ "$bos" -lt 6 ] && sorun+=" disk-az(${bos}G)"
  echo "$(date +%T) goruntu=$(basename "$v2") ses=$(basename "$s2") sonm4a=${mv}dB bos=${bos}G $sorun"
  [ -n "$sorun" ] && { echo "SORUN:$sorun"; exit 3; }
done
