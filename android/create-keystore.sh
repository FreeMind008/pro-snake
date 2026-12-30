#!/usr/bin/env bash
set -euo pipefail

OUT_KEYSTORE="android/upload-keystore.jks"
ALIAS="prodreems-upload"

if [[ -f "$OUT_KEYSTORE" ]]; then
  echo "Keystore already exists at $OUT_KEYSTORE"
  exit 1
fi

keytool -genkey -v \
  -keystore "$OUT_KEYSTORE" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias "$ALIAS"

echo ""
echo "Created $OUT_KEYSTORE (alias: $ALIAS)."
echo "Now copy android/key.properties.example to android/key.properties, enter your passwords, and run:"
echo "  flutter build appbundle --release"
