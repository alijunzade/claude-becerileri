#!/bin/bash
# Zoom ders kaydı araçlarını derler (bir kez). macOS 14.4+, Apple Silicon önerilir.
set -e; D="$(cd "$(dirname "$0")" && pwd)"; cd "$D"
command -v brew >/dev/null || { echo "Homebrew gerekli: https://brew.sh"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { xcode-select --install; echo "Komut satırı araçları kurulunca yeniden çalıştırın."; exit 1; }
command -v ffmpeg >/dev/null || brew install ffmpeg
command -v whisper-cli >/dev/null || brew install whisper-cpp
swiftc -O zoomkayit.swift -o zoomkayit
swiftc -O zoomses.swift -o zoomses
chmod +x *.sh
mkdir -p model
[ -f model/ggml-large-v3-turbo.bin ] || curl -L -o model/ggml-large-v3-turbo.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin
echo "Tamam. İlk kayıtta macOS 'Ekran ve Sistem Sesi Kaydı' izni ister; terminal uygulamanıza izin verin."
echo "Gömülü altyazı için ffmpeg'in libass desteği gerekir: ffmpeg -filters | grep -w ass"
