# .bashrc

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

export XDG_CONFIG_HOME="$HOME/.config"
export TERMINAL="alacritty"
export VISUAL="nvim"
export EDITOR="nvim"
export MANPAGER="nvim +Man!"

# export ALTERNATE_EDITOR="" # start emacs daemon if it's not started yet
export PATH="$PATH:$HOME/opt/bin"

alias ls="ls --color=auto"
alias search="fd --type f --hidden --exclude .git | fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}' | xargs nvim"
alias gsearch="fd . / --type f --hidden --exclude .git | fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}' | xargs nvim"
alias bills="bills '# Faktura' ~/SyncthingNixOS/ŁukaszCiwoniuk/_Important/Rozliczenia.md"

alias copy="xclip -selection clipboard"
alias paste="xclip -selection clipboard -o"
alias from="pwd | copy"
alias to='cd $(paste)'

alias ne="emacs ~/dotfiles/configuration.nix"
alias nr="sudo nixos-rebuild switch"
alias u="sudo nixos-rebuild switch --upgrade-all"

typ-preview() {
    if [ -z "$1" ]; then
	echo "provide file name without extension"
	return
    fi

    parallel ::: "typst watch $1.typ" "sleep 0.1 && zathura $1.pdf"
}

br() { brightnessctl set "$1%"; }
red() { redshift -P -O "$1"; }
volume() { wpctl set-volume @DEFAULT_SINK@ "$1%"; }

alias day="br 100 >/dev/null && red 3500 >/dev/null"
alias night="br 30 >/dev/null && red 1500 >/dev/null"

PS1='[\u@\h \W]\$ '
