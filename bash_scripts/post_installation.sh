#!/usr/bin/env bash

source .exports

source bash_scripts/kitty_conf.sh
source bash_scripts/install-vim-plugins.sh
source ~/.bashrc
source bash_scripts/create_paths.sh
source bash_scripts/scripts_privileges.sh

# Disable GNOME alert/error event sounds
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.sound event-sounds false
fi

