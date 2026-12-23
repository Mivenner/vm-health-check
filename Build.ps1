#Requires -Version 5.1
<# Compila VMHealthCheck.exe (PS2EXE) e, se presente Inno Setup 6, l'installer. Eseguire in Windows PowerShell 5.1 come amministratore. #>
[CmdletBinding()] param([switch]$SkipInstaller, [string]$Version = '')
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot; $dist = Join-Path $src 'dist'
if (-not $Version) {
    # La versione vive in un solo punto: il motore. Build e installer la leggono da li'.
    $m = Select-String -LiteralPath (Join-Path $src 'VMHealth.Engine.psm1') -Pattern "Version\s*=\s*'([0-9.]+)'" | Select-Object -First 1
    if (-not $m) { throw 'Versione non trovata in VMHealth.Engine.psm1' }
    $Version = $m.Matches[0].Groups[1].Value
}
New-Item -ItemType Directory -Path $dist -Force | Out-Null
& (Join-Path $src 'Tests\Test-Syntax.ps1')
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
if (-not (Get-Module -ListAvailable -Name ps2exe)) { Install-Module -Name ps2exe -Scope CurrentUser -Force -AllowClobber }
Import-Module ps2exe -Force
$exe = Join-Path $dist 'VMHealthCheck.exe'
Invoke-PS2EXE -InputFile (Join-Path $src 'VMHealth.GUI.ps1') -OutputFile $exe -IconFile (Join-Path $src 'app.ico') -NoConsole -STA -x64 `
    -Title 'VM Health Check' -Description 'Diagnostica rapida PC Windows con report' -Company 'vm technology' -Product 'VM Health Check' -Copyright "(c) $(Get-Date -Format yyyy) vm technology" -Version "$Version.0"
foreach ($f in 'VMHealth.Engine.psm1', 'VMHealth.CLI.ps1', 'GUI.xaml', 'logo.png', 'app.ico', 'README.md', 'LICENSE', 'RELEASE-NOTES.md', 'Avvia-CLI.cmd') { $p = Join-Path $src $f; if (Test-Path $p) { Copy-Item $p $dist -Recurse -Force } }
$zipFiles = Get-ChildItem -LiteralPath $dist -File | Where-Object { $_.Extension -notin '.zip', '.sha256' }
Compress-Archive -Path $zipFiles.FullName -DestinationPath (Join-Path $dist "VMHealthCheck_Portable_$Version.zip") -Force
foreach ($asset in @("VMHealthCheck_Portable_$Version.zip")) { $ap = Join-Path $dist $asset; $h = (Get-FileHash -LiteralPath $ap -Algorithm SHA256).Hash.ToLowerInvariant(); [IO.File]::WriteAllText($ap + '.sha256', ($h + '  ' + $asset + "`n"), [Text.Encoding]::ASCII) }
Write-Host "[+] Compilazione completata: $dist"
if ($SkipInstaller) { return }
$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { Write-Warning 'Inno Setup 6 non trovato: salto l''installer.'; return }
& $iscc "/DMyAppVersion=$Version" "/DSourceDir=$dist" "/O$dist" (Join-Path $src 'installer.iss')
if ($LASTEXITCODE -ne 0) { throw "ISCC ha restituito $LASTEXITCODE" }
$setup = Join-Path $dist "VMHealthCheck_Setup_$Version.exe"; if (Test-Path -LiteralPath $setup) { $h = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash.ToLowerInvariant(); [IO.File]::WriteAllText($setup + '.sha256', ($h + '  ' + [IO.Path]::GetFileName($setup) + "`n"), [Text.Encoding]::ASCII) }
Write-Host "[+] Installer creato in $dist"
