#!/bin/zsh
# gonder.sh "<sohbet adı>" <metin.txt> [--gonder] [--etiketsiz]
# --etiketsiz (kullanıcı, 15 Ara 2026): büyük/resmî kurum sohbetinde etiket satırı aranmaz, varsa gönderilmez.
# Sohbeti ac.sh ile açar, metni kutuya yapıştırır, kutuyu panoya GERİ kopyalayıp beklenen metinle
# birebir karşılaştırır, başlığı yeniden doğrular. --gonder yoksa kutuyu temizler (kuru deneme).
# --gonder varsa Return'e basar, son balonu OCR'la gösterir; balon yoksa YENİDEN GÖNDERMEZ.
# Çıkış: 0 tamam · 3/4/5 ac.sh'den · 6 kutudaki metin beklenenle aynı değil · 7 Return'den önce başlık değişti
#        8 gönderim durumu belirsiz · 10 WhatsApp önde değil (kapi.sh), tuş/tıklama gönderilmedi
ETIKET="${WA_ETIKET:-Bu mesaj Claude ile hazırlandı.}"
W=${0:A:h}; AD="$1"; METIN="$2"; GONDER=""; ETIKETSIZ=""
for a in "${@:3}"; do case "$a" in --gonder) GONDER=--gonder;; --etiketsiz) ETIKETSIZ=1;; "") ;; *) echo "BİLİNMEYEN SEÇENEK: $a"; exit 6;; esac; done
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if [[ -n "$ETIKETSIZ" ]]; then
  grep -qF "$ETIKET" "$METIN" && { echo "--etiketsiz VERİLDİ AMA METİNDE ETİKET VAR: gönderilmedi"; exit 6; }
else
  head -1 "$METIN" | grep -qxF "$ETIKET" || { echo "İLK SATIR ZORUNLU ETİKET DEĞİL: gönderilmedi (büyük/resmî kurum sohbetiyse --etiketsiz)"; exit 6; }
fi
temizle() {
  # 14 Kas 2026: tek osascript içinde activate + Cmd+A + Delete kutuyu BOŞALTMADI (kuru denemeden sonra 841
  # karakter kutuda kaldı, aynı mesaj iki kez gitti). Çalışan sıra: öne al, kutuya tıkla, tuşları ayrı çağrılarda bas,
  # sonra AX ile kutunun boşaldığını sına
  osascript -e 'tell application id "net.whatsapp.WhatsApp" to activate' -e 'delay 0.4'
  # 15 Kas 2026 ön kapı: frontmost yetmiyor, mesaj kutusu noktasındaki en üst pencere WhatsApp'ın olmalı (kapi.sh)
  $W/kapi.sh 650 1001 >/dev/null || { echo "UYARI: WhatsApp önde değil (çıkış 10 kapısı), kutu temizlenemedi, elle bakılmalı"; return 1; }
  $W/tikla 650 1001; sleep 0.3
  $W/kapi.sh 650 1001 >/dev/null || { echo "UYARI: WhatsApp önden kaydı, kutu temizlenemedi, elle bakılmalı"; return 1; }
  osascript -e 'tell application "System Events" to keystroke "a" using command down'; sleep 0.4
  $W/kapi.sh 650 1001 >/dev/null || { echo "UYARI: WhatsApp önden kaydı, kutu temizlenemedi, elle bakılmalı"; return 1; }
  osascript -e 'tell application "System Events" to key code 51'; sleep 0.5
  local k=$($W/metin --kutu 2>/dev/null)
  [[ -z "$k" || "$k" == "Mesaj yazın" ]] || { echo "UYARI: kutu temizlenemedi (${#k} karakter kaldı), elle bakılmalı"; return 1; }
}
geri() { osascript -e 'tell application "iTerm2" to activate'; }

$W/ac.sh "$AD" $T/panel.png || exit $?
$W/ac.sh --dogrula "$AD" >/dev/null; RC=$?
(( RC == 10 )) && { echo "WHATSAPP ÖNDE DEĞİL: yapıştırılmadı (çıkış 10)"; exit 10; }
(( RC == 0 )) || { echo "Yapıştırmadan önce başlık tutmadı"; exit 4; }
ONTASLAK=$($W/metin --kutu 2>/dev/null)   # kullanıcının yarım taslağı silinmesin (2 Kas: "diye" taslağı silindi)
[[ -z "$ONTASLAK" || "$ONTASLAK" == "Mesaj yazın" ]] || { geri; echo "KUTUDA TASLAK VAR (${#ONTASLAK} karakter): dokunulmadı, gönderilmedi"; exit 6; }
osascript -e 'tell application "System Events" to set visible of process "iTerm2" to false'
osascript -e 'tell application id "net.whatsapp.WhatsApp" to activate'; sleep 0.5
$W/kapi.sh 650 1001 || { geri; exit 10; }   # 15 Kas 2026 ön kapı: tıklama/yapıştırma başka pencereye gitmesin
$W/tikla 650 1001; sleep 0.4
pbcopy < "$METIN"
$W/kapi.sh 650 1001 || { geri; exit 10; }
# Yapıştır + geri kopyala tek osascript içinde, her tuştan önce WhatsApp öne alınır: ayrı çağrılarda
# iTerm öne geçince Cmd+A/C boşa gidiyor, geri kopya boş geliyordu (25 Eki). Boşsa 3 kez yeniden kopyala.
osascript <<'AS' >/dev/null
tell application id "net.whatsapp.WhatsApp" to activate
delay 0.4
tell application "System Events" to keystroke "v" using command down
delay 1.2
AS
for deneme in 1 2 3; do
  $W/kapi.sh 650 1001 || { temizle; geri; exit 10; }
  print -n "" | pbcopy
  osascript <<'AS' >/dev/null
tell application id "net.whatsapp.WhatsApp" to activate
delay 0.4
tell application "System Events"
  keystroke "a" using command down
  delay 0.3
  keystroke "c" using command down
  delay 0.4
  key code 124
end tell
AS
  [[ -n "$(pbpaste)" ]] && break
  sleep 0.8
done
pbpaste | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' > $T/kutu.txt
sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$METIN" > $T/beklenen.txt
if ! cmp -s $T/kutu.txt $T/beklenen.txt; then
  temizle; geri; echo "KUTUDAKİ METİN FARKLI: temizlendi, gönderilmedi"; diff $T/beklenen.txt $T/kutu.txt | head -5; exit 6
fi
if ! $W/ac.sh --dogrula "$AD" >/dev/null; then
  temizle; geri; echo "Return'den önce başlık değişti: temizlendi, gönderilmedi"; exit 7
fi
# İkinci bağımsız kanal (ikinci görüş 2 Kas): erişilebilirlik ağacından başlık birebir + kutu metni birebir.
# Pano ve OCR'dan bağımsız; biri tutmazsa gönderilmez.
sadeAX() { /usr/bin/python3 -c 'import sys,unicodedata as u,re
s=u.normalize("NFKD",sys.argv[1].replace("ı","i").replace("İ","i")).lower()
print(re.sub(r"[^a-z0-9()]","","".join(c for c in s if not u.combining(c))))' "$1"; }
AXB=$($W/metin --baslik 2>/dev/null)
if [[ -z "$AXB" || "$(sadeAX "$AXB")" != "$(sadeAX "$AD")" && "$(sadeAX "$AXB")(siz)" != "$(sadeAX "$AD")" ]]; then
  temizle; geri; echo "AX BAŞLIK TUTMADI ('$AXB'): temizlendi, gönderilmedi"; exit 7
fi
$W/metin --kutu > $T/axkutu.txt 2>/dev/null
if ! /usr/bin/python3 -c 'import sys;a=open(sys.argv[1]).read().strip().replace("\r","\n");b=open(sys.argv[2]).read().strip();sys.exit(0 if a==b else 1)' $T/axkutu.txt $T/beklenen.txt; then
  temizle; geri; echo "AX KUTU METNİ FARKLI: temizlendi, gönderilmedi"; exit 6
fi
if [[ "$GONDER" != "--gonder" ]]; then
  temizle; geri; echo "KURU DENEME TAMAM: metin birebir, başlık doğru; kutu temizlendi"; exit 0
fi
# Gönderim kanıtı üç koşul (ikinci görüş 25 Eki): kutu boş + en alttaki giden balon değişti + o balonda
# metnin SON satırı var. İlk satıra bakılmaz: etiket satırı her Claude mesajında aynı.
# iconv TRANSLIT OCR çıktısında (ayrışık Unicode) tutarsız: ı→1/o, ö düşüyor. Python NFKD kullan.
sade() { /usr/bin/python3 -c 'import sys,unicodedata as u,re
s=u.normalize("NFKD",sys.argv[1].replace("ı","i").replace("İ","i")).lower()
print(re.sub(r"[^a-z0-9]","","".join(c for c in s if not u.combining(c))))' "$1"; }
giden() { screencapture -x -R460,33,387,993 $1; $W/oku $1 | grep '^[[:space:]]*>>' | tail -3; }
# 14 Kas 2026 mükerrer kapısı: son giden mesaj bu metnin son satırını zaten taşıyorsa basılmaz (aynı mesaj iki kez gitti).
SONSATIR0=$(grep -v '^[[:space:]]*$' "$METIN" | tail -1)
AXSON0=$($W/metin --son 1 | sed 1,2d | sed '/^KUTU: /,$d' | tr '\n' ' ')
if [[ "$AXSON0" == ">> "* && "$(sade "$AXSON0")" == *"$(sade "$SONSATIR0")"* ]]; then
  temizle; geri; echo "SON GİDEN MESAJ ZATEN BU METİN: mükerrer olur, gönderilmedi (wa son ile bak)"; exit 8
fi
ONCE=$(giden $T/once.png)
# Enter yerine AX "Gönder" düğmesi (2 Kas): kutu metni kontrolü ve basış aynı süreçte, araya tuş giremez.
$W/metin --bas "$METIN"; BRC=$?
if (( BRC != 0 )); then temizle; geri; echo "GÖNDER DÜĞMESİNE BASILMADI (çıkış $BRC): kutu temizlendi, gönderilmedi"; exit 6; fi
sleep 2.5
# Kanıt AX'ten: kutu boş + son giden mesaj metnin son satırını taşıyor
SONSATIR=$(grep -v '^[[:space:]]*$' "$METIN" | tail -1)
AXKUTU=$($W/metin --kutu); AXSON=$($W/metin --son 1 | sed 1,2d | grep -v '^KUTU: ' | tr '\n' ' ')   # çok satırlı mesajın tamamı
[[ "$AXSON" == ">> "* ]] || AXSON=""
if [[ ( -z "$AXKUTU" || "$AXKUTU" == "Mesaj yazın" ) && "$(sade "$AXSON")" == *"$(sade "$SONSATIR")"* ]]; then
  geri; echo "GÖNDERİLDİ (AX kanıtı): kutu boş, son giden mesajda son satır var"; exit 0
fi
SONRA=$(giden $T/son.png)
print -n "" | pbcopy
$W/kapi.sh 650 1001 >/dev/null || { geri; echo "GÖNDERİM DURUMU BELİRSİZ ve WhatsApp önde değil: kutu kopyalanmadı, ekrana bakılmalı"; exit 8; }
osascript -e 'tell application "System Events" to keystroke "a" using command down' \
          -e 'delay 0.2' -e 'tell application "System Events" to keystroke "c" using command down'; sleep 0.4
osascript -e 'tell application "System Events" to key code 124'
KUTU=$(pbpaste | tr -d '[:space:]')
geri
SON=$(grep -v '^[[:space:]]*$' "$METIN" | tail -1)
IZ=$(sade "$SON"); IZ=${IZ: -20}   # son 20 karakter: uzun satır kırılsa da balonun sonunda durur
if [[ -z "$KUTU" && "$SONRA" != "$ONCE" && "$(sade "$SONRA")" == *"$IZ"* ]]; then
  echo "GÖNDERİLDİ: kutu boş, yeni giden balonda son satır görünüyor"; exit 0
else
  echo "GÖNDERİM DURUMU BELİRSİZ (kutu boş: $([[ -z $KUTU ]] && echo evet || echo HAYIR), balon değişti: $([[ "$SONRA" != "$ONCE" ]] && echo evet || echo hayır)); yeniden gönderilmedi, ekrana bakılmalı"; exit 8
fi
