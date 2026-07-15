#!/bin/zsh

DOTFILES_DIR=${HOME}/dotfiles

source ${DOTFILES_DIR}/setup/util.zsh

#----------------------------------------------------------
# Clone or update dotfiles
#----------------------------------------------------------
if [[ ! -e ${DOTFILES_DIR} ]]; then
  git clone --recursive https://github.com/motoshifurugen/dotfiles.git ${DOTFILES_DIR}
elif [[ -d ${DOTFILES_DIR}/.git ]] && ! util::is_ci; then
  # gitリポジトリの場合のみ更新（ローカルコピー/CIのときはスキップ）
  (cd ${DOTFILES_DIR} && git pull)
else
  util::info "${DOTFILES_DIR} の更新をスキップします（非gitまたはCI環境）。"
fi

cd ${DOTFILES_DIR}

#----------------------------------------------------------
# Create symbolic links for dotfiles
#
# 注意: 明示的にリンク対象を指定する。
#   - 以前のglob方式は .config/.zshrc 等のドットファイルにマッチせず、
#     代わりに git/ にマッチして ~/.git という危険なリンクを作っていた。
#----------------------------------------------------------

# .zshrc は「実ファイル」として残し、リポジトリの設定を source する形にする。
# （install スクリプトが ~/.zshrc に環境変数などを追記するため、
#   リポジトリ本体を symlink にすると追記がリポジトリを汚染してしまう）
ZSHRC="${HOME}/.zshrc"
SOURCE_LINE="[ -f \"${DOTFILES_DIR}/.zshrc\" ] && source \"${DOTFILES_DIR}/.zshrc\""
if [[ -L ${ZSHRC} ]]; then
  # 旧セットアップで symlink になっていた場合は実ファイルに戻す
  unlink ${ZSHRC}
fi
touch ${ZSHRC}
if ! grep -qF "${DOTFILES_DIR}/.zshrc" "${ZSHRC}"; then
  echo "" >> ${ZSHRC}
  echo "# dotfiles設定を読み込む" >> ${ZSHRC}
  echo "${SOURCE_LINE}" >> ${ZSHRC}
  util::info "~/.zshrc に dotfiles の読み込み設定を追加しました。"
fi

# ~/.config 配下の設定ファイルをリンク（starship.toml など）
if [[ ! -d ${HOME}/.config ]]; then
  mkdir -p ${HOME}/.config
fi
for src in ${DOTFILES_DIR}/.config/*; do
  [[ -e ${src} ]] || continue
  name=${src:t}   # basename
  dst=${HOME}/.config/${name}
  if [[ -L ${dst} ]]; then
    unlink ${dst}
  elif [[ -e ${dst} ]]; then
    mv ${dst} ${dst}.bak
    util::info "既存の ~/.config/${name} を ${name}.bak にバックアップしました。"
  fi
  ln -sfv ${src} ${dst}
done

#----------------------------------------------------------
# Run installation scripts
#----------------------------------------------------------
FORCE=1
. ${DOTFILES_DIR}/setup/install.zsh

#----------------------------------------------------------
# last message
#----------------------------------------------------------
util::info "🎉 全ての設定が完了しました！ターミナルを再起動して、新しい環境を楽しんでください！"
