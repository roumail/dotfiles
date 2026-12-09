#!/usr/bin/env bash
# Bash-specific completion setup

# fzf bash/zsh completion
[ -f ~/.fzf.bash ] && source ~/.fzf.bash
# slides, handoff: their subcommands, read from their help (bash shows no descriptions;
# zsh does, see zsh/functions)
_help_subcommands() {
  local cur=${COMP_WORDS[COMP_CWORD]}
  if [ "$COMP_CWORD" -eq 1 ]; then
    COMPREPLY=($(compgen -W "$("$1" help 2>/dev/null | sed -nE 's/^  ([a-z][a-z-]*).*/\1/p')" -- "$cur"))
  elif [ "$1" = handoff ] && [ "$COMP_CWORD" -eq 2 ]; then
    case ${COMP_WORDS[1]} in
      edit | build | archive)  # folders only once the word is a path
        case $cur in
          */* | .* | '~'*) COMPREPLY=($(compgen -d -- "$cur")) ;;
          *) COMPREPLY=($(compgen -W "$(handoff list 2>/dev/null | cut -f1 | sed 's|^[^/]*/||')" -- "$cur")) ;;
        esac ;;
      unarchive)
        COMPREPLY=($(compgen -W "$(handoff list archived 2>/dev/null | cut -f1 | sed 's|^[^/]*/||')" -- "$cur")) ;;
      list)
        COMPREPLY=($(compgen -W "-a active archived all" -- "$cur")) ;;
      import | scope)
        COMPREPLY=($(compgen -f -- "$cur")) ;;
    esac
  else
    COMPREPLY=($(compgen -f -- "$cur"))
  fi
}
complete -F _help_subcommands slides handoff
