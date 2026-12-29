# Valida el skill y crea <nombre>.zip junto a su carpeta.
# Uso: powershell -ExecutionPolicy Bypass -File scripts/package-skill.ps1 [carpeta-de-salida]
param([string]$Out)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$name = Split-Path -Leaf $root
if (-not $Out) { $Out = Split-Path -Parent $root }
$Out = (New-Item -ItemType Directory -Force $Out).FullName
$files = 'SKILL.md','INSTALAR.md','templates/app.html','references/guia-tecnica.md','scripts/package-skill.sh','scripts/package-skill.ps1','scripts/serve.sh','scripts/serve.ps1'

foreach ($f in $files) { if (-not (Test-Path (Join-Path $root $f))) { throw "Falta $f" } }
$md = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'))
if (-not $md.StartsWith('---')) { throw 'SKILL.md no empieza con frontmatter' }
if ($md -notmatch "(?m)^name: $([regex]::Escape($name))\s*$") { throw "'name' en SKILL.md debe coincidir con la carpeta: $name" }
if ($md -notmatch '(?m)^description: (.+)$') { throw "Falta 'description' en SKILL.md" }
if ($Matches[1].Length -gt 1024) { throw "'description' supera 1024 caracteres" }
# rutas absolutas de una computadora concreta
foreach ($f in $files) {
  if ([IO.File]::ReadAllText((Join-Path $root $f)) -match '[A-Za-z]:[\\]Users|/[U]sers/[A-Za-z]|/[h]ome/[A-Za-z]') { throw "Hay una ruta absoluta en $f" }
}

# Compress-Archive de Windows PowerShell guarda '\' y rompe el zip en macOS y Linux: se crean las entradas con '/'.
# Solo entra la lista de archivos: no viaja contenido de ningun proyecto.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$zip = Join-Path $Out "$name.zip"
if (Test-Path $zip) { Remove-Item $zip -Confirm:$false }
$z = [IO.Compression.ZipFile]::Open($zip, 'Create')
try { foreach ($f in $files) { [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z, (Join-Path $root $f), "$name/$f") } }
finally { $z.Dispose() }
"Creado: $zip"
