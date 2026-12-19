#!/bin/zsh
# Video deşifresi: yerel dosya | YouTube linki | Google Drive linki -> zaman damgalı transkript
# Kullanım: desifre.sh <kaynak> <video-adi>
# Çıktı: ~/Video-Denetim/<YYYY-AA-GG>_<video-adi>/{ses.m4a,transkript.txt,transkript.json}
# Gerekenler: ffmpeg, yt-dlp (YouTube/Drive için), mlx-whisper (Apple Silicon) ya da openai-whisper.
#   brew install ffmpeg yt-dlp && pip3 install --user mlx-whisper
set -e
KAYNAK="$1"; AD="${2:-video}"
[[ -z "$KAYNAK" ]] && { echo "kullanım: desifre.sh <dosya|youtube|drive> <video-adi>"; exit 1; }
D="${VIDEO_DENETIM_KLASOR:-$HOME/Video-Denetim}/$(date +%F)_$AD"
mkdir -p "$D"; cd "$D"
if [[ -f "$KAYNAK" ]]; then
  ffmpeg -nostdin -loglevel error -y -i "$KAYNAK" -vn -ac 1 -ar 16000 -c:a aac -b:a 64k ses.m4a
elif [[ "$KAYNAK" == *youtu* || "$KAYNAK" == *drive.google* ]]; then
  # Drive'da yalnız ses akışı (itag 140) çoğu zaman videonun tamamından çok daha hızlı iner.
  if [[ "$KAYNAK" == *drive.google* ]]; then yt-dlp -q -f 140 -o ses_ham.m4a "$KAYNAK" || true; fi
  [[ -s ses_ham.m4a ]] || yt-dlp -q -f bestaudio -x --audio-format m4a -o "ses_ham.%(ext)s" "$KAYNAK"
  ffmpeg -nostdin -loglevel error -y -i ses_ham.m4a -ac 1 -ar 16000 -c:a aac -b:a 64k ses.m4a && rm -f ses_ham.m4a
else
  echo "tanınmayan kaynak: $KAYNAK"; exit 2
fi
if command -v mlx_whisper >/dev/null; then
  mlx_whisper ses.m4a --model mlx-community/whisper-large-v3-turbo --language tr \
    --output-format json --output-name transkript --output-dir . >/dev/null
else
  whisper ses.m4a --model large-v3-turbo --language tr --output_format json --output_dir . >/dev/null
  mv ses.json transkript.json
fi
# [dk:sn] satırlı okunur metin
python3 - <<'PY'
import json
d=json.load(open("transkript.json"))
with open("transkript.txt","w") as f:
    for s in d["segments"]:
        t=int(s["start"]); f.write(f"[{t//60:02d}:{t%60:02d}] {s['text'].strip()}\n")
PY
echo "$D"
wc -l transkript.txt
