# Ferrum Machina (FM)

Menu principale M01 e prototipo tecnico M00a separato, Object Pascal / Lazarus LCL. Il tecnico decide, il software fornisce gli strumenti.

## Menu principale M01

Distribuzione: `C:\Users\be_fr\ITHelper\dist\Ferrum Machina M01\FerrumMachina.exe`.
Versione 0.1.0, autore Nicco. NUOVA e CARICA mostrano messaggi temporanei M02; EXIT chiude. Menu verticale, minimale e adattivo, basato sulla descrizione testuale esplicitamente autorizzata dal proprietario. Nessuna lavorazione creata o caricata in M01.

[Screenshot effettivo](docs/evidence/m01-menu.jpg), [report e file modificati](docs/M01_REPORT.md), [checklist M01](docs/M01_TEST_PLAN.md). Build i386, verifiche GUI Windows 11, regressioni M00a e analisi PE superate. Nessun commit/push/merge M01; branch `feature/m01-main-menu` dal checkpoint `6fb1dd915999ec4d16f6642cd151f46eb9c80145`, già verificato su origin/main.

**M00a R3 approvata dal proprietario per proseguire lo sviluppo Windows.** BUG-001/002 risolti sul sistema di sviluppo; soluzione ShellExecuteW/open e stack FPC 3.2.2 i386/Lazarus 4.8/LCL Win32 approvati. Regressioni R3 XP SP3 e USB FAT32/exFAT pendenti, avanzamento espressamente autorizzato. Approvazione e completamento dei collaudi restano distinti. M01 autorizzata dopo consolidamento Git; M00b non iniziata.

## Eseguibile portable R3

`C:\Users\be_fr\ITHelper\dist\Ferrum Machina M00a R3\ferrum_machina_m00.exe`

1.960.448 byte; SHA-256 in SHA256.txt. Cartella distinta da R1/R2 per preservare i dati esistenti. Eseguibile non firmato, LEGGIMI.txt e SHA256.txt; nessuna DLL o runtime da installare. JSON/backup/TXT accanto all'eseguibile, una sola istanza per cartella.

## Build e regressioni

Toolchain esistente: Lazarus 4.8 Win32, FPC 3.2.2 i386, LCL Win32 in C:/Lazarus; PATH/policy invariati.

```powershell
.\scripts\build.ps1 -Cpu i386
.\dist\i386-win32\fm_storage_tests.exe
.\scripts\test-layout.ps1
.\dist\i386-win32\fm_menu_tests.exe
.\scripts\package.ps1
.\scripts\package-m01.ps1
```

VS Code: Ctrl+Shift+B per la build; attività separate per persistenza, layout e distribuzione. Nessuna installazione automatica. Test persistenti, layout/scroll/coordinate, Unicode e scrittura negata superati. PE i386, GUI 4.0, otto DLL OS; unica sostituzione di import rispetto a R2: CreateProcessW → ShellExecuteW.

## Terminale diagnostico temporaneo

Apri terminale usa l'interprete CMD assoluto e `/D /K "echo FERRUM MACHINA TEST OK & ver"`. Il proprietario ha confermato **messaggio, versione e prompt visibili automaticamente dopo il clic in FM**, senza copia/incolla. I test Win+R sono documentati separatamente e non sono usati come prova del pulsante.

Log distinto fra richiesta, avvio accettato o errore shell dettagliato. Accettazione non equivale a comando riuscito. Nessuna cattura output, input simulato o attribuzione automatica esito; Copia continua a copiare ver indipendentemente. START non incluso perché la soluzione semplice è risultata funzionante.

Layout e persistenza invariati in R3. I precedenti OK del proprietario su XP essenziale, USB FAT32/exFAT e offline restano registrati; non certificano il nuovo avvio su XP. Il marcatore echo è temporaneo per il collaudo richiesto.

- [Report R3](docs/M00_REPORT.md)
- [Checklist per il proprietario](docs/TEST_PLAN.md)
- [Compatibilità](docs/COMPATIBILITY.md)
- [Prova dal pulsante e conferma manuale](docs/evidence/r3-button-validation.md)
- [Specifiche](docs/PROJECT_SPECIFICATION.md), [roadmap](docs/ROADMAP.md), [wireframe](docs/wireframes/README.md)

Nessuna AI, server, account, database, telemetria o manutenzione reale nel prototipo. PowerPC escluso dal perimetro iniziale. Consolidamento M00a su main autorizzato ed eseguito; modifiche M01 lasciate senza commit, push o merge.

M01 verificata e approvata dal proprietario: consolidamento su main autorizzato,
seguito da M02 sul nuovo checkpoint verificato. Le modifiche M02 resteranno
senza commit, push o merge per revisione. M03 e M00b non autorizzate.
