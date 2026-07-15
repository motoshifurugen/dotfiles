# Gitトレース用のON/OFF切り替えエイリアス
# 注意: トレースは常時ONにしない（毎回のgitコマンドが大量のログを吐くため）。
#       必要なときだけ enable-git-trace で有効化し、disable-git-trace で無効化する。
alias enable-git-trace='export GIT_TRACE=1; export GIT_TRACE_PACK_ACCESS=1; export GIT_TRACE_SETUP=1; echo "git trace: ON"'
alias disable-git-trace='unset GIT_TRACE GIT_TRACE_PACK_ACCESS GIT_TRACE_SETUP; echo "git trace: OFF"'
