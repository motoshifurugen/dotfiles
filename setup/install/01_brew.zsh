#!/bin/zsh

source "${HOME}/dotfiles/setup/util.zsh"

# macOS以外（CI等）ではこのステップをスキップ
if ! util::is_mac; then
  util::info "macOS以外の環境のため、Brewのセットアップをスキップします。"
  return 0 2>/dev/null || exit 0
fi

util::info "Brewのセットアップを開始します..."

export HOMEBREW_NO_AUTO_UPDATE=1

# Check if Xcode Command Line Tools are installed
if ! xcode-select -p &> /dev/null; then
    util::info "Xcode Command Line Toolsが見つかりません。インストール中..."
    xcode-select --install
    util::info "インストールが完了するまでお待ちください。その後、このスクリプトを再度実行してください。"
    exit 1
fi

# Install Homebrew if missing (original script assumed brew was already present)
if ! util::has "brew"; then
    util::info "Homebrewが見つかりません。インストールします..."
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Apple Silicon / Intel の両方でPATHを通す
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

if ! util::has "brew"; then
    util::error "Homebrewのインストールに失敗しました。手動で導入してから再実行してください。"
    exit 1
fi

# ~/.zshrc に brew の PATH 設定を追記（Apple Silicon）
if [[ -x /opt/homebrew/bin/brew ]] && ! grep -q "brew shellenv" "${HOME}/.zshrc" 2>/dev/null; then
    echo -e "\n# Homebrew\neval \"\$(/opt/homebrew/bin/brew shellenv)\"" >> "${HOME}/.zshrc"
fi

# Check Xcode version if installed but only display warning without asking
if [ -d "/Applications/Xcode.app" ]; then
    xcode_version=$(defaults read /Applications/Xcode.app/Contents/Info.plist CFBundleShortVersionString 2>/dev/null || echo "0")
    if [ "$(printf '%s\n' "16.0" "$xcode_version" | sort -V | head -n1)" = "16.0" ]; then
        util::info "Xcodeバージョン $xcode_version は互換性があります。"
    else
        util::info "警告: Xcodeバージョン $xcode_version は古いです。App StoreからXcode 16.0以上への更新をお勧めします。"
        util::info "または、特に必要でない場合はXcodeを削除することもできます。"
        util::info "インストールを続行します..."
        # 確認なしで自動的に続行
    fi
fi

# Note about font installation
util::info "Nerd Fontsを直接インストールします（非推奨のcask-fontsタップは使用しません）"

formulas=(
    fzf          # Fuzzy finder
    git          # Version control system
    zsh          # Shell
    yarn         # JavaScript package manager
    sheldon      # Shell plugin manager
    starship     # Customizable prompt
    uv           # Python package manager
    tmux         # Terminal multiplexer
    openssl@3    # OpenSSL (newer version, replacing openssl@1.1)
    mas          # Mac App Store CLI（App Store配布アプリのインストール用）
    gh           # GitHub CLI（認証・PR操作）
)

# Install Nerd Fonts
util::info "Nerd Fontsをインストール中..."
casks=(
    font-hack-nerd-font      # Programming font
    font-fira-code-nerd-font # Another programming font
)

brew upgrade || true  # Continue even if upgrade fails

for formula in "${formulas[@]}"; do
    brew install "${formula}" || util::info "${formula}のインストールに失敗しました。続行します..."
done

for cask in "${casks[@]}"; do
    brew install --cask "${cask}" || util::info "${cask}のインストールに失敗しました。続行します..."
done

util::info "Brewのセットアップが完了しました！\n"
