# Ferrum Machina (FM)

Leggere `docs/PROJECT_SPECIFICATION.md`, `docs/ROADMAP.md` e `docs/M00_REPORT.md` prima di intervenire.

- Nome definitivo: Ferrum Machina; abbreviazione FM.
- M00a R3 e stack Windows approvati dal proprietario per proseguire: BUG-001/002 risolti sul sistema di sviluppo. Regressioni R3 XP SP3 e USB FAT32/exFAT pendenti, avanzamento espressamente autorizzato. Dopo checkpoint M00a verificato su origin/main è autorizzata esclusivamente M01 su feature/m01-main-menu. M02 e M00b vietate; PowerPC escluso.
- Applicazione portable, offline, italiana, senza AI, API, rete, server, account, database, telemetria o installazioni sul cliente.
- Dati operativi esclusivamente nella cartella di distribuzione. Nessun fallback in AppData, home o directory temporanee esterne.
- Il tecnico decide: esecuzione solo esplicita, stato assegnato manualmente. Il prototipo permette soltanto `ver` e `sw_vers`.
- Mantenere Object Pascal, Free Pascal e Lazarus LCL come stack candidato; niente sostituzioni autonome con altri framework.
- Monolite semplice con separazione logica tra GUI, lavorazioni, catalogo, esecuzione e persistenza. Niente infrastruttura speculativa.
- Retrocompatibilità come obiettivo, mai come dichiarazione senza collaudo: distinguere build, avvio e funzionalità per ogni OS/architettura/toolchain.
- Stack approvato: Lazarus 4.8 Win32/FPC 3.2.2 i386/LCL Win32, installazione esistente C:/Lazarus. Nessun altro software, hypervisor o immagine Windows autorizzato. Non modificare globalmente PATH, policy PowerShell o protezioni. Autorizzati commit e push ordinari su main soltanto per consolidare M00a R3, senza riscrivere la cronologia. Modifiche M01 senza commit/push/merge per revisione.
- Non cancellare contenuti preesistenti. Documentare limiti, test realmente svolti e blocker; non presentare una revisione statica come test runtime.
- Dipendenze runtime da installare vietate. Tool di sviluppo consentiti previa autorizzazione all’installazione.
- Il prototipo tecnico non rappresenta il menu reale. Per M01 il proprietario ha autorizzato esplicitamente la descrizione testuale come riferimento anche senza wireframe originale.
- Persistenza M00a: validare il nuovo JSON e il principale prima di aggiornare `.bak`. Mai sovrascrivere un backup valido con JSON corrotto. Recupero solo previa conferma; temporanei residui segnalati.
- M00a richiede prove su XP SP3 x86 e USB reali FAT32/exFAT. Quando manca l'hardware, registrare "in attesa di collaudo manuale". Non dichiarare completamento anticipato.
- M00b: bundle `.app`, dati fuori dal bundle firmato e directory di distribuzione esterna. Il codice/script macOS ereditato da M00 resta sperimentale, non approvato. Non eseguirlo in M00a.
- Nessuna formattazione di supporti, installazione di hypervisor o immagini Windows autorizzata. Non disattivare protezioni per collaudare.
- Collaudo del proprietario: XP SP3 x86 essenziale, USB FAT32/exFAT e offline OK sulla build precedente. CMD escluso dagli OK; non estendere i risultati alle modifiche R2 senza regressione. BUG-002 resta aperto finché il risultato non è leggibile automaticamente.
- M00a R3 autorizza temporaneamente `echo FERRUM MACHINA TEST OK & ver` per il collaudo del terminale. Avvio dal pulsante con ShellExecuteW/open confermato visivamente dal proprietario su Windows 11; regressione R3 su XP ancora necessaria. Non dedurre il successo dal codice restituito dalla shell.
- M01: usare la descrizione testuale autorizzata; originali eventualmente aggiunti dal proprietario in docs/wireframes. Menu verticale compatto con soli titolo centrato, NUOVA/CARICA grandi e uguali, spazio libero, EXIT piccolo in basso a destra, versione/autore in basso a sinistra. Prototipo tecnico separato e preservato.
- Identità M01 centralizzata: Ferrum Machina (FM), versione 0.1.0, autore provvisorio Nicco. Eseguibile FerrumMachina.exe. NUOVA/CARICA solo messaggi temporanei M02; EXIT chiude.
- Non modificare ShellExecuteW approvata o persistenza JSON. Non confondere approvazione progettuale con superamento di tutti i collaudi.

## Autorizzazione successiva M01/M02

Il proprietario ha verificato e approvato M01 e autorizza commit, integrazione e
push ordinario su main per consolidarla. Dopo verifica remota creare
feature/m02-work-management. Autorizzata solo M02: nuova/carica, validazione,
JSON con backup in Lavorazioni, schermata temporanea descrizione/note con
autosalvataggio. Riutilizzare la persistenza M00a senza riscriverla inutilmente.
M02 senza commit/push/merge; M03 e M00b non iniziate. Questa autorizzazione
sostituisce i precedenti divieti relativi a M02 e al consolidamento M01.
