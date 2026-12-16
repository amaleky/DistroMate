#!/bin/sh

install_nodejs() {
  if ! command -v npm >/dev/null 2>&1; then
    curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh" | bash
    . ~/.nvm/nvm.sh
    nvm install --lts
  fi
}

main() {
  while :; do
    printf '%s\n' '1) Docker'
    printf '%s\n' '2) Kubectl'
    printf '%s\n' '3) Helm'
    printf '%s\n' '4) K9s'
    printf '%s\n' '5) IDE'
    printf '%s\n' '6) Postman'
    printf '%s\n' '7) NodeJS'
    printf '%s\n' '8) Bun'
    printf '%s\n' '9) Python'
    printf '%s\n' '10) GoLang'
    printf '%s\n' '11) Dotnet'
    printf '%s' 'Enter your choice: '
    IFS= read -r PROGRAMMING_CHOICE_INDEX || return 0
    case "$PROGRAMMING_CHOICE_INDEX" in
      1) PROGRAMMING_CHOICE="Docker" ;;
      2) PROGRAMMING_CHOICE="Kubectl" ;;
      3) PROGRAMMING_CHOICE="Helm" ;;
      4) PROGRAMMING_CHOICE="K9s" ;;
      5) PROGRAMMING_CHOICE="IDE" ;;
      6) PROGRAMMING_CHOICE="Postman" ;;
      7) PROGRAMMING_CHOICE="NodeJS" ;;
      8) PROGRAMMING_CHOICE="Bun" ;;
      9) PROGRAMMING_CHOICE="Python" ;;
      10) PROGRAMMING_CHOICE="GoLang" ;;
      11) PROGRAMMING_CHOICE="Dotnet" ;;
      *) printf '%s\n' "Invalid option $PROGRAMMING_CHOICE_INDEX" >&2; continue ;;
    esac
    info "Installing $PROGRAMMING_CHOICE..."
    case "$PROGRAMMING_CHOICE" in
    "Docker")
      if [ "$IS_WSL" = "true" ]; then
        winget.exe install -e --id Docker.DockerDesktop
        winget.exe install -e --id Docker.DockerCompose
      fi
      case "$DETECTED_DISTRO" in
      "debian")
        curl -fsSL "https://get.docker.com/" | sh
        ensure_packages "docker-compose"
        ;;
      "arch")
        ensure_packages "docker docker-compose"
        ;;
      "fedora")
        sudo dnf-3 config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
        ensure_packages "docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin"
        sudo systemctl start docker
        ;;
      "mac")
        ensure_packages "docker" "--cask"
        ensure_packages "docker-compose"
        ;;
      esac
      if [ "$DETECTED_DISTRO" != "mac" ]; then
        sudo usermod -aG docker $USER
        if command -v dockerd-rootless-setuptool.sh >/dev/null 2>&1; then
          dockerd-rootless-setuptool.sh install
        fi
      fi
      ;;
    "Kubectl")
      case "$DETECTED_DISTRO" in
      "debian")
        sudo curl -fL -o /usr/bin/kubectl "https://dl.k8s.io/release/$(curl -fsSL "https://dl.k8s.io/release/stable.txt")/bin/linux/$SYSTEM_ARCH/kubectl"
        sudo chmod +x /usr/bin/kubectl
        ;;
      "arch")
        ensure_packages "kubectl"
        ;;
      "fedora")
        ensure_packages "kubernetes-client"
        ;;
      "mac")
        ensure_packages "kubectl"
        ;;
      esac
      if [ -f ~/.bashrc ]; then
        if ! grep -q 'export KUBE_EDITOR="vim"' ~/.bashrc; then
          echo 'export KUBE_EDITOR="vim"' >> ~/.bashrc
        fi
      fi
      if [ -f ~/.zshrc ]; then
        if ! grep -q 'export KUBE_EDITOR="vim"' ~/.zshrc; then
          echo 'export KUBE_EDITOR="vim"' >> ~/.zshrc
        fi
      fi
      ;;
    "Helm")
      case "$DETECTED_DISTRO" in
      "debian")
        curl -fsSL "https://get.helm.sh/helm-$(curl -fsSL 'https://get.helm.sh/helm-latest-version')-linux-$SYSTEM_ARCH.tar.gz" | sudo tar -xz --strip-components=1 -C /usr/bin/ "linux-$SYSTEM_ARCH/helm"
        ;;
      *)
        ensure_packages "helm"
        ;;
      esac
      ;;
    "K9s")
      case "$DETECTED_DISTRO" in
      "debian")
        curl -fL "https://github.com/derailed/k9s/releases/latest/download/k9s_linux_$SYSTEM_ARCH.deb" -o "/tmp/k9s.deb"
        ensure_packages "/tmp/k9s.deb"
        rm -rfv "/tmp/k9s.deb"
        ;;
      "arch")
        ensure_packages "k9s"
        ;;
      "fedora")
        curl -fL "https://github.com/derailed/k9s/releases/latest/download/k9s_linux_$SYSTEM_ARCH.rpm" -o "/tmp/k9s.rpm"
        ensure_packages "/tmp/k9s.rpm"
        rm -rfv "/tmp/k9s.rpm"
        ;;
      "mac")
        ensure_packages "derailed/k9s/k9s"
        ;;
      esac
      ;;
    "IDE")
      while :; do
        printf '%s\n' '1) JetBrains'
        printf '%s\n' '2) VSCode'
        printf '%s\n' '3) Antigravity'
        printf '%s\n' '4) Cursor'
        printf '%s\n' '5) Windsurf'
        printf '%s' 'Enter your choice: '
        IFS= read -r IDE_CHOICE_INDEX || return 0
        case "$IDE_CHOICE_INDEX" in
          1) IDE_CHOICE="JetBrains" ;;
          2) IDE_CHOICE="VSCode" ;;
          3) IDE_CHOICE="Antigravity" ;;
          4) IDE_CHOICE="Cursor" ;;
          5) IDE_CHOICE="Windsurf" ;;
          *) printf '%s\n' "Invalid option $IDE_CHOICE_INDEX" >&2; continue ;;
        esac
        info "Installing $IDE_CHOICE..."
        case "$IDE_CHOICE" in
          "JetBrains")
            if [ "$IS_WSL" = "true" ]; then
              winget.exe install -e --id JetBrains.Toolbox
            else
              case "$DETECTED_DISTRO" in
              "debian" | "fedora")
                if [ "$DETECTED_DISTRO" = "debian" ]; then
                  ensure_packages "jq libfuse2 libxi6 libxrender1 libxtst6 mesa-utils libfontconfig libgtk-3-bin tar dbus-user-session"
                elif [ "$DETECTED_DISTRO" = "fedora" ]; then
                  ensure_packages "jq fuse fuse-libs"
                fi
                ensure_packages "jq"
                if [ "$SYSTEM_ARCH" = "arm64" ]; then
                  TOOLBOX_PLATFORM="linuxARM64"
                else
                  TOOLBOX_PLATFORM="linux"
                fi
                TOOLBOX_URL="$(curl -fsSL "https://data.services.jetbrains.com/products/releases?code=TBA&latest=true&type=release" | jq -r ".TBA[0].downloads.$TOOLBOX_PLATFORM.link")"
                curl -fsSL "$TOOLBOX_URL" | sudo tar -xz -C /opt
                sudo rm -rfv /opt/jetbrains-toolbox
                sudo mv -v /opt/jetbrains-toolbox-* /opt/jetbrains-toolbox
                if [ ! -f "/opt/jetbrains-toolbox/bin/toolbox.svg" ]; then
                  sudo curl -fL "https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-icon-theme/master/Papirus/64x64/apps/jetbrains-toolbox.svg" -o "/opt/jetbrains-toolbox/bin/toolbox.svg"
                fi
                /opt/jetbrains-toolbox/bin/jetbrains-toolbox &
                ;;
              "arch")
                if [ "$SYSTEM_ARCH" = "arm64" ]; then
                  ensure_packages "jq fuse2"
                  TOOLBOX_URL="$(curl -fsSL "https://data.services.jetbrains.com/products/releases?code=TBA&latest=true&type=release" | jq -r ".TBA[0].downloads.linuxARM64.link")"
                  curl -fsSL "$TOOLBOX_URL" | sudo tar -xz -C /opt
                  sudo rm -rfv /opt/jetbrains-toolbox
                  sudo mv -v /opt/jetbrains-toolbox-* /opt/jetbrains-toolbox
                  /opt/jetbrains-toolbox/bin/jetbrains-toolbox &
                else
                  ensure_packages "jetbrains-toolbox"
                  if [ ! -f "/opt/jetbrains-toolbox/toolbox.svg" ]; then
                    sudo curl -fL "https://raw.githubusercontent.com/PapirusDevelopmentTeam/papirus-icon-theme/master/Papirus/64x64/apps/jetbrains-toolbox.svg" -o "/opt/jetbrains-toolbox/toolbox.svg"
                    sudo sed -i 's|^Icon=.*|Icon=/opt/jetbrains-toolbox/toolbox.svg|' /usr/share/applications/jetbrains-toolbox.desktop
                  fi
                fi
                ;;
              "mac")
                ensure_packages "jetbrains-toolbox" "--cask"
                ;;
              esac
            fi
            ;;
          "VSCode")
            if [ "$IS_WSL" = "true" ]; then
              winget.exe install -e --id Microsoft.VisualStudioCode
            else
              case "$DETECTED_DISTRO" in
              "debian")
                curl -fL "https://update.code.visualstudio.com/latest/linux-deb-$URL_ARCH/stable" -o "/tmp/vscode.deb"
                ensure_packages "/tmp/vscode.deb"
                rm -rfv "/tmp/vscode.deb"
                ;;
              "arch")
                ensure_packages "visual-studio-code-bin"
                ;;
              "fedora")
                curl -fL "https://update.code.visualstudio.com/latest/linux-rpm-$URL_ARCH/stable" -o "/tmp/vscode.rpm"
                ensure_packages "/tmp/vscode.rpm"
                rm -rfv "/tmp/vscode.rpm"
                ;;
              "mac")
                ensure_packages "visual-studio-code" "--cask"
                ;;
              esac
            fi
            ;;
          "Antigravity")
            if [ "$IS_WSL" = "true" ]; then
              winget.exe install -e --id Google.Antigravity
            else
              case "$DETECTED_DISTRO" in
              "debian")
                sudo mkdir -p /etc/apt/keyrings
                curl -fsSL https://us-central1-apt.pkg.dev/doc/repo-signing-key.gpg | sudo gpg --dearmor -o /etc/apt/keyrings/antigravity-repo-key.gpg
                echo "deb [signed-by=/etc/apt/keyrings/antigravity-repo-key.gpg] https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev/ antigravity-debian main" | sudo tee /etc/apt/sources.list.d/antigravity.list > /dev/null
                sudo apt update
                ensure_packages "antigravity"
                ;;
              "arch")
                ensure_packages "antigravity-bin"
                ;;
              "fedora")
                sudo tee /etc/yum.repos.d/antigravity.repo << EOL
[antigravity-rpm]
name=Antigravity RPM Repository
baseurl=https://us-central1-yum.pkg.dev/projects/antigravity-auto-updater-dev/antigravity-rpm
enabled=1
gpgcheck=0
EOL
                sudo dnf makecache
                ensure_packages "antigravity"
                ;;
              "mac")
                ensure_packages "antigravity" "--cask"
                ;;
              esac
            fi
            ;;
          "Cursor")
            if [ "$IS_WSL" = "true" ]; then
              winget.exe install -e --id Anysphere.Cursor
            else
              case "$DETECTED_DISTRO" in
              "debian")
                curl -fL -o "/tmp/cursor.deb" "$(curl -sL "https://cursor.com/download" | grep -o 'https://[^"]*/linux-'"$URL_ARCH"'-deb/cursor/[^"]*' | head -n 1)"
                ensure_packages "/tmp/cursor.deb"
                rm -rfv "/tmp/cursor.deb"
                ;;
              "arch")
                ensure_packages "cursor-bin"
                ;;
              "fedora")
                curl -fL -o "/tmp/cursor.rpm" "$(curl -sL "https://cursor.com/download" | grep -o 'https://[^"]*/linux-'"$URL_ARCH"'-rpm/cursor/[^"]*' | head -n 1)"
                ensure_packages "/tmp/cursor.rpm"
                rm -rfv "/tmp/cursor.rpm"
                ;;
              "mac")
                ensure_packages "cursor" "--cask"
                ;;
              esac
            fi
            ;;
          "Windsurf")
            if [ "$IS_WSL" = "true" ]; then
              winget.exe install -e --id Codeium.Windsurf
            else
              case "$DETECTED_DISTRO" in
              "debian")
                sudo apt-get install curl gpg
                curl -fsSL "https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/windsurf.gpg" | gpg --dearmor > windsurf-stable.gpg
                sudo install -D -o root -g root -m 644 windsurf-stable.gpg /etc/apt/keyrings/windsurf-stable.gpg
                echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/windsurf-stable.gpg] https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/apt stable main" | sudo tee /etc/apt/sources.list.d/windsurf.list > /dev/null
                rm -f windsurf-stable.gpg
                sudo apt update
                ensure_packages "windsurf"
                ;;
              "arch")
                ensure_packages "windsurf"
                ;;
              "fedora")
                sudo rpm --import https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/yum/RPM-GPG-KEY-windsurf
                cat <<'EOF' | sudo tee /etc/yum.repos.d/windsurf.repo > /dev/null
[windsurf]
name=Windsurf Repository
baseurl=https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/yum/repo/
enabled=1
autorefresh=1
gpgcheck=1
gpgkey=https://windsurf-stable.codeiumdata.com/wVxQEIWkwPUEAGf3/yum/RPM-GPG-KEY-windsurf
EOF
                sudo dnf check-update
                ensure_packages "windsurf"
                ;;
              "mac")
                ensure_packages "windsurf" "--cask"
                ;;
              esac
            fi
            ;;
        esac
      done
      ;;
    "Postman")
      if [ "$IS_WSL" = "true" ]; then
        winget.exe install -e --id Postman.Postman
      else
        case "$DETECTED_DISTRO" in
        "debian" | "arch" | "fedora")
          if [ "$SYSTEM_ARCH" = "arm64" ]; then
            POSTMAN_ARCH="arm64"
          else
            POSTMAN_ARCH="64"
          fi
          curl -fsSL "https://dl.pstmn.io/download/latest/linux_$POSTMAN_ARCH" | sudo tar -xz -C /opt
          cat <<'EOF' | sudo tee /usr/share/applications/postman.desktop > /dev/null
[Desktop Entry]
Encoding=UTF-8
Name=Postman
Exec=/opt/Postman/app/Postman %U
Icon=/opt/Postman/app/resources/app/assets/icon.png
Terminal=false
Type=Application
Categories=Development;
EOF
          ;;
        "mac")
          ensure_packages "postman" "--cask"
          ;;
        esac
      fi
      ;;
    "NodeJS")
      curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh" | bash
      . ~/.nvm/nvm.sh
      nvm install --lts
      npm install --global yarn
      ;;
    "Bun")
      curl -fsSL https://bun.sh/install | bash
      ;;
    "Python")
      case "$DETECTED_DISTRO" in
      "mac")
        ensure_packages "python3"
        brew postinstall python3
        ;;
      "arch")
        ensure_packages "python python-pip"
        ;;
      *)
        ensure_packages "python3 python3-pip"
        ;;
      esac
      if [ -e ~/bin ]; then
        chmod -v +x ~/bin -R
      fi
      if [ -f ~/.bashrc ]; then
        if ! cat ~/.bashrc | grep -q '$HOME/.local/bin:$PATH'; then
          echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
        fi
      fi
      if [ -f ~/.zshrc ]; then
        if ! cat ~/.zshrc | grep -q '$HOME/.local/bin:$PATH'; then
          echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
        fi
      fi
      mkdir -p ~/.pip
      printf '%s\n' '[global]' 'user = true' > ~/.pip/pip.conf
      ;;
    "GoLang")
      case "$DETECTED_DISTRO" in
      "debian")
        ensure_packages "golang-go"
        ;;
      "arch")
        ensure_packages "go"
        ;;
      "fedora")
        ensure_packages "golang"
        ;;
      "mac")
        ensure_packages "go"
        ;;
      esac
      ;;
    "Dotnet")
      case "$DETECTED_DISTRO" in
      "debian")
        ensure_packages "dotnet8"
        ;;
      "arch")
        ensure_packages "dotnet-sdk"
        ;;
      "fedora")
        ensure_packages "dotnet8"
        ;;
      "mac")
        ensure_packages "dotnet-sdk" "--cask"
        ;;
      esac
      ;;
    esac
    menu
  done
}

main "$@"
