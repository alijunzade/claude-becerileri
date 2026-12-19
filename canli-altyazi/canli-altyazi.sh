#!/bin/bash
# Zoom'daki İngilizce konuşmayı canlı Türkçe altyazıya çevirir; ekranın altında sürüklenebilir şerit.
# Kullanım: ./canli-altyazi.sh     Durdurmak: Ctrl-C.
D="$(cd "$(dirname "$0")" && pwd)"; M="${MODEL:-$D/model/ggml-small.en-q5_1.bin}"
K="$HOME/Documents/Zoom-Altyazi/altyazi_$(date +%Y-%m-%d_%H%M).tsv"; mkdir -p "$(dirname "$K")"
F="/tmp/canli-perde-$$.fifo"; rm -f "$F"; mkfifo "$F"
pgrep -x zoom.us >/dev/null || { echo "Önce Zoom toplantısına girin."; exit 1; }
if ! curl -s -o /dev/null http://127.0.0.1:8178/; then
  whisper-server -m "$M" --host 127.0.0.1 --port 8178 -t 6 >/tmp/canli-whisper.log 2>&1 & WS=$!
  for i in $(seq 1 60); do curl -s -o /dev/null http://127.0.0.1:8178/ && break; sleep 1; done
fi
"$D/perde" < "$F" & PP=$!
exec 3>"$F"
trap 'kill $WS $PP 2>/dev/null; pkill -f "$D/zoomakis"; rm -f "$F"; exit 0' INT TERM
echo "Altyazı çalışıyor. Döküm: $K  (durdurmak için Ctrl-C)"
while pgrep -x zoom.us >/dev/null && kill -0 $PP 2>/dev/null; do
  "$D/zoomakis" | python3 "$D/canli.py" "${1:-0.006}" "$K" >&3
  pkill -f "$D/zoomakis"; sleep 1
done
kill $WS $PP 2>/dev/null; rm -f "$F"
