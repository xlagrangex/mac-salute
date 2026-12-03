# mac-salute

Un controllo della RAM e del disco per macOS che ti chiede il permesso prima di chiudere qualcosa.

Ogni ora guarda cosa occupa memoria senza servirti. Se trova più di 1 GB da liberare, o se la RAM è in affanno, ti apre un pannello con l'elenco e due pulsanti: **Lascia stare** o **Libera RAM**. Una volta al giorno fa lo stesso con il disco.

<img src="docs/pannello.png" alt="Il pannello di mac-salute" width="420">

*Il pannello vero, sul mio Mac, il giorno in cui ho pubblicato la repo.*

## Perché esiste

Un giorno il Mac non apriva più nemmeno VS Code. Disco al 99%, 26 GB di swap, e 28 sessioni di Claude Code lanciate dall'app Claude e mai chiuse, alcune vive da giorni, ognuna con i suoi server MCP attaccati. Chiudere la finestra dell'app non ammazza quei processi, e loro ignorano il normale segnale di chiusura.

I "pulitori" che si trovano in giro chiudono tutto alla cieca, browser compreso. Così perdi le schede. Questo script fa una cosa sola: ti dice cosa c'è e aspetta che decidi tu.

## Cosa controlla

**RAM, ogni ora**
- app aperte che non sono nella tua lista di quelle da tenere (con quanta RAM usa ciascuna, sommando tutti i suoi processi)
- sessioni di Claude Code (o Codex, o un altro agente) aperte da più di 24 ore
- server MCP rimasti orfani, cioè vivi anche se il programma che li aveva lanciati è morto
- quanta RAM usa il browser. Questo **non lo chiude mai**: lo segnala e basta

**Disco, una volta al giorno**
- spazio libero
- cache che si rigenerano da sole (npm, uv, pnpm, Yarn, Playwright, Puppeteer, Spotify)
- i file in Downloads più grossi di 500 MB e fermi da più di un mese. Questi li elenca soltanto: in Downloads non cancella niente

Se tutto è sotto soglia il pannello non compare. Se premi **Lascia stare**, per 3 ore non ti disturba più.

## Installazione

```bash
git clone https://github.com/xlagrangex/mac-salute.git
cd mac-salute
./install.sh
```

Da qui in poi la RAM viene controllata ogni ora e il disco ogni giorno alle 10:30. Per vedere subito il pannello, anche se è tutto a posto:

```bash
~/.local/bin/mac-salute ram --sempre
```

Poi passa a [Personalizzalo](#personalizzalo).

Per toglierlo: `./uninstall.sh`.

## Personalizzalo

Appena installato funziona per chi usa Chrome, VS Code e Claude Code. Se usi altro, bastano cinque minuti. Tutto sta in un file:

```bash
open -e ~/.config/mac-salute/config.sh
```

Lo script lo rilegge a ogni controllo: salvi, e vale dal giro dopo. Non serve reinstallare. Il file è diviso in cinque parti, nello stesso ordine dei passi qui sotto.

### 1. Le app che non vuoi vedere nel pannello

Apri le app che usi tutti i giorni, poi lancia:

```bash
mac-salute app
```

Ti stampa i nomi esatti delle app aperte. Metti quelle da tenere in `KEEP`, separate da `|`:

```bash
KEEP='^(Terminal|Finder|Arc|Cursor|Slack|Wispr Flow)$'
```

Due tipi di app stanno già in `NEVER` e non vengono mai proposte: quelle che possono avere un documento non salvato (Word, Pages, Figma) e quelle che registrano o sono in chiamata (Loom, OBS, QuickTime, Zoom, Teams). Questa seconda lista l'ho aggiunta dopo aver chiuso Loom a metà di una registrazione di un'ora: se usi un altro registratore, aggiungilo.

### 2. Il tuo agente AI

Di base lo script cerca le sessioni di **Claude Code** aperte dall'app Claude e dimenticate lì da più di 24 ore. Se usi **Codex**, togli il `#` davanti a queste due righe:

```bash
SESSIONI_NOME="Codex"
SESSIONI_PATTERN='(^| |/)codex( |$)'
```

Prima controlla che il pattern trovi davvero le tue sessioni:

```bash
ps -axo etime=,command= | grep -i codex
```

La prima colonna è da quanto tempo gira ciascun processo (`2-03:10:00` vuol dire 2 giorni e 3 ore). Per Cursor, Aider, Gemini CLI o qualsiasi altro agente il metodo è lo stesso: cerchi il nome con `ps` e copi in `SESSIONI_PATTERN` un pezzo di percorso che compare solo lì.

Altre impostazioni:
- `SESSIONI_ORE=8`: considera vecchia una sessione dopo 8 ore invece di 24
- `SESSIONI_PATTERN=""`: non usi agenti, spegni il controllo
- `MCP_PATTERN`: i nomi dei server MCP da cercare tra gli orfani. Aggiungi i tuoi se ne usi di particolari

### 3. Il browser

Il browser non viene mai chiuso. Il pannello ti dice solo quanta RAM sta usando, perché di solito è la voce più grossa e conviene saperlo. Se non usi Chrome:

```bash
BROWSER_APP="/Applications/Arc.app"
```

### 4. Quando deve comparire il pannello

| Impostazione | Predefinito | Il pannello compare se |
|---|---|---|
| `SOGLIA_SPRECO_MB` | 1024 | la roba chiudibile supera 1 GB |
| `SOGLIA_RAM_LIBERA` | 30 | la RAM libera scende sotto il 30% |
| `SOGLIA_SWAP_MB` | 8000 | la swap supera 8 GB |
| `SOGLIA_DISCO_GB` | 80 | lo spazio libero scende sotto 80 GB |
| `SOGLIA_CACHE_GB` | 10 | le cache superano 10 GB |
| `PAUSA_ORE` | 3 | (ore di silenzio dopo un "Lascia stare") |

Con un disco da 256 GB, 80 GB liberi sono tanti: abbassa `SOGLIA_DISCO_GB` a 30.

Per cambiare quanto spesso gira, rilancia l'installer:

```bash
./install.sh --ram-ogni 30 --disco 18:00
```

### 5. Le cache da svuotare

"Svuota cache" cancella solo cartelle che i programmi ricreano da soli. Per aggiungerne una:

```bash
CACHE_DIRS+=("$HOME/Library/Caches/Cursor")
```

### Prova le modifiche

```bash
mac-salute ram --sempre
```

`--sempre` apre il pannello anche se è tutto sotto soglia, così vedi subito cosa troverebbe. Ogni giro finisce nel log, `~/.local/share/mac-salute/mac-salute.log`:

```
2026-12-03 14:27:55 [ram] libera=58% swap=8775MB browser=16.6GB app=172MB sessioni=4 orfani=0
```

Se `~/.local/bin` non è nel tuo PATH, scrivi il percorso intero: `~/.local/bin/mac-salute`.

## Come funziona

È un unico script Bash, senza dipendenze. Usa solo strumenti che macOS ha già: `lsappinfo` per le app in primo piano, `ps` per la memoria dei processi, `memory_pressure` e `sysctl` per RAM e swap, `osascript` per il pannello. I due LaunchAgent lo lanciano all'orario giusto, e se il Mac dormiva recuperano il giro appena si sveglia.

Le app le chiude con un normale segnale di uscita, come Cmd+Q. Le sessioni Claude Code e i server MCP ricevono prima lo stesso segnale e, cinque secondi dopo, quello forzato.

Non chiede permessi di accessibilità: legge le app aperte senza toccare finestre e tastiera.

## Limiti

- Solo macOS (testato su Apple Silicon).
- Il pannello è un dialogo AppleScript: semplice, non bello.
- macOS protegge la cartella Downloads. Se nel pannello del disco leggi "non leggibile", vai in Impostazioni di Sistema > Privacy e sicurezza > Accesso completo al disco e aggiungi `/bin/bash`. Senza, il resto funziona lo stesso.
- Riconosce le sessioni dell'agente dal percorso dell'eseguibile. Se un aggiornamento lo cambia, va aggiornato `SESSIONI_PATTERN`.
- Safari tiene le pagine in processi di sistema, fuori dal suo .app: il numero della RAM del browser per Safari esce più basso del vero.

## Licenza

MIT
