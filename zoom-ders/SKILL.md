---
name: zoom-ders
description: Kayda izin verilmiş ve izni önceden ayrıntılı alınmış bir Zoom eğitimini (masterclass, kurs, webinar) kişisel çalışma için kaydedip her dersi Türkçe altyazılı video ve özet kitapçığa çevirir. "zoom kaydı", "dersi kaydet", "eğitim başlıyor kaydet", "ders başladı", "ders bitti hazırla", "altyazılı video" dendiğinde kullanılır. Kayda başlamadan önce izin denetimi zorunludur.
---

# Zoom dersi: kayıt, altyazılı video ve kitapçık

> **UYARI: Bu beceri yalnız kayda izin veren ve izni ayrıntılı olarak önceden alınmış eğitimleriniz için
> kullanılır. Eğitmenin ve katılımcıların açık onayı olmadan kayıt yapılmaz; kayıtlar paylaşılmaz, yalnız
> kişisel çalışma içindir.**
>
> Hasta görüşmesi, vaka tartışması, süpervizyon ya da klinik içerikli toplantı bu araçla **kaydedilmez**.

Araçlar: `A=~/.claude/skills/zoom-ders/araclar`. İlk kurulum (bir kez): `bash $A/kur.sh`.

## 0. İzin kapısı (kayıttan önce, atlanmaz)

Kaydı başlatmadan önce kullanıcıya şu soruları sor ve hepsine açık "evet" almadan kayda geçme:

1. Eğitmen (ve düzenleyen kurum) bu eğitimin kaydedilmesine **yazılı ya da açık sözlü** izin verdi mi?
2. Katılımcılar kaydın yapıldığından haberdar mı ve itiraz eden var mı? (Zoom'un kendi kayıt bildirimi bunun yerine geçmez.)
3. Kayıt yalnız kişisel çalışma için mi kullanılacak, kimseyle paylaşılmayacak mı?
4. Eğitimde hasta, vaka ya da katılımcıların kişisel bilgisi konuşulacak mı? (Evetse kayıt yapılmaz.)

İzin alınmadıysa kayıt yapma; bunun yerine kullanıcıya not almasında yardım et. İzin bilgisini
(kimden, ne zaman, hangi kapsamda) proje klasöründeki `IZIN.md` dosyasına tek satırla yaz.

## Akış

1. **Kayıt:** iTerm ya da Terminal'de `$A/zoom-kayit.sh` (toplantı penceresini bekler) ya da
   `$A/zoom-kayit.sh --hemen`. ScreenCaptureKit ile yalnız Zoom penceresi ve sesi kaydedilir, host
   izni gerektirmez, Mac'i kilitlemez. 15 dakikalık parçalar `~/Movies/Zoom-Kayit/` altına yazılır.
   Ders öncesi 10 saniyelik bir deneme kaydı alıp sesin geldiğini doğrula.
2. **Ses ayrıca (önerilir):** Zoom sesi yankı giderme aygıtından çalınca görüntü kaydı sesi hiç almayabilir.
   İkinci pencerede `caffeinate -i $A/zoomses-nobet.sh` (Core Audio süreç musluğu, macOS 14.4+) ve
   `$A/ses-sikistir.sh` (CAF'ı m4a yapar). İlk 2 dakikada ilk parçayı `ffprobe` ile yokla; ses izi yoksa
   mikrofon yedeği aç. İsteğe bağlı bekçi: `$A/kayit-bekci.sh` (10 dakikada bir yoklar).
3. **Ders başı/sonu:** kullanıcı "başladı" / "bitti" der, saat not edilir.
4. **Hazırla:** proje klasöründe `$A/ders-hazirla.sh <kod> <bas> <bit> <parçalar...>` → kesilmiş video, ses,
   20 saniyede bir kare, kaynak dilde zaman damgalı srt.
5. **Çeviri ve kitapçık:** Türkçe srt (blok sayısı ve zaman damgaları kaynakla birebir; betikle doğrula) ve
   ders özeti kitapçığı (kareler + döküm üzerinden). Çok uzun derslerde bu ikisi paralel alt ajanlara verilebilir.
6. **Gömülü altyazı:** `$A/altyazi-gom.sh <video> <tr.srt> <cikti.mp4>`. Teslimden önce bir kare çıkarıp
   altyazının göründüğüne bak.

## Kapılar

- Drive ve telefon oynatıcıları MP4 içindeki yumuşak altyazı izini göstermez; izlenecek sürüm gömülü olandır.
- `ffmpeg` her zaman `-nostdin` ile; yoksa arka planda asılı kalır.
- Whisper dili dersin diline göre (`DIL=en`). Çalışma odası (breakout) ya da uzun sessizlik bölümlerinde
  Whisper tekrar döngüsüne girebilir ("Thank you" vb.); o bloklar işaretlenir, çevrilmez.
- **Katılımcı adı kitapçığa ve altyazıya yazılmaz.** Uydurma atıf yok.
- Kayıt boşluğu varsa kitapçığa "Kayıtta yok" notu, süresiyle.
- Kayıt sürerken `zoomkayit` yeniden derlenmez; `zoom-kayit.sh --help | head` gibi boru kullanma (kaydı öldürür).
- Paylaşım bağlantısı açılmaz; kayıt, altyazılı video ve kitapçık kişisel çalışma içindir. Eğitimin malzemesi
  (slayt, kitapçık içeriği) eğitmenin eseridir; çoğaltılmaz, dağıtılmaz.
