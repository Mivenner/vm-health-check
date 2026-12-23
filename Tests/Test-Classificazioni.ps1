# Test delle classificazioni pure del motore (eseguibili anche fuori da Windows).
# Uscita: 0 = tutti superati, 1 = almeno un fallimento.
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\VMHealth.Engine.psm1') -Force -DisableNameChecking

$script:Ok = 0; $script:Ko = 0
function Assert-Eq($Nome, $Atteso, $Ottenuto) {
    if ("$Atteso" -eq "$Ottenuto") { $script:Ok++; Write-Host "  ok  $Nome" }
    else { $script:Ko++; Write-Host "  KO  $Nome (atteso '$Atteso', ottenuto '$Ottenuto')" }
}

Write-Host 'Get-HcStatoDirty (regressione falso positivo dirty-bit)'
Assert-Eq 'EN pulito' 'Pulito' (Get-HcStatoDirty 'Volume - C: is NOT Dirty')
Assert-Eq 'EN sporco' 'Dirty' (Get-HcStatoDirty 'Volume - C: is Dirty')
Assert-Eq 'IT pulito' 'Pulito' (Get-HcStatoDirty "Volume - C: non e' danneggiato")
Assert-Eq 'IT sporco' 'Dirty' (Get-HcStatoDirty "Volume - C: e' danneggiato")
Assert-Eq 'vuoto' 'ND' (Get-HcStatoDirty '')
Assert-Eq 'errore fsutil' 'ND' (Get-HcStatoDirty 'Error: Access is denied.')
# La vecchia regex dava sporco anche sul pulito: documenta il difetto corretto
Assert-Eq 'vecchia regex sul pulito (difetto)' 'True' ("Volume - C: is NOT Dirty" -match 'is Dirty|DIRTY')

Write-Host 'Get-HcStatoSupportoOs'
Assert-Eq 'Win10 senza ESU' 'CRIT' (Get-HcStatoSupportoOs 'Microsoft Windows 10 Pro' 19045 $false).Stato
Assert-Eq 'Win10 con ESU' 'WARN' (Get-HcStatoSupportoOs 'Microsoft Windows 10 Pro' 19045 $true).Stato
Assert-Eq 'Win11 recente' 'OK' (Get-HcStatoSupportoOs 'Microsoft Windows 11 Pro' 26100 $false).Stato
Assert-Eq 'Win11 vecchio' 'WARN' (Get-HcStatoSupportoOs 'Microsoft Windows 11 Pro' 22631 $false).Stato

Write-Host 'Get-HcStatoAggiornamenti'
$oggi = [datetime]'2026-12-08'
Assert-Eq 'nessuna fonte' 'NA' (Get-HcStatoAggiornamenti $null $oggi).Stato
Assert-Eq '10 giorni' 'OK' (Get-HcStatoAggiornamenti ([datetime]'2026-11-28') $oggi).Stato
Assert-Eq '40 giorni' 'WARN' (Get-HcStatoAggiornamenti ([datetime]'2026-10-29') $oggi).Stato
Assert-Eq '90 giorni' 'CRIT' (Get-HcStatoAggiornamenti ([datetime]'2026-09-09') $oggi).Stato

Write-Host 'Get-HcStatoAntivirus'
Assert-Eq 'AV terzi attivo, Defender passivo' 'OK' (Get-HcStatoAntivirus $false -1 @('Avast Antivirus') $true).Stato
Assert-Eq 'Defender attivo firme vecchie' 'WARN' (Get-HcStatoAntivirus $true 10 @() $true).Stato
Assert-Eq 'Defender attivo' 'OK' (Get-HcStatoAntivirus $true 1 @() $true).Stato
Assert-Eq 'nessun AV attivo' 'CRIT' (Get-HcStatoAntivirus $false -1 @() $true).Stato
Assert-Eq 'non rilevabile' 'NA' (Get-HcStatoAntivirus $false -1 @() $false).Stato

Write-Host 'Get-HcStatoConnettivita'
Assert-Eq 'TCP+DNS ok, ICMP filtrato' 'OK' (Get-HcStatoConnettivita $true $true $false).Stato
Assert-Eq 'TCP ok, DNS ko' 'WARN' (Get-HcStatoConnettivita $false $true $true).Stato
Assert-Eq 'solo ICMP' 'WARN' (Get-HcStatoConnettivita $false $false $true).Stato
Assert-Eq 'nulla' 'CRIT' (Get-HcStatoConnettivita $false $false $false).Stato

Write-Host 'Get-HcStatoSmart (UNKNOWN/N/D non verde)'
Assert-Eq 'Healthy completo' 'OK' (Get-HcStatoSmart 'Healthy' 10 40 0 0 $true)
Assert-Eq 'Unknown' 'NA' (Get-HcStatoSmart 'Unknown' $null $null $null $null $true)
Assert-Eq 'vuoto' 'NA' (Get-HcStatoSmart '' $null $null $null $null $true)
Assert-Eq 'Healthy senza contatori' 'NA' (Get-HcStatoSmart 'Healthy' $null $null $null $null $false)
Assert-Eq 'usura alta' 'WARN' (Get-HcStatoSmart 'Healthy' 90 40 0 0 $true)
Assert-Eq 'errori non corretti' 'WARN' (Get-HcStatoSmart 'Healthy' 10 40 1 0 $true)
Assert-Eq 'Unhealthy' 'CRIT' (Get-HcStatoSmart 'Unhealthy' 10 40 0 0 $true)

Write-Host 'Get-HcSemaforo (molti N/D non verde)'
Assert-Eq 'tutto ok' 'VERDE' (Get-HcSemaforo 0 0 0 30).Semaforo
Assert-Eq 'pochi N/D' 'VERDE' (Get-HcSemaforo 0 0 2 30).Semaforo
Assert-Eq 'tre N/D' 'GIALLO' (Get-HcSemaforo 0 0 3 30).Semaforo
Assert-Eq '20 percento N/D' 'GIALLO' (Get-HcSemaforo 0 0 2 10).Semaforo
Assert-Eq 'incomplete dichiarate' 'True' (Get-HcSemaforo 0 0 3 30).VerificheIncomplete
Assert-Eq 'critico prevale' 'ROSSO' (Get-HcSemaforo 1 0 5 30).Semaforo

Write-Host 'ConvertTo-HcHtml (escaping)'
Assert-Eq 'tag e virgolette' '&lt;b&gt;&amp;&quot;x&quot;&lt;/b&gt;' (ConvertTo-HcHtml '<b>&"x"</b>')
Assert-Eq 'apostrofo' 'l&#39;utente' (ConvertTo-HcHtml "l'utente")

Write-Host 'Test-HcInterruzione'
$annullato = $false; try { Test-HcInterruzione -CancelFlag @{ Cancel = $true } } catch [System.OperationCanceledException] { $annullato = $true }
Assert-Eq 'annulla' 'True' $annullato
$timeout = $false; try { Test-HcInterruzione -Deadline (Get-Date).AddSeconds(-1) } catch [System.TimeoutException] { $timeout = $true }
Assert-Eq 'timeout' 'True' $timeout

Write-Host ("Risultato: {0} superati, {1} falliti" -f $script:Ok, $script:Ko)
if ($script:Ko -gt 0) { exit 1 } else { exit 0 }
