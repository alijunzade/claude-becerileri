#!/bin/bash
# masaustu-geri-al.sh <günlük>   Genel temizlikte Masaüstünden taşınanları geri koyar.
# Günlük biçimi: her satırda  eski_yol<TAB>yeni_yol
set -u; G="${1:?kullanım: masaustu-geri-al.sh <günlük dosyası>}"
while IFS=$'\t' read -r eski yeni; do
  [ -e "$yeni" ] || { echo "yok, atlandı: $yeni"; continue; }
  [ -e "$eski" ] && { echo "yerinde başka öğe var, atlandı: $eski"; continue; }
  mkdir -p "$(dirname "$eski")"; mv -n "$yeni" "$eski" && echo "geri: $eski"
done < "$G"
