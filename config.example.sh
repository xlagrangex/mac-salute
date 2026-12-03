# Copia questo file in ~/.config/mac-salute/config.sh e cambia quello che ti serve.
# Tutto quello che non scrivi qui resta col valore predefinito dello script.

# App che non vengono mai proposte per la chiusura (nome esatto come in Dock)
KEEP='^(Terminal|iTerm2|Finder|Google Chrome|Code|Visual Studio Code|Claude)$'

# App che potrebbero avere documenti non salvati: mai chiuse in automatico
# NEVER='^(TextEdit|Preview|Pages|Numbers|Keynote|Microsoft Word|Microsoft Excel|Xcode|Figma)$'

# Browser di cui mostrare il consumo (non viene mai chiuso, solo segnalato)
# BROWSER_APP="/Applications/Arc.app"

# Il pannello RAM compare se una di queste è vera
SOGLIA_SPRECO_MB=1024     # roba chiudibile oltre 1 GB
SOGLIA_RAM_LIBERA=30      # RAM libera sotto il 30%
SOGLIA_SWAP_MB=8000       # swap oltre 8 GB

# Il pannello disco compare se una di queste è vera
SOGLIA_DISCO_GB=80        # spazio libero sotto 80 GB
SOGLIA_CACHE_GB=10        # cache oltre 10 GB

# Dopo "Lascia stare", quante ore di silenzio
PAUSA_ORE=3

# Cartelle di cache che "Svuota cache" cancella (si rigenerano da sole)
# CACHE_DIRS+=("$HOME/Library/Caches/com.openai.codex")
