---
name: tsb
description: '"tsb" = "tüm sekmeleri birleştir". Kullanıcı "tsb" yazınca (ya da "tüm sekmeleri birleştir", "sekmeleri birleştir", "pencereleri birleştir", yazım bozuk olsa da) iTerm2''deki bütün pencerelerin sekmeleri sormadan tek pencerede toplanır. Yalnız iTerm2 içindir, Chrome''u kapsamaz.'
---

# tsb: tüm iTerm sekmelerini tek pencerede birleştir

Sormadan çalıştır:

```bash
bash ~/.claude/skills/tsb/tst.sh
```

Betik iTerm2'nin "Window > Arrange Windows > Merge All Windows" menüsünü tıklar. Sekme kapatmaz, oturum öldürmez.
İlk çalıştırmada macOS, terminal uygulamasına Erişilebilirlik izni ister (menüyü tıklamak için).

## Doğrulama

Pencere sayısı gecikmeli düşer; 2-3 sn sonra gerçek durumu ölç:

```bash
osascript -e 'tell application "iTerm2"
set o to ""
repeat with w in windows
set o to o & (count tabs of w) & " "
end repeat
o
end tell'
```

Sekmesi 0 olan pencereler ekranda görünmeyen hayalet kayıtlardır; sekmeli tek pencere kaldıysa iş tamamdır.

## Rapor

Tek satır: "N sekme tek pencerede." Birleştirme olmadıysa nedenini söyle (iTerm2 sürümünde menü yolu ya da
menü dili değişmiş olabilir; Türkçe arayüzde menü adları farklıdır, `tst.sh` içindeki adları ona göre düzeltin).
