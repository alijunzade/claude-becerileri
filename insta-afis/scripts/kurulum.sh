#!/usr/bin/env bash
# Instagram afiş hattı için tek seferlik kurulum.
# Playwright + Chromium çoğu ortamda hazırdır; bu script eksikleri tamamlar.
set -e

echo "→ Türkçe destekli değişken fontlar (latin-ext) kuruluyor..."
npm i --silent @fontsource-variable/inter @fontsource-variable/source-serif-4

# Google Fonts'a doğrudan HTTP erişimi çoğu sandbox'ta kapalıdır; npm registry açıktır.
# latin-ext alt kümesi ğ ş İ ı ö ü ç karakterlerini içerir: düz "latin" olanı KULLANMA.

echo "→ Playwright kontrol ediliyor..."
if ! node -e "require('playwright')" 2>/dev/null; then
  echo "  playwright bulunamadı, kuruluyor (chromium indirmesi atlanır)..."
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm i --silent playwright
fi

echo "→ Chromium aranıyor..."
if [ -d "/opt/pw-browsers" ]; then
  echo "  /opt/pw-browsers bulundu (PLAYWRIGHT_BROWSERS_PATH ile kullanılır)"
else
  echo "  UYARI: sistemde hazır Chromium yok."
  echo "  Ortam izin veriyorsa: npx playwright install chromium"
fi

echo "→ Küçültme için sharp (feed testi): opsiyonel"
npm i --silent sharp 2>/dev/null || echo "  sharp kurulamadı; feed testi Python/PIL ile yapılabilir"

echo
echo "Hazır. Kullanım:"
echo "  cp <skill>/assets/sablon.html ."
echo "  cp <skill>/assets/render.js ."
echo "  node render.js"
