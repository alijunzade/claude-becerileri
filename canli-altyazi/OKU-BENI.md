# Zoom için canlı Türkçe altyazı

Zoom toplantısında karşı taraf İngilizce konuşurken, ekranın altında 1-3 saniye gecikmeyle
Türkçe altyazı akan küçük bir şerit açar. Şerit her pencerenin üstünde durur, fareyle sürüklenir.

## Gereken
- Mac, Apple Silicon (M1 ve sonrası), macOS 14.4 ya da üstü
- Homebrew (https://brew.sh)
- Zoom masaüstü uygulaması

## Kurulum (bir kez, ~5 dk)
Klasörü açın, Terminal'de:

    cd ~/Downloads/canli-altyazi
    bash kur.sh

## Kullanım
Zoom toplantısına girin, sonra Terminal'de:

    ~/Downloads/canli-altyazi/canli-altyazi.sh

Durdurmak için Terminal'de Ctrl-C. Konuşmanın dökümü Belgeler > Zoom-Altyazi klasörüne yazılır.

İlk çalıştırmada macOS sistem sesine erişim izni isteyebilir; Terminal'e izin verin.

## Claude Code kullananlar için
Klasörü `~/.claude/skills/canli-altyazi/` altına koyun; Claude'a "canlı altyazıyı aç" demeniz yeter.

## Nasıl çalışır
- Ses yalnız Zoom'dan alınır (mikrofonunuz ve oda sesi girmez).
- Konuşma Mac'inizde, yerel olarak yazıya dökülür (whisper.cpp).
- Yazıya dökülen İngilizce metin Türkçeye çevrilmek üzere Google'ın çeviri servisine gider.
  Gizli toplantılarda bunu göz önünde bulundurun.
