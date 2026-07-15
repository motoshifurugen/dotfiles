#!/bin/zsh

source "${HOME}/dotfiles/setup/util.zsh"

# macOS以外（CI等）ではこのステップをスキップ
if ! util::is_mac; then
  util::info "macOS以外の環境のため、RunCat Neoのセットアップをスキップします。"
  return 0 2>/dev/null || exit 0
fi

util::info "RunCat Neoのセットアップを開始します..."

RUNCAT_APP_ID=6757801838   # App Store: RunCat Neo（要 macOS 26以上）

#----------------------------------------------------------
# RunCat Neo 本体（App Store経由）
#----------------------------------------------------------
if [[ -d "/Applications/RunCat Neo.app" ]]; then
  util::info "RunCat Neo は既にインストールされています。"
elif util::has "mas"; then
  util::info "App Store から RunCat Neo をインストールします（sudo/サインインが必要な場合があります）..."
  if ! mas install "${RUNCAT_APP_ID}"; then
    util::warning "mas でのインストールに失敗しました。App Store から手動で取得してください:"
    util::warning "  open 'macappstore://apps.apple.com/app/id${RUNCAT_APP_ID}'"
  fi
else
  util::warning "mas が見つかりません（01_brew.zsh で導入されます）。App Store から手動で取得してください:"
  util::warning "  open 'macappstore://apps.apple.com/app/id${RUNCAT_APP_ID}'"
fi

#----------------------------------------------------------
# Claude Code 使用率を表示する statusLine 連携
#   Claude Code の statusLine が実行されるたびに
#   ~/.claude/runcat-usage.json（RunCat Neoのカスタムメトリクス形式）を書き出す。
#----------------------------------------------------------
CLAUDE_DIR="${HOME}/.claude"
SRC_SCRIPT="${HOME}/dotfiles/claude/runcat-statusline.py"
DST_SCRIPT="${CLAUDE_DIR}/runcat-statusline.py"
SETTINGS="${CLAUDE_DIR}/settings.json"

if [[ -f "$SRC_SCRIPT" ]]; then
  mkdir -p "$CLAUDE_DIR"
  cp "$SRC_SCRIPT" "$DST_SCRIPT"
  chmod +x "$DST_SCRIPT"
  util::info "statusLine スクリプトを配置しました: $DST_SCRIPT"

  # settings.json に statusLine を設定（既存キーは保持、他のstatusLineがあれば警告）
  python3 - "$SETTINGS" "$DST_SCRIPT" <<'PY'
import json, sys, pathlib
settings_path = pathlib.Path(sys.argv[1])
script_path = sys.argv[2]
data = {}
if settings_path.exists():
    try:
        data = json.loads(settings_path.read_text())
    except Exception:
        data = {}
existing = data.get("statusLine")
if existing and existing.get("command") not in (None, script_path):
    print("WARN: 既存の statusLine 設定が見つかりました。RunCat連携とマージが必要です:")
    print("      現在: " + str(existing.get("command")))
    print("      RunCat連携を有効にするには両方の処理を行う1つのスクリプトにまとめてください。")
else:
    data["statusLine"] = {"type": "command", "command": script_path}
    settings_path.parent.mkdir(parents=True, exist_ok=True)
    settings_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print("OK: settings.json に statusLine を設定しました。")
PY
else
  util::warning "statusLine スクリプトが見つかりません: $SRC_SCRIPT"
fi

#----------------------------------------------------------
# 最後の案内（RunCat Neo側のGUI設定は手動が必要）
#----------------------------------------------------------
util::info "RunCat Neoのセットアップが完了しました！"
util::info "最後にRunCat Neo側で手動設定してください（GUIのため自動化不可）:"
util::info "  設定 → Metrics → Custom Metrics → Add JSON Source →"
util::info "  ~/.claude/runcat-usage.json を選択"
util::info "Claude Codeを1ターン動かすとカードが更新されます。\n"
