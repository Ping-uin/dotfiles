# HACK: ln -s ~/.config/zsh/.zshrc ~/.zshrc

# --- ENV & PATHS ---
export PATH="$HOME/.atuin/bin:$HOME/.config/emacs/bin:$PATH"
[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"
# --- ATUIN SETUP ---
eval "$(atuin init zsh)"

# --- ALIASES ---
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    export CLICOLOR=1
    alias ls='ls -G'
else
    # Linux
    alias ls='ls --color=auto'
fi

# Emacs im Hintergrund starten + auf Ubuntu Wayland erzwingen
if [[ -f /etc/NIXOS ]]; then
    emacs() { command emacs "$@" &! }
else
    emacs() { WAYLAND_DISPLAY=wayland-0 GDK_BACKEND=wayland command emacs "$@" &! }
fi
# alias emacs="emacs & disown"
alias sw="cd $HOME/Documents/sw_workspace"
alias pomo="$HOME/Documents/sw_workspace/yapt/pomo"
alias asw="~/acc_switch/switch_acc.sh"

# --- GIT INFORMATION SETUP ---
autoload -Uz vcs_info
precmd() { vcs_info; }
# Simples Git-Format in Klammern, ohne Farben: (branch) oder (branch|action)
zstyle ':vcs_info:git:*' formats ' (%b)'
zstyle ':vcs_info:git:*' actionformats ' (%b|%a)'
setopt PROMPT_SUBST

# --- PROMPT ---
# Format: user@host:~/pfad (git-branch) $
PROMPT='%n@%m:%~${vcs_info_msg_0_} $ '

# --- HISTORY SETTINGS ---
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

setopt SHARE_HISTORY        # Share history between sessions
setopt HIST_IGNORE_DUPS     # Don't record duplicates
setopt HIST_IGNORE_ALL_DUPS # Remove older duplicates
setopt HIST_FIND_NO_DUPS    # Don't display duplicates when searching
setopt HIST_IGNORE_SPACE    # Don't record commands starting with space
setopt HIST_REDUCE_BLANKS   # Remove superfluous blanks
setopt INC_APPEND_HISTORY   # Append to history immediately

# --- STARTUP (to make active zsh visible) ---

CHARM_PINK=$'\033[38;2;242;93;148m'   # #F25D94
CHARM_YELLOW=$'\033[38;2;243;210;80m' # #F3D250
RESET=$'\033[0m'

# Quotes the penguin can say. Long lines are word-wrapped automatically;
# use $'...\n...' when you want to force the line breaks yourself.
PENGUIN_QUOTES=(
  $'Make it work\nMake it right\nMake it fast'
  $'Structure over function!'
  'Everybody lies.'
)

# Draw the penguin saying $1 (or a random quote from PENGUIN_QUOTES).
# The bubble sizes itself to the text; the beak always points at it.
penguin_say() {
  setopt localoptions extendedglob
  local pad='' text line word cur lb rb
  local cols=${COLUMNS:-80}
  (( cols <= 0 )) && cols=80
  local maxw=$(( cols > 42 ? 26 : (cols > 26 ? cols - 16 : 10) ))
  local -a raw lines bubble penguin
  text=${1:-${PENGUIN_QUOTES[RANDOM % ${#PENGUIN_QUOTES} + 1]}}

  # honour explicit newlines first, then greedy word-wrap each line at $maxw
  raw=( "${(@f)text}" )
  for line in "${raw[@]}"; do
    cur=''
    for word in ${=line}; do
      if [[ -z $cur ]]; then cur=$word
      elif (( ${#cur} + 1 + ${#word} <= maxw )); then cur+=" $word"
      else lines+=( "$cur" ); cur=$word
      fi
    done
    lines+=( "$cur" )
  done

  # a single line gets blank rows above and below, so the bubble keeps
  # its three-row shape and the / \ corners stay visible
  (( ${#lines} == 1 )) && lines=( '' "$lines[1]" '' )

  local n=${#lines} w=0 i
  for line in "${lines[@]}"; do (( ${#line} > w )) && w=${#line}; done

  bubble=( "  ${(l:$((w+1))::_:)pad}" )
  for i in {1..$n}; do
    if   (( i == 1 )); then lb='/' rb='\'
    elif (( i == n )); then lb='\' rb='/'
    else                    lb='|' rb='|'
    fi
    bubble+=( "$lb ${(r:$w:)lines[i]} $rb" )
  done
  bubble+=( "  ${(l:$((w+1))::-:)pad}" )

  penguin=(
    " ${CHARM_PINK}⋈${RESET}_         "
    "( o${CHARM_YELLOW}>${RESET}      < "
    '///\        '
    "\\V${CHARM_YELLOW}_${RESET}/${CHARM_YELLOW}_${RESET}       "
  )

  # the beak (penguin row 2) lines up with the bubble's middle text row
  local po=$(( (n + 1) / 2 - 1 ))
  local rows=$(( (n + 2) > (po + 4) ? (n + 2) : (po + 4) ))
  local r k
  print ""
  for r in {1..$rows}; do
    k=$(( r - po ))
    if (( k >= 1 && k <= 4 )); then line=${penguin[k]}; else line='            '; fi
    (( r <= n + 2 )) && line+=${bubble[r]}
    print -r -- "${line%%[[:space:]]#}"
  done
  print ""
}

penguin_say
