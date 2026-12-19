---
name: whatsapp
description: Mac'teki WhatsApp masaüstü uygulamasında adı verilen kişinin ya da grubun sohbetini okur, uzun mesajları açar, cevap yazar ve (açık izinle) gönderir. "whatsapp", "whatsapp'tan yaz", "X whatsapp yazmış oku", "whatsapptan bak", "X'e cevap ver", "X bir şey dedi mi" dendiğinde kullanılır. WhatsApp Web'e geçilmez; yerel veritabanı okunmaz.
---

# WhatsApp masaüstü yordamı

Araçlar bu klasörün `araclar/` alt klasöründedir. İlk kurulum (bir kez):
`bash ~/.claude/skills/whatsapp/araclar/kur.sh` (Swift araçlarını derler, `wa` komutunu `~/.local/bin` altına bağlar).
Terminal uygulamasına Erişilebilirlik ve Ekran Kaydı izni verilmelidir.

## Sınırlar (pazarlık dışı)

- Yalnız kullanıcının adını verdiği sohbet açılır. Sohbet listesi okunmaz; ekran görüntüsü listeyi
  taşıyorsa içeriği rapora ya da nota yazılmaz (hekimlerde hasta yazışmaları orada durur).
- Yerel WhatsApp veritabanı okunmaz.
- Hasta/danışan bilgisi taşıyan sohbet bu beceriyle açılmaz, içeriği Claude'a verilmez.
- Claude'un gönderdiği mesaj bir etiket satırıyla başlar. Varsayılan: `Bu mesaj Claude ile hazırlandı.`
  Kendi cümlenizi `WA_ETIKET` ortam değişkeniyle verin (ör. `export WA_ETIKET="Bu mesajı Claude yazdı, Dr. X'in isteğiyle."`).
  Resmî kurum ya da yabancı dildeki sohbette etiket istemiyorsanız `--etiketsiz` kullanılır.
- "Cevap ver / gereğini yap" gönderme yetkisidir; "taslak yaz" değildir. Emin değilsen önce metni göster.
- Kullanıcı Mac'te WhatsApp'ta yazıyorken başlama: öndeki uygulama WhatsApp ise ya da klavye son 30 saniyede
  kullanıldıysa (`ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print $NF/1000000000; exit}'`) bekle ve söyle.

## Varsayılan yol: `wa`

Mesaj metni WhatsApp'ın erişilebilirlik (AX) ağacından düz metin olarak okunur: ekran görüntüsü yok,
OCR yok, "Devamını okuyun" tıklaması yok (uzun mesaj tam gelir). Okuyucu yalnız sağ paneli gezer.

```bash
wa oku "<ad>" [N]              # aç + başlığı OCR ve AX ile doğrula + son N mesaj (varsayılan 25)
wa son "<ad>" [N]              # açık sohbeti gezinmeden oku (başlık <ad> değilse okumaz)
wa yaz "<ad>" metin.txt        # kuru deneme: yapıştır, bayt bayt karşılaştır, başlığı sına, temizle
wa yaz "<ad>" metin.txt --gonder   # gönder + son 3 mesajı kanıt olarak bas
wa kutu                        # yazma kutusunda ne var
```

Örnek: `wa oku "Ahmet Yılmaz" 10`. Kısmi ad tek adaya iniyorsa açılır ve ilk satırda `AD: <tam ad>` basılır;
gönderimde bu tam adı kullan. Tek kelimelik kişi adıyla arama yapma, başka kişilerle çakışabilir.

Çıktı: `HH:MM Gönderen: metin`; `>>` ile başlayan satır kullanıcının kendi mesajıdır.

Çıkış kodları: 0 tamam · 3 aramada yok · 4 yanlış sohbet (DUR) · 5 aynı adlı birden çok sohbet (DUR, kullanıcıya sor) ·
6 kutu metni farklı · 7 başlık değişti · 8 gönderim belirsiz (YENİDEN GÖNDERME, önce `wa son` ile bak) ·
9 AX başlığı tutmuyor (DUR) · 10 WhatsApp önde değil, hiçbir tuş gönderilmedi (DUR, birazdan yeniden dene).

**Gönderim kapıları:** ilk satır etiket değilse gönderilmez (`--etiketsiz` ile tersi) · kutuda önceden taslak
varsa dokunulmaz (çıkış 6) · kutu metni dosyayla birebir sınanır · kanıt AX'ten (kutu boş + son giden mesajda
metnin son satırı). Uzun metinde numaralı liste kullanma (WhatsApp biçimi bozar).

Aynı grup aramada hem "Sohbetler" hem "Mesajlar" altında görünebilir; bu iki ayrı sohbet değildir.

## Jeton kuralları

- Bir iş = en fazla iki çağrı: `wa oku`, sonra gerekirse `wa yaz ... --gonder`.
  Kullanıcı "önce göreyim" demedikçe kuru deneme ve gönderim zincirlenebilir:
  `wa yaz "Ad" m.txt && wa yaz "Ad" m.txt --gonder`.
- Ekran görüntüsü Read ile açılmaz. Yalnız anket, görsel, belge eki ya da `wa` hata verdiğinde
  `YEDEK-YOL.md` okunur.
- Soru "X ne dedi" ise az mesaj yeter: `wa oku "X" 10`.

## Rehberde kayıtlı olmayan kişi

Dökümde adın başında `~` varsa kişi rehberde yoktur; sohbet başlığı telefon numarasıdır. WhatsApp aramasına
kişinin mesajından ayırt edici bir parça yapıştırıp "Mesajlar" sonucundan başlığı (numarayı) öğren, sonra
`wa oku "<numara>"`.

## İsteğe bağlı: kişisel takma adlar

Rehberde farklı adla kayıtlı kişiler için bu dosyanın sonuna kendi tablonuzu ekleyebilirsiniz:

| Siz dersiniz | WhatsApp rehber adı |
|---|---|
| Ahmet Bey | `Ahmet Yılmaz İş` |
