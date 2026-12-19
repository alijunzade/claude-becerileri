# Görsel teknikler: kopyalanabilir CSS

Hiçbiri kütüphane kurulumu gerektirmez. Hepsi Chromium'da (Playwright) test edilmiştir.

## 1. Film grain: en yüksek getirili tek ekleme

Düz dijital zemin ucuz görünür. Grain, basılı bir yüzey hissi verir ve koyu gradient'lerdeki JPEG bantlaşmasını gizler.

```css
.slide { position: relative; overflow: hidden; isolation: isolate; }
.slide::after {
  content: ""; position: absolute; inset: 0; z-index: 2; pointer-events: none;
  opacity: .15; mix-blend-mode: overlay;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 1024 1024' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.5' numOctaves='1' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)'/%3E%3C/svg%3E");
  background-size: 512px 512px;
}
```

**Kritik**: `isolation: isolate` olmadan `mix-blend-mode` kök sayfayla harmanlanır ve grain kaybolur. Koyu zeminlerde `overlay` az etki eder: `.12-.18` bandında dene; açık zeminde `.06-.10` yeter.

`baseFrequency` çözünürlüğe bağlıdır: `deviceScaleFactor: 2` ile render ediyorsan grain yarı yarıya incelir. 2x render için `0.5`, 1x için `0.25` iyi başlangıçlardır.

## 2. Mesh gradient + vignette: derinlik

Tek renk zemin yerine iki uzak köşeden gelen geniş radial gradient, tuvale hacim verir. Vignette gözü merkeze kilitler.

```css
.slide {
  background:
    radial-gradient(1150px 820px at 20% 2%,  #1B3468 0%, rgba(27,52,104,0) 58%),
    radial-gradient(900px 760px at 92% 96%, #3A2A12 0%, rgba(58,42,18,0) 52%),
    #091428;
}
.slide::before {
  content: ""; position: absolute; inset: 0; z-index: 1; pointer-events: none;
  background: radial-gradient(125% 95% at 50% 40%, transparent 42%, rgba(0,0,0,.62) 100%);
}
```

İki gradient'ten biri marka aksanının koyu tonu olsun (örnekte sağ altta altın): zemin fark edilmeden markayla konuşur.

## 3. Aksan renkli gradient metin + glow

Başlığın bir kısmını veya fiyatı öne çıkarmak için:

```css
.vurgu {
  background: linear-gradient(178deg, #F3E2B4 4%, #D2B173 52%, #A8873F 100%);
  -webkit-background-clip: text; background-clip: text; color: transparent;
}
.glow-sarmal { filter: drop-shadow(0 0 26px rgba(210,177,115,.16)); }
```

Glow'u metnin kendisine değil **sarmalayan kutuya** ver; aynı elemana hem `background-clip: text` hem `filter` verirsen Chromium bazı sürümlerde metni kaybeder.

## 4. Taşan geometri: hem derinlik hem kaydırma sinyali

Kenardan taşan büyük bir çember, "devamı var" hissi yaratır. Nokta göstergeleri mobilde fark edilmiyor; kesilmiş görsel çalışan sinyaldir.

```css
.arc {
  position: absolute; right: -250px; top: 50%; transform: translateY(-50%);
  width: 760px; height: 760px; border-radius: 50%;
  border: 1.5px solid rgba(210,177,115,.16); z-index: 1; pointer-events: none;
}
.arc::before { content: ""; position: absolute; inset: 96px; border: 1px solid rgba(210,177,115,.10); border-radius: 50%; }
```

Yanına açık bir "Kaydır →" işareti koy: **yalnızca kapak slaytında**.

## 5. İnce çerçeve + köşe vurgusu

Editoryal, kurumsal bir çerçeveleme:

```css
.frame { position: absolute; inset: 30px; border: 1px solid rgba(210,177,115,.20); z-index: 3; pointer-events: none; }
.frame::before, .frame::after { content: ""; position: absolute; width: 52px; height: 52px; border: 0 solid var(--gold); }
.frame::before { top: -1px; left: -1px; border-top-width: 2px; border-left-width: 2px; }
.frame::after { bottom: -1px; right: -1px; border-bottom-width: 2px; border-right-width: 2px; }
```

## 6. Halftone şerit (opsiyonel, güçlü aksan)

Matbaa tram noktası hissi. Editoryal karakter katar ama dikkatli kullan: abartılırsa gürültü olur.

```css
.halftone {
  height: 64px;
  background:
    radial-gradient(closest-side, #C9A227, transparent) 0 0 / 9px 9px space,
    linear-gradient(90deg, #000, #fff);
  background-blend-mode: multiply;
  filter: contrast(14);
  opacity: .55;
  mask-image: linear-gradient(90deg, #000 60%, transparent);
}
```

## Playwright tuzakları

1. **Fontları bekle**: screenshot'tan önce `await page.evaluate(() => document.fonts.ready)`: yoksa serif font yüklenmeden çekilir, düzen kayar.
2. **`backdrop-filter` kullanma**: headless'ta yavaş ve tutarsız. Yukarıdaki tekniklerin hiçbiri buna ihtiyaç duymaz.
3. **`deviceScaleFactor: 2`**: metin keskinliği için iyi, ama grain ve desen frekanslarını buna göre ayarla.
4. **Element screenshot**: sayfa screenshot'ı yerine `element.screenshot()` kullan: her slaytı ayrı almak, tek dosyada beş slayt tutmayı mümkün kılar.
5. **`mix-blend-mode` + `isolation`**: bkz. madde 1.

## Ne zaman AI görsel üretimi eklemeli

Metni asla AI'ya bastırma. Ama şunlar için değerlidir:
- Soyut arka plan dokusu (üstüne CSS ile metin bas)
- İllüstrasyon veya konsept görseli (bir köşeye yerleştir)
- Ürün mockup'ı

Üretilen görseli base64 olarak HTML'e göm ki dosya tek parça kalsın:
```bash
python3 -c "import base64,sys; print(base64.b64encode(open('gorsel.jpg','rb').read()).decode())" | head -c 100
```
