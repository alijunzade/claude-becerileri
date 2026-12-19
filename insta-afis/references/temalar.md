# Temalar

Şablondaki `:root` değişkenlerini ve `.slide` zemin gradient'ini değiştirerek tema kurarsın. Fontlar `@font-face` bloğunda.

## Tema kurma yöntemi

Bir tema dört karardan ibarettir:

1. **Zemin**: bir taban rengi + iki geniş radial gradient (biri soğuk, biri aksan tonunda sıcak)
2. **Aksan**: tek renk. Tüm slaytlarda aynı, alanın ~%10'unu geçmez
3. **Metin**: birincil (kırık beyaz veya koyu gri) + ikincil (zemine göre 4,5:1 üstü)
4. **Font çifti**: başlıkta serif, gövdede sans: ya da tersi, ama ikiden fazla aile kullanma

## Hazır temalar

### Akademik gece

Koyu lacivert + altın. Kurumsal ciddiyet, akademik yayın estetiği. Sağlık, hukuk, eğitim, danışmanlık markaları için uygun.

```css
:root{
  --gold:#D2B173;        /* aksan */
  --gold-deep:#A8873F;   /* aksanın koyusu, sayfa no vb. */
  --paper:#F6F3EC;       /* birincil metin */
  --muted:#AFC0D4;       /* ikincil metin */
}
.slide{
  background:
    radial-gradient(1150px 820px at 20% 2%,  #1B3468 0%, rgba(27,52,104,0) 58%),
    radial-gradient(900px 760px at 92% 96%, #3A2A12 0%, rgba(58,42,18,0) 52%),
    #091428;
}
```
Fontlar: Source Serif 4 (başlık) + Inter (gövde).

### Kağıt (açık zemin)

Krem zemin + koyu mürekkep. Basılı dergi hissi; alıntı, manifesto, uzun metin ağırlıklı setlerde iyi.

```css
:root{ --gold:#8A5A2B; --gold-deep:#6B441F; --paper:#1A1712; --muted:#5C5449; }
.slide{
  background:
    radial-gradient(1100px 800px at 15% 0%, #FBF7EE 0%, rgba(251,247,238,0) 60%),
    #F3EEE2;
}
```
Grain opaklığını `.06`'ya düşür, vignette'i `rgba(0,0,0,.18)`'e indir.

### Klinik (nötr, soğuk)

Koyu gri-mavi + tek soğuk aksan. Teknik içerik, veri, yazılım.

```css
:root{ --gold:#4FA8C7; --gold-deep:#2E7290; --paper:#F2F5F7; --muted:#9AAAB6; }
.slide{
  background:
    radial-gradient(1100px 800px at 25% 5%, #1D3340 0%, rgba(29,51,64,0) 60%),
    #0E1A21;
}
```

## Marka rengi verildiğinde ne yapmalı

Kullanıcı tek bir marka rengi verdiyse (örneğin `#C0392B`):

1. Aksan = o renk.
2. Zeminin taban rengi = aynı rengin çok koyu, doygunluğu düşürülmüş hâli (HSL'de L'yi %8-12'ye, S'yi yarıya indir).
3. İkinci gradient = aksanın koyu tonu, sağ alt köşeye.
4. İkincil metin = zeminin ton ailesinden açık bir gri (tamamen nötr gri yerine zeminin tonunu taşıyan gri daha uyumlu durur).

Kontrastı mutlaka sağla: ikincil metin/zemin ≥ 4,5:1.

## Logo kullanımı

Logo varsa marka bandındaki geçici amblemin yerine koy; tuvalin **%15'ini geçmesin**. Logo yoksa şablondaki tipografik bant (harf aralığı açılmış büyük harfli kurum adı + ince amblem) yeterlidir ve çoğu zaman kötü basılmış bir logodan daha iyi durur.
