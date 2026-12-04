#!/bin/bash
# Verify each shipped executable and the enclosing app without changing it.
set -euo pipefail
if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
    echo 'Kullanım: verify-release-app.sh /tam/yol/Sıkıştırıcı.app' >&2
    exit 64
fi
app="$1"
identifier=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Contents/Info.plist")
[ "$identifier" = local.sikistirici.app ] || { echo 'Beklenmeyen uygulama kimliği.' >&2; exit 65; }
/usr/bin/codesign --verify --deep --strict "$app"
for code in "$app/Contents/Resources/7zz" \
    "$app/Contents/PlugIns/SikistiriciFinder.appex" \
    "$app/Contents/PlugIns/SikistiriciPreview.appex" "$app"; do
    /usr/bin/codesign --verify --strict "$code"
    signature=$(/usr/bin/codesign -d --verbose=4 "$code" 2>&1)
    # Ad hoc signatures report (adhoc,runtime), Developer ID may report (runtime).
    if ! grep -Eq 'flags=0x[[:xdigit:]]+\(([^,)]*,)*runtime(,[^,)]*)*\)' <<< "$signature"; then
        printf 'Hardened Runtime yok: %s\n' "$code" >&2
        exit 65
    fi
done
/usr/bin/lipo -verify_arch arm64 "$app/Contents/MacOS/Sikistirici"
printf 'Yerel imza ve Hardened Runtime kontrolleri başarılı (Apple noter onayı anlamına gelmez).\n'
