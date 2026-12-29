#!/bin/sh
# Valida el skill y crea <nombre>.zip junto a su carpeta.
# Uso: sh scripts/package-skill.sh [carpeta-de-salida]
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
NAME=$(basename -- "$ROOT")
OUT=${1:-"$ROOT/.."}
mkdir -p "$OUT"; OUT=$(CDPATH= cd -- "$OUT" && pwd)
FILES="SKILL.md INSTALAR.md templates/app.html references/guia-tecnica.md scripts/package-skill.sh scripts/package-skill.ps1 scripts/serve.sh scripts/serve.ps1"

cd "$ROOT"
for f in $FILES; do [ -f "$f" ] || { echo "Falta $f" >&2; exit 1; }; done
[ "$(head -n 1 SKILL.md | tr -d '\r')" = "---" ] || { echo "SKILL.md no empieza con frontmatter" >&2; exit 1; }
grep -q "^name: $NAME" SKILL.md || { echo "'name' en SKILL.md debe coincidir con la carpeta: $NAME" >&2; exit 1; }
grep -q '^description: .' SKILL.md || { echo "Falta 'description' en SKILL.md" >&2; exit 1; }
# rutas absolutas de una computadora concreta (los corchetes evitan que el patrón se detecte a sí mismo)
if grep -nE '[A-Za-z]:[\\]Users|/[U]sers/[A-Za-z]|/[h]ome/[A-Za-z]' $FILES; then echo "Hay rutas absolutas; quítalas antes de empaquetar" >&2; exit 1; fi

# solo entra la lista de archivos: así no viaja contenido de ningún proyecto
cd ..
ZIP="$OUT/$NAME.zip"; rm -f "$ZIP"
set --
for f in $FILES; do set -- "$@" "$NAME/$f"; done
if command -v zip >/dev/null 2>&1; then zip -q -X "$ZIP" "$@"
elif command -v python3 >/dev/null 2>&1; then python3 -c 'import sys,zipfile
z=zipfile.ZipFile(sys.argv[1],"w",zipfile.ZIP_DEFLATED)
for f in sys.argv[2:]: z.write(f,f)
z.close()' "$ZIP" "$@"
else echo "Instala zip o python3, o copia la carpeta completa" >&2; exit 1; fi
echo "Creado: $ZIP"
