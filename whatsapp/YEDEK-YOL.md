# WhatsApp: yedek yollar ve bilinen tuzaklar

Yalnız `wa` hata verirse ya da dosya eki, anket, görsel gerekiyorsa okunur. `W=~/.claude/skills/whatsapp/araclar`.

## Görüntüye değil metne bak

Ekran görüntüsü alınabilir ama Read ile açılmaz; `$W/oku <png>` (macOS Vision, tr+en) yazıyı satır satır basar,
`>>` ile başlayan satır sağdaki balondur (kullanıcı). Görüntüyü Read ile açmak yalnız OCR boş çıktıysa ya da
düğme konumu gerekiyorsa. Sohbet listesi satırları rapora yazılmaz.

## Sohbeti açma ve gönderme (elle)

- `$W/ac.sh "<ad>" <çıktı.png>`: adla arar, satırı AX ağacından bulup açar, başlığı doğrular.
  Çıkış 0 doğru sohbet; 3 bulunamadı; 4 yanlış sohbet (dur); 5 aynı adlı birden çok sohbet (dur, sor).
- `$W/gonder.sh "<ad>" <metin.txt> [--gonder] [--etiketsiz]`: `wa yaz` bunun kısayoludur.
- `$W/kapi.sh X Y`: tıklamadan hemen önce o noktadaki en üst pencerenin WhatsApp olduğunu sınar (çıkış 10 = değil).
- `$W/tikla X Y` (CGEvent tıklama), `$W/kaydir X Y PIKSEL` (pozitif yukarı kaydırır).
  System Events "click at" sohbet satırında tutmaz; CGEvent şart.
- Betikler pencereyi (0,33) konumuna ve 847x993 boyutuna sabitler; koordinatlar buna göredir.

## Dosya eki

1. Dosyayı iCloud dışı yerel bir klasöre koy (iCloud'da yalnız bulutta duran dosya yapışmaz).
2. `open -R <dosya>` ile Finder'da seç, Finder öndeyken Cmd+C; `osascript -e 'clipboard info'` çıktısında
   «class furl» görünmeli.
3. WhatsApp'ı öne al, `wa son "<ad>" 3` ile başlığı doğrula, mesaj kutusuna (650,995) tıkla, Cmd+V.
4. Önizleme açılır (5-15 sn gecikebilir); dosya adı ve alıcı görülünce yeşil gönder düğmesine bas.
   Gönder düğmesinin AX açıklaması "Gönder"dir (başında görünmez bir yön karakteri olabilir).
5. Ekten sonra sesli kayıt başlarsa (alt çubukta kırmızı nokta) çöp kutusu simgesiyle sil, asla gönderme.

## Bilinen tuzaklar

- Pencere küçültülmüşse ya da başka uygulama öndeyse tıklama ve yapıştırma o uygulamaya gider. Her adımdan
  önce WhatsApp'ın önde olduğunu sına (`kapi.sh`).
- İş bitince terminali öne al; WhatsApp'ı mesaj kutusu odaklı bırakma (yanlışlıkla yazılan metin sohbete gider).
- `wa yaz` çıkış 6 ya da 8 verdiğinde mesaj yine de gitmiş olabilir: yeniden göndermeden önce `wa son "<ad>" 3`.
- Sohbet listesinde "Okunmamış" süzgeci seçili kalınca arama yalnız okunmamışlarda arar; `ac.sh` aramadan önce
  "Tümü"ye geçer.
- Uzun grup adı listede "…" ile kesilir; tam eşleşme için AX başlığı esas alınır.
- WhatsApp "Otomatik olarak güncellenemedi" kilidine düşerse resmî siteden güncel sürümü kurun.
