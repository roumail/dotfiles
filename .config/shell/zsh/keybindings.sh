# bindkey '^G' list-expand prevents binding to work on mac, hence removing this here
bindkey -r '^G'

# TAB cycles through completions (menu-complete); fzf's widget takes `**<TAB>`
# and hands every other TAB to menu-complete
if zle -l fzf-completion; then
  fzf_default_completion=menu-complete
  bindkey '^I'  fzf-completion
else
  bindkey '^I'  menu-complete
fi
bindkey '^[[Z'  reverse-menu-complete
# Arrow keys: history prefix search (history-search-backward/forward)
bindkey '^[[A'  history-beginning-search-backward
bindkey '^[[B'  history-beginning-search-forward
# Alt+Backspace: delete last path component (unix-filename-rubout)
bindkey '\e^?'  backward-kill-word
# Alt+d: delete next word (kill-word); vi insert mode has no binding for it
bindkey '\ed'   kill-word
# Ctrl+K / Ctrl+U: delete to line end / start, kept off the system clipboard.
# zsh-vi-mode's Ctrl+U reads its legacy-undo setting "false" as on, so it
# deletes the whole line and copies it (ZVM_SYSTEM_CLIPBOARD_ENABLED).
bindkey '^K'    kill-line
bindkey '^U'    backward-kill-line

# ai and aid (common/functions.sh) take the rest of the line as typed, as
# :Ai does in Vim: unquoted, zsh would end it at a #source
# (interactivecomments), wait at an apostrophe and glob a ?. Quoted whole
# before it runs; a line recalled from history is quoted already. So does an
# alias for either (local/aliases.sh.example).
function _ai_raw_line {
  [[ $BUFFER =~ '^([^ ]+) +(.*[^ ])' ]] || return 0
  local cmd=$match[1] rest=$match[2]
  [[ $cmd == (ai|aid) || ${aliases[$cmd]-} == (ai|aid) ]] || return 0
  [[ ${(qq)${(Q)rest}} == "$rest" ]] || BUFFER="$cmd ${(qq)rest}"
}
# Once, before zsh-vi-mode's init, which keeps this zle-line-finish inside
# its own; again (from zvm_after_init) it would replace zsh-vi-mode's
autoload -Uz add-zle-hook-widget
() {
  local hooks
  zstyle -a zle-line-finish widgets hooks
  [[ " ${hooks[*]} " == *:_ai_raw_line\ * ]] || add-zle-hook-widget line-finish _ai_raw_line
}

