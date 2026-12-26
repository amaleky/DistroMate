#!/bin/sh

main() {
  if [ "$IS_WSL" = "true" ]; then
    winget.exe install -e --id AhmedNefzaoui.MisterDownloadManager
  else
    case "$DETECTED_DISTRO" in
    "debian")
      MDM_APP_PACKAGE="/tmp/mdm.deb"
      ensure_packages "jq"
      MDM_ARCH="$SYSTEM_ARCH"
      [ "$MDM_ARCH" = "amd64" ] && MDM_ARCH="x86_64"
      MDM_DOWNLOAD_URL="$(curl -fsSL "https://api.github.com/repos/anefzaoui/misterdownloadmanager/releases/latest" | jq -er --arg arch "$MDM_ARCH" '.assets[] | select(.name | endswith("linux-\($arch).deb")) | .browser_download_url')"
      curl -fL "$MDM_DOWNLOAD_URL" -o "$MDM_APP_PACKAGE"
      ensure_packages "$MDM_APP_PACKAGE"
      rm -rfv "$MDM_APP_PACKAGE"
      ;;
    "fedora")
      MDM_APP_PACKAGE="/tmp/mdm.rpm"
      ensure_packages "jq"
      MDM_ARCH="$SYSTEM_ARCH"
      [ "$MDM_ARCH" = "amd64" ] && MDM_ARCH="x86_64"
      MDM_DOWNLOAD_URL="$(curl -fsSL "https://api.github.com/repos/anefzaoui/misterdownloadmanager/releases/latest" | jq -er --arg arch "$MDM_ARCH" '.assets[] | select(.name | endswith("linux-\($arch).rpm")) | .browser_download_url')"
      curl -fL "$MDM_DOWNLOAD_URL" -o "$MDM_APP_PACKAGE"
      ensure_packages "$MDM_APP_PACKAGE"
      rm -rfv "$MDM_APP_PACKAGE"
      ;;
    "arch")
      ensure_packages "mister-download-manager-bin"
      ;;
    "mac")
      open "$(curl -fsSL "https://api.github.com/repos/anefzaoui/misterdownloadmanager/releases/latest" | jq -r '.assets[] | select(.name | endswith("macos-'"$SYSTEM_ARCH"'.dmg")) | .browser_download_url')"
      ;;
    esac
  fi
}

main "$@"
