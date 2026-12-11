# Luke's config for the Zoomer Shell

# Enable colors and change prompt:
autoload -U colors && colors
PS1="%B%{$fg[red]%}[%{$fg[yellow]%}%n%{$fg[green]%}@%{$fg[blue]%}%M %{$fg[magenta]%}%~%{$fg[red]%}]"
PS1+='%{$fg[yellow]%}$(git_branch_name)'
PS1+='%{$reset_color%}$%b '

# History in cache directory:
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.cache/zsh/history # fix no history preserve: create the folder ~/.cache/zsh/

# set editor
export EDITOR=nvim

# android sdk
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

# The meaning of these options can be found in man page of `zshoptions`.
setopt HIST_IGNORE_ALL_DUPS  # do not put duplicated command into history list
setopt HIST_SAVE_NO_DUPS  # do not save duplicated command
setopt HIST_REDUCE_BLANKS  # remove unnecessary blanks
setopt INC_APPEND_HISTORY_TIME  # append command to history file immediately after execution
setopt EXTENDED_HISTORY  # record command start time

# Basic auto/tab complete:
autoload -U compinit
zstyle ':completion:*' menu select
zmodload zsh/complist
compinit
_comp_options+=(globdots)		# Include hidden files.

# vi mode
bindkey -v
export KEYTIMEOUT=1

# add zoxide cd command
# eval "$(zoxide init zsh)"

# Use vim keys in tab complete menu:
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -v '^?' backward-delete-char

# Find and set branch name var if in git repository.
function git_branch_name()
{
  branch=$(git symbolic-ref HEAD 2> /dev/null | awk 'BEGIN{FS="/"} {print $NF}')
  if [[ $branch == "" ]];
  then
    :
  else
    echo '('$branch')'
  fi
}

# Download youtube sound track as MP3
function ytmp3(){ 
  [[ $# -eq 1 ]] || {
      echo "Usage: ytmp3 <URL> or ytmp3 <videoID>"
      return 1
  }

  yt-dlp -x --audio-format mp3 --audio-quality 0 -P "$HOME/Downloads/YouTube" "$1" \
  && xdg-open "$HOME/Downloads/YouTube"
}
function ytmp3-ff(){ 
  [[ $# -eq 1 ]] || {
      echo "Usage: ytmp3 <URL> or ytmp3 <videoID>"
      return 1
  }

  yt-dlp --cookies-from-browser firefox -x --audio-format mp3 --audio-quality 0 -P "$HOME/Downloads/YouTube" "$1" \
  && xdg-open "$HOME/Downloads/YouTube"
}

# Download youtube as MP4
function ytmp4() {
    [[ $# -eq 1 ]] || {
        echo "Usage: ytmp4 <URL> or ytmp4 <videoID>"
        return 1
    }

    yt-dlp \
        -f "bv*+ba/b" --merge-output-format mp4 \
        -P "$HOME/Downloads/YouTube" "$1" \
        && xdg-open "$HOME/Downloads/YouTube"
}

function ytmp4-ff() {
    [[ $# -eq 1 ]] || {
        echo "Usage: ytmp4 <URL> or ytmp4 <videoID>"
        return 1
    }

    yt-dlp --cookies-from-browser firefox \
        -f "bv*+ba/b" --merge-output-format mp4 \
        -P "$HOME/Downloads/YouTube" "$1" \
        && xdg-open "$HOME/Downloads/YouTube"
}


# Enable substitution in the prompt.
setopt prompt_subst

# Config for prompt. PS1 synonym.


# Change cursor shape for different vi modes.
function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]] ||
     [[ $1 = 'block' ]]; then
    echo -ne '\e[1 q'
  elif [[ ${KEYMAP} == main ]] ||
       [[ ${KEYMAP} == viins ]] ||
       [[ ${KEYMAP} = '' ]] ||
       [[ $1 = 'beam' ]]; then
    echo -ne '\e[5 q'
  fi
}
zle -N zle-keymap-select
zle-line-init() {
    zle -K viins # initiate `vi insert` as keymap (can be removed if `bindkey -V` has been set elsewhere)
    echo -ne "\e[5 q"
}
zle -N zle-line-init
echo -ne '\e[5 q' # Use beam shape cursor on startup.
preexec() { echo -ne '\e[5 q' ;} # Use beam shape cursor for each new prompt.

# Use lf to switch directories and bind it to ctrl-o
lfcd () {
    tmp="$(mktemp)"
    lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir="$(cat "$tmp")"
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}
bindkey -s '^o' 'lfcd\n'

# zip a folder excluding the .git folder
function zipfolder {
    FOLDER=$1
    ZIPFILE=$1
    zip -r "$ZIPFILE.zip" "$FOLDER" -x '*.git*' -x '*/AGENTS.md' -x 'AGENTS.md'
}

# send ntfy to flip5
function ntfy-flip5(){
    curl -d "$1" ntfy.sh/flip5-NV5YQkJ5C8X
}
# send ntfy to all
function ntfy-all(){
    curl -d "$1" ntfy.sh/all-x2UausHp1irL
}

function shower-first () {
printf "Kenai\nJordi\nAgam\n" | shuf | nl -w1 -s'. ' | while read line; do 
  sleep 0.4;
  echo "$line";
done
}


# Edit line in vim with ctrl-e:
autoload edit-command-line; zle -N edit-command-line
bindkey '^e' edit-command-line

# Load aliases and shortcuts if existent.
[ -f "$HOME/.config/shortcutrc" ] && source "$HOME/.config/shortcutrc"
[ -f "$HOME/.zsh_aliases" ] && source "$HOME/.zsh_aliases"

# update $PATH
export PATH="/home/eyal/.local/bin/:$PATH"

# add go bins to path
export PATH="$PATH:$HOME/go/bin/"

# Load zsh-syntax-highlighting; should be last.
# install with: "sudo pacman -S zsh-syntax-highlighting" or get the plugin with: git clone https://github.com/zsh-users/zsh-syntax-highlighting.git
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
# install with: "sudo pacman -S zsh-autosuggestions" or git "clone https://github.com/zsh-users/zsh-autosuggestions.git" 
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null

# load rust
# Only use rustup in interactive shells
if [[ $- == *i* ]]; then
    source "$HOME/.cargo/env"
fi

source /home/eyal/.config/broot/launcher/bash/br

. "$HOME/.local/bin/env"
