cask "age-plugin-icloud" do
  version "0.2.2"
  sha256 "65ec0dc10a1d60b599538c8063a9cd5bebf62fe6ff60921707eb6966c4565aba"

  url "https://github.com/lstoll/icloud-keys/releases/download/age-plugin-icloud-v#{version}/age-plugin-icloud-#{version}-darwin.zip"
  name "age-plugin-icloud"
  desc "Age plugin that stores secrets in iCloud Keychain"
  homepage "https://github.com/lstoll/icloud-keys"

  # The repo also releases icloud-ssh-agent, so github_latest would be wrong.
  # Releases are age-plugin-icloud-v* (v0.1.0 predates the prefix).
  livecheck do
    url :url
    regex(/^(?:age-plugin-icloud-)?v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]

        match = release["tag_name"]&.match(regex)
        match[1] if match
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "age-plugin-icloud.app"
  # Symlink, not a copy: AMFI kills a Mach-O taken out of the bundle.
  binary "#{appdir}/age-plugin-icloud.app/Contents/MacOS/age-plugin-icloud"

  # No zap: dummy background .app, secrets live in iCloud Keychain.
end
