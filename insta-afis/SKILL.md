---
name: insta-afis
description: Instagram carousel, afiş, duyuru görseli, kapak ve story üretir; HTML/CSS ile tasarlayıp Playwright ile keskin PNG'ye render ederek, metinleri mobilde okunacak boyutta tutarak. Kullanıcı "afiş yap", "carousel hazırla", "Instagram görseli", "duyuru görseli", "eğitim/kurs/webinar afişi", "story görseli", "kapak tasarla", "post tasarımı", "slayt seti", "tanıtım görseli" dediğinde ya da bir etkinlik/ürün/eğitim için sosyal medyada paylaşılacak görsel istediğinde, beceriyi ismen anmasa bile, bu beceriyi kullan. Türkçe metinli görsellerde özellikle değerli, çünkü AI görsel üreticileri Türkçe yazıyı bozar; bu hat yazıyı piksel piksel doğru basar. Also trigger for Instagram carousel design, social media graphics, poster design, event flyer, announcement graphic, promotional image, slide set for social.
---

# Instagram Afiş ve Carousel Üretimi

## Neden bu yol

Sosyal medya görselinde iki şey aynı anda doğru olmak zorunda: **yazı kusursuz** ve **tasarım tutarlı**. AI görsel üreticileri (Higgsfield, Midjourney vb.) ikincisinde iyi, birincisinde felakettir: özellikle Türkçe'de "ğ", "ş", "İ" harflerini bozar, kelimeleri uydurur. Canva gibi araçlar ise elle çalışmayı gerektirir, tekrarlanamaz.

Bu beceri üçüncü yolu kullanır: **HTML/CSS ile tasarla, Playwright/Chromium ile PNG'ye bas.** Yazı tarayıcının metin motorundan geçtiği için harfler kusursuz çıkar, tasarım CSS olduğu için tekrarlanabilir ve saniyeler içinde revize edilir. Beş slaytlık bir seti tek dosyada tutar, tek komutla yeniden üretirsin.

AI görsel üretimi bu hattın yerine geçmez, **içine girer**: arka plan dokusu veya illüstrasyon gerekiyorsa onu üret, metni yine CSS ile üstüne bas.

## İş akışı

### 1. Önce sistemi ilan et, sonra tasarla

Tasarıma başlamadan önce şu dördünü yazılı olarak belirle: bu, çıktının "AI slop" gibi görünmesini engelleyen en etkili tek adımdır:

1. **Tip ölçeği**: başlık / madde / açıklama / dipnot kaç px? (bkz. `references/tipografi.md`)
2. **Zemin ve aksan**: en fazla 2 zemin tonu + **tek** aksan renk. Aksan tüm slaytlarda aynı olmalı ve alanın ~%10'unu geçmemeli.
3. **Ritim**: tüm slaytlarda aynı dış boşluk (1080px tuvalde 60-72px), aynı üst bant (marka satırı), aynı alt bant (bilgi + sayfa no).
4. **Slayt tipleri**: her slaytın işlevi ne? (kapak / kazanım / program / kanıt / katılım)

Bunu kullanıcıya tek paragraf olarak söyle, sonra kod yaz. Sisteme sonradan karar vermek, slaytlar arasında tutarsızlık üretir.

### 2. İçeriği slayt tiplerine göre yerleştir

Beş slaytlık bir set için işe yarayan iskelet:

| # | Tip | İşlevi |
|---|---|---|
| 1 | **Kapak / kanca** | Konuyu söyler, sonucu saklar. Tarih-saat-yer künyesi burada. Kaydırma sinyali burada. |
| 2 | **Kazanım** | "Sonunda elinizde ne olacak?": Instagram kaydırmayanlara carousel'i 2. slayttan yeniden gösterdiği için bu slayt **tek başına ayakta durmalı**: üst bantta etkinlik adı + tarih olsun. |
| 3-4 | **Program / içerik** | Detay. Her madde tek satır başlık + tek satır açıklama. |
| 5 | **Katılım / CTA** | Tarih, saat, format, ücret, ayrıcalıklar, kimler için, kayıt yolu. |

Daha uzun setlerde araya **kanıt** (sayı, referans, önce-sonra) ve **itiraz karşılama** slaytları girer. Beşten fazla slayt planlıyorsan her birinin ayrı bir işi olduğundan emin ol: dolgu slayt seti zayıflatır.

### 3. Şablonu kopyala ve doldur

Şablondaki "Kurum Adı", "Dr. Ad Soyad", "AS" (monogram) ve "ornek.com" yer tutuculardır; kendi kurum adınızı, unvanınızı ve adresinizi yazın. Logonuz varsa `references/temalar.md` içindeki yönteme göre ekleyin (pakette logo ya da fotoğraf yoktur).

`assets/sablon.html` çalışan, kalibre edilmiş bir beş slaytlık settir: mesh gradient zemin, film grain, vignette, taşan ark, marka bandı, üç farklı gövde düzeni (kapak / liste / künye). Çalışma dizinine kopyala, içeriği değiştir.

Renkleri ve fontu değiştirmek için `references/temalar.md`'ye bak: hazır temalar ve yeni tema kurma yöntemi orada.

### 4. Fontları kur (bir kez)

Sistemde iyi bir Türkçe font olmayabilir; Google Fonts'a doğrudan HTTP erişimi çoğu ortamda kapalıdır ama **npm üzerinden açıktır**:

```bash
npm i @fontsource-variable/inter @fontsource-variable/source-serif-4
```

`latin-ext` alt kümesi Türkçe karakterleri içerir: dosya adında `latin-ext` geçen woff2'yi kullan, düz `latin` olanı değil, yoksa "ğ" ve "ş" düşer. Şablon bu yolları zaten referans alır.

Font tercihi için: başlıkta yüksek kontrastlı bir serif + gövdede nötr bir sans, "zanaat ve otorite" hissi verir ve AI-tekdüzeliğinden ayrışır. İkiden fazla font ailesi kullanma.

### 5. Render et ve kontrol et

```bash
node assets/render.js
```

Bu script beş slaytı `out/` altına 2160×2160 PNG olarak basar ve iki kontrolü otomatik yapar:
- **Taşma tespiti**: bir kutunun içeriği kutudan taşıyorsa uyarır (`bad: [...]`).
- **Boş alan ölçümü**: gövdede ne kadar kullanılmamış dikey alan kaldığını söyler (`free`). 300px üstü genelde "içerik az ya da font küçük" demektir.

Script ayrıca **feed testi** üretir: her slaytı 350px'e küçültüp yan yana dizer. Bu kritik: Instagram akışında görsel telefonda yaklaşık bu boyutta görünür. `out/feed-test.png`'ye bak: okuyamadığın her şeyi büyüt.

### 6. Gözle bak, sonra teslim et

Render edilen PNG'leri gerçekten aç ve incele: taşma scripti yakalamayan hizalama sorunlarını, çakışan öğeleri, rahatsız edici boşlukları ancak göz yakalar. Özellikle şunlara bak:
- Mutlak konumlu öğeler (kaydırma oku, sayfa numarası) birbirinin üstüne binmiş mi?
- Başlık satır kırılmaları mantıklı mı? (`text-wrap: balance` çoğunu düzeltir)
- Alt/üst boşluklar slaytlar arasında tutarlı mı?

Sonra dosyaları numaralandırarak teslim et: `01-kapak.png`, `02-...`: kullanıcı yükleme sırasını böyle bilir.

## Kaçınılması gerekenler

Bu liste, çıktıyı anında "AI ile yapılmış" gösteren kalıplardır:

- **Agresif gradient**: mor-pembe geçişler, gökkuşağı. Zemin gradient'i neredeyse fark edilmez olmalı: sadece derinlik için.
- **Emoji madde işareti**: 🚀 ✅ 💡 ile başlayan maddeler. Bunun yerine ince altın çizgi, numara veya nokta.
- **Yuvarlak köşeli, sol kenarlıklı kart yığını**: her maddeyi bir karta koymak. Tipografi zaten hiyerarşi kuruyor.
- **Gerçek görsel yerine SVG siluet**: içi boş insan figürleri, jenerik ikon setleri.
- **Her slaytta kaydırma oku**: yalnızca kapakta olmalı, tekrarı gürültüdür.
- **Merkeze hizalı uzun metin**: 3 satırdan uzun her blok sola hizalı olmalı.

## Sık gereken varyasyonlar

- **Story (9:16)**: `.slide` boyutunu `1080×1920` yap, dikey boşluğu artır, içerik miktarını yarıya indir. Story'de metin daha az, punto daha büyük olmalı.
- **Dikey feed postu (4:5)**: `1080×1350`. Instagram akışında kareden daha çok yer kaplar; kapak slaytı için tercih edilebilir.
- **Hatırlatma serisi**: aynı şablondan "Son 3 gün", "Yarın", "Bugün 20:00" varyantları üret: sadece kapak slaytının kanca metnini değiştir.
- **Eğitmen/konuşmacı fotoğrafı**: kapakta yuvarlak bir alana yerleştir. Yüz içeren görseller ölçülebilir biçimde daha fazla dikkat çeker: fotoğraf varsa monogram yerine mutlaka onu kullan. Fotoğrafı base64 olarak göm (`<img src="data:image/jpeg;base64,...">`) ki HTML tek dosya kalsın.

## Referanslar

- `references/tipografi.md`: punto ölçekleri, mobil okunabilirlik eşikleri, güvenli alanlar, kontrast kuralları. **Yeni bir set tasarlarken mutlaka oku.**
- `references/gorsel-teknikler.md`: grain, mesh gradient, vignette, halftone, altın gradient metin: kopyalanabilir CSS ve Playwright tuzakları.
- `references/temalar.md`: hazır tema paletleri ve yeni tema kurma yöntemi.

Metin tarafı (kanca cümlesi, açıklama, hashtag, story metni) için `sosyal-medya-metni` becerisi varsa onu da kullan; görsel ile metnin kancası aynı olmalı.
