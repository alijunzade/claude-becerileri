---
name: canli-altyazi
description: Zoom toplantısında konuşulan İngilizceyi canlı Türkçe altyazıya çevirip ekranın altında şerit olarak gösterir. "canlı altyazı", "zoom'u türkçe altyazıla", "toplantıyı çevir", "karşıdakini türkçe göster" dendiğinde kullanılır.
---

# Canlı Türkçe altyazı (Zoom)

Bu klasör `~/.claude/skills/canli-altyazi/` altında durur.

1. İlk kez: `bash ~/.claude/skills/canli-altyazi/kur.sh` (whisper.cpp, model 190 MB, derleme).
2. Kullanıcı Zoom toplantısındayken arka planda çalıştır:
   `~/.claude/skills/canli-altyazi/canli-altyazi.sh`
3. 20 sn sonra `/tmp/canli-whisper.log` ve terminal çıktısına bak; şeritte Türkçe satır gelmiyorsa
   Zoom'da ses var mı, `pgrep -fl zoomakis` çalışıyor mu kontrol et.
4. Durdurmak: süreci Ctrl-C / kill ile bitir. Döküm `~/Documents/Zoom-Altyazi/` altında TSV
   (saat, dil, asıl, Türkçe); toplantı sonrası tutanağa çevrilebilir.

Notlar: Ses doğrudan Zoom sürecinden alınır (Core Audio process tap), mikrofon girmez.
Yazıya döküm yereldir; çeviri için metin Google çeviri servisine gider (ses gitmez).
Mac aşırı yüklüyse gecikme artar; hafif model (small.en) bu yüzden seçildi.
