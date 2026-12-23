<!-- header -->
<p align="center"><img src="logo.png" width="96" alt="vm technology"></p>
<h1 align="center">VM Health Check</h1>
<p align="center">Diagnostica rapida di un PC Windows con report HTML/PDF in italiano e semaforo verde/giallo/rosso. Sola lettura.</p>
<p align="center">
  <a href="https://github.com/Mivenner/vm-health-check/actions/workflows/build.yml"><img src="https://github.com/Mivenner/vm-health-check/actions/workflows/build.yml/badge.svg" alt="Build"></a>
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4" alt="Windows 10 | 11">
  <img src="https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE" alt="PowerShell 5.1 | 7">
</p>

**Download dell'ultima build:** [File singolo .cmd](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Portable.cmd) ([SHA256](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Portable.cmd.sha256)) · [Zip portable](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Portable.zip) ([SHA256](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Portable.zip.sha256)) · [Installer](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Setup.exe) ([SHA256](https://github.com/Mivenner/vm-health-check/releases/latest/download/VMHealthCheck_Setup.exe.sha256))

Altri strumenti vm technology: [Migration Suite](https://github.com/Mivenner/vm-migration-suite) · [Health Check](https://github.com/Mivenner/vm-health-check) · [Setup Suite](https://github.com/Mivenner/vm-setup-suite) · [Printer Manager](https://github.com/Mivenner/vm-printer-manager)

---

Diagnostica rapida (1-3 minuti) di un PC Windows 10/11 con report HTML/PDF in italiano e semaforo VERDE/GIALLO/ROSSO. **Sola lettura**: non modifica impostazioni né file del PC; scrive solo il report (e un log) nella cartella scelta, e la versione portatile si estrae in `%LOCALAPPDATA%`. Funziona da chiavetta.

## Requisiti
- Windows 10 o 11 a 64 bit, PowerShell 5.1 o 7.
- Permessi di amministratore consigliati, non imposti da GUI/portatile: senza, alcuni controlli risultano "non determinabile" (N/D). Con 3 o più N/D (o almeno il 20% dei controlli) il semaforo non è VERDE ma GIALLO con "verifiche incomplete". L'installer richiede admin solo per installare in Programmi.
- Microsoft Edge per la generazione del PDF (presente su ogni Windows 10/11).

> **Avviso SmartScreen:** l'eseguibile non è ancora firmato con un certificato Authenticode, quindi Windows può mostrare "editore sconosciuto". Scarica solo dai link di questa pagina e verifica che l'indirizzo sia `github.com/Mivenner/vm-health-check`; la release pubblica anche gli SHA256 dei file per confrontare l'impronta del download.

- GUI: `VMHealthCheck.exe` (o `Avvia-GUI.cmd`) → cliente, tecnico, cartella, *Avvia diagnostica* → *Apri report / PDF*.
- CLI: `Avvia-CLI.cmd -Pdf -Cliente "Nome" [-Deep] [-Json] [-TimeoutSecondi 1200]`. Codice di uscita 0 verde, 1 giallo (incluse verifiche incomplete), 2 rosso, 3 errore/timeout/PDF richiesto non creato → usabile da RMM/attività pianificata. La GUI ha pulsante **Annulla** cooperativo tra un controllo e l'altro.
- Report: `HealthCheck_<PC>_<data>.html` + `.json` (+ `.pdf` via Edge headless).

## Controlli
Sistema (modello, S/N, versione e supporto Windows, attivazione, uptime, riavvio in sospeso) · Hardware (CPU, RAM, TPM, Secure Boot, batteria, dispositivi con errori, temperatura) · Dischi (spazio, SMART/usura/temperatura, predizione guasto, dirty bit, eventi disco) · Eventi (errori di sistema, spegnimenti anomali, BSOD, WHEA, crash applicazioni) · Avvio (tempo di avvio, programmi in esecuzione automatica) · Aggiornamenti (ultimo installato, in attesa, servizio) · Sicurezza (Defender/antivirus, firewall, BitLocker, UAC, SMB1, RDP, amministratori, account senza password, autologon) · Rete (schede, gateway, Internet/DNS, orario) · Stampanti e servizi (spooler, code, servizi fermi, punti di ripristino, temporanei) · Integrità (SFC/DISM con *Analisi approfondita*).

Ogni voce ha stato, dettaglio e **azione consigliata**; il report è pensato per essere lasciato al cliente.

## Privacy
Il report contiene dati identificativi del PC: numero di serie, nome del computer, utente e dominio, amministratori locali, indirizzi IP e server DNS. È generato in locale e non viene inviato da nessuna parte: condividilo solo con chi deve leggerlo (per esempio il tecnico o il cliente a cui appartiene il PC).

## Versione e licenza
Versione corrente: **1.0.6** (la versione vive nel motore, `VMHealth.Engine.psm1`, e da lì la leggono build e installer). Licenza [MIT](LICENSE), © 2026 vm technology.

## Novità della 1.0.6
- Corretto il falso positivo "volume dirty": un volume pulito non viene più segnalato da correggere con chkdsk (il semaforo può di nuovo essere VERDE).
- Antivirus: Defender passivo con un antivirus di terze parti attivo non è più un critico.
- Windows 10 con ESU attivi segnalato come supportato (avviso), non critico.
- Ultimo aggiornamento: fonte combinata (Get-HotFix + registro Windows Update); se non determinabile, esito N/D invece di un falso critico.
- Rete: il giudizio di connettività si basa su TCP 443 e DNS; il ping filtrato non è più un critico.
- I controlli di sicurezza in errore risultano N/D espliciti invece di sparire dal report.
- PDF più robusto (percorsi con spazi/accenti, timeout di generazione); se il PDF richiesto non viene creato, GUI e CLI lo dichiarano e la CLI esce con codice 3.
- SMART sconosciuto o senza contatori di affidabilità = N/D, mai verde; molti N/D rendono il semaforo GIALLO "verifiche incomplete".
- SHA256 reali per portable .cmd, zip e installer, anche nei nomi fissi `latest`; licenza MIT inclusa in zip, installer e portatile.

## Build
`.\Build.ps1` oppure push su GitHub (workflow incluso: exe, zip portable, Setup, release `latest`).
