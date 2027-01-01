#!/bin/bash
echo "Installing keyd & Omarchy shortcuts for Linux Mint Xfce..."

sudo apt update && sudo apt install -y keyd
sudo mkdir -p /etc/keyd
sudo cp ./keyd-default.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo systemctl restart keyd

xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Super_L" -r 2>/dev/null
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>Return" -n -t string -s "x-terminal-emulator"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>b" -n -t string -s "exo-open --launch WebBrowser"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>e" -n -t string -s "thunar"

xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>q" -n -t string -s "close_window_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>f" -n -t string -s "fullscreen_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>m" -n -t string -s "hide_window_key"

xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Left" -n -t string -s "tile_left_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Right" -n -t string -s "tile_right_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Up" -n -t string -s "tile_up_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Down" -n -t string -s "tile_down_key"

for i in 1 2 3 4 5 6 7 8 9; do
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>$i" -n -t string -s "workspace_${i}_key"
  xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>$i" -n -t string -s "move_window_workspace_${i}_key"
done
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Super>0" -n -t string -s "workspace_10_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>0" -n -t string -s "move_window_workspace_10_key"

mkdir -p ~/.config/xfce4/terminal
sed -i 's/; (gtk_accel_path "<Actions>\/terminal-window\/paste".*/(gtk_accel_path "<Actions>\/terminal-window\/paste" "<Primary>v")/' ~/.config/xfce4/terminal/accels.scm 2>/dev/null
sed -i 's/; (gtk_accel_path "<Actions>\/terminal-window\/copy".*/(gtk_accel_path "<Actions>\/terminal-window\/copy" "<Primary>c")/' ~/.config/xfce4/terminal/accels.scm 2>/dev/null

nohup xfwm4 --replace >/dev/null 2>&1 &
echo "Done! Linux Mint Xfce shortcuts active."
