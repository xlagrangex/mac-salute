# mac-salute

Un controllo della RAM e del disco per macOS che ti chiede il permesso prima di chiudere qualcosa.

Ogni ora guarda cosa occupa memoria senza servirti. Se trova più di 1 GB da liberare, ti apre un pannello con l'elenco e due pulsanti: **Lascia stare** o **Libera RAM**. Una volta al giorno fa lo stesso con il disco.

## Perché esiste

Un giorno il Mac non apriva più nemmeno VS Code. Disco al 99%, 26 GB di swap, e 28 sessioni di Claude Code lanciate dall'app Claude e mai chiuse, alcune vive da giorni, ognuna con i suoi server MCP attaccati. Chiudere la finestra dell'app non ammazza quei processi, e loro ignorano il normale segnale di chiusura.

I "pulitori" che si trovano in giro chiudono tutto alla cieca, browser compreso. Così perdi le schede. Questo script fa una cosa sola: ti dice cosa c'è e aspetta che decidi tu.

## Cosa controlla

**RAM, ogni ora**
- app aperte che non sono nella tua lista di quelle da tenere (con quanta RAM usa ciascuna, sommando tutti i suoi processi)
- sessioni Claude Code dell'app desktop aperte da più di 24 ore
- server MCP rimasti orfani, cioè vivi anche se il programma che li aveva lanciati è morto
- quanta RAM usa il browser. Questo **non lo chiude mai**: lo segnala e basta

**Disco, una volta al giorno**
- spazio libero
- cache che si rigenerano da sole (npm, uv, pnpm, Yarn, Playwright, Puppeteer, Spotify…)
- i file in Downloads più grossi di 500 MB e fermi da più di un mese. Questi li elenca soltanto: in Downloads non cancella niente

Se tutto è sotto soglia il pannello non compare. Se premi **Lascia stare**, per 3 ore non ti disturba più.

## Installazione

```bash
git clone https://github.com/xlagrangex/mac-salute.git
cd mac-salute
./install.sh
```

Per provarlo subito, anche se è tutto a posto:

```bash
~/.local/bin/mac-salute ram --sempre
~/.local/bin/mac-salute disco --sempre
```

Il controllo del disco parte alle 10:30. Per cambiare orario: `./install.sh --disco 18:00`.

Per toglierlo: `./uninstall.sh`.

## Configurazione

Tutto sta in `~/.config/mac-salute/config.sh`. Le cose che vale la pena toccare:

- `KEEP`: le app che non vuoi mai vedere nell'elenco (nome come appare nel Dock)
- `NEVER`: le app che potrebbero avere documenti non salvati, escluse anche loro
- le soglie: RAM libera, swap, spazio su disco, dimensione delle cache
- `PAUSA_ORE`: quanto silenzio dopo un "Lascia stare"
- `CACHE_DIRS`: le cartelle che "Svuota cache" cancella

Il log di ogni giro è in `~/.local/share/mac-salute/mac-salute.log`:

```
2026-12-02 18:02:04 [ram] libera=77% swap=1822MB browser=18.2GB app=0MB sessioni=0 orfani=0
2026-12-02 18:02:04 [ram] tutto ok, nessun pannello
```

## Come funziona

È un unico script Bash, senza dipendenze. Usa solo strumenti che macOS ha già: `lsappinfo` per le app in primo piano, `ps` per la memoria dei processi, `memory_pressure` e `sysctl` per RAM e swap, `osascript` per il pannello. I due LaunchAgent lo lanciano all'orario giusto, e se il Mac dormiva recuperano il giro appena si sveglia.

Le app le chiude con un normale segnale di uscita, come Cmd+Q. Le sessioni Claude Code e i server MCP ricevono prima lo stesso segnale e, cinque secondi dopo, quello forzato.

Non chiede permessi di accessibilità: legge le app aperte senza toccare finestre e tastiera.

## Limiti

- Solo macOS (testato su Apple Silicon).
- Il pannello è un dialogo AppleScript: semplice, non bello.
- macOS protegge la cartella Downloads. Se nel pannello del disco leggi "non leggibile", vai in Impostazioni di Sistema > Privacy e sicurezza > Accesso completo al disco e aggiungi `/bin/bash`. Senza, il resto funziona lo stesso.
- Riconosce le sessioni Claude Code dell'app desktop dal percorso dell'eseguibile. Se Anthropic lo cambia, va aggiornato `SESSIONI_PATTERN`.

## Licenza

MIT
