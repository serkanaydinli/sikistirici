cask "sikistirici" do
  version "0.4.6"
  sha256 "b5b33a519324aca0ce5a53ed31b09a8a74011675827419a284d33c7e9da9c4f3"

  url "https://github.com/serkanaydinli/sikistirici/releases/download/v#{version}/Sikistirici-#{version}-macOS-arm64.zip"
  name "Sıkıştırıcı"
  desc "Turkish, local archive utility for macOS"
  homepage "https://github.com/serkanaydinli/sikistirici"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Sıkıştırıcı.app"

  caveats <<~EOS
    Bu beta Apple Developer ID imzası ve noter onayı içermez.
    macOS Gatekeeper uyarısı verebilir veya Homebrew kurulumu reddedebilir.
    Güvenlik denetimleri devre dışı bırakılmaz.
    Kurulum rehberi: https://github.com/serkanaydinli/sikistirici#macos-açılmadı-uyarısı
  EOS
end
