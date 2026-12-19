#!/bin/bash
# WhatsApp araçlarını derler (bir kez). macOS, Xcode komut satırı araçları (swiftc) gerekir.
set -e; D="$(cd "$(dirname "$0")" && pwd)"; cd "$D"
xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Komut satırı araçları kurulunca kur.sh'yi yeniden çalıştırın."; exit 1; }
for s in metin oku sec tikla kaydir onde; do
  echo "derleniyor: $s"; swiftc -O "$s.swift" -o "$s"
done
chmod +x wa ac.sh gonder.sh kapi.sh
mkdir -p "$HOME/.local/bin"; ln -sf "$D/wa" "$HOME/.local/bin/wa"
echo "Tamam. 'wa' komutu ~/.local/bin/wa olarak bağlandı (PATH'te değilse: export PATH=\"\$HOME/.local/bin:\$PATH\")."
echo "İlk çalıştırmada Sistem Ayarları > Gizlilik ve Güvenlik > Erişilebilirlik ve Ekran Kaydı altında"
echo "Terminal (ya da iTerm) uygulamasına izin verin."
