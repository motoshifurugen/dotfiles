# mfurugen's Dotfiles

Dear Future Me

How are you doing? This repository contains configuration files to automatically set up your preferred development environment on macOS.

## Features

- zsh configuration (including Starship prompt)

## Setup Instructions

1. Clone this repository:
```zsh
git clone https://github.com/motoshifurugen/dotfiles.git
cd dotfiles
```

1. Set up configurations:
```zsh
chmod +x ./setup/setup.zsh
./setup/setup.zsh
```

## Notes

### 共有Mac（Homebrewが別ユーザー所有）の場合

会社Macなどで `/opt/homebrew` が別の管理者ユーザー所有になっていると、brew でのインストール・更新はスキップされます（既存パッケージはそのまま使えます）。すべて入れたい場合は管理者権限で以下を実行してから再実行してください:

```zsh
sudo chown -R $(whoami) $(brew --prefix)
```

### Claude Code

`claude` コマンド（Claude Code CLI）は `08_claude_code.zsh` がネイティブインストーラで `~/.local/bin` に導入します（sudo・Homebrew 権限不要）。セットアップ後、新しいターミナルで `claude` を実行して初回ログインしてください。
