#!/usr/bin/env bash
# Compila ModelNap (binario universal: Apple Silicon + Intel) y arma el bundle.
# Sin proyecto de Xcode: swiftc directo.
#   ./build.sh            -> construye en ./build
#   ./build.sh --install  -> además lo copia a ~/Applications y lo relanza
#   ./build.sh --test     -> solo el banco de pruebas del «sin uso» (Ollama y Splash)
# La primera vez baja Sparkle a vendor/ (versión y sha256 fijos).
# Para el instalador .dmg que se comparte: ./package.sh
set -euo pipefail

cd "$(dirname "$0")"

if [[ "${1:-}" == "--test" ]]; then
  mkdir -p build
  swiftc -swift-version 5 Sources/Activity.swift Sources/Ollama.swift Sources/Splash.swift Sources/SystemMemory.swift Sources/L10n.swift Sources/URLCommand.swift Tests/main.swift \
    -o build/idle-tests 2>&1 | grep -v "^$" || true
  exec ./build/idle-tests
fi
ROOT="$PWD"
BUILD="$ROOT/build"
APP="$BUILD/ModelNap.app"
VERSION="$(cat VERSION)"
MIN_OS="14.0"

# Sparkle (actualizaciones a mano): versión y sha256 fijos, se baja una vez a vendor/.
SPARKLE_VERSION="2.10.1"
SPARKLE_SHA256="1a856d2a9edb8e628de88121d7be04cf0e2167f8641650b78fca00b14244cf27"
SPARKLE="$ROOT/vendor/Sparkle-$SPARKLE_VERSION"
if [[ ! -d "$SPARKLE/Sparkle.framework" ]]; then
  echo "==> Sparkle $SPARKLE_VERSION"
  mkdir -p "$ROOT/vendor"
  TARBALL="$ROOT/vendor/Sparkle-$SPARKLE_VERSION.tar.xz"
  curl -fsSL -o "$TARBALL" "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE_VERSION/Sparkle-$SPARKLE_VERSION.tar.xz"
  echo "$SPARKLE_SHA256  $TARBALL" | shasum -a 256 -c - >/dev/null
  rm -rf "$SPARKLE" && mkdir -p "$SPARKLE"
  tar -xf "$TARBALL" -C "$SPARKLE"
  rm "$TARBALL"
fi
# Clave pública EdDSA: Sparkle solo instala lo firmado con su pareja privada
# (llavero de Erik, cuenta «modelnap»; la usa package.sh con sign_update).
SPARKLE_PUBLIC_KEY="HpCPMD6OyojYoFgvf3F9SOsYM3jkYg6JFbS8c6j4Nss="
FEED_URL="https://github.com/eriktaveras/modelnap/releases/latest/download/appcast.xml"

rm -rf "$BUILD"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks"

echo "==> binario universal"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos$MIN_OS" \
    -framework AppKit -framework SwiftUI -framework ServiceManagement \
    -F "$SPARKLE" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
    Sources/*.swift \
    -o "$BUILD/ModelNap-$arch"
done
lipo -create "$BUILD/ModelNap-arm64" "$BUILD/ModelNap-x86_64" \
  -output "$APP/Contents/MacOS/ModelNap"
rm "$BUILD"/ModelNap-{arm64,x86_64}

echo "==> Sparkle.framework"
ditto "$SPARKLE/Sparkle.framework" "$APP/Contents/Frameworks/Sparkle.framework"
# Los servicios XPC solo hacen falta en apps con sandbox, y ModelNap no lo tiene.
rm -rf "$APP/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices" \
       "$APP/Contents/Frameworks/Sparkle.framework/XPCServices"

echo "==> traducciones"
cp -R Resources/*.lproj "$APP/Contents/Resources/"

echo "==> icono"
swiftc -O -swift-version 5 -framework AppKit \
  Sources/Logo.swift Sources/Mark.swift Tools/main.swift \
  -o "$BUILD/makeicon"
"$BUILD/makeicon" "$BUILD/AppIcon.iconset"
iconutil -c icns "$BUILD/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

echo "==> Info.plist"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>ModelNap</string>
  <key>CFBundleIdentifier</key><string>com.taverassolutions.modelnap</string>
  <key>CFBundleName</key><string>ModelNap</string>
  <key>CFBundleDisplayName</key><string>ModelNap</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleDevelopmentRegion</key><string>es</string>
  <key>CFBundleLocalizations</key><array><string>es</string><string>en</string></array>
  <!-- modelnap://on|off|status para Raycast, Alfred y atajos. -->
  <key>CFBundleURLTypes</key>
  <array>
    <dict>
      <key>CFBundleURLName</key><string>com.taverassolutions.modelnap</string>
      <key>CFBundleURLSchemes</key><array><string>modelnap</string></array>
    </dict>
  </array>
  <!-- Actualizaciones con Sparkle, solo a mano (nunca busca por su cuenta). -->
  <key>SUFeedURL</key><string>$FEED_URL</string>
  <key>SUPublicEDKey</key><string>$SPARKLE_PUBLIC_KEY</string>
  <key>SUEnableAutomaticChecks</key><false/>
  <key>SUAllowsAutomaticUpdates</key><false/>
  <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
  <key>LSMinimumSystemVersion</key><string>$MIN_OS</string>
  <key>NSHumanReadableCopyright</key><string>© 2026 Taveras Solutions LLC · No afiliado a Ollama</string>
  <!-- Vive en la barra de menús: sin icono en el Dock ni en el conmutador. -->
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

# Con DEVELOPER_ID (p. ej. "Developer ID Application: Taveras Solutions LLC (TEAMID)")
# se firma con runtime endurecido para poder notarizar; si no, firma ad-hoc.
if [[ -n "${DEVELOPER_ID:-}" ]]; then
  echo "==> firma Developer ID"
  SIGN=(--options runtime --timestamp --sign "$DEVELOPER_ID")
else
  echo "==> firma ad-hoc (solo pruebas locales; para compartir usa DEVELOPER_ID y NOTARY_PROFILE)"
  SIGN=(--sign -)
fi
# De dentro hacia fuera: lo que lleva Sparkle, el framework y al final la app.
FW="$APP/Contents/Frameworks/Sparkle.framework"
codesign --force "${SIGN[@]}" "$FW/Versions/B/Autoupdate"
codesign --force "${SIGN[@]}" "$FW/Versions/B/Updater.app"
codesign --force "${SIGN[@]}" "$FW"
codesign --force "${SIGN[@]}" "$APP"

echo "==> listo: $APP"

if [[ "${1:-}" == "--install" ]]; then
  DEST="$HOME/Applications"
  mkdir -p "$DEST"
  pkill -x ModelNap 2>/dev/null || true
  rm -rf "$DEST/ModelNap.app"
  cp -R "$APP" "$DEST/"
  echo "==> instalado en $DEST/ModelNap.app"
  open "$DEST/ModelNap.app"
fi
