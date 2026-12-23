# VM Health Check 1.0.6

Diagnostica rapida e in sola lettura di un PC Windows 10/11, con report HTML/PDF in italiano e semaforo VERDE/GIALLO/ROSSO.

## Correzioni e onestà del semaforo

- Corretto il falso positivo "volume dirty": `is NOT Dirty` / "non è danneggiato" non viene più segnalato da correggere con chkdsk.
- SMART con stato sconosciuto, senza dischi rilevati o senza contatori di affidabilità risulta **N/D**, mai verde.
- Con 3 o più controlli N/D, oppure almeno il 20% del totale, il semaforo è **GIALLO — verifiche incomplete**, anche senza avvisi o critici.
- Antivirus di terze parti attivo con Defender passivo non è un critico; Windows 10 con ESU attivi è segnalato come supportato con avviso.
- Ultimo aggiornamento e connettività usano fonti combinate e dichiarano N/D quando il dato non è determinabile; il ping filtrato non è un critico se TCP 443 e DNS funzionano.
- I controlli di sicurezza in errore risultano N/D espliciti invece di sparire dal report.

## Uso

- Amministratore consigliato, non imposto da GUI e portatile: senza privilegi alcuni controlli sono N/D.
- GUI con pulsante **Annulla** cooperativo tra un controllo e l'altro e timeout complessivo di 20 minuti.
- CLI con `-TimeoutSecondi` (default 1200). Codici di uscita: `0` verde, `1` giallo/verifiche incomplete, `2` rosso, `3` errore, timeout o PDF richiesto non creato.
- Se Edge manca, va in timeout o non produce il file, il PDF viene dichiarato **non creato**; il report HTML resta disponibile.

## Download e verifica

- `VMHealthCheck_Portable.cmd`: file singolo portatile.
- `VMHealthCheck_Portable_1.0.6.zip`: zip con eseguibile, script, README, note e licenza MIT.
- `VMHealthCheck_Setup_1.0.6.exe`: installer con licenza MIT mostrata e inclusa.
- Ogni asset ha il corrispondente `.sha256`: verificare con `Get-FileHash <file>` in PowerShell.

L'eseguibile non è ancora firmato Authenticode: Windows SmartScreen può mostrare "editore sconosciuto". Scaricare solo da questa release e verificare lo SHA256.

Il report contiene dati identificativi del PC ed è generato in locale: condividerlo solo con chi deve leggerlo.

Licenza MIT, © 2026 vm technology.
