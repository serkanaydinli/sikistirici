# İmzalama ve Apple noter onayı

Derleme betiği uygulama, 7zz ve iki uzantı için Hardened Runtime açar. Varsayılan yerel ad hoc imza Apple Developer ID veya noter onayı değildir.

Yerel kontrolde `security find-identity -v -p codesigning` sıfır geçerli kimlik döndürdü. Dolayısıyla bu makinede Developer ID imzalama ve noter gönderimi doğrulanamadı. Kullanıcı Apple Developer hesabından Developer ID Application sertifikasını Anahtar Zinciri'ne eklemeli ve `xcrun notarytool store-credentials` ile kendi oturumunda bir profil hazırlamalı. Parolayı sohbet veya betik içine yazmamalı.

Kimlik hazır olduğunda:

```sh
SIKISTIRICI_SIGN_IDENTITY='Developer ID Application: Adınız (TEAMID)' \
SIKISTIRICI_APP_PATH='/tam/yol/Sıkıştırıcı.app' ./scripts/build-app.sh
./scripts/notarize-app.sh '/tam/yol/Sıkıştırıcı.app' 'noter-profili' '/tam/yol/Sikistirici-notarized.zip'
```

İmzalı yapı güvenli zaman damgası içerir. Noter betiği kimliği, imzayı, Hardened Runtime ve zaman damgasını kontrol eder; yalnız Developer ID imzalı uygulamayı Apple'a yükler. Kabul yanıtından sonra bileti uygulamaya iliştirir, doğrular, Gatekeeper değerlendirmesini çalıştırır ve son ZIP'i oluşturur. Mevcut çıktı üzerine yazmaz. Kabul edilmeyen işlemde dağıtıma hazır olduğunu söylemez. Apple'a gönderme yalnız bu betiğin açıkça çalıştırılmasıyla yapılır.

Otomatik uygulama güncellemesi bu düzeltmenin kapsamına eklenmedi; mevcut manuel kurulum korunur. İleride güncelleyici eklenirse güncelleme paketlerinin imzaları doğrulanmalıdır.

Kaynaklar: [Apple — Notarizing macOS software](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution), [Apple — Resolving common notarization issues](https://developer.apple.com/documentation/security/resolving-common-notarization-issues).

## PKG kurulum dosyası

`./scripts/build-installer.sh /tam/yol/Sıkıştırıcı.app /tam/yol/Sikistirici.pkg` logo ve geliştirici bilgili bir kurulum paketi üretir. Paket `/Applications` konumunu kullanır; kullanıcı ana dizinine veya taşınmış uygulama kopyalarına kurulum yapmaz. Gömülü uygulama imzası derleme aşamasındaki imzadır. PKG kabı varsayılan olarak imzasızdır.

Herkese yönelik imzalı PKG dağıtımı için ayrıca **Developer ID Installer** sertifikası ve `productsign` gerekir; bu sertifika **Developer ID Application** sertifikasından farklıdır. Mevcut makinede bu işlem doğrulanmadı. `notarize-app.sh` yalnız uygulama ZIP'i içindir; PKG noter onayı tamamlanmış gibi değerlendirilmemelidir.

## Ücretsiz beta dağıtımı (Developer ID olmadan)

Apple Silicon ve macOS 14+ için yayımlanmış 0.4.6 PKG ve ZIP dosyaları korunur; [DMG](https://github.com/serkanaydinli/sikistirici/releases/download/v0.4.6/Sikistirici-0.4.6-macOS-arm64.dmg) de 4 Aralık 2026'da sürüm eklerine eklenmiştir. Uygulama ad hoc imzalıdır; PKG ve DMG kapları Developer ID imzalı değildir ve hiçbirinin Apple noter onayı yoktur. SHA-256 bütünlüğü ve yerel kod imzası, geliştirici kimliği veya zararlı yazılım taraması yerine geçmez.

### SHA-256 ile indirme doğrulama

Resmi [0.4.6 sürüm sayfasından](https://github.com/serkanaydinli/sikistirici/releases/tag/v0.4.6) istediğiniz dosyayı ve uygun SHA-256 listesini aynı dizine indirin. PKG ve ZIP için [`SHA256SUMS-0.4.6.txt`](https://github.com/serkanaydinli/sikistirici/releases/download/v0.4.6/SHA256SUMS-0.4.6.txt); DMG için ayrı [`SHA256SUMS-0.4.6-DMG.txt`](https://github.com/serkanaydinli/sikistirici/releases/download/v0.4.6/SHA256SUMS-0.4.6-DMG.txt) kullanılır. Terminalde ilgili dizine geçerek:

```sh
shasum -a 256 Sikistirici-0.4.6-macOS-arm64.pkg
shasum -a 256 Sikistirici-0.4.6-macOS-arm64.zip
# DMG indirildiyse:
shasum -a 256 -c SHA256SUMS-0.4.6-DMG.txt
```

Yalnız indirdiğiniz PKG/ZIP için komutu çalıştırıp sonucu listede aynı dosya adına karşılık gelen değerle karşılaştırın. Özet uyuşmuyorsa kurmayın. Bir dosyanın aynı depoda yayımlanan özeti tek başına kaynağın güvenilirliğini kanıtlamaz.

### DMG (sürükle-bırak)

`scripts/build-dmg.sh` uygulamanın imzasını, gömülü 7zz ve uzantıların imzasını, Hardened Runtime ve arm64 mimarisini denetler; imzalı uygulamayı değiştirmeden salt okunur, sıkıştırılmış DMG üretir. Disk görüntüsünü doğrular, salt okunur bağlayıp uygulamayı tekrar denetler. Applications kısayolu ve Türkçe kurulum metni içerir.

```sh
./scripts/build-app.sh
./scripts/build-dmg.sh "$PWD/dist/Sıkıştırıcı.app" "$PWD/dist/Sikistirici-0.4.6-macOS-arm64.dmg"
(cd dist && shasum -a 256 Sikistirici-0.4.6-macOS-arm64.dmg > SHA256SUMS-0.4.6-DMG.txt)
```

Yayın iş akışı (`.github/workflows/publish-0.4.6-dmg.yml`) mevcut 0.4.6 ZIP'ini sabit SHA-256 ile doğrulayıp macOS üzerinde DMG oluşturur. Eski PKG/ZIP dosyalarına veya sürüm etiketine dokunmadan yalnız yeni DMG ve ayrı özet listesini ekler. 4 Aralık 2026 tarihli [başarılı yayın kaydında](https://github.com/serkanaydinli/sikistirici/actions/runs/47353685781) DMG bütünlüğü, salt okunur bağlama, uygulama imzaları ve yükleme sonrası SHA-256 doğrulanmıştır. Gerçek kullanıcı kurulumu ve Homebrew kurulumu henüz test edilmemiştir. Mevcut aynı adlı eklerin üzerine yazılmaz; kısmi yükleme durumunda sürüm ekleri elle incelenmelidir.

### Homebrew (üçüncü taraf tap)

```sh
brew tap serkanaydinli/sikistirici https://github.com/serkanaydinli/sikistirici.git
brew install --cask serkanaydinli/sikistirici/sikistirici
```

Cask mevcut 0.4.6 ZIP'ini sabit SHA-256 ile doğrular ve uygulamayı Uygulamalar klasörüne taşır. Bu, resmi Homebrew Cask deposuna kabul edilmiş bir paket değildir. Yalnız güvendiğiniz tap'i kullanın; Gatekeeper veya Homebrew kurulumu reddederse güvenlik denetimlerini atlamayın. PKG/ZIP ile manuel kurulum seçeneği korunur. Homebrew sürümüne göre kurulum mümkün olmayabilir; gerçek kurulum testi gereklidir.

### Gatekeeper

Apple Developer ID ve noter onayı olmadığından uyarılar devam edebilir. Dosyayı resmi kaynaktan indirdiğinizden ve bütünlüğünden eminseniz Apple'ın dosyaya özel [Yine de Aç](https://support.apple.com/tr-tr/102445) adımlarını izleyebilirsiniz. Hasarlı dosya veya kötü amaçlı yazılım uyarısında devam etmeyin. Betikler Gatekeeper'ı kapatmaz, karantinayı silmez ve noter onayı iddia etmez.
