#!/bin/sh

main() {
  while :; do
    printf '%s\n' '1) Codex'
    printf '%s\n' '2) Claude'
    printf '%s\n' '3) OpenCode'
    printf '%s\n' '4) Ollama'
    printf '%s\n' '5) LM Studio'
    printf '%s' 'Enter your choice: '
    IFS= read -r AI_CHOICE_INDEX || return 0
    case "$AI_CHOICE_INDEX" in
      1) AI_CHOICE="Codex" ;;
      2) AI_CHOICE="Claude" ;;
      3) AI_CHOICE="OpenCode" ;;
      4) AI_CHOICE="Ollama" ;;
      5) AI_CHOICE="LM Studio" ;;
      *) printf '%s\n' "Invalid option $AI_CHOICE_INDEX" >&2; continue ;;
    esac
    echo "Installing $AI_CHOICE..."
    case $AI_CHOICE in
      "Codex")
        if [ "$IS_WSL" = "true" ]; then
          winget.exe install --id 9PLM9XGG6VKS -s msstore
        else
          case "$DETECTED_DISTRO" in
          "arch")
            ensure_packages "chatgpt-desktop"
            ;;
          "debian")
            CODEX_APP_PACKAGE="/tmp/chatgpt_${DEB_ARCH}.deb"
            curl -fL "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_${DEB_ARCH}.deb" -o "$CODEX_APP_PACKAGE"
            ensure_packages "$CODEX_APP_PACKAGE"
            rm -rfv "$CODEX_APP_PACKAGE"
            ;;
          "fedora")
            CODEX_APP_PACKAGE="/tmp/chatgpt.${RPM_ARCH}.rpm"
            curl -fL "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.${RPM_ARCH}.rpm" -o "$CODEX_APP_PACKAGE"
            ensure_packages "$CODEX_APP_PACKAGE"
            rm -rfv "$CODEX_APP_PACKAGE"
            ;;
          "mac")
            ensure_packages "chatgpt" "--cask"
            ;;
          esac
        fi
        ;;
      "Claude")
        if [ "$IS_WSL" = "true" ]; then
          winget.exe install -e --id Anthropic.Claude
        else
          case "$DETECTED_DISTRO" in
          "arch")
            ensure_packages "claude-desktop"
            ;;
          "debian")
            curl -fLO "https://downloads.claude.ai/claude-desktop/apt/stable/$(curl -s "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-$(dpkg --print-architecture)/Packages" | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | sort -V | tail -n 1 | cut -d' ' -f2)"
            ensure_packages ./claude-desktop_*.deb
            rm -rfv claude-desktop_*.deb
            ;;
          "fedora")
            curl -fLO "https://downloads.claude.ai/claude-desktop/apt/stable/$(curl -s "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-$(dpkg --print-architecture)/Packages" | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | sort -V | tail -n 1 | cut -d' ' -f2)"
            ensure_packages ./claude-desktop_*.rpm
            rm -rfv claude-desktop_*.rpm
            ;;
          "mac")
            ensure_packages "claude" "--cask"
            ;;
          esac
        fi
        ;;
      "OpenCode")
        if [ "$IS_WSL" = "true" ]; then
          winget.exe install -e --id SST.opencode
        else
          case "$DETECTED_DISTRO" in
          "mac")
            ensure_packages "opencode-desktop" "--cask"
            ;;
          "arch")
            ensure_packages "opencode-desktop-bin"
            ;;
          "debian")
            OPENCODE_DESKTOP_PACKAGE="/tmp/opencode-desktop.deb"
            if [ "$SYSTEM_ARCH" = "arm64" ]; then
              OPENCODE_DEB_URL="https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-arm64.deb"
            else
              OPENCODE_DEB_URL="https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-amd64.deb"
            fi
            curl -fL "$OPENCODE_DEB_URL" -o "$OPENCODE_DESKTOP_PACKAGE"
            ensure_packages "$OPENCODE_DESKTOP_PACKAGE"
            rm -rfv "$OPENCODE_DESKTOP_PACKAGE"
            ;;
          "fedora")
            OPENCODE_DESKTOP_PACKAGE="/tmp/opencode-desktop.rpm"
            if [ "$SYSTEM_ARCH" = "arm64" ]; then
              OPENCODE_RPM_URL="https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-aarch64.rpm"
            else
              OPENCODE_RPM_URL="https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-x86_64.rpm"
            fi
            curl -fL "$OPENCODE_RPM_URL" -o "$OPENCODE_DESKTOP_PACKAGE"
            ensure_packages "$OPENCODE_DESKTOP_PACKAGE"
            rm -rfv "$OPENCODE_DESKTOP_PACKAGE"
            ;;
          esac
        fi
        ;;
      "Ollama")
        case "$DETECTED_DISTRO" in
        "mac")
          ensure_packages "ollama" "--cask"
          ;;
        *)
          curl -fsSL https://ollama.com/install.sh | sh
          ;;
        esac
        ;;
      "LM Studio")
        if [ "$IS_WSL" = "true" ]; then
          winget.exe install -e --id ElementLabs.LMStudio
        else
          case "$DETECTED_DISTRO" in
          "mac")
            ensure_packages "lm-studio" "--cask"
            ;;
          *)
            case "$DETECTED_DISTRO" in
            "debian" | "fedora")
              ensure_packages "fuse fuse-libs"
              ;;
            "arch")
              ensure_packages "fuse"
              ;;
            esac
            APP_IMAGE_FILENAME="lm-studio.AppImage"
            APP_NAME="LM Studio"
            EXECUTABLE_PATH="/usr/bin/$APP_IMAGE_FILENAME"
            sudo curl -fL "https://lmstudio.ai/download/latest/linux/$URL_ARCH" -o "$EXECUTABLE_PATH"
            sudo chmod +x "$EXECUTABLE_PATH"
            RAW_ICON="/usr/share/icons/hicolor/scalable/apps/lm-studio.webp"
            sudo rm -rfv $RAW_ICON
            sudo curl -fL "https://thanhtunguet.info/assets/img/lmstudio.webp" -o "$RAW_ICON"
            DESKTOP_ENTRY_DIR="$HOME/.local/share/applications"
            sudo rm -rfv "$DESKTOP_ENTRY_DIR/$APP_NAME.desktop"
            cat << EOF > "$DESKTOP_ENTRY_DIR/$APP_NAME.desktop"
[Desktop Entry]
Name=$APP_NAME
Comment=Local LLM Interface
Exec=$EXECUTABLE_PATH --no-sandbox
Icon=$RAW_ICON
Type=Application
Terminal=false
Categories=Development;AI;Utility;
StartupNotify=true
EOF
            chmod +x "$DESKTOP_ENTRY_DIR/$APP_NAME.desktop"
            update-desktop-database "$DESKTOP_ENTRY_DIR"
            ;;
          esac
        fi
        ;;
    esac
    menu
  done
}

main "$@"
