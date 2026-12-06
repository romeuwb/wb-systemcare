# release.ps1 - WB SystemCare: build + git + GitHub Release automatico
# Uso:
#   powershell -ExecutionPolicy Bypass -File release.ps1           (minor: 1.6 -> 1.7)
#   powershell -ExecutionPolicy Bypass -File release.ps1 -Patch    (patch: 1.6 -> 1.6.1)
#   powershell -ExecutionPolicy Bypass -File release.ps1 -Major    (major: 1.6 -> 2.0)
#   powershell -ExecutionPolicy Bypass -File release.ps1 -Version "2.0"
#   powershell -ExecutionPolicy Bypass -File release.ps1 -DryRun   (simula sem alterar)

param(
    [string]$Version = "",
    [switch]$Patch,
    [switch]$Minor,
    [switch]$Major,
    [string]$Notes   = "",
    [switch]$DryRun
)

$py   = "C:\Users\romeu\AppData\Local\Programs\Python\Python312\python.exe"
$dir  = "d:\Projetos\limpaPC"
$repo = "romeuwb/wb-systemcare"
$site = "https://romeuwb.github.io/wb-systemcare/"

Set-Location $dir
$sep  = "========================================================"

Write-Host $sep -ForegroundColor DarkYellow
Write-Host "  W.B. SystemCare - Release Automatico" -ForegroundColor Yellow
Write-Host $sep -ForegroundColor DarkYellow

# --- 1. Le versao atual -------------------------------------------------
Write-Host ""
Write-Host "  [1/8] Lendo versao atual..." -ForegroundColor Cyan

$currentVer = "1.6"
$match = Select-String -Path "$dir\app.py" -Pattern 'APP_VERSION\s*=\s*"([\d.]+)"' | Select-Object -First 1
if ($match -and $match.Line -match '"([\d.]+)"') {
    $currentVer = $Matches[1]
}
Write-Host "  Versao atual: v$currentVer" -ForegroundColor Green

# --- 2. Calcula nova versao ---------------------------------------------
Write-Host "  [2/8] Calculando nova versao..." -ForegroundColor Cyan

if ($Version -ne "") {
    $newVer = $Version
} else {
    $parts = $currentVer -split '\.'
    $maj   = [int]($parts[0])
    $min   = if ($parts.Count -ge 2) { [int]($parts[1]) } else { 0 }
    $pat   = if ($parts.Count -ge 3) { [int]($parts[2]) } else { 0 }

    if ($Major)      { $maj += 1; $min = 0; $pat = 0 }
    elseif ($Patch)  { $pat += 1 }
    else             { $min += 1; $pat = 0 }

    if ($pat -gt 0) { $newVer = "$maj.$min.$pat" } else { $newVer = "$maj.$min" }
}

Write-Host "  Nova versao: v$newVer" -ForegroundColor Yellow

if ($DryRun) {
    Write-Host ""
    Write-Host "  [DryRun] Seria: v$currentVer -> v$newVer" -ForegroundColor Cyan
    Write-Host "  [DryRun] Nenhuma alteracao feita." -ForegroundColor Cyan
    exit 0
}

$confirm = Read-Host "  Publicar v$newVer? (S/N)"
if ($confirm -notmatch "^[Ss]") { Write-Host "  Cancelado."; exit 0 }

# --- 3. Atualiza versao no app.py ---------------------------------------
Write-Host "  [3/8] Atualizando versao em app.py..." -ForegroundColor Cyan

& $py "$dir\set_version.py" $newVer
Write-Host "  app.py -> v$newVer" -ForegroundColor Green

# --- 4. Atualiza pagina docs/index.html ---------------------------------
Write-Host "  [4/8] Atualizando pagina GitHub Pages..." -ForegroundColor Cyan

$pagePath = "$dir\docs\index.html"
if (Test-Path $pagePath) {
    & $py -c @"
import re, sys
path = r'$pagePath'
ver  = '$newVer'
date = __import__('datetime').datetime.now().strftime('%d/%m/%Y')
c = open(path, 'r', encoding='utf-8').read()
# Badge de versao
c = re.sub(r'<span class="badge">v[\d.]+</span>', f'<span class="badge">v{ver}</span>', c)
# Link de download direto
c = re.sub(r'releases/download/v[\d.]+/WB_SystemCare\.exe', f'releases/download/v{ver}/WB_SystemCare.exe', c)
# Data de atualizacao — se existir
c = re.sub(r'Atualizado em: [\d/]+', f'Atualizado em: {date}', c)
open(path, 'w', encoding='utf-8').write(c)
print('OK: docs/index.html -> v' + ver)
"@
    Write-Host "  docs/index.html atualizado" -ForegroundColor Green
} else {
    Write-Host "  docs/index.html nao encontrado - pulando" -ForegroundColor Yellow
}

# --- 5. Valida sintaxe --------------------------------------------------
Write-Host "  [5/8] Validando sintaxe..." -ForegroundColor Cyan
$ok = $true
foreach ($f in @("theme_restore.py","file_scanner.py","tray_win32.py","user_manager.py","credential_helper.py","app.py")) {
    $out = & $py -c "import ast; ast.parse(open(r'$dir\$f','r',encoding='utf-8').read()); print('OK')" 2>&1
    if ($out -match "OK") { Write-Host "    OK: $f" -ForegroundColor Green }
    else { Write-Host "    ERRO: $f" -ForegroundColor Red; Write-Host "    $out" -ForegroundColor Red; $ok = $false }
}
if (-not $ok) { Write-Host "  ERROS de sintaxe - abortando." -ForegroundColor Red; exit 1 }

# --- 6. Compila exe -----------------------------------------------------
Write-Host "  [6/8] Compilando WB_SystemCare.exe..." -ForegroundColor Cyan

if (Test-Path "$dir\build\WB_SystemCare") { Remove-Item "$dir\build\WB_SystemCare" -Recurse -Force }
if (Test-Path "$dir\WB_SystemCare.spec")  { Remove-Item "$dir\WB_SystemCare.spec"  -Force }
if (Test-Path "$dir\dist\WB_SystemCare.exe") { Remove-Item "$dir\dist\WB_SystemCare.exe" -Force }

& $py -m PyInstaller `
    --onefile --windowed `
    --name "WB_SystemCare" `
    --icon "$dir\assets\logo.ico" `
    --add-data "$dir\theme_restore.py;." `
    --add-data "$dir\file_scanner.py;." `
    --add-data "$dir\tray_win32.py;." `
    --add-data "$dir\user_manager.py;." `
    --add-data "$dir\credential_helper.py;." `
    --add-data "$dir\assets\logo.ico;assets" `
    --clean `
    --distpath "$dir\dist" `
    --workpath "$dir\build" `
    --specpath "$dir" `
    "$dir\app.py" | Out-Null

if (-not (Test-Path "$dir\dist\WB_SystemCare.exe")) {
    Write-Host "  ERRO: exe nao gerado." -ForegroundColor Red; exit 1
}
$mbRaw = (Get-Item "$dir\dist\WB_SystemCare.exe").Length / 1MB
$mbStr = [math]::Round($mbRaw, 1).ToString() + " MB"
Write-Host "  WB_SystemCare.exe: $mbStr" -ForegroundColor Green

# --- 7. Git commit + push -----------------------------------------------
Write-Host "  [7/8] Enviando para o GitHub..." -ForegroundColor Cyan

git add app.py docs\index.html release.ps1 set_version.py README.md `
        theme_restore.py file_scanner.py tray_win32.py `
        user_manager.py credential_helper.py `
        build_exe.ps1 .gitignore assets\logo.ico 2>&1 | Out-Null
git commit -m "v$newVer" 2>&1 | Out-Null
git push origin main 2>&1 | Out-Null
Write-Host "  Codigo enviado: v$newVer" -ForegroundColor Green

# --- 8. Cria release no GitHub ------------------------------------------
Write-Host "  [8/8] Criando release v$newVer no GitHub..." -ForegroundColor Cyan

gh release delete "v$newVer" --yes 2>&1 | Out-Null
git tag -d "v$newVer" 2>&1 | Out-Null
git push origin ":refs/tags/v$newVer" 2>&1 | Out-Null

$date = (Get-Date).ToString("dd/MM/yyyy")
if ($Notes -ne "") {
    $releaseBody = $Notes + "`n`nSite: $site"
} else {
    $releaseBody = "v$newVer - $date`nUsina da Paz Salinopolis - Sala de Tecnologia`nDesenvolvido por Waldemir (@romeuwb)`n`nSite: $site"
}

gh release create "v$newVer" "$dir\dist\WB_SystemCare.exe" `
    --title "WB SystemCare v$newVer" `
    --notes $releaseBody 2>&1 | Out-Null

Write-Host "  Release v$newVer publicada!" -ForegroundColor Green

# --- Resumo -------------------------------------------------------------
Write-Host ""
Write-Host $sep -ForegroundColor DarkYellow
Write-Host "  CONCLUIDO: v$currentVer -> v$newVer" -ForegroundColor Yellow
Write-Host "  Codigo  : https://github.com/$repo" -ForegroundColor Cyan
Write-Host "  Release : https://github.com/$repo/releases/tag/v$newVer" -ForegroundColor Cyan
Write-Host "  Site    : $site" -ForegroundColor Cyan
Write-Host "  EXE     : $dir\dist\WB_SystemCare.exe  $mbStr" -ForegroundColor Cyan
Write-Host $sep -ForegroundColor DarkYellow
