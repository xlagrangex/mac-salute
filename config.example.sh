# Le impostazioni di mac-salute. Lo script rilegge questo file a ogni controllo:
# salvi e vale dal giro dopo, senza reinstallare niente.
# Una riga che comincia con # è spenta. Toglile il # per accenderla.

# ── 1. Le app da non toccare ───────────────────────────────────────────────
# Non compaiono mai nel pannello. Il nome giusto te lo dà: mac-salute app
KEEP='^(Terminal|iTerm2|Finder|Google Chrome|Code|Visual Studio Code|Claude)$'

# Escluse anche le app che possono avere documenti non salvati e quelle che registrano
# o sono in chiamata (Loom, OBS, QuickTime, Zoom, Teams...). Se riscrivi NEVER, tienile dentro.
# NEVER='^(TextEdit|Pages|Microsoft Word|Figma|Loom|OBS|QuickTime Player|zoom\.us|Microsoft Teams.*)$'

# ── 2. Il tuo agente AI ────────────────────────────────────────────────────
# Le sessioni aperte da più di SESSIONI_ORE ore vengono proposte per la chiusura.
# Predefinito: Claude Code lanciato dall'app Claude.
# SESSIONI_NOME="Claude Code"
# SESSIONI_PATTERN='claude-code/.*/claude\.app/Contents/MacOS/claude'
# SESSIONI_ORE=24

# Codex (CLI e app): controlla con  ps -axo etime=,command= | grep -i codex
# SESSIONI_NOME="Codex"
# SESSIONI_PATTERN='(^| |/)codex( |$)'

# Nessun agente: lascia vuoto
# SESSIONI_PATTERN=""

# Server MCP rimasti orfani (il programma che li aveva lanciati è morto)
# MCP_PATTERN='(playwright-mcp|chrome-devtools-mcp|mcp-server|mcp@latest|-mcp( |$)| mcp( |$))'

# ── 3. Il browser ──────────────────────────────────────────────────────────
# Non viene mai chiuso: il pannello dice solo quanta RAM usa (se supera 1 GB).
# BROWSER_APP="/Applications/Arc.app"
# BROWSER_APP="/Applications/Brave Browser.app"
# BROWSER_APP="/Applications/Firefox.app"

# ── 4. Quando compare il pannello ──────────────────────────────────────────
SOGLIA_SPRECO_MB=1024     # RAM: roba chiudibile oltre 1 GB
SOGLIA_RAM_LIBERA=30      # RAM: libera sotto il 30%
SOGLIA_SWAP_MB=8000       # RAM: swap oltre 8 GB
SOGLIA_DISCO_GB=80        # disco: spazio libero sotto 80 GB
SOGLIA_CACHE_GB=10        # disco: cache oltre 10 GB
PAUSA_ORE=3               # ore di silenzio dopo "Lascia stare"

# ── 5. Le cache che "Svuota cache" cancella ────────────────────────────────
# Aggiungi le tue con +=, una per riga.
# CACHE_DIRS+=("$HOME/Library/Caches/com.openai.codex")
# CACHE_DIRS+=("$HOME/Library/Caches/Cursor")
