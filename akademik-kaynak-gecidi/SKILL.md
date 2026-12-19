---
name: akademik-kaynak-gecidi
description: >-
  Akademik çıktılar için ZORUNLU kaynak doğrulama geçidi (rutin).
  Atıf veya kaynakça içeren HERHANGİ bir akademik teslimat (makale, manuscript,
  tez, TÜBİTAK proje önerisi, hakemlik raporu, etik kurul dosyası, poster,
  sunum, literatür özeti) tamamlanmadan önce bu beceri OTOMATİK çalıştırılır;
  kullanıcının istemesi gerekmez. Ayrıca kullanıcı "kaynakları doğrula",
  "kaynak geçidi", "referans kontrolü", "künye kontrolü", "uydurma kaynak",
  "atıfları kontrol et", "citation check", "verify references" dediğinde de
  tetiklenir. Her atıf tek tek PubMed / Scite / CrossRef üzerinden doğrulanır;
  doğrulanamayan atıf içeren metin teslim edilmez. Also trigger for: reference
  verification gate, fabricated citation audit, bibliography validation before
  submission.
---

# Akademik Kaynak Doğrulama Geçidi

## Neden var

Yapay zekâ destekli yazımda "uydurma kaynak" riskine karşı kalıcı rutindir.
Hedef: sizin adınızla çıkan hiçbir akademik metinde var olmayan, künyesi
bozuk, geri çekilmiş veya iddiayı desteklemeyen bir kaynak bulunmaması.
Bu geçit bir öneri değil, teslimatın parçasıdır ve atlanamaz.

## Ne zaman çalışır

1. **Otomatik (rutin):** Atıf ya da kaynakça içeren herhangi bir akademik
   çıktı (docx, pdf, tex, md, pptx) teslim edilmeden önce, son adım olarak.
   Kullanıcı istemese de çalıştırılır; çalıştırılmadan "hazır" denmez.
2. **Manuel:** Kullanıcı mevcut bir metnin kaynaklarını kontrol ettirmek
   istediğinde.
3. Ortamda `verify-refs` becerisi varsa denetim adımında ondan yararlanılır;
   bu beceri onun üzerine iddia-uyum kontrolü ve teslim engeli ekler.

## Protokol

### 1. Atıf envanteri
Metindeki TÜM metin içi atıfları ve kaynakça girişlerini çıkar. Her atıfı
desteklediği cümleyle eşleştir (atıf → iddia tablosu). Kaynakçada olup
metinde kullanılmayan ve metinde olup kaynakçada olmayan girişleri ayrıca
listele.

### 2. Tek tek doğrulama
Her atıf AYRI AYRI doğrulanır; toplu "hepsi makul görünüyor" değerlendirmesi
geçersizdir. Araç önceliği:

1. **PubMed MCP**: `lookup_article_by_citation` veya `search_articles`
   (başlık + ilk yazar). PMID/DOI eşleşmesi ara.
2. **Scite MCP**: `search_literature` (tercihen `dois` parametresiyle).
   `editorialNotices` alanından retraction/correction kontrolü ZORUNLU.
3. **CrossRef**: WebFetch ile `https://api.crossref.org/works/{doi}` veya
   başlık sorgusu (`query.bibliographic`).
4. **Son çare:** Chrome/WebFetch ile `https://doi.org/{doi}` ve derginin
   kendi sayfası.

Her atıf için dört kontrol:

- **a. Varlık:** Makale gerçekten var mı?
- **b. Künye:** Yazar sırası, yıl, dergi, cilt/sayı/sayfa, DOI birebir
  doğru mu? "Yaklaşık doğru" yetmez; tek harf farkı bile KÜNYE HATASI'dır.
- **c. Retraction/correction:** Scite editorialNotices + PubMed retraction
  notice taraması.
- **d. İddia uyumu:** Metindeki cümle, makalenin bulgusuyla YÖN ve GÜÇ
  olarak uyumlu mu? Abstract (gerekirse Scite tam metin alıntıları) ile
  karşılaştır. Gözlemsel çalışmaya "kanıtladı" yazılmışsa uyumsuzdur.

### 3. Etiketleme
Her atıf tam olarak bir etiket alır:

- `DOĞRULANDI`
- `KÜNYE HATASI` (makale var, künye bozuk)
- `BULUNAMADI` (hiçbir kaynakta eşleşme yok)
- `İDDİA UYUMSUZ` (makale var, metindeki cümleyi desteklemiyor)
- Ek bayrak: `GERİ ÇEKİLMİŞ` (retraction): otomatik teslim engeli.

### 4. Aksiyon
- **KÜNYE HATASI** → doğru künyeyle düzelt, kaynağı belirt.
- **BULUNAMADI** → atıfı sil. Cümleyi kaynaksız bırakma: ya doğrulanmış
  başka bir kaynak bul ya da cümleyi çıkar/yumuşat. ASLA tahminle künye
  tamamlama, ASLA benzer bir makaleyi "muhtemelen buydu" diye yerine koyma.
- **İDDİA UYUMSUZ** → cümleyi kaynağın kendi diliyle yeniden yaz
  ("ilişkili bulundu" / "azalttığı gösterildi" / "kanıt düzeyi orta").
- **GERİ ÇEKİLMİŞ** → kaynağı ve dayandığı cümleyi kaldır, kullanıcıya
  açıkça bildir.
- Belirsiz kalan (ör. tek kaynakta bulunan, erişilemeyen) atıflar
  "doğrulanamadı" olarak açıkça raporlanır; sessizce DOĞRULANDI sayılmaz.

### 5. Rapor
Teslimatla birlikte kısa doğrulama raporu ver (tablo):
atıf no, künye, etiket, yapılan işlem, doğrulama kaynağı (PMID/DOI linki).
Özet satırı: toplam / doğrulanan / düzeltilen / çıkarılan / doğrulanamayan.
Mümkünse raporu `qc/reference_audit.md` olarak dosyaya da yaz.

### 6. Teslim kuralı
`DOĞRULANDI` dışında etiket taşıyan atıf içeren metin TESLİM EDİLMEZ.
Düzeltilemeyen durumda ilgili cümle çıkarılır ve kullanıcıya bildirilir.
Eksik ama doğru bir metin, tam ama tek yanlış künyeli bir metinden her
zaman iyidir.

## Yasaklar

- Kaynak uydurmak, künyeyi hafızadan/tahminle tamamlamak.
- Doğrulama araçları çalıştırılmadan "kaynaklar kontrol edildi" demek.
- "Eğitim verimde tanıdık geliyor" gerekçesiyle aramayı atlamak; tanıdıklık
  doğruluk değildir, her künye araçla teyit edilir.
- Rate limit veya araç hatasında geçidi sessizce atlamak. Araç çalışmıyorsa
  bekle/alternatif araca geç; hiçbiri çalışmıyorsa kullanıcıya "geçit
  tamamlanamadı, şu atıflar doğrulanamadı" diye açıkça bildir ve teslimatı
  taslak olarak işaretle.

## Uygulama notları

- Çok atıflı metinlerde (20+) atıfları alt-ajanlara paylaştırarak paralel
  doğrula; ama her atıfın sonucu tabloda tek tek görünür.
- Consensus/Scite'tan yeni derlenen içerikte de geçit atlanmaz: aracın
  döndürdüğü künye bile metne aktarılırken bozulabilir; kontrol metindeki
  SON HALİ üzerinden yapılır.
- Scite sorgu limitine takılırsa 30 sn bekleyip devam et; PubMed'i öncele.
