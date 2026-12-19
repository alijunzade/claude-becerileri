#!/bin/bash
# Zoom dersini kaydeder: toplantı penceresi açılınca başlar, kapanınca (~3 dk) durur, 15 dk'lık MP4 parçaları yazar.
# YALNIZ kayda izin verilmiş eğitimlerde kullanın (SKILL.md "İzin kapısı").
# Kullanım: zoom-kayit.sh          (toplantıyı bekle, sonra başlat)  |  zoom-kayit.sh --hemen  (şimdi başlat)
# Durdurmak: bu pencerede Ctrl-C (dosya düzgün kapanır).
D="$(cd "$(dirname "$0")" && pwd)"; KLASOR="${ZOOM_KAYIT_KLASOR:-$HOME/Movies/Zoom-Kayit}"; mkdir -p "$KLASOR"
printf '\e]1;Zoom kayıt nöbeti\a'
# caffeinate: kayıt boyunca Mac uyumasın, ekran kararmasın (karanlık ekranda görüntü gelmez).
exec caffeinate -dis "$D/zoomkayit" "$KLASOR" "$@"
