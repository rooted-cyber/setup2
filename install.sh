LOG="$HOME/install.log"
: > "$LOG"
export DEBIAN_FRONTEND=noninteractive

msg() { echo -e "\033[1;92m[+] $*\033[0m" >&2; }

# run "message" command... : output log file me jata hai
run() {
    local text="$1"; shift
    msg "$text"
    "$@" >>"$LOG" 2>&1 </dev/null || echo -e "\033[1;91m[!] fail: $text (dekho $LOG)\033[0m" >&2
}

apty() { apt -o Dpkg::Options::=--force-confold "$@"; }

banner() {
    clear
    echo -e "\033[1;96m"
    if command -v figlet >/dev/null 2>&1; then
        figlet -f slant "Rooted Cyber"
    else
        echo "==== Rooted Cyber ===="
    fi
    echo -e "\033[1;92m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "        ⚡ AUTO SETUP TOOL ⚡"
    echo -e "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
}

ff() {
    rm -f "$PREFIX"/var/lib/dpkg/lock* "$PREFIX"/var/lib/apt/lists/lock "$PREFIX"/var/cache/apt/archives/lock
    chmod +w ~/.zshrc 2>/dev/null
    run "dpkg repair" dpkg --force-confold --configure -a
    run "fixing packages" apty --fix-broken install -y
}

ch() {
    cd ~/.abc || return
    if [ -n "$PREFIX" ]; then
        msg "Termux found"
        run "copying config" cp .termux* ~/termux
        run "installing deb" dpkg --force-confold -i Termux.deb
    else
        msg "Ubuntu found"
        run "installing deb" dpkg --force-confold -i Termux-ubuntu.deb
    fi
}

gc() {
    cd ~
    if [ -d .abc/.git ]; then
        cd .abc && run "updating repo" git pull
    else
        rm -rf ~/.abc
        run "cloning repo" git clone https://github.com/rooted-cyber/setup2 .abc
    fi
    ch
}

tp() {
    [ -n "$PREFIX" ] || return 0
    msg "adding termux keys + shortcuts"
    local f="$HOME/.termux/termux.properties"
    mkdir -p "$HOME/.termux"
    touch "$f"
    cp "$f" "$f.bak"
    # purani same settings hatao, taaki duplicate na bane
    sed -i -e '/^[[:space:]]*extra-keys[[:space:]]*=/{:x' -e '/\\$/{N;bx' -e '};d' -e '}' \
        -e '/^[[:space:]]*shortcut\.\(create\|next\|previous\|rename\)-session[[:space:]]*=/d' "$f"
    sed -i '/^# >>> rootedcyber$/,/^# <<< rootedcyber$/d' "$f"
    cat >>"$f" <<'PROPS'
# >>> rootedcyber
extra-keys = [['DRAWER','/','ls','sm','~','UP','ep','*'],['KEYBOARD','BACKSPACE','CTRL','ENTER','LEFT','DOWN','RIGHT','F2']]

# Open a new terminal with ctrl + t (volume down + t)
shortcut.create-session = ctrl + t
# Go one session down with (for example) ctrl + 2
shortcut.next-session = ctrl + 2
# Go one session up with (for example) ctrl + 1
shortcut.previous-session = ctrl + 1
# Rename a session with (for example) ctrl + n
shortcut.rename-session = ctrl + n
# <<< rootedcyber
PROPS
    command -v termux-reload-settings >/dev/null 2>&1 && termux-reload-settings
}

a() {
    banner
    msg "starting..."
    ff
    run "updating lists" apty update -y
    run "upgrading" apty upgrade -y
    for b in curl nano proot git wget figlet toilet python3 sudo; do
        if command -v "$b" >/dev/null 2>&1; then
            msg "already installed $b"
        else
            run "installing $b" apty install "$b" -y
        fi
    done
    run "installing pip" apty install python-pip -y
    [ -z "$PREFIX" ] && run "installing venv" apty install python3-venv -y
    run "fixing packages" apty install --fix-broken -y
    gc
    tp
    cd ~
    [ -f .bashrc ] && cp .bashrc .bashrc.bak
    run "downloading .bashrc" wget -O .bashrc.new https://github.com/rooted-cyber/Zsh-files/raw/main/.bashrc
    [ -s .bashrc.new ] && mv .bashrc.new .bashrc
    msg "run this ➤ termux-setup-storage"
}

a
