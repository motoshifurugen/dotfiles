#!/bin/zsh

source "${HOME}/dotfiles/setup/util.zsh"

# macOS以外（CI等）ではこのステップをスキップ
if ! util::is_mac; then
  util::info "macOS以外の環境のため、React Native環境のセットアップをスキップします。"
  return 0 2>/dev/null || exit 0
fi

util::info "React Native開発環境のセットアップを開始します..."

# Homebrew関連の確認
if ! util::has "brew"; then
  util::error "Homebrewがインストールされていません"
  util::info "先に01_brew.zshスクリプトを実行してください"
  exit 1
fi

#----------------------------------------------------------
# 基本ツール
#----------------------------------------------------------
# Node.js（最新のLTS）
util::info "Node.jsをインストール中..."
if ! brew list node &>/dev/null; then
  util::brew_mutate brew install node
else
  util::info "Node.jsは既にインストールされています"
fi

# Watchman（ファイル変更検知用）
util::info "Watchmanをインストール中..."
if ! brew list watchman &>/dev/null; then
  util::brew_mutate brew install watchman
else
  util::info "Watchmanは既にインストールされています"
fi

# CocoaPods（iOSアプリのライブラリ管理用）
util::info "CocoaPodsをインストール中..."
if ! util::has "pod"; then
  util::brew_mutate brew install cocoapods
else
  util::info "CocoaPodsは既にインストールされています"
fi

#----------------------------------------------------------
# iOS（Xcode）
#----------------------------------------------------------
if [ -d "/Applications/Xcode.app" ]; then
  util::info "Xcodeが見つかりました"
else
  util::warning "Xcodeが見つかりません。iOSビルドにはApp StoreからのXcodeが必要です"
  if [[ ${FORCE} = 1 ]]; then
    util::info "自動モードのため、Xcodeなしで続行します（iOS実機/シミュレータビルドは後で要対応）"
  fi
fi

# Xcodeコマンドラインツールの確認
if ! xcode-select -p &>/dev/null; then
  util::info "Xcodeコマンドラインツールをインストール中..."
  xcode-select --install
else
  util::info "Xcodeコマンドラインツールは既にインストールされています"
fi

#----------------------------------------------------------
# Android（Android Studio）
#----------------------------------------------------------
util::info "Android Studioのセットアップ中..."
if ! brew list --cask android-studio &>/dev/null; then
  util::brew_mutate brew install --cask android-studio
  util::info "Android Studioがインストールされました。初回起動時にSDKをインストールしてください。"
else
  util::info "Android Studioは既にインストールされています"
  # 注意: 自動upgradeは行わない（共有Macで権限エラーになる上、セットアップの責務外。
  #        更新したいときは手動で: brew upgrade --cask android-studio）
fi

# adb などの platform-tools
if ! util::has "adb"; then
  util::info "Android Platform Tools（adb）をインストール中..."
  util::brew_mutate brew install --cask android-platform-tools
fi

# Android SDK の場所を確認
ANDROID_SDK_LOCATIONS=(
  "$HOME/Library/Android/sdk"
  "$HOME/Android/Sdk"
)
ANDROID_SDK_FOUND=false
for location in "${ANDROID_SDK_LOCATIONS[@]}"; do
  if [ -d "$location" ]; then
    ANDROID_SDK_PATH="$location"
    ANDROID_SDK_FOUND=true
    break
  fi
done
if $ANDROID_SDK_FOUND; then
  util::info "Android SDKが見つかりました: $ANDROID_SDK_PATH"
else
  util::warning "Android SDKが見つかりません。Android Studioを起動してSDKをインストールしてください。"
fi

#----------------------------------------------------------
# JDK（React NativeはJDK 17を推奨）
#----------------------------------------------------------
util::info "JDK 17をインストール中..."
if ! brew list openjdk@17 &>/dev/null; then
  util::brew_mutate brew install openjdk@17
  util::info "OpenJDK 17がインストールされました。システムに認識させるには以下を手動実行してください："
  util::info "  sudo ln -sfn $(brew --prefix)/opt/openjdk@17/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-17.jdk"
  if ! grep -q "openjdk@17/bin" "${HOME}/.zshrc"; then
    cat << 'EOF' >> "${HOME}/.zshrc"

# OpenJDK 17設定
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"
export CPPFLAGS="-I/opt/homebrew/opt/openjdk@17/include"
EOF
    util::info "OpenJDK 17の環境変数を.zshrcに追加しました"
  fi
else
  util::info "JDK 17は既にインストールされています"
fi

#----------------------------------------------------------
# 環境変数（Android）
#----------------------------------------------------------
util::info "環境変数を設定中..."
if ! grep -q "ANDROID_HOME" "${HOME}/.zshrc"; then
  cat << 'EOF' >> "${HOME}/.zshrc"

# React Native環境変数
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
EOF
  util::info "環境変数を.zshrcに追加しました"
fi

#----------------------------------------------------------
# 完了メッセージ
#
# 注意（現代化）:
#   - グローバルの `react-native-cli` / `expo-cli` インストールは廃止しました。
#     現在は npx でプロジェクトごとに最新CLIを使うのが公式推奨です。
#   - Flipper は React Native から標準サポート終了のため導入しません
#     （デバッグは React Native DevTools を使用）。
#----------------------------------------------------------
util::info "React Native開発環境のセットアップが完了しました！"
util::info "Android Studioを起動し、SDKマネージャーでAndroid SDKをインストールしてください。"
util::info ""
util::info "新しいプロジェクトの作成（グローバルインストール不要・npx推奨）:"
util::info "  # React Native（Community CLI）:"
util::info "  npx @react-native-community/cli@latest init MyApp"
util::info "  # Expo（推奨）:"
util::info "  npx create-expo-app@latest MyApp"
util::info ""
util::info "詳細は公式ドキュメント https://reactnative.dev/docs/environment-setup と"
util::info "Expoドキュメント https://docs.expo.dev/get-started/create-a-new-app/ を参照してください。\n"
