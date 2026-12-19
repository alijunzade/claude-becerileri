---
name: mub
description: '"müb" = "muhteşem üçlü baksın". Önemli bir konuyu, metni ya da kararı aynı anda üç farklı üst modele (ör. Gemini, GPT, Claude) verir; üç bağımsız cevabı karşılaştırıp uzlaşma, ayrışma ve Claude''un hükmüyle tek rapor çıkarır. Tetik: "müb", "mub", "muhteşem üçlü", "muhteşem üçlü baksın", "üçlüye ver", "üç modele sor".'
---

# müb: muhteşem üçlü baksın

Önemli bir kararda tek modelin görüşüne yaslanmamak için aynı brifi üç farklı sağlayıcının en üst modeline
paralel verir, sonra bu oturumdaki Claude hakem olarak sentezler.

## Gerekenler (kendi araçlarınızla değiştirin)

Varsayılan betik `muboku.sh` üç resmî komut satırı aracını kullanır; hepsi kendi aboneliğinizle giriş yapar:

| Ayak | Araç | Kurulum |
|---|---|---|
| Gemini | `gemini` (Google Gemini CLI) | `npm i -g @google/gemini-cli`, sonra `gemini` ile giriş |
| GPT | `codex` (OpenAI Codex CLI) | `npm i -g @openai/codex`, sonra `codex login` |
| Claude | `claude -p` (Claude Code) | zaten kurulu |

Elinizde başka bir yol varsa (ör. kendi API sarmalayıcınız) `muboku.sh` içindeki üç komut satırını değiştirin.
Model adlarını `MUB_GEMINI_MODEL`, `MUB_GPT_MODEL`, `MUB_CLAUDE_MODEL` ortam değişkenleriyle verebilirsiniz;
verilmezse her aracın varsayılanı kullanılır. Ücretli API anahtarı gerektiren yolu kullanmadan önce maliyeti bilin.

## Ne yapılır

0. **Önce seviyeyi sor** (tek soru): **En üst** (en güçlü model, en derin düşünme; yavaş) ya da **Normal** (hızlı).
   Kullanıcı mesajında söylediyse ("müb üst", "müb normal") sorma. Başka soru sorulmaz.
1. **Konuyu belirle.** "müb" tek başına gelirse konu, bu sohbette üzerinde çalışılan son metin, karar ya da sorudur.
2. **Gizlilik kapısı.** Brifte hasta/danışan adı, dosya no, seans notu, telefon varsa üçlüye **gönderilmez**;
   anonimleştir ya da kullanıcıya tek satırla söyle. Anahtar, jeton, parola da gitmez. Kişisel bilgi gereksizse çıkar.
3. **Brifi yaz.** Diğer modeller bu sohbeti görmüyor: bağlamı, amacı, neyin değerlendirileceğini ve istenen
   çıktı biçimini brife koy. Geçici klasöre `brif.md` olarak yaz.
4. **Koş** (arka planda, birkaç dakika sürebilir):
   `bash ~/.claude/skills/mub/muboku.sh [--ust|--normal] brif.md`
   Üç model paralel koşar; çıktılar `~/mub-ciktilari/<zaman>/{gemini,gpt,claude}.md`, son satır `MUB_KLASOR=...`.
5. **Sentezle** (bu oturumdaki Claude yapar, asıl hakem odur):
   - **Uzlaşma:** üçünün birlikte söylediği.
   - **Ayrışma:** kim neyi farklı söyledi, hangisi neden daha sağlam.
   - **Tek kalan uyarı:** yalnız birinin gördüğü ama önemli olan risk.
   - **Hüküm:** Claude'un kararı ve gerekçesi; kullanıcıya katılmak zorunda değil.
   - Modellerin verdiği sayı ve atıf doğrulanmadan geçmez; doğrulanamayanı "doğrulanmadı" diye işaretle.
6. **Teslim:** Sohbete kısa sentez + klasör yolu. Uzun ham cevaplar sohbete dökülmez, dosyada kalır.

## Hata olursa

- Bir ayak boş ya da hata dönerse (`durum.txt` içinde çıkış kodu 0 değil) o ayağı bir kez elle yeniden koş.
  Yine düşerse sentezi iki modelle yap ve raporun başına `ÜÇLÜ DEĞİL: <ayak> düştü` yaz. Sessizce ikiliye inme.
- "limit", "quota", "rate limit" içeren cevap geçerli cevap sayılmaz.
- Abonelik sınırı dolunca araç hata verir; para çekecek bir yola kendiliğinden geçme.
