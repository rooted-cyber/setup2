LOG="$HOME/th.log"
: > "$LOG"

msg() { echo -e "\033[1;92m[+] $*\033[0m"; }
run() {
    local text="$1"; shift
    msg "$text"
    "$@" >>"$LOG" 2>&1 </dev/null || { echo -e "\033[1;91m[!] fail: $text (dekho $LOG)\033[0m"; return 1; }
}

th() {
    if [ -d ~/.Rootedcyber ] && [ -f ~/.zshrc ]; then
        msg "already cloned + installed"
        return
    fi
    run "installing zsh, git, wget" apt install zsh git wget -y || return
    mkdir -p ~/.Rootedcyber && cd ~/.Rootedcyber || return
    for p in zsh-autosuggestions zsh-syntax-highlighting; do
        [ -d "$p" ] || run "cloning $p" git clone "https://github.com/zsh-users/$p"
    done
    [ -d ~/.oh-my-zsh ] || run "cloning oh-my-zsh" git clone https://github.com/ohmyzsh/ohmyzsh ~/.oh-my-zsh

    cd ~ || return
    local base=https://raw.githubusercontent.com/rooted-cyber/Zsh-Random-Theme/refs/heads/main
    local f
    for f in so .zshrc; do
        run "downloading $f" wget -O "$f.new" "$base/$f" || { rm -f "$f.new"; return 1; }
    done
    for f in so .zshrc; do
        [ -f "$f" ] && cp "$f" "$f.bak"
        mv "$f.new" "$f"
    done
    msg "changing shell"
    chsh -s zsh 2>>"$LOG" || msg "shell khud badlo: chsh -s \$(command -v zsh)"
    msg "completed"
}

ban() {
    clear
    msg "╭────────────────────────╮"
    msg "│    ROOTEDCYBER • ZSH   │"
    msg "│    Random Theme Setup  │"
    msg "╰────────────────────────╯"
}

ban
read -rp "[+] Install Zsh-Random-Theme? Enter dabao "
th
