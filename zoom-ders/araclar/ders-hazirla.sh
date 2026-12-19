#!/bin/bash
# ders-hazirla.sh <kod> <baslangic HH:MM:SS> <bitis HH:MM:SS> <parca.mp4...>
# Parçaları birleştirir, saat aralığını keser (ilk parçanın oluşturulma saatine göre),
# ses + 20 sn'de bir kare + İngilizce zaman damgalı döküm (srt) çıkarır. Çalışma klasörü: geçerli dizin.
# Ders dili İngilizce değilse DIL=tr gibi verin.
set -e; D="$(cd "$(dirname "$0")" && pwd)"; kod=$1; bas=$2; bit=$3; shift 3
mkdir -p cikti ses kare srt
ilk=$(stat -f %SB -t %H:%M:%S "$1")
s2(){ IFS=: read h m s <<<"$1"; echo $((10#$h*3600+10#$m*60+10#$s)); }
ofs=$(( $(s2 $bas) - $(s2 $ilk) )); sure=$(( $(s2 $bit) - $(s2 $bas) ))
printf "file '%s'\n" "$@" > ${kod}_liste.txt
ffmpeg -nostdin -loglevel error -y -f concat -safe 0 -i ${kod}_liste.txt -ss $ofs -t $sure -c copy -movflags +faststart cikti/${kod}_ham.mp4
ffmpeg -nostdin -loglevel error -y -i cikti/${kod}_ham.mp4 -vn -ac 1 -ar 16000 -c:a pcm_s16le ses/${kod}.wav
ffmpeg -nostdin -loglevel error -i cikti/${kod}_ham.mp4 -vf "fps=1/20,scale=1280:-2" -q:v 4 kare/${kod}_%04d.jpg
whisper-cli -m "${WHISPER_MODEL:-$D/model/ggml-large-v3-turbo.bin}" -l "${DIL:-en}" -osrt -otxt -of srt/${kod}_kaynak ses/${kod}.wav > srt/${kod}_whisper.log 2>&1
echo "$kod HAZIR: ofs=$ofs sure=$sure blok=$(grep -c -- '-->' srt/${kod}_kaynak.srt)"
