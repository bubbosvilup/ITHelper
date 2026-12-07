# Roadmap — Ferrum Machina

| Milestone | Ambito | Stato |
|---|---|---|
| M00a | Fattibilità Windows | R3 approvata per proseguire Windows; regressioni R3 XP SP3 e USB FAT32/exFAT pendenti |
| M00b | Fattibilità macOS | Non iniziata; sola pianificazione |
| M01 | Menu principale da wireframe | Autorizzata dopo checkpoint M00a su origin/main; wireframe originale da verificare |
| M02 | Gestione lavorazioni | Non iniziata |
| M03 | Area di lavoro e card | Non iniziata |
| M04 | Catalogo, ricerca e importazione | Non iniziata |
| M05 | Esecuzione nativa e risoluzione parametri | Non iniziata |
| M06 | Esportazione TXT della lavorazione | Non iniziata |
| M07 | Comandi e procedure personalizzate | Non iniziata |
| M08 | Tagliando PC | Non iniziata |
| M09 | Collaudo multipiattaforma e distribuzione portable | Non iniziata |

M00a e M00b hanno criteri indipendenti. Il proprietario approva R3 e autorizza espressamente M01 Windows nonostante i collaudi pendenti. Nessuna prova XP/USB pendente è dichiarata superata. M00b resta non iniziata; PowerPC escluso.

Prima di M01: consolidare M00a su main, verificare il commit su origin/main e partire da quel checkpoint sul branch feature/m01-main-menu. Nessun commit/push/merge M01 autorizzato. Approvazione progettuale e completamento di tutti i collaudi sono stati distinti.

Il prototipo è una verifica tecnica; menu, catalogo, banco multicard e motore di esecuzione restano fuori ambito. I wireframe originali devono essere forniti dal proprietario prima di M01: vedere [wireframes](wireframes/README.md).

## M00b — pianificazione, nessuna implementazione autorizzata

Target: Intel legacy, Intel moderno e Apple Silicon; FPC 3.2.2 primo candidato anche ARM64. Altre toolchain solo con incompatibilità documentata e approvazione. Determinare versioni OS minime, SDK, LCL Cocoa/Carbon legacy con prove effettive.

Distribuzione mediante bundle `.app`: cartella di distribuzione = directory contenente il bundle, non `Contents/MacOS`. Dati e cataloghi modificabili fuori dal bundle firmato. Il codice macOS iniziale è un esperimento non verificato, non soddisfa questo packaging e non è una distribuzione supportata.

Collaudare firma ad-hoc ARM64, avvio Apple Silicon, eventuali Developer ID/notarizzazione, quarantena, Gatekeeper, App Translocation, scrivibilità e supporti FAT32/exFAT. Posizione translocata o non scrivibile: errore chiaro, nessun fallback silenzioso. Non disattivare protezioni.

Terminale: valutare AppleScript, autorizzazioni di Automazione e rifiuto; alternativa `.command`, permessi su rimovibili, quarantena, spazi e Unicode. Nessun supporto macOS dichiarato finché persistenza portable ed esecuzione nativa non sono collaudate. Nessuna prova macOS svolta in M00a.
