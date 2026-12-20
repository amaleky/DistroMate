#!/bin/sh

main() {
  if [ "$IS_WSL" = "true" ]; then
    winget.exe install -e --id AhmedNefzaoui.MisterDownloadManager
  else
    case "$DETECTED_DISTRO" in
    "debian")
      MDM_APP_PACKAGE="/tmp/mdm.deb"
      curl -fL "$(curl -fsSL "https://api.github.com/repos/anefzaoui/misterdownloadmanager/releases/latest" | jq -r '.assets[] | select(.name | endswith("linux-'"$DEB_ARCH"'.deb")) | .browser_download_url')" -o "$MDM_APP_PACKAGE"
      ensure_packages "$MDM_APP_PACKAGE"
      rm -rfv "$MDM_APP_PACKAGE"
      ;;
    "fedora")
      MDM_APP_PACKAGE="/tmp/mdm.rpm"
      curl -fL "$(curl -fsSL "https://api.github.com/repos/anefzaoui/misterdownloadmanager/releases/latest" | jq -r '.assets[] | select(.name | endswith("linux-'"$DEB_ARCH"'.rpm")) | .browser_download_url')" -o "$MDM_APP_PACKAGE"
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
