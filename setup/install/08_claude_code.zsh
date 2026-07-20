#!/bin/zsh

source "${HOME}/dotfiles/setup/util.zsh"

# macOS以外（CI等）ではこのステップをスキップ
if ! util::is_mac; then
  util::info "macOS以外の環境のため、Claude Codeのセットアップをスキップします。"
  return 0 2>/dev/null || exit 0
fi

util::info "Claude Code CLIのセットアップを開始します..."

#----------------------------------------------------------
# Claude Code CLI（ターミナルの claude コマンド）
#
# ネイティブインストーラを使う理由:
#   - ~/.local/bin に入るため sudo も Homebrew の書き込み権限も不要
#     （会社Mac等で /opt/homebrew が別ユーザー所有でも動く）
#   - Node.js / npm に依存しない・自動アップデート付き
#----------------------------------------------------------
if util::has "claude" || [[ -x "${HOME}/.local/bin/claude" ]]; then
  util::info "Claude Code は既にインストールされています。スキップします。"
else
  util::info "Claude Code をインストールします（native installer → ~/.local/bin）..."
  if curl -fsSL https://claude.ai/install.sh | bash; then
    util::info "Claude Code をインストールしました。"
  else
    util::warning "Claude Code のインストールに失敗しました。ネットワークを確認して再実行するか、"
    util::warning "手動で以下を実行してください: curl -fsSL https://claude.ai/install.sh | bash"
  fi
fi

# PATH を .zshrc に永続化（インストーラも追記するが、冪等に保証しておく）
if ! grep -q 'HOME/.local/bin' "${HOME}/.zshrc" 2>/dev/null; then
  cat >> "${HOME}/.zshrc" << 'EOF'

# Claude Code (native installer)
export PATH="$HOME/.local/bin:$PATH"
EOF
  util::info "~/.local/bin をPATHに追加しました。"
fi

util::info "Claude Code CLIのセットアップが完了しました！"
util::info "新しいターミナルで 'claude' を実行し、初回はブラウザでログインしてください（Pro/Maxアカウント）。\n"
