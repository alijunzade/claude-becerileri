#!/bin/zsh
# ac.sh "<sohbet adı>" <çıktı.png>    sohbeti ADIYLA bulur, açar, başlığı doğrular, ancak o zaman paneli yakalar
# ac.sh --dogrula "<sohbet adı>"       yalnız açık sohbetin başlığını sınar (yapıştırmadan ve Return'den hemen önce)
# Çıkış: 0 doğru sohbet · 3 aramada yok · 4 yanlış sohbet (DUR, yazma) · 5 birden çok aynı adlı sonuç (DUR)
#        10 WhatsApp önde değil: hedef noktada başka pencere (kapi.sh), hiçbir tuş/tıklama gönderilmedi (DUR)
# Gizlilik: başlık doğrulanmadan sohbet gövdesi yakalanmaz; arama yakalaması ve başlık görüntüsü iş bitince silinir.
W=${0:A:h}; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# iconv TRANSLIT OCR çıktısında tutarsız (ı→1/o, ö düşer); Python NFKD (ikinci görüş 25 Eki)
sade() { /usr/bin/python3 -c 'import sys,unicodedata as u,re
s=u.normalize("NFKD",sys.argv[1].replace("ı","i").replace("İ","i")).lower()
print(re.sub(r"[^a-z0-9()]","","".join(c for c in s if not u.combining(c))))' "$1"; }
on_al() {   # WhatsApp gerçekten öne gelene kadar (en çok 3 deneme) tek osascript içinde
  # 15 Kas 2026: WhatsApp penceresi kapalıyken (süreç açık, pencere 0) activate süreci "frontmost" yapıyor ama
  # ekranda pencere yok, arkadaki iTerm görünüyor; tıklama oraya düşüyordu. Pencere yoksa önce aç, sonra AXRaise.
  local n=$(osascript -e 'tell application "System Events" to count windows of process "WhatsApp"' 2>/dev/null)
  [[ "$n" == <1-> ]] || { open -b net.whatsapp.WhatsApp; sleep 2.5; }
  osascript <<'AS' >/dev/null
tell application "System Events" to set visible of process "iTerm2" to false
repeat 3 times
  tell application id "net.whatsapp.WhatsApp" to activate
  tell application "System Events" to tell process "WhatsApp"
    set frontmost to true -- 15 Kas 2026: activate tek başına Chrome'un önüne geçemedi
    try
      set value of attribute "AXMinimized" of window 1 to false
    end try
    try
      perform action "AXRaise" of window 1 -- frontmost pencereyi öne dizmiyor; pencereyi ayrıca kaldır
    end try
  end tell
  delay 0.8
  tell application "System Events"
    if frontmost of process "WhatsApp" and (count of windows of process "WhatsApp") > 0 then exit repeat
  end tell
end repeat
tell application "System Events" to tell process "WhatsApp"
  set position of window 1 to {0, 33}
  set size of window 1 to {847, 993}
  perform action "AXRaise" of window 1
end tell
AS
}
# ÖN KAPI (15 Kas 2026): her tıklama/tuştan önce. Noktalar WhatsApp'ın değilse hiçbir şey basılmaz, çıkış 10.
kapi() { $W/kapi.sh "$@" && return 0; geri; exit 10; }
geri() { osascript -e 'tell application "iTerm2" to activate'; }
baslik_tutuyor() {   # $1 = beklenen ad; öndeki uygulama WhatsApp olmalı, başlık birebir eşit olmalı
  osascript -e 'tell application "System Events" to set visible of process "iTerm2" to false' \
            -e 'tell application id "net.whatsapp.WhatsApp" to activate' -e 'tell application "System Events" to set frontmost of process "WhatsApp" to true' -e 'delay 0.5'
  local on=$(osascript -e 'tell application "System Events" to name of first process whose frontmost is true')
  [[ "$on" == "WhatsApp" ]] || { echo "ÖNDE BAŞKA UYGULAMA: $on"; return 1; }
  kapi 650 55 650 500   # başlık/panel bölgesinde başka pencere varsa onu OCR'lamasın: çıkış 10
  screencapture -x -R508,33,320,45 $T/baslik.png
  BASLIK=$($W/oku $T/baslik.png | grep -v "^ *>>" | head -1)   # saydam başlığın arkasındaki kendi balonumuz (>>) ilk satır olabiliyor (25 Eki)
  [[ "$(sade "$BASLIK")" == "$(sade "$1")" ]] && return 0
  # Uzun balon saydam başlığın arkasına girince Vision adı hiç okumuyor; dar kesitte (yalnız ad) birebir eşitlik ara.
  # Uzun ad kesilirse eşitlik tutmaz, iş güvenli yanda durur (25 Eki).
  screencapture -x -R508,40,170,30 $T/baslik2.png
  BASLIK=$($W/oku $T/baslik2.png | grep -v "^ *>>" | head -1)
  [[ "$(sade "$BASLIK")" == "$(sade "$1")" ]] && return 0
  # 14 Kas 2026: sol panel x≈547'ye genişleyince yeşil "+" bölgeye giriyor, OCR başlığı "+" okuyor (çıkış 4).
  # Panel sınırının sağından (avatar dahil) yeniden oku; yine birebir eşitlik şart, güvenlik gevşemez.
  screencapture -x -R560,33,268,45 $T/baslik3.png
  BASLIK=$($W/oku $T/baslik3.png | grep -v "^ *>>" | grep -v "^ *+ *$" | head -1)
  [[ "$(sade "$BASLIK")" == "$(sade "$1")" ]] && return 0
  # 13 Ara 2026: çok uzun ad başlıkta "…" ile kesilir, OCR tam adı hiç göremez. Asıl kanıt AX başlığıdır:
  # AX başlığı tam adla BİREBİR olmalı; OCR yalnız ikinci göz olarak adın başını (en az 12 harf) tutmalı.
  # 18 Ara 2026: avatarsız grup başlığı x<508'de başlıyor, kesitler adın başını kaçırıyordu ("eka 2025-..."). Geniş kesit.
  screencapture -x -R440,33,420,45 $T/baslik4.png
  local b4=$($W/oku $T/baslik4.png | grep -v "^ *>>" | head -1); b4="${b4%%...*}"
  [[ ${#b4} -gt ${#BASLIK} ]] && BASLIK="$b4"
  local axb=$($W/metin --baslik 2>/dev/null) o=$(sade "${BASLIK%%…*}") h=$(sade "$1")
  [[ -n "$axb" && "$(sade "$axb")" == "$h" && ${#o} -ge 12 && "$h" == "$o"* ]] && { BASLIK="$axb (OCR kesik: $BASLIK)"; return 0; }
  return 1
}

if [[ "$1" == "--dogrula" ]]; then
  on_al
  if baslik_tutuyor "$2"; then geri; echo "TAMAM: başlık '$BASLIK'"; exit 0
  else geri; echo "YANLIŞ SOHBET: başlık '$BASLIK' (beklenen '$2')"; exit 4; fi
fi

AD="$1"; OUT="$2"
on_al
kapi   # arama kutusu, başlık, mesaj kutusu noktaları WhatsApp'ın mı
# 12 Kas 2026: uzun grup adı arama listesinde "..." ile kesilince --bul tutmuyor (çıkış 3).
# Sohbet zaten açıksa ve AX başlığı + OCR başlığı birebir tutuyorsa aramayı atla.
AXB=$($W/metin --baslik 2>/dev/null)
if [[ -n "$AXB" && "$(sade "$AXB")" == "$(sade "$AD")" ]] && baslik_tutuyor "$AD"; then
  screencapture -x -R460,33,387,993 "$OUT"
  geri; echo "AD: $AXB"; echo "TAMAM (zaten açık): başlık '$BASLIK'"; exit 0
fi
# 14 Ara 2026: sohbet listesinde "Okunmamış" (ya da başka) süzgeç seçili kalınca arama yalnız o kümede arıyor; grup okununca
# düşüyor, tam adla bile çıkış 3. Aramadan önce süzgeç AX ile "Tümü"ye çekilir (yalnız o düğmeye AXPress, koordinat yok).
SZ=$($W/sec --tumu 2>/dev/null); [[ "$SZ" == *"->"* ]] && echo "$SZ"
for arama in 1 2; do   # arama arada boş dönüyor (25 Eki, ~7de 1): bulunamazsa bir kez daha
  kapi 300 107; $W/tikla 300 107; kapi 300 107; osascript -e 'tell application "System Events" to keystroke "a" using command down'
  K0=$($W/metin --kutu 2>/dev/null)
  printf "%s" "$AD" | pbcopy; kapi 300 107; osascript -e 'tell application "System Events" to keystroke "v" using command down'; sleep 1.2
  # 2 Kas: arama tıklaması tutmayınca ad MESAJ kutusuna yapıştı (kanıt: kutuda sohbet adı; olası "ni" olayı).
  # Kutu değiştiyse: boştuysa temizle, taslak vardıysa yalnız geri al; dur.
  K1=$($W/metin --kutu 2>/dev/null)
  # 12 Kas 2026: WhatsApp güncellemesinden sonra arama kutusu odaktayken AX okuyucu "SOHBET PANELİ YOK" döndürüyor.
  # Bu, adın aramaya gittiğinin kanıtıdır (mesaj kutusuna gitseydi kutuda ad görünürdü); değişiklik sayılmaz.
  [[ "$K1" == SOHBET\ PANEL* && "$K0" != *"$AD"* ]] && K1="$K0"
  if [[ "$K1" != "$K0" ]]; then
    $W/kapi.sh 650 1001 >/dev/null || { geri; echo "AD MESAJ KUTUSUNA GİTTİ ama WhatsApp önde değil: geri alma tuşu basılmadı, kutuya elle bakılmalı"; exit 10; }
    if [[ -z "$K0" || "$K0" == "Mesaj yazın" ]]; then
      osascript -e 'tell application id "net.whatsapp.WhatsApp" to activate' -e 'delay 0.2' -e 'tell application "System Events" to keystroke "a" using command down' -e 'tell application "System Events" to key code 51'
    else
      osascript -e 'tell application id "net.whatsapp.WhatsApp" to activate' -e 'delay 0.2' -e 'tell application "System Events" to keystroke "z" using command down'
    fi
    geri; echo "AD ARAMA YERİNE MESAJ KUTUSUNA GİTTİ: geri alındı, dur"; exit 3
  fi
  # 12 Ara 2026: ÖNCE AX. Satır AX açıklamasında ad kesilmeden durur; uzun grup adı ("Proje Ekibi 2026 Çalışma Grubu")
  # listede "…" ile kesildiği için OCR yolu çıkış 3 veriyordu. sec satırı bulur, AXPress ile açar (koordinat yok).
  for bekle in 1 2 3 4 5; do
    sleep 0.6; SEC=$($W/sec "$AD" --bas); SRC=$?
    (( SRC == 2 )) || break
  done
  if (( SRC == 5 )); then geri; echo "BİRDEN ÇOK aday '$AD' ($SEC): tam adı ver, dur"; exit 5; fi
  if (( SRC == 0 )); then
    TAMAD=${SEC#AD: }
    [[ -n "$TAMAD" && "$SEC" == AD:* ]] || { geri; echo "SEÇİCİ ADI VERMEDİ: dur"; exit 4; }   # 13 Ara (ikinci görüş)
    sleep 1.5
    if baslik_tutuyor "$TAMAD"; then
      screencapture -x -R460,33,387,993 "$OUT"
      geri; echo "AD: $TAMAD"; echo "TAMAM: başlık '$BASLIK'"; exit 0
    fi
    geri; echo "YANLIŞ SOHBET: başlık '$BASLIK' (beklenen '$TAMAD'); gövde yakalanmadı"; exit 4
  fi
  # AX bulamadı: eski OCR yolu (yedek). sonuç listesi yüklenirken kayıyor (5'te 1 yanlış satır, 25 Eki): iki ardışık yakalama aynı olana kadar bekle
  # 14 Kas 2026: WhatsApp sola yeni gezinme sütunu ekledi (x≈0-150), sohbet listesi x≈230-547'ye kaydı.
  # Eski kesit (150..460) ad satırını 460'ta kesiyordu, OCR "Dr Ahmet Yılmaz Psi" okuyup birebir eşleşme
  # tutmuyordu (çıkış 3). Kesit 150..550: eski ve yeni yerleşimin ikisini de kapsar
  kapi 300 300 500 600   # sonuç listesi bölgesi WhatsApp'ın olmalı
  screencapture -x -R150,140,400,560 $T/sonuc.png        # arama kutusunun altı
  for i in 1 2 3 4 5 6; do
    sleep 0.7; screencapture -x -R150,140,400,560 $T/sonuc2.png
    cmp -s $T/sonuc.png $T/sonuc2.png && break
    mv $T/sonuc2.png $T/sonuc.png
  done
  XY=$($W/oku $T/sonuc.png --bul "$AD"); RC=$?
  (( RC == 2 )) || break
done
if (( RC == 5 )); then geri; echo "BİRDEN ÇOK '$AD' var, hangisi belli değil: dur"; exit 5; fi
if (( RC != 0 )); then geri; echo "YOK: arama sonucunda '$AD' bulunamadı"; exit 3; fi
X=$(( 150 + ${XY% *} / 2 )); Y=$(( 140 + ${XY#* } / 2 ))
kapi $X $Y; $W/tikla $X $Y; sleep 2
# 13 Ara 2026 (ikinci görüş): OCR yedek yolu koordinatla açar; açılan sohbet AX başlığıyla birebir tutmazsa hiç sayılmaz
AXB2=$($W/metin --baslik 2>/dev/null)
[[ -n "$AXB2" && "$(sade "$AXB2")" == "$(sade "$AD")" ]] || { geri; echo "YANLIŞ SOHBET (OCR yedek yolu, AX başlığı tutmadı): gövde yakalanmadı"; exit 4; }
if baslik_tutuyor "$AD"; then
  screencapture -x -R460,33,387,993 "$OUT"
  geri; echo "TAMAM: başlık '$BASLIK'"; exit 0
else
  geri; echo "YANLIŞ SOHBET: başlık '$BASLIK' (beklenen '$AD'); gövde yakalanmadı"; exit 4
fi
