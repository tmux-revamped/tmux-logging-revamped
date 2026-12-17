# shellcheck shell=bash

_logging_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_logging_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _logging_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  --rolling)
    _logging_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --color)
    _logging_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --output-only)
    _logging_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --menu-key | --toggle-key | --save-key | --screenshot-key | --label-key | --window-key | --clear-key | --tail-key | --search-key | --path | --prompt-pattern | --pager | --retain-days | --retain-max | --status-on | --status-off | --medium | --compact)
    return
    ;;
  *) ;;
  esac

  _logging_revamped_reply -W "apply list toggle save screenshot label window clear tail search copy compress prune status doctor version help --json --theme --menu-key --toggle-key --save-key --screenshot-key --label-key --window-key --clear-key --tail-key --search-key --path --rolling --color --output-only --prompt-pattern --pager --retain-days --retain-max --status-on --status-off --medium --compact" -- "${cur}" || :
}

complete -F _logging_revamped logging-revamped
