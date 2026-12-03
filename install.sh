#!/bin/bash
# Installa mac-salute: script in ~/.local/bin, config in ~/.config/mac-salute,
# controllo RAM ogni ora e controllo disco una volta al giorno (LaunchAgent).
#   ./install.sh                 RAM ogni ora, disco alle 10:30
#   ./install.sh --disco 18:00   cambia l'orario del disco
#   ./install.sh --ram-ogni 30   controllo RAM ogni 30 minuti invece che ogni ora
set -euo pipefail
cd "$(dirname "$0")"

DISCO="10:30"; RAM_MIN=60
while [ $# -gt 0 ]; do
  case "$1" in
    --disco) DISCO="${2:?orario mancante, es. 18:00}"; shift 2 ;;
    --ram-ogni) RAM_MIN="${2:?minuti mancanti, es. 30}"; shift 2 ;;
    *) echo "opzione sconosciuta: $1"; exit 1 ;;
  esac
done
ORA=$((10#${DISCO%%:*})); MIN=$((10#${DISCO##*:}))

BIN="$HOME/.local/bin"; CONF="$HOME/.config/mac-salute"; AGENTS="$HOME/Library/LaunchAgents"
mkdir -p "$BIN" "$CONF" "$AGENTS" "$HOME/.local/share/mac-salute"
install -m 755 mac-salute "$BIN/mac-salute"
[ -f "$CONF/config.sh" ] || cp config.example.sh "$CONF/config.sh"

agente() {  # $1 nome, $2 modo, $3 blocco di pianificazione
  local label="io.github.mac-salute.$1" plist="$AGENTS/io.github.mac-salute.$1.plist"
  cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key>
  <array><string>$BIN/mac-salute</string><string>$2</string></array>
  $3
  <key>StandardErrorPath</key><string>$HOME/.local/share/mac-salute/errori.log</string>
</dict>
</plist>
PLIST
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$plist"
}

# Ogni ora allo scoccare (StartCalendarInterval recupera il giro perso se il Mac dormiva)
if [ "$RAM_MIN" = 60 ]; then
  agente ram ram "<key>StartCalendarInterval</key><dict><key>Minute</key><integer>0</integer></dict>"
else
  agente ram ram "<key>StartInterval</key><integer>$((RAM_MIN * 60))</integer>"
fi
agente disco disco "<key>StartCalendarInterval</key><dict><key>Hour</key><integer>$ORA</integer><key>Minute</key><integer>$MIN</integer></dict>"

echo "Installato."
echo "  RAM:   ogni $RAM_MIN minuti, il pannello compare solo se c'è da liberare"
echo "  Disco: ogni giorno alle $DISCO"
echo "  Config: $CONF/config.sh"
echo "  Prova subito: $BIN/mac-salute ram --sempre"
echo "  Per personalizzarlo: sezione \"Personalizzalo\" del README"
