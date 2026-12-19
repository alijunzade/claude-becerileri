# Claude Code becerileri: hekimler için Mac paketi

Bu depo, Claude Code (Anthropic'in komut satırı yapay zekâ asistanı) için hazırlanmış 11 beceriyi (skill)
içerir. Günlük akademik ve klinik dışı işlerde (toplantı, yazışma, literatür, yayın öncesi denetim,
afiş, Mac düzeni) kullanılmak üzere yazıldı ve kişisel bilgilerden arındırılarak paylaşıldı.

Hazırlayan: Doç. Dr. Alişan Burak Yaşar. Lisans: MIT (bkz. `LICENSE`).

## Kurulum

1. Claude Code kurulu olmalı: https://docs.claude.com/claude-code
2. Depoyu indirin, istediğiniz beceri klasörlerini `~/.claude/skills/` altına kopyalayın:

   ```bash
   git clone https://github.com/alijunzade/claude-becerileri.git
   mkdir -p ~/.claude/skills
   cp -R claude-becerileri/perplex ~/.claude/skills/        # tek beceri
   cp -R claude-becerileri/*/ ~/.claude/skills/              # hepsi
   ```

3. Claude Code'u yeniden başlatın. Beceriler adlarıyla ya da açıklamalarındaki cümlelerle
   ("maillerime bak", "canlı altyazıyı aç" gibi) kendiliğinden devreye girer.
4. Yardımcı betiği olan becerilerde (aşağıda belirtildi) bir kez `kur.sh` çalıştırın.

Hepsi macOS için yazıldı; çoğu Apple Silicon (M1 ve sonrası) varsayar. Swift araçları için Xcode komut
satırı araçları (`xcode-select --install`), çoğu betik için Homebrew (https://brew.sh) gerekir.

## Beceriler

**1. canli-altyazi.** Zoom'da konuşulan İngilizceyi ekranın altında canlı Türkçe altyazı şeridi olarak
gösterir. Ses yalnız Zoom sürecinden alınır, mikrofon girmez; yazıya döküm yerelde (whisper.cpp) yapılır,
çeviri için yalnız metin Google çeviri servisine gider. **Toplantı dökümü:** konuşmanın tamamı zaman
damgalı olarak (saat, dil, asıl metin, Türkçe) `~/Documents/Zoom-Altyazi/` altına TSV dosyası olarak kaydedilir;
toplantıdan sonra tutanağa çevrilebilir. Gereken: macOS 14.4+, Homebrew. Kurulum: `bash kur.sh`.

**2. whatsapp.** Mac'teki WhatsApp masaüstü uygulamasında adını verdiğiniz sohbeti okur, cevap yazar ve açık
izninizle gönderir. Metni ekran görüntüsünden değil erişilebilirlik ağacından okur; gönderimden önce sohbet
başlığını ve kutudaki metni bayt bayt doğrular. Gereken: WhatsApp masaüstü, Xcode komut satırı araçları,
terminal için Erişilebilirlik ve Ekran Kaydı izni. Kurulum: `bash araclar/kur.sh`. Kendi etiket cümleniz:
`WA_ETIKET` ortam değişkeni.

**3. perplex.** Chrome üzerinden kendi Perplexity hesabınızla soru sorar, doğru projeyi seçer, cevabı ve
atıfları PubMed / Consensus / Scite ile süzerek Türkçe özetler. Kredi yakan modlara izinsiz geçmez;
Perplexity'den gelen "kaç tane" sayılarını alt sınır sayar. Gereken: Chrome'da Claude uzantısı,
`claude --chrome`, Perplexity hesabı.

**4. mub ("muhteşem üçlü baksın").** Önemli bir soruyu üç farklı sağlayıcının üst modeline (Gemini, GPT,
Claude) paralel verir, Claude hakem olarak uzlaşma, ayrışma ve hükümle tek rapor çıkarır. Gereken:
`gemini` CLI, `codex` CLI, `claude` (kendi abonelik girişlerinizle). Başka araç kullanıyorsanız `muboku.sh`
içindeki üç satırı değiştirin.

**5. tsb.** "tsb" yazınca iTerm2'deki bütün pencerelerin sekmelerini tek pencerede toplar. Gereken: iTerm2,
Erişilebilirlik izni.

**6. genel-temizlik.** "genel temizlik" deyince Chrome sekmelerini (yedekleyerek), boş iTerm sekmelerini,
İndirilenler'deki birebir kopyaları ve Masaüstünü toplar. Hiçbir şey kalıcı silinmez; taşınır ya da Çöp'e
gider, Masaüstü taşımaları geri alınabilir. Hasta verisi taşıyabilecek dosyalara dokunmaz. Gereken: Chrome,
iTerm2 (isteğe bağlı).

**7. video-yayin-denetimi.** YouTube/Instagram videonuzu yayından önce hukuk (TCK 190, 84, 125, 216, 226,
5651, KVKK), hekimlik etiği ve sağlık tanıtım mevzuatı, platform kuralları ve bilimsel doğruluk açısından
denetler; zaman damgalı bulgu raporu, kesite alınmayacak aralıklar ve açıklama metni önerisi çıkarır. Bir
denetçi ajanla gelir (`agents/video-denetci.md`, `~/.claude/agents/` altına kopyalayın). Gereken: ffmpeg,
yt-dlp, mlx-whisper ya da openai-whisper. Avukatlık görüşü değildir.

**8. gelen-kutusu.** Bağlı e-posta kutularınızı (Gmail, Microsoft 365, Outlook) tarar, önceliklendirir,
cevap taslağı hazırlar. Hasta yazışmalarını açmaz, yalnız sayar; "yolla" demeden göndermez. Gereken:
claude.ai bağlayıcıları (Gmail, Microsoft 365) ya da eşdeğer MCP sunucuları.

**9. zoom-ders.**
> **Bu beceri yalnız kayda izin veren ve izni ayrıntılı olarak önceden alınmış eğitimleriniz için
> kullanılır. Eğitmenin ve katılımcıların açık onayı olmadan kayıt yapılmaz; kayıtlar paylaşılmaz, yalnız
> kişisel çalışma içindir.**

İzinli bir Zoom eğitimini yalnız Zoom penceresi ve sesiyle kaydeder, her dersi kesip zaman damgalı döküm,
Türkçe altyazı (gömülü) ve özet kitapçığa çevirir. Kayıttan önce izin denetimi adımı zorunludur; hasta,
vaka ya da süpervizyon içerikli toplantılar kaydedilmez. Gereken: macOS 14.4+, Homebrew, ffmpeg,
whisper-cpp. Kurulum: `bash araclar/kur.sh`.

**10. akademik-kaynak-gecidi.** Atıf içeren her akademik metni teslimden önce kaynak kaynak doğrular
(varlık, künye, geri çekilme, iddia uyumu) ve doğrulanamayan atıfla metni teslim etmez. Gereken: PubMed ve
Scite bağlayıcıları (claude.ai), yoksa CrossRef üzerinden web erişimi.

**11. insta-afis.** Instagram carousel, afiş, story ve kapak görsellerini HTML/CSS ile tasarlayıp
Playwright ile keskin PNG'ye basar; Türkçe karakterler kusursuz çıkar, mobil okunabilirlik testi yapar.
Gereken: Node.js, Playwright + Chromium. Kurulum: `bash scripts/kurulum.sh`. **Pakette logo ya da
fotoğraf yoktur;** şablondaki "Kurum Adı", "Dr. Ad Soyad", "AS" ve "ornek.com" yer tutucularının yerine
kendi bilgilerinizi ve logonuzu koyun.

## Kendi bilgilerinizi şu yerlere yazın

| Beceri | Nereye | Ne |
|---|---|---|
| whatsapp | `WA_ETIKET` ortam değişkeni (`~/.zshrc`) | Claude'un gönderdiği mesajın ilk satırı |
| whatsapp | `whatsapp/SKILL.md` sonundaki tablo | Rehberde farklı adla kayıtlı kişiler (isteğe bağlı) |
| perplex | `perplex/SKILL.md` "Projeler" tablosu | Kendi Perplexity proje adlarınız |
| mub | `MUB_GEMINI_MODEL`, `MUB_GPT_MODEL`, `MUB_CLAUDE_MODEL` | Kullanılacak model adları (isteğe bağlı) |
| gelen-kutusu | `gelen-kutusu/SKILL.md` "Kendi bilgilerinizi yazın" tablosu | E-posta adresleriniz, kişiye özel notlar |
| genel-temizlik | `~/.config/genel-temizlik/sekme-koru.txt` | Kapatılmasın istediğiniz sekme adres parçaları |
| video-yayin-denetimi | `DENETIM-OLCUTLERI.md` | Yeni risk türleri, kurumunuzun kuralları |
| zoom-ders | `ZOOM_KAYIT_KLASOR` | Kayıt klasörü (varsayılan `~/Movies/Zoom-Kayit`) |
| insta-afis | `assets/sablon.html`, `references/temalar.md` | Kurum adı, unvan, adres, renkler, logo |

Anahtar, jeton ya da parola hiçbir beceri dosyasına yazılmaz.

## Sorumluluk reddi

- **Hasta verisi bu araçlara girmez.** Hasta ya da danışan adı, dosya numarası, seans notu, telefon, görüntü
  veya ses kaydı Claude'a, Perplexity'ye ya da başka bir yapay zekâ servisine verilmez. Beceriler hasta
  yazışmalarını açmamak üzere yazıldı, ama son sorumluluk kullanıcıdadır (6698 sayılı KVKK, Kişisel Sağlık
  Verileri Hakkında Yönetmelik, hekimlik meslek etiği).
- Bu beceriler kişisel üretkenlik araçlarıdır; tıbbi karar desteği değildir, tanı ya da tedavi önermez.
- `video-yayin-denetimi` çıktısı avukatlık görüşü değildir; mevzuat maddeleri değişebilir, birincil
  kaynaktan doğrulayın.
- `zoom-ders` ve `canli-altyazi` ile toplantı kaydı ya da dökümü almadan önce tüm katılımcıların ve
  düzenleyenin açık onayını alın. Kayıtlar ve dökümler paylaşılmaz.
- Yapay zekâ çıktıları hatalı olabilir; atıf, sayı ve hukuki ifade içeren her çıktıyı kendiniz doğrulayın.
- Yazılım "olduğu gibi" sunulur; kullanımından doğan sonuçlardan yazar sorumlu tutulamaz (MIT lisansı).
