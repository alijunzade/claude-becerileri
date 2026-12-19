---
name: genel-temizlik
description: 'Kullanıcı "genel temizlik" ya da "genel temizlik yap" dediğinde Mac''te dört ayaklı temizliği sormadan yürütür: Chrome sekmeleri, iTerm sekmeleri, Masaüstü, İndirilenler''deki birebir kopyalar. Kısmi istekte ("masaüstünü temizle", "sekmeleri kapat", "iTerm''i topla") yalnız o ayak koşar. Dosyalar taşınır ya da Çöp''e gider, kalıcı silinmez.'
---

# Genel temizlik

"genel temizlik" cümlesi onaydır, "yapayım mı" diye sorulmaz. Bitince tek rapor verilir.
Araçlar: `A=~/.claude/skills/genel-temizlik/araclar`.

**Tetik sınırı.** Dört ayak yalnız açık emirle koşar ("genel temizlik", "genel temizlik yap"). Kısmi istekte
yalnız adı geçen ayak koşar. Soru ("genel temizlik ne yapıyor?"), olumsuz ("yapma"), alıntı ya da gelecek
("Pazar yaparız") kullanımında tetiklenmez.

## Sınırlar (pazarlık dışı)

- Hiçbir şey kalıcı silinmez. Masaüstündekiler taşınır; kopyalar ve boş klasörler Çöp'e gider
  (`rm` ve `rmdir` kullanılmaz; Finder ile ya da `trash` aracıyla Çöp'e).
- Sekme yedeği yalnız adresi saklar; doldurulmuş form, yazılmış metin, yükleme geri gelmez. Oturumlu form,
  düzenleyici ya da yarım iş sayfası kapatılmaz. Durumu belirlenemeyen sekme açık kalır.
- Chrome'un kendisi, Zoom ve çalışan bir Claude oturumu kapatılmaz.
- **Hasta verisi taşıyabilecek dosyalar** (randevu tabloları, konsültasyon yanıtı, klinik not, rapor, adı kişi
  adı olan pdf'ler) açılmaz, taşınmaz. Raporda yalnız sayıları yazılır, adları yazılmaz; kullanıcıya
  "bunlar hasta arşivinize gitmeli" denir.
- iCloud'da yalnız bulutta duran (dataless) dosyaya `cat`, `md5`, `shasum` uygulanmaz; indirme tetiklenir, iş takılır.

## 1. Chrome sekmeleri

```bash
python3 $A/sekme-temizle.py --kuru   # önce liste
python3 $A/sekme-temizle.py          # kapatır, yedek HTML yolunu basar
```

Kalanlar: her pencerenin aktif sekmesi; `~/.config/genel-temizlik/sekme-koru.txt` içindeki adres parçaları
(her satıra bir parça, `#` yorum); claude.ai, WhatsApp, Zoom, Meet, Gmail, Takvim, localhost. Kapatılanların
tıklanabilir yedeği `~/.config/genel-temizlik/chrome-yedek/`. Listede yarım bir işin sayfası varsa önce koruma
dosyasına ekle. İlk çalıştırmada macOS, Chrome'u yönetmek için Otomasyon izni ister.

## 2. iTerm sekmeleri

```bash
bash $A/iterm-bos-sekme.sh --kuru    # sayar
bash $A/iterm-bos-sekme.sh           # program koşmayan sekmeleri kapatır
```

Boş sekme = tty'sinde kabuk dışında süreç yok. ssh, durmuş iş ya da arka plan süreci varsa boş sayılmaz.
Claude oturumu koşan sekmeye dokunulmaz.

## 3. İndirilenler'deki birebir kopyalar

```bash
bash $A/indirilenler-kopya.sh --kuru
bash $A/indirilenler-kopya.sh
```

`ad (1).pdf` gibi kopyalar yalnız asıl dosyayla bayt bayt aynıysa, ikisi de yerelde ve bağlantı değilse Çöp'e gider.

## 4. Masaüstü

Masaüstündeki her öğeye şu kuralları sırayla uygula:

1. Son 10 günde değiştiyse ya da açıldıysa KALSIN (`stat -f %m`, `mdls -name kMDItemLastUsedDate`).
2. Hasta verisi şüphesi varsa KALSIN, kullanıcıya sayı olarak bildir.
3. Araç ya da kısayolsa KALSIN: `.app`, `.command`, `.applescript`, `.rdp`, takma adlar.
4. Kullanıcının sohbette andığı aktif bir projeye aitse KALSIN.
5. Word kilit dosyası (`~$...`) ve Word kapalıysa Çöp'e (`pgrep -x "Microsoft Word"`).
6. Boş klasörse Çöp'e.
7. Geri kalanı `~/Desktop/Arşiv/Masaüstünden YYYY-AA/` klasörüne taşı. Adı aynı ilk üç kelimeyle başlayan
   üç ya da daha fazla dosya varsa onlara o ortak adla alt klasör aç. Belirsiz kalan her öğe KALSIN.

Taşımadan önce hedefte aynı ad var mı bak (`mv -n` çakışmada sessizce atlar, sonucu doğrula). Yalnız
doğrulanmış taşımayı günlüğe yaz: `~/Desktop/Arşiv/toparlama-YYYYAAGG.log`, her satırda eski yol, sekme
karakteri, yeni yol. Geri almak için: `bash $A/masaustu-geri-al.sh <günlük>`.

## 5. Rapor

Kısa yaz, sonuçla başla. Her ayak için önce ve sonra sayısı, yedek yolları, geri alma komutu, bilerek
bırakılanlar ve nedenleri. Hasta şüphesi olan dosyaların adı yazılmaz.

## Bilinen tuzaklar

- Chrome AppleScript'te `close (every tab of ... whose id is T)` -1719 hatası verir. Doğru biçim:
  `tell window id W to close (first tab whose id is T)` (betik böyle yapar).
- iTerm'de sekme kapatınca liste kayar; kapatma döngüyle yapılır (betik bunu kendisi yapar).
- iCloud'da yalnız bulutta duran klasöre `ls` ya da `find` uygulamak takılabilir.
