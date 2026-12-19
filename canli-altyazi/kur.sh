#!/bin/bash
# Tek seferlik kurulum: whisper.cpp + numpy + model + derleme. macOS 14.4 ve üstü, Apple Silicon.
set -e; D="$(cd "$(dirname "$0")" && pwd)"; cd "$D"
command -v brew >/dev/null || { echo "Homebrew gerekli: https://brew.sh"; exit 1; }
command -v whisper-server >/dev/null || brew install whisper-cpp
python3 -c "import numpy" 2>/dev/null || python3 -m pip install --user numpy || brew install numpy
xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Komut satırı araçları kurulunca kur.sh'yi yeniden çalıştırın."; exit 1; }
mkdir -p model
[ -f model/ggml-small.en-q5_1.bin ] || curl -L -o model/ggml-small.en-q5_1.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.en-q5_1.bin
swiftc -O zoomakis.swift -o zoomakis
swiftc -O perde.swift -o perde
chmod +x canli-altyazi.sh
echo "Kurulum tamam. Zoom toplantısına girin, sonra: $D/canli-altyazi.sh"
echo "İlk çalıştırmada macOS 'Ses kaydı / sistem sesi' izni isterse Terminal'e izin verin."
