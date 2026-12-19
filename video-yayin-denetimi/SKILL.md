---
name: video-yayin-denetimi
description: Hekimin kendi YouTube, Instagram ya da başka platformdaki videosunu yayından önce hukuk (TCK 190 özendirme, 84, 125, 5651, KVKK), hekimlik etiği ve sağlık tanıtım mevzuatı, platform kuralları ve bilimsel doğruluk açısından denetler; zaman damgalı bulgu raporu, kesit (reels/shorts) yasak aralıkları, açıklama ve sesli uyarı metni çıkarır. "videomu denetle", "yayın öncesi denetim", "bu videoyu hukuken/etik incele", "reels'e uygun mu", "youtube videomu kontrol et" dendiğinde ya da kullanıcı yayınlanacak bir video (dosya, Drive, YouTube linki, transkript) verdiğinde kullanılır.
---

# Video yayın öncesi denetim

Parçalar (bu klasörde):
- Ölçütler (kural kitabı): `DENETIM-OLCUTLERI.md`
- Deşifre: `araclar/desifre.sh <dosya|youtube|drive> <video-adi>` (ses çıkarır, Whisper ile `[dk:sn]` satırlı
  `transkript.txt` yazar; çıktı `~/Video-Denetim/<tarih>_<ad>/`)
- Denetçi ajan: `agents/video-denetci.md`. Kurulumda bu dosyayı `~/.claude/agents/` altına kopyalayın
  (`cp ~/.claude/skills/video-yayin-denetimi/agents/video-denetci.md ~/.claude/agents/`).

## Adımlar

1. **Kaynağı al.** Dosya yolu, Drive linki, YouTube (liste dışı da olur) linki ya da hazır transkript.
2. **Deşifre et.** `desifre.sh` koş; 30 dakikalık video Mac'te birkaç dakika sürer, arka planda koştur.
   Drive dosyası paylaşıma kapalıysa kullanıcıdan "bağlantıya sahip herkes" izni ya da yerel dosya iste.
3. **Denetle.** `video-denetci` ajanını çağır; brife video klasörünü, transkript yolunu, video adını,
   konuşmacıların unvanlarını (ör. "psikiyatrist", "psikolog", "konuk"), varsa kullanıcının özel kaygısını yaz.
   Ajan `denetim-raporu.md` yazar. Ajan kurulmamışsa aynı yönergeyi bu oturumda kendin uygula.
4. **Kontrol et.** Raporu oku. KIRMIZI bulguların zaman damgasında transkripti kendin aç, alıntının doğru
   olduğunu gör. Sayıları (kaç KIRMIZI/SARI) tablodan say, ajanın sayısına güvenme. Hukuki belirsizlikte
   ikinci bir model ya da avukat görüşü öner.
5. **Raporla.** Kısa özet: genel düzey, KIRMIZI bulgular (zaman + çözüm), rapor yolu. Kurgu yapan kişiye
   gidecekse uygulanabilir dil kullan: "07:42'den sonraki cümleyi kes", uzun hukuki gerekçe yok.
6. **Öğren.** Yeni risk türü çıktıysa `DENETIM-OLCUTLERI.md`'ye tarih ve video adıyla ekle.

## Kaynak kartı (isteğe bağlı)

Videoda bir araştırmaya atıf yapılıyorsa kurguya metin listesi yerine hazır kart görseli vermek işi kolaylaştırır:
koyu zemin, "KAYNAK" başlığı, kısa başlık, tam künye ve DOI; saydam PNG. Künyeler önce PubMed/CrossRef ile doğrulanır
(`akademik-kaynak-gecidi` becerisi).

## Sınırlar

- Kurgu dosyasına ve yayın hesabına dokunulmaz; yayın kararı kullanıcınındır.
- Olgu anlatımı varsa tanınabilir ayrıntı rapora yazılmaz (hasta verisi sınırı). Hasta görüntüsü, sesi ya da
  kimliği açan bilgi içeren video bu araca hiç verilmemelidir.
- Bu bir avukatlık görüşü değildir; KIRMIZI ve hukuki belirsizlikte avukata okutma önerilir.
- Mevzuat maddeleri değişebilir; ölçüt dosyasındaki dayanakları yayından önce birincil kaynaktan doğrulayın.
