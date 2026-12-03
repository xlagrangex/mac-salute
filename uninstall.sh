#!/bin/bash
# Toglie i LaunchAgent e lo script. Config e log restano, cancellali a mano se vuoi.
for m in ram disco; do
  launchctl bootout "gui/$(id -u)/io.github.mac-salute.$m" 2>/dev/null
  rm -f "$HOME/Library/LaunchAgents/io.github.mac-salute.$m.plist"
done
rm -f "$HOME/.local/bin/mac-salute"
echo "Disinstallato. Restano ~/.config/mac-salute e ~/.local/share/mac-salute."
