#!/bin/bash
# Read-only drag-and-drop DMG; does not sign again or remove quarantine.
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
if [ "$#" -ne 2 ]; then
    echo 'Kullanım: build-dmg.sh /tam/yol/Sıkıştırıcı.app /tam/yol/Sikistirici.dmg' >&2
    exit 64
fi
app="$1"
output="$2"
case "$app" in /*.app) ;; *) echo 'Mutlak .app yolu gerekli.' >&2; exit 64 ;; esac
case "$output" in /*.dmg) ;; *) echo 'Mutlak .dmg yolu gerekli.' >&2; exit 64 ;; esac
[ -d "$app" ] && [ -d "$(dirname "$output")" ] || exit 66
[ ! -e "$output" ] && [ ! -L "$output" ] || { echo 'Çıktı zaten var.' >&2; exit 73; }
"$project_root/scripts/verify-release-app.sh" "$app"
version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")
work=$(mktemp -d "$(dirname "$output")/.sikistirici-dmg.XXXXXX")
mounted=false
cleanup() {
    if [ "$mounted" = true ]; then
        /usr/bin/hdiutil detach "$work/mount" >/dev/null || {
            echo "Disk ayrılamadı; geçici dizin korundu: $work" >&2
            return 1
        }
    fi
    rm -rf "$work"
}
trap cleanup EXIT
mkdir "$work/stage" "$work/mount"
/usr/bin/ditto "$app" "$work/stage/Sıkıştırıcı.app"
ln -s /Applications "$work/stage/Applications"
cat > "$work/stage/Kurulum.txt" <<'GUIDE'
SIKIŞTIRICI — Az yer. Çok iş.

Sıkıştırıcı.app dosyasını Applications (Uygulamalar) kısayoluna sürükleyin.
Apple Silicon ve macOS 14 veya sonrası gereklidir.

Bu beta, Apple Developer ID imzası ve noter onayı içermez.
İndirilen dosyanın SHA-256 özetini resmi sürüm sayfasıyla karşılaştırın.
Kaynağa güveniyorsanız Apple'ın dosyaya özel "Yine de Aç" seçeneğini
kullanabilirsiniz. Gatekeeper'ı genel olarak kapatmayın.
Hasarlı dosya veya kötü amaçlı yazılım uyarısında kuruluma devam etmeyin.

https://github.com/serkanaydinli/sikistirici/releases
https://support.apple.com/tr-tr/102445
GUIDE
"$project_root/scripts/verify-release-app.sh" "$work/stage/Sıkıştırıcı.app"
/usr/bin/hdiutil create -srcfolder "$work/stage" -volname "Sıkıştırıcı $version" \
    -fs HFS+ -format UDZO "$work/result.dmg"
/usr/bin/hdiutil verify "$work/result.dmg"
/usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$work/mount" "$work/result.dmg" >/dev/null
mounted=true
[ "$(readlink "$work/mount/Applications")" = /Applications ]
"$project_root/scripts/verify-release-app.sh" "$work/mount/Sıkıştırıcı.app"
/usr/bin/hdiutil detach "$work/mount" >/dev/null
mounted=false
# Publish only after verification; a hard link on the same filesystem refuses
# replacing an existing regular file.
[ ! -e "$output" ] && [ ! -L "$output" ] || exit 73
ln "$work/result.dmg" "$output"
shasum -a 256 "$output"
printf 'DMG hazır (Apple noter onayı yok): %s\n' "$output"
