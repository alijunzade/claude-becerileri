#!/bin/zsh
# kapi.sh [X Y]...   ÖN KAPI (15 Kas 2026). Tıklama ya da tuş göndermeden HEMEN önce çağrılır.
# Koşul: (1) öndeki süreç WhatsApp, (2) verilen her (X,Y) noktasındaki en üst pencerenin sahibi WhatsApp
# (CGWindowList, `onde` aracı). Tutmazsa activate + frontmost + AXRaise ile iki kez daha dener.
# Yine tutmazsa HİÇBİR tuş/tıklama göndermeden çıkış 10. Kapı fail-closed: onde yoksa, hata verirse,
# noktada pencere yoksa geçmez.
# Neden: 15 Kas 2026'da WhatsApp "frontmost" görünürken iTerm penceresi üstte kaldı; arama tıklaması
# iTerm'e düştü, Cmd+V sohbet adını bir Claude oturumunun yazma kutusuna yapıştırdı.
# Noktasız çağrı: arama kutusu (300,107), sohbet başlığı (650,55), mesaj kutusu (650,1001).
W=${0:A:h}
(( $# >= 2 )) || set -- 300 107 650 55 650 1001
NEDEN=""
sahibi() { local o; o=$($W/onde $1 $2 2>/dev/null) || o=""; print -r -- "${o//[^A-Za-z0-9]/}"; }   # sahip adının başında görünmez LRM (U+200E) var
dene() {
  local on; on=$(osascript -e 'tell application "System Events" to name of first process whose frontmost is true' 2>/dev/null)
  [[ "$on" == "WhatsApp" ]] || { NEDEN="öndeki uygulama '${on:-?}'"; return 1; }
  local i s
  for (( i = 1; i < $#; i += 2 )); do
    s=$(sahibi ${@[i]} ${@[i+1]})
    [[ "$s" == "WhatsApp" ]] || { NEDEN="(${@[i]},${@[i+1]}) noktasında en üst pencere '${s:-yok}'"; return 1; }
  done
}
kaldir() {
  osascript >/dev/null 2>&1 <<'AS'
tell application id "net.whatsapp.WhatsApp" to activate
tell application "System Events" to tell process "WhatsApp"
  set frontmost to true
  if (count of windows) > 0 then perform action "AXRaise" of window 1
end tell
AS
}
dene "$@" && exit 0
for bekle in 0.6 1.2; do
  kaldir; sleep $bekle
  dene "$@" && exit 0
done
echo "WHATSAPP ÖNDE DEĞİL: $NEDEN; hiçbir tuş/tıklama gönderilmedi, dur (çıkış 10)"
exit 10
