# Envía el pronóstico de este equipo al hub como pull request (sin GitHub CLI).
param([Parameter(Mandatory=$true)][string]$Cuenta, [string]$Dueno = "gustavws12", [string]$Repo = "epihub-plataforma-prueba")
$ErrorActionPreference = "Continue"
$aqui = Split-Path $PSScriptRoot -Parent
Set-Location $aqui
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Write-Host "Instale Git: https://git-scm.com/download/win" -ForegroundColor Red; exit 1 }

$carpeta = (Get-ChildItem model-output -Directory | Select-Object -First 1).Name
$rama = "envio-$carpeta-" + (Get-Date -Format "yyyyMMdd-HHmm")
$clon = Join-Path $aqui "_hub_clon"
$url = "https://$Cuenta@github.com/$Dueno/$Repo.git"

Write-Host "Equipo: $carpeta | Cuenta: $Cuenta | Hub: $Dueno/$Repo" -ForegroundColor Cyan
if (Test-Path (Join-Path $clon ".git")) {
  git -C $clon remote set-url origin $url
  git -C $clon checkout main; git -C $clon pull origin main
} else {
  Write-Host "1) Clonando el hub. Si se abre el inicio de sesión, entre con la cuenta $Cuenta."
  git clone $url $clon
  if ($LASTEXITCODE -ne 0) { Write-Host "No se pudo clonar. ¿La cuenta $Cuenta aceptó la invitación de colaborador en $Dueno/$Repo?" -ForegroundColor Red; exit 1 }
}
git -C $clon checkout -b $rama
foreach ($d in "model-output","model-metadata","codigo") { if (Test-Path $d) { Copy-Item $d $clon -Recurse -Force } }
git -C $clon add model-output model-metadata codigo
git -C $clon -c user.name="$Cuenta" -c user.email="$Cuenta@users.noreply.github.com" commit -m "Envío ronda 1: $carpeta"
Write-Host "2) Subiendo la rama $rama"
git -C $clon push -u origin $rama
if ($LASTEXITCODE -ne 0) { Write-Host "No se pudo subir: la cuenta $Cuenta necesita permiso Write en el hub." -ForegroundColor Red; exit 1 }
$pr = "https://github.com/$Dueno/$Repo/compare/main...$rama" + "?expand=1"
Write-Host "3) Abra el pull request (se abre en el navegador): $pr" -ForegroundColor Green
Start-Process $pr
