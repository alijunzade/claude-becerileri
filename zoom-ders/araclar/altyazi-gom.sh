#!/bin/bash
# altyazi-gom.sh <video.mp4> <altyazi.srt> <cikti.mp4>
# Altyazıyı görüntüye gömer (Drive ve telefon oynatıcıları MP4 içindeki yumuşak altyazı izini göstermez).
# ffmpeg'in libass desteği gerekir (ffmpeg -filters | grep -w ass). Yoksa FFMPEG=/libass/destekli/ffmpeg verin.
set -e; V="$1"; S="$2"; O="$3"; F="${FFMPEG:-ffmpeg}"
[ -f "$V" ] && [ -f "$S" ] && [ -n "$O" ] || { echo "kullanım: altyazi-gom.sh video.mp4 altyazi.srt cikti.mp4"; exit 1; }
A="$(mktemp -t altyazi).ass"
read W H < <(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 "$V" | tr ',' ' ')
python3 - "$S" "$A" "$W" "$H" <<'PY'
import re,sys
src,dst,W,H=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); fs=int(H*0.042)
bas=f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Arial,{fs},&H00FFFFFF,&H00FFFFFF,&H00000000,&H99000000,1,0,0,0,100,100,0,0,3,2,0,2,60,60,{int(H*0.04)},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
def z(t): h,m,r=t.split(':'); s,ms=r.split(','); return f"{int(h)}:{m}:{s}.{int(ms)//10:02d}"
out=[]
for b in re.split(r"\n\s*\n", open(src,encoding='utf-8').read().strip()):
    s=b.strip().split("\n")
    if len(s)<3 or "-->" not in s[1]: continue
    a,e=[x.strip() for x in s[1].split("-->")]; tx="\\N".join(x.strip() for x in s[2:])
    out.append(f"Dialogue: 0,{z(a)},{z(e)},Default,,0,0,0,,{tx}")
open(dst,"w",encoding='utf-8').write(bas+"\n".join(out)+"\n")
PY
"$F" -nostdin -loglevel error -y -i "$V" -map 0:v -map 0:a -vf "ass=$A" -c:v h264_videotoolbox -b:v 2000k -c:a copy -movflags +faststart "$O"
rm -f "$A"; echo "GÖMÜLDÜ: $O"
