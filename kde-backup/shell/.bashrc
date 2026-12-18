# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

# Tampilkan fastfetch hanya di terminal interaktif
if [[ $- == *i* ]]; then
    fastfetch
fi

# opencode
export PATH=/run/media/r4mzy/DATA/linux-programs/opencode/bin:$PATH

export PATH=$PATH:/home/r4mzy/.spicetify
source /run/media/r4mzy/DATA/devtools-linux/setup-env.sh > /dev/null
alias kelurahan="cd /run/media/r4mzy/DATA/opencode\ project/website-kelurahan && ./start-kelurahan.sh"

kali() {
    if ! mountpoint -q /run/media/r4mzy/DATA/kali-linux/mnt; then
        sudo mount -o loop /run/media/r4mzy/DATA/kali-linux/kali-disk.img /run/media/r4mzy/DATA/kali-linux/mnt
    fi
    export XDG_DATA_HOME=/run/media/r4mzy/DATA/kali-linux/mnt/storage
    distrobox enter kali
}

kali() {
    if ! mountpoint -q /run/media/r4mzy/DATA/kali-linux/mnt; then
        sudo mount -o loop /run/media/r4mzy/DATA/kali-linux/kali-disk.img /run/media/r4mzy/DATA/kali-linux/mnt
    fi
    export XDG_DATA_HOME=/run/media/r4mzy/DATA/kali-linux/mnt/storage
    distrobox enter kali
}

kali() {
    if ! mountpoint -q /run/media/r4mzy/DATA/kali-linux/mnt; then
        sudo mount -o loop /run/media/r4mzy/DATA/kali-linux/kali-disk.img /run/media/r4mzy/DATA/kali-linux/mnt
    fi
    export XDG_DATA_HOME=/run/media/r4mzy/DATA/kali-linux/mnt/storage
    distrobox enter kali
}

kali-stop() {
    export XDG_DATA_HOME=/run/media/r4mzy/DATA/kali-linux/mnt/storage
    distrobox stop -Y kali
}
. "/run/media/r4mzy/DATA/linux-programs/moviebox-tui/cargo/env"
source /run/media/r4mzy/DATA/linux-programs/moviebox-tui/env.sh

# opencode
export PATH=/home/r4mzy/.opencode/bin:$PATH
export PATH="/run/media/r4mzy/DATA/linux-programs/opencode/bin:$PATH"

# DeskDive
export PATH="/run/media/r4mzy/DATA/linux-programs/deskdive/bin:$PATH"
export PATH="/run/media/r4mzy/DATA/linux-programs/deskdive/bin:$PATH"
