# Roadmap — Ferrum Machina

| Milestone | Ambito | Stato |
|---|---|---|
| M00a | Fattibilità Windows | R3 approvata per proseguire Windows; regressioni R3 XP SP3 e USB FAT32/exFAT pendenti |
| M00b | Fattibilità macOS | Non iniziata; sola pianificazione |
| M01 | Menu principale da descrizione testuale autorizzata | Approvata e consolidata su origin/main: 7ba3a052c102d04782d7ee0e1975d0a865aadcf1 |
| M02 | Gestione lavorazioni | Collaudata e approvata dal proprietario; consolidamento su main autorizzato |
| M03 | Area di lavoro e card | Funzioni precedenti collaudate e approvate dal proprietario; R2 (anteprima drag e card compatte) compilata e testata senza GUI, collaudo grafico R2 pendente su feature/m03-completion |
| M04 | Catalogo, ricerca e importazione | Non iniziata |
| M05 | Esecuzione nativa e risoluzione parametri | Non iniziata |
| M06 | Esportazione TXT della lavorazione | Non iniziata |
| M07 | Comandi e procedure personalizzate | Non iniziata |
| M08 | Tagliando PC | Non iniziata |
| M09 | Collaudo multipiattaforma e distribuzione portable | Non iniziata |

M00a e M00b hanno criteri indipendenti. Il proprietario approva R3 e autorizza espressamente M01 Windows nonostante i collaudi pendenti. Nessuna prova XP/USB pendente è dichiarata superata. M00b resta non iniziata; PowerPC escluso.

Prima di M01: consolidare M00a su main, verificare il commit su origin/main e partire da quel checkpoint sul branch feature/m01-main-menu. Consolidamento M01 con commit, integrazione e push su main ora autorizzato dal proprietario. M02 senza commit/push/merge. Approvazione progettuale e completamento di tutti i collaudi sono stati distinti.

Il prototipo M00a resta una verifica tecnica separata. M01 usa la descrizione testuale, espressamente autorizzata anche senza gli originali: vedere [wireframes](wireframes/README.md) e [report M01](M01_REPORT.md). Catalogo, banco multicard e motore definitivo di esecuzione restano fuori ambito. M02 realizzata dal checkpoint M01 verificato; vedere [report M02](M02_REPORT.md). M03 e M00b non iniziate.

## M00b — pianificazione, nessuna implementazione autorizzata

Target: Intel legacy, Intel moderno e Apple Silicon; FPC 3.2.2 primo candidato anche ARM64. Altre toolchain solo con incompatibilità documentata e approvazione. Determinare versioni OS minime, SDK, LCL Cocoa/Carbon legacy con prove effettive.

Distribuzione mediante bundle `.app`: cartella di distribuzione = directory contenente il bundle, non `Contents/MacOS`. Dati e cataloghi modificabili fuori dal bundle firmato. Il codice macOS iniziale è un esperimento non verificato, non soddisfa questo packaging e non è una distribuzione supportata.

Collaudare firma ad-hoc ARM64, avvio Apple Silicon, eventuali Developer ID/notarizzazione, quarantena, Gatekeeper, App Translocation, scrivibilità e supporti FAT32/exFAT. Posizione translocata o non scrivibile: errore chiaro, nessun fallback silenzioso. Non disattivare protezioni.

Terminale: valutare AppleScript, autorizzazioni di Automazione e rifiuto; alternativa `.command`, permessi su rimovibili, quarantena, spazi e Unicode. Nessun supporto macOS dichiarato finché persistenza portable ed esecuzione nativa non sono collaudate. Nessuna prova macOS svolta in M00a.
