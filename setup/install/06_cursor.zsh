#!/bin/zsh

source "${HOME}/dotfiles/setup/util.zsh"

# macOS以外（CI等）ではこのステップをスキップ
if ! util::is_mac; then
  util::info "macOS以外の環境のため、Cursorのセットアップをスキップします。"
  return 0 2>/dev/null || exit 0
fi

util::info "Cursorのセットアップを開始します..."

# CursorはVSCodeのフォークのため、VSCodeと同じ拡張機能リスト・設定を流用する
VSCODE_DIR="${HOME}/dotfiles/.vscode"
EXTENSIONS_FILE="${VSCODE_DIR}/extensions.zsh"
SOURCE_SETTINGS="${VSCODE_DIR}/settings.json"

CURSOR_APP="/Applications/Cursor.app"
CURSOR_BIN="${CURSOR_APP}/Contents/Resources/app/bin/cursor"

#----------------------------------------------------------
# cursorコマンドの確認
#----------------------------------------------------------
if [[ ! -d "$CURSOR_APP" ]]; then
  util::warning "Cursorがインストールされていません。02_gui_apps.zshで導入してください。拡張機能のインストールをスキップします。"
  SKIP_EXTENSIONS=1
elif [[ ! -f "$CURSOR_BIN" ]]; then
  util::warning "cursorコマンド（${CURSOR_BIN}）が見つかりません。拡張機能のインストールをスキップします。"
  SKIP_EXTENSIONS=1
else
  util::info "Cursorが見つかりました。"
  # .zshrc に cursor コマンドのPATH統合を追記（永続化）
  if ! grep -q "# Cursor command integration" "${HOME}/.zshrc" 2>/dev/null; then
    cat >> "${HOME}/.zshrc" << 'EOF'

# Cursor command integration
if [[ -f "/Applications/Cursor.app/Contents/Resources/app/bin/cursor" && ! $(command -v cursor) ]]; then
    export PATH="$PATH:/Applications/Cursor.app/Contents/Resources/app/bin"
fi
EOF
    util::info "cursorコマンドのPATH統合を.zshrcに追加しました。"
  fi
fi

#----------------------------------------------------------
# 拡張機能をインストール（extensions.zsh を流用）
#----------------------------------------------------------
extensions=()
if [[ -f "$EXTENSIONS_FILE" ]]; then
  while IFS= read -r line; do
    if [[ -n "$line" && ! "$line" =~ ^# ]]; then
      extension_id=$(echo "$line" | awk '{print $1}')
      [[ -n "$extension_id" ]] && extensions+=("$extension_id")
    fi
  done < "$EXTENSIONS_FILE"
fi

# Cursor(OpenVSX)には存在しないMS専有拡張。試すだけ無駄なので最初からスキップ（❌ノイズ防止）
cursor_unavailable=(
  dgeibi.alias-tool           # OpenVSXに未登録
  ms-vsliveshare.vsliveshare  # Microsoft専有ライセンスでOpenVSXに無い
)

if [[ ${#extensions[@]} -gt 0 && -z "$SKIP_EXTENSIONS" ]]; then
  util::info "Cursorに拡張機能をインストールしています...\n"
  installed_extensions=$("$CURSOR_BIN" --list-extensions 2>/dev/null || echo "")
  success_count=0; skip_count=0; fail_count=0

  for extension in "${extensions[@]}"; do
    extension_lower=$(echo "$extension" | tr '[:upper:]' '[:lower:]')
    installed_lower=$(echo "$installed_extensions" | tr '[:upper:]' '[:lower:]')

    if (( ${cursor_unavailable[(Ie)$extension]} )); then
      util::info "⏭️ ${extension} は Cursor のマーケットプレイスに無いためスキップします。"
      ((skip_count++)); continue
    fi

    if echo "$installed_lower" | grep -q "^${extension_lower}$"; then
      util::info "⏭️ ${extension} は既にインストールされています。スキップします。"
      ((skip_count++)); continue
    fi

    util::info "拡張機能をインストール中: ${extension}..."
    if "$CURSOR_BIN" --install-extension "${extension}" --force &> /dev/null; then
      util::info "✅ ${extension} のインストールに成功しました。"
      ((success_count++))
    else
      # Cursor(OpenVSX)にはMS独自の一部拡張が無い場合がある
      util::warning "❌ ${extension} のインストールに失敗しました（Cursorのマーケットプレイスに無い可能性）。"
      ((fail_count++))
    fi
    sleep 1
  done

  util::info "\n拡張機能のインストール結果:"
  util::info "✅ 成功: ${success_count}  ⏭️ スキップ: ${skip_count}  ❌ 失敗: ${fail_count}  📊 合計: ${#extensions[@]}"
else
  [[ -n "$SKIP_EXTENSIONS" ]] && util::warning "拡張機能のインストールをスキップしました。"
fi

#----------------------------------------------------------
# 設定ファイルを更新（settings.json を流用）
#----------------------------------------------------------
util::info "Cursor設定を更新しています..."
CURSOR_SETTINGS_DIR="${HOME}/Library/Application Support/Cursor/User"
SETTINGS_FILE="${CURSOR_SETTINGS_DIR}/settings.json"

if [[ ! -d "$CURSOR_SETTINGS_DIR" ]]; then
  mkdir -p "$CURSOR_SETTINGS_DIR"
  util::info "Cursor設定ディレクトリを作成しました: $CURSOR_SETTINGS_DIR"
fi

if [[ -f "$SOURCE_SETTINGS" ]]; then
  if [[ -f "$SETTINGS_FILE" ]]; then
    cp "$SETTINGS_FILE" "${SETTINGS_FILE}.bak" 2>/dev/null || true
    util::info "既存のCursor設定ファイルをバックアップしました。"
  fi
  cp "$SOURCE_SETTINGS" "$SETTINGS_FILE" 2>/dev/null || true
  chmod 644 "$SETTINGS_FILE" 2>/dev/null || true
  util::info "Cursor設定ファイルを更新しました。"
else
  util::warning "元のsettings.jsonが見つかりません。Cursor設定のコピーをスキップしました。"
fi

util::info "Cursorのセットアップが完了しました！\n"
