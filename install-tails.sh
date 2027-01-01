#!/bin/bash
set -e
echo "Installing keyd & shortcuts for Tails OS..."

PERSIST_BIN="$HOME/Persistent/keyd-bin"

# 1. Herstel keyd vanuit Persistent Storage als hij al eerder gebouwd is, anders bouw vanaf broncode
if [ -f "$PERSIST_BIN/keyd" ]; then
    echo "Restoring pre-built keyd from Persistent Storage..."
    sudo cp "$PERSIST_BIN/keyd" /usr/local/bin/keyd
    sudo cp "$PERSIST_BIN/keyd.service" /etc/systemd/system/keyd.service
else
    echo "Building keyd from source (first time only)..."
    sudo apt update
    sudo apt install -y build-essential git gsettings-desktop-schemas
    HOST="github.com"
    torsocks git clone "https://${HOST}/rvaiya/keyd.git" /tmp/keyd
    cd /tmp/keyd
    make && sudo make install
    if [ -d "$HOME/Persistent" ]; then
        mkdir -p "$PERSIST_BIN"
        cp /usr/local/bin/keyd "$PERSIST_BIN/keyd"
        cp /usr/local/lib/systemd/system/keyd.service "$PERSIST_BIN/keyd.service" 2>/dev/null || cp /lib/systemd/system/keyd.service "$PERSIST_BIN/keyd.service"
    fi
    cd -
    rm -rf /tmp/keyd
fi

# 2. Configure keyd
sudo mkdir -p /etc/keyd
sudo cp ./keyd-default.conf /etc/keyd/default.conf
sudo sed -i 's/space = A-f3/space = A-f1/' /etc/keyd/default.conf

sudo systemctl daemon-reload
sudo systemctl enable --now keyd
sudo systemctl restart keyd

# 3. Configure GNOME keybindings (Tails uses GNOME)
echo "Configuring GNOME keybindings..."
gsettings set org.gnome.desktop.wm.keybindings close "['<Super>q']" || true
gsettings set org.gnome.desktop.wm.keybindings toggle-fullscreen "['<Super>f']" || true
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-1 "['<Super>1']" || true
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-2 "['<Super>2']" || true
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-3 "['<Super>3']" || true
gsettings set org.gnome.desktop.wm.keybindings switch-to-workspace-4 "['<Super>4']" || true

gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "[
    '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/',
    '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/'
]" || true

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ name 'Terminal' || true
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ command 'gnome-terminal' || true
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ binding '<Super>Return' || true

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ name 'Tor Browser' || true
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ command 'tor-browser' || true
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ binding '<Super>b' || true

if gsettings list-schemas | grep -q org.gnome.Terminal; then
    gsettings set org.gnome.Terminal.Legacy.Keybindings:/org/gnome/terminal/legacy/keybindings/ paste '<Primary>v' 2>/dev/null || true
fi

echo "Done! All shortcuts are active."
