setopt prompt_subst
autoload -U colors && colors
autoload -U add-zsh-hook

function theme_precmd {
  local TERMWIDTH=$((COLUMNS - ${ZLE_RPROMPT_INDENT:-1}))
  typeset -g PR_PWDLEN=""
  local promptsize=${#${(%):---(%n@%m:%l)---()--}}
  local pwdsize=${#${(%):-%~}}
  local rubypromptsize=${#${(%)$(ruby_prompt_info)}}
  local venvpromptsize=$((${#$(virtualenv_prompt_info)}))
  local condapromptsize=$((${#$(conda_prompt_info)}))

  if (( promptsize + rubypromptsize + pwdsize + venvpromptsize + condapromptsize > TERMWIDTH )); then
    (( PR_PWDLEN = TERMWIDTH - promptsize ))
  fi

  local fw=$((TERMWIDTH - promptsize - pwdsize - rubypromptsize - venvpromptsize - condapromptsize))
  ((fw < 0)) && fw=0
  typeset -g PR_FILLBAR="\${(l:${fw}::─:)}"
}

add-zsh-hook precmd theme_precmd

# Git prompt
ZSH_THEME_GIT_PROMPT_PREFIX=" on %{$fg[green]%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_DIRTY=""
ZSH_THEME_GIT_PROMPT_CLEAN=""
ZSH_THEME_GIT_PROMPT_ADDED="%{$fg[green]%} %{%G✚%}"
ZSH_THEME_GIT_PROMPT_MODIFIED="%{$fg[blue]%} %{%G✹%}"
ZSH_THEME_GIT_PROMPT_DELETED="%{$fg[red]%} %{%G✖%}"
ZSH_THEME_GIT_PROMPT_RENAMED="%{$fg[magenta]%} %{%G➜%}"
ZSH_THEME_GIT_PROMPT_UNMERGED="%{$fg[yellow]%} %{%G═%}"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{$fg[cyan]%} %{%G✭%}"

# Bold color shortcuts (using terminfo)
zmodload zsh/terminfo
for color in RED GREEN YELLOW BLUE MAGENTA CYAN WHITE GREY; do
  typeset -g PR_$color="%{$terminfo[bold]$fg[${(L)color}]%}"
  typeset -g PR_LIGHT_$color="%{$fg[${(L)color}]%}"
done
PR_NO_COLOUR="%{$terminfo[sgr0]%}"

# Titlebar
case $TERM in
  xterm*)
    PR_TITLEBAR=$'%{\e]0;%(!.-=*[ROOT]*=- | .)%n@%m:%~ | ${COLUMNS}x${LINES} | %y\a%}'
    ;;
  *)
    PR_TITLEBAR=""
    ;;
esac

PROMPT='${(e)PR_TITLEBAR}'\
'${PR_CYAN}┌─${PR_GREY}('\
'${PR_GREEN}%${PR_PWDLEN}<...<%~%<<'\
'${PR_GREY})$(virtualenv_prompt_info)$(ruby_prompt_info)$(conda_prompt_info)${PR_CYAN}──${(e)PR_FILLBAR}─${PR_GREY}('\
'${PR_CYAN}%(!.%SROOT%s.%n)${PR_GREY}@${PR_GREEN}%m:%l'\
'${PR_GREY})${PR_CYAN}─┐
'\
'${PR_CYAN}└─${PR_BLUE}('\
'${PR_YELLOW}%D{%H:%M:%S}'\
'${PR_LIGHT_BLUE}%{$reset_color%}$(git_prompt_info)$(git_prompt_status)${PR_BLUE})${PR_CYAN}──>${PR_NO_COLOUR} '

return_code="%(?..%{$fg[red]%}%? ↵ %{$reset_color%})"
RPROMPT=' $return_code'\
'${PR_CYAN}─${PR_BLUE}─('\
'${PR_YELLOW}%D{%a,%b%d}'\
'${PR_BLUE})─${PR_CYAN}─┘${PR_NO_COLOUR}'
