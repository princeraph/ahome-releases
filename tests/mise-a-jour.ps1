# Mise à jour d'une Ahome installée « pour tous les utilisateurs » (C:\Program Files), sur un poste Windows.
#
# Reproduit le défaut « Ahome cannot be closed… Retry » : un fichier du dossier d'installation reste ouvert, donc
# l'ancien désinstallateur ne peut pas le déplacer et sort en code 2 ; fenêtre visible, l'installateur redemande
# « Retry » sans fin. L'installateur testé passe s'il ne lance pas l'ancien désinstallateur : il se termine seul,
# installe la nouvelle version et le journal le dit.
#
#   -Avant     installateur de la version installée d'abord
#   -Nouvelle  installateur de la mise à jour (lancé comme l'appli le fait : --updated, fenêtre visible)
#   -Version   version attendue après la mise à jour
#   -Bloque    la mise à jour DOIT rester bloquée (témoin : prouve que l'essai reproduit le défaut)
param(
  [Parameter(Mandatory)] [string] $Avant,
  [Parameter(Mandatory)] [string] $Nouvelle,
  [Parameter(Mandatory)] [string] $Version,
  [switch] $Bloque
)
$ErrorActionPreference = 'Stop'
$journal = Join-Path $env:TEMP 'Ahome-installation.log'
Remove-Item $journal -ErrorAction SilentlyContinue

function Entree {
  Get-ChildItem HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall |
    ForEach-Object { Get-ItemProperty $_.PSPath } |
    Where-Object { $_.DisplayName -like 'Ahome*' } | Select-Object -First 1
}

# 1. Version de départ, pour tous les utilisateurs.
$p = Start-Process -FilePath $Avant -ArgumentList '/S', '/allusers' -Wait -PassThru
if ($p.ExitCode -ne 0) { throw "Installation de départ : code $($p.ExitCode)" }
$e = Entree
if (-not $e) { throw 'Installation de départ : aucune entrée Ahome sous HKLM' }
$dossier = $e.InstallLocation
if (-not $dossier) { $dossier = Split-Path ($e.UninstallString -replace '^"([^"]+)".*$', '$1') }
"Départ : $($e.DisplayVersion) dans $dossier"

# 2. Un fichier du dossier reste ouvert pendant la mise à jour (sans partage) : l'ancien désinstallateur échouera.
$verrou = [IO.File]::Open((Join-Path $dossier 'verrou-essai.txt'), 'Create', 'ReadWrite', 'None')

# 3. Mise à jour comme l'appli la lance. Bloquée = toujours là après 4 minutes (boîte « Retry »).
$m = Start-Process -FilePath $Nouvelle -ArgumentList '--updated' -PassThru
$bloquee = -not $m.WaitForExit(240000)
if ($bloquee) { $m.Kill() }
Start-Sleep -Seconds 3
Get-Process -Name Ahome -ErrorAction SilentlyContinue | Stop-Process -Force
$verrou.Close()

"--- journal de l'installateur ---"
if (Test-Path $journal) { Get-Content $journal } else { '(vide)' }
"---"

if ($Bloque) {
  if (-not $bloquee) { throw 'Témoin : la mise à jour aurait dû rester bloquée ; l''essai ne reproduit pas le défaut.' }
  'Témoin : bloquée, comme chez le propriétaire. L''essai reproduit le défaut.'
  exit 0
}

if ($bloquee) { throw 'Mise à jour bloquée plus de 4 minutes (boîte « Retry » ?).' }
if ($m.ExitCode -ne 0) { throw "Mise à jour : code $($m.ExitCode)" }
$e = Entree
if ($e.DisplayVersion -ne $Version) { throw "Version après mise à jour : $($e.DisplayVersion), attendu $Version" }
if (-not $e.UninstallString) { throw 'UninstallString absent après la mise à jour' }
if (-not (Test-Path (Join-Path $dossier 'Uninstall Ahome.exe'))) { throw 'Désinstallateur absent après la mise à jour' }
$lignes = if (Test-Path $journal) { Get-Content $journal } else { @() }
if (-not ($lignes | Where-Object { $_ -like "Ahome $Version before install:*still there=0*" })) { throw 'Journal : pas de ligne « before install » avec still there=0' }
if ($lignes | Where-Object { $_ -like "Ahome ${Version}: old uninstaller exit code*" }) { throw 'Journal : l''ancien désinstallateur a été lancé' }
"Mise à jour $Version : terminée seule, sans lancer l'ancien désinstallateur."
