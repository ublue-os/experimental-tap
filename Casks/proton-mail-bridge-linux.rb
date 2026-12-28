cask "proton-mail-bridge-linux" do
  version "3.27.3"
  sha256 "ebdb6a5a7fbe0671e474f9be313c973efef13087fab8441ad89021fa90d8e789"

  url "https://github.com/ProtonMail/proton-bridge/releases/download/v#{version}/protonmail-bridge_#{version}-1_amd64.deb"
  name "Proton Mail Bridge"
  desc "Integrate Proton Mail with email clients via local IMAP/SMTP"
  homepage "https://proton.me/mail/bridge"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on formula: "dpkg"

  binary "usr/lib/protonmail/bridge/proton-bridge", target: "proton-mail-bridge"

  preflight_steps do
    # Normalise the versioned deb filename, then extract.
    move "protonmail-bridge_*-1_amd64.deb", "proton-mail-bridge.deb", source_glob: true
    run "{{HOMEBREW_PREFIX}}/opt/dpkg/bin/dpkg-deb",
        args: ["-x", "{{staged_path}}/proton-mail-bridge.deb", "{{staged_path}}"]
    remove "proton-mail-bridge.deb"
  end

  postflight_steps do
    mkdir_p ".local/share/applications", base: :home
    mkdir_p ".local/share/icons/hicolor/scalable/apps", base: :home

    copy "usr/share/icons/hicolor/scalable/apps/protonmail-bridge.svg",
         ".local/share/icons/hicolor/scalable/apps/proton-mail-bridge.svg", target_base: :home

    inreplace "usr/share/applications/protonmail-bridge.desktop", /^Exec=.*/,
              "Exec={{HOMEBREW_PREFIX}}/bin/proton-mail-bridge", audit_result: false
    inreplace "usr/share/applications/protonmail-bridge.desktop", /^Icon=.*/,
              "Icon=proton-mail-bridge", audit_result: false
    copy "usr/share/applications/protonmail-bridge.desktop",
         ".local/share/applications/proton-mail-bridge.desktop", target_base: :home

    # Hidden entry matching the window's Wayland app ID, which provides the window icon.
    inreplace "usr/share/applications/ch.proton.bridge-gui.desktop", /^Exec=.*/,
              "Exec={{HOMEBREW_PREFIX}}/bin/proton-mail-bridge", audit_result: false
    inreplace "usr/share/applications/ch.proton.bridge-gui.desktop", /^Icon=.*/,
              "Icon=proton-mail-bridge", audit_result: false
    copy "usr/share/applications/ch.proton.bridge-gui.desktop",
         ".local/share/applications/ch.proton.bridge-gui.desktop", target_base: :home
  end

  uninstall_postflight_steps do
    remove ".local/share/applications/proton-mail-bridge.desktop", base: :home
    remove ".local/share/applications/ch.proton.bridge-gui.desktop", base: :home
    remove ".local/share/icons/hicolor/scalable/apps/proton-mail-bridge.svg", base: :home
  end

  zap trash: [
    "~/.cache/protonmail/bridge-v3",
    "~/.config/protonmail/bridge-v3",
    "~/.local/share/protonmail/bridge-v3",
  ]
end
