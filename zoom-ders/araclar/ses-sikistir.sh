#!/bin/bash
# Kapanmış ses_*.caf parçalarını 128k AAC m4a'ya çevirir, süre tutunca CAF'ı kaldırır. Yazılmakta olan CAF'ı zoomses sürecinin argümanından tanır (ls -t yarışı yok).
K="${ZOOM_KAYIT_KLASOR:-$HOME/Movies/Zoom-Kayit}"; F="${FFMPEG:-ffmpeg}"; printf '\e]1;Zoom ses sıkıştırma\a'
while true; do
  acik=$(pgrep -fl "/zoomses " | awk '{print $3}')
  for c in "$K"/ses_*.caf; do
    [ -f "$c" ] || continue; echo "$acik" | grep -qF "$c" && continue
    yas=$(( $(date +%s) - $(stat -f%m "$c") )); [ $yas -lt 180 ] && continue  # son 3 dk dokunulmuş: yazılıyor olabilir
    m="${c%.caf}.m4a"
    d1=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$c" 2>/dev/null)
    if ! [[ "$d1" =~ ^[0-9.]+$ ]] || python3 -c "import sys; sys.exit(0 if float('$d1')<1 else 1)"; then echo "$(date +%T) bos/okunamaz, birakildi: $c"; mv "$c" "$c.bos"; continue; fi
    "$F" -nostdin -y -loglevel error -i "$c" -c:a aac -b:a 128k "$m" && \
    d2=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$m") && \
    python3 -c "import sys; sys.exit(0 if abs($d1-$d2)<2 else 1)" && rm "$c" && echo "$(date +%T) $m ($d2 sn)"
  done
  pgrep -f zoomses-nobet.sh >/dev/null || [ "$(ls "$K"/ses_*.caf 2>/dev/null | wc -l)" -gt 0 ] || { echo bitti; exit 0; }
  sleep 60
done
