# Instalar en otra computadora

La carpeta es autosuficiente: no usa rutas absolutas ni requiere instalar paquetes. Hace falta internet la primera vez, porque Three.js se carga por CDN.

## 1. Crear el .zip

Desde esta carpeta:

- macOS o Linux: `sh scripts/package-skill.sh`
- Windows: `powershell -ExecutionPolicy Bypass -File scripts/package-skill.ps1`

El resultado queda junto a la carpeta del skill: `threejs-sequence-claymation-mp4.zip`. También puedes copiar la carpeta tal cual.

## 2. Colocarlo

**Claude Code o la app de escritorio.** Descomprime de modo que quede `skills/threejs-sequence-claymation-mp4/SKILL.md` en uno de estos lugares:

- Para todos tus proyectos: `~/.claude/skills/` (en Windows, `%USERPROFILE%\.claude\skills\`).
- Para una sola carpeta de animación: `<carpeta>/.claude/skills/`.

Abre una sesión nueva y escribe `/threejs-sequence-claymation-mp4`, o adjunta tus imágenes numeradas y pide la animación.

**claude.ai.** Sube el `.zip` en la sección de skills de la configuración.

## 3. Pedir una animación

```
Imágenes: 1.jpg, 2.jpg, 3.jpg (adjuntas)

PROMPT POSITIVO
1: <acción, cámara>
2: <acción, cámara>
3: <acción, cámara>
Global: <ritmo, duración, loop sí/no>

PROMPT NEGATIVO
<lo que no debe aparecer>
```

## 4. Probar la plantilla sin Claude

- Doble clic en `templates/app.html` y elige tus imágenes numeradas: verás un borrador en relieve.
- Para servir un proyecto: `sh scripts/serve.sh <carpeta>` o `powershell -ExecutionPolicy Bypass -File scripts/serve.ps1 <carpeta>`, y abre `http://localhost:8080`.

Usa Chrome o Edge reciente para obtener MP4 directo.
