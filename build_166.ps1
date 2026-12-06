$py  = "C:\Users\romeu\AppData\Local\Programs\Python\Python312\python.exe"
$dir = "d:\Projetos\limpaPC"

# Atualiza versao
& $py "$dir\set_version.py" "1.6.6"

# Valida sintaxe
Write-Host "Validando..." -ForegroundColor Cyan
$ok = $true
foreach ($f in @("app.py","user_manager.py","credential_helper.py","theme_restore.py","file_scanner.py","tray_win32.py")) {
    $out = & $py -c "import ast; ast.parse(open(r'$dir\$f','r',encoding='utf-8').read()); print('OK')" 2>&1
    if ($out -match "OK") { Write-Host "  OK: $f" -ForegroundColor Green }
    else { Write-Host "  ERRO: $f" -ForegroundColor Red; $ok = $false }
}
if (-not $ok) { Write-Host "ERROS - abortando" -ForegroundColor Red; exit 1 }

# Build
Write-Host "Compilando..." -ForegroundColor Cyan
& $py -m PyInstaller --onefile --windowed --name "WB_SystemCare" --icon "$dir\assets\logo.ico" `
    --add-data "$dir\theme_restore.py;." --add-data "$dir\file_scanner.py;." `
    --add-data "$dir\tray_win32.py;." --add-data "$dir\user_manager.py;." `
    --add-data "$dir\credential_helper.py;." --add-data "$dir\assets\logo.ico;assets" `
    --clean --distpath "$dir\dist" --workpath "$dir\build" --specpath "$dir" "$dir\app.py" | Out-Null

if (-not (Test-Path "$dir\dist\WB_SystemCare.exe")) { Write-Host "FALHA BUILD" -ForegroundColor Red; exit 1 }
$mb = [math]::Round((Get-Item "$dir\dist\WB_SystemCare.exe").Length/1MB,1)
Write-Host "  Exe: ${mb} MB" -ForegroundColor Green

# Push
Write-Host "Push..." -ForegroundColor Cyan
cd $dir
git add app.py set_version.py
git commit -m "v1.6.6 - auto-update usa TEMP para download e bat"
git push origin main 2>&1 | Out-Null
Write-Host "  Push ok" -ForegroundColor Green

# Release
gh release create v1.6.6 "dist\WB_SystemCare.exe" --title "WB SystemCare v1.6.6" --notes "v1.6.6 - Auto-update corrigido: usa pasta TEMP para download e bat (sem erro de permissao em pastas protegidas). Site: https://romeuwb.github.io/wb-systemcare/" 2>&1
Write-Host "=== CONCLUIDO v1.6.6 ===" -ForegroundColor Yellow
