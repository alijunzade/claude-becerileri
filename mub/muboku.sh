#!/bin/bash
# muboku.sh [--ust|--normal] <brif.md>
# Aynı brifi üç modele paralel verir. Komutları kendi araçlarınıza göre değiştirin.
set -u
SEVIYE=normal
[ "${1:-}" = "--ust" ] && { SEVIYE=ust; shift; }
[ "${1:-}" = "--normal" ] && shift
BRIF="${1:?kullanım: muboku.sh [--ust|--normal] brif.md}"
[ -f "$BRIF" ] || { echo "brif yok: $BRIF"; exit 1; }
K="$HOME/mub-ciktilari/$(date +%Y%m%d-%H%M%S)-$$"; mkdir -p "$K"; cp "$BRIF" "$K/soru.md"
EK=""; [ "$SEVIYE" = ust ] && EK=$'\n\nBu konuyu en derin düzeyde, adım adım düşünerek değerlendir.'
SORU="$(cat "$BRIF")$EK"

gm=(); [ -n "${MUB_GEMINI_MODEL:-}" ] && gm=(-m "$MUB_GEMINI_MODEL")
om=(); [ -n "${MUB_GPT_MODEL:-}" ] && om=(-m "$MUB_GPT_MODEL")
cm=(); [ -n "${MUB_CLAUDE_MODEL:-}" ] && cm=(--model "$MUB_CLAUDE_MODEL")

kos() { # ad, komut...
  local ad="$1"; shift
  command -v "$1" >/dev/null || { echo "$ad 127 (araç yok: $1)" >> "$K/durum.txt"; return; }
  "$@" > "$K/$ad.md" 2> "$K/$ad.err"; echo "$ad $?" >> "$K/durum.txt"
}
kos gemini gemini ${gm[@]+"${gm[@]}"} -p "$SORU" &
kos gpt codex exec ${om[@]+"${om[@]}"} --skip-git-repo-check "$SORU" &
kos claude claude -p ${cm[@]+"${cm[@]}"} "$SORU" &
wait
cat "$K/durum.txt"
for a in gemini gpt claude; do
  if [ ! -s "$K/$a.md" ] || grep -qiE 'rate limit|quota|usage limit|hit your limit' "$K/$a.md"; then echo "ÜÇLÜ DEĞİL: $a düştü"; fi
done
echo "MUB_KLASOR=$K"
