#!/usr/bin/env bash
set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter SDK bulunamadi. Flutter stable 3.50.0 veya ustunu kurup tekrar deneyin." >&2
  exit 1
fi

# The source-only workspace ships without generated native runner projects.
# Flutter creates the standard Android and iOS runners here.
flutter create --platforms=android,ios --org com.nova --project-name mini_katalog .
flutter pub get
