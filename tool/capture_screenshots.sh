#!/usr/bin/env bash
set -euo pipefail
mkdir -p screenshots
flutter pub get
flutter build apk --debug
if ! command -v adb >/dev/null 2>&1; then echo "adb bulunamadi; Android Studio SDK platform-tools yolunu PATH'e ekleyin." >&2; exit 1; fi
if ! adb get-state >/dev/null 2>&1; then echo "Bir Android Emulator baslatin veya cihaz baglayin." >&2; exit 1; fi
flutter install --debug
adb shell am force-stop com.nova.mini_katalog || true
adb shell monkey -p com.nova.mini_katalog 1 >/dev/null 2>&1 || true
sleep 3
adb exec-out screencap -p > screenshots/01-kesfet.png
cat <<'MSG'
Keşfet ekranı kaydedildi. Diğer ekranlar için uygulamada Katalog, bir ürünün detayı ve Sepet sekmesini açıp şu komutu çalıştırın:
  adb exec-out screencap -p > screenshots/02-katalog.png
  adb exec-out screencap -p > screenshots/03-urun-detayi.png
  adb exec-out screencap -p > screenshots/04-sepet.png
MSG
