# Tipografi, okunabilirlik ve güvenli alan

Bu dosyadaki sayılar 1080×1080 tuval içindir. Başka boyutta çalışıyorsan oranla.

## Neden punto bu kadar kritik

Instagram akışında 1080px'lik bir görsel telefonda yaklaşık **350-393 CSS px** genişlikte render edilir. Yani tuvaldeki her şey **3,09 kata kadar küçülür**.

Bunun pratik sonucu: tuvalde 27px yazdığın bir açıklama, kullanıcının telefonunda **~9px** olarak görünür. Okunmaz. Tasarımı 1080px'de büyük ekranda değerlendirmek bu yüzden yanıltıcıdır: her zaman küçültülmüş hâline bak.

## Punto tablosu

| Öğe | Minimum | Rahat | Notlar |
|---|---|---|---|
| Kapak başlığı | 72px | 88-110px | 3 satırı geçmesin |
| Slayt başlığı (h2) | 52px | 58-66px | 2 satır ideal |
| Liste maddesi | 36px | 40-44px | Telefonda ~13px'e denk gelir |
| Madde altı açıklama | 26px | 27-30px | Bunun altına inme |
| Kanca / spot cümle | 30px | 34-38px | |
| Künye, tarih, ücret | 22px | 24-42px | Fiyat büyük olabilir |
| Marka bandı, dipnot | 17px | 18-21px | Mutlak alt sınır 17px |

**Sağlama**: en küçük metnini 3,09'a böl. Sonuç 5px'in altındaysa o metin dekoratiftir, bilgi taşıyamaz.

## Kaç kelime sığar

- Kapak kancası: **10 kelimeyi geçme**. Türkçe sondan eklemeli olduğu için kelime başına ~1,4 kat karakter düşer; kancayı **55-65 karakter** bandında tut.
- Bir slaytta toplam **25 kelimeyi** geçmemeye çalış (başlık hariç). Fazlası tamamlanma oranını düşürür.
- Liste maddesi: tek satırda bitmeli. İki satıra taşıyorsa ya kısalt ya da açıklamaya böl.
- Beş maddeli bir liste + iki satırlık başlık, 1080px'de 40/27px punto ile rahat sığar. Altı madde sıkışır.

## Kontrast

WCAG'ın "büyük metin" eşiği 24 CSS px'tir; tuvalde bu **74px** eder.

- **74px ve üstü** metin: zemine karşı en az **3:1** kontrast
- **74px altı** metin: en az **4,5:1**

Koyu zeminde açık gri kullanırken dikkat: `#888` üzerine koyu lacivert 3,5:1 verir ve gövde metni için yetersizdir. Denenmiş güvenli kombinasyon: zemin `#091428`, ikincil metin `#AFC0D4` (~7,6:1), birincil metin `#F6F3EC`.

## Güvenli alanlar

- **Dış boşluk**: 60-72px. Tüm slaytlarda aynı olmalı: değişen boşluk göze anında çarpar.
- **Instagram arayüz örtmesi**: feed'de kare görselin kenarları kırpılmaz, ama **story'de** üstten ~250px ve alttan ~250px arayüz öğeleriyle örtülebilir. Story tasarlarken kritik metni ortadaki 1080×1420 alana sığdır.
- **Profil ızgarası**: profil sayfasında kare görseller kırpılmaz, ancak 4:5 dikey postlar **kareye kırpılır**: 1080×1350 tasarlıyorsan başlığın üst ve alt 135px'e taşmadığından emin ol.

## Satır kırılması

Türkçe uzun bileşik kelimeler ("değerlendirilmesi", "yükseköğretim") başlıkları çirkin kırar. Üç araç:

1. `text-wrap: balance`: satırları eşit uzunluğa dağıtır, Chromium'da native çalışır. Başlıklarda varsayılan olarak kullan.
2. Manuel `<br>`: tam kontrol istediğinde. Kapak başlığında genelde bu daha iyidir.
3. `hyphens: none`: istenmeyen tirelemeyi kapatır.

## Hiyerarşi kuralı

Bir slaytta gözün gideceği **tek bir** birincil öğe olmalı. İki şey aynı anda bağırıyorsa (büyük başlık + büyük fiyat) biri kazanmalı. Pratikte: aksan rengi tek bir öğeye ver, gerisi beyaz/gri tonlarında kalsın.
