#!/usr/bin/env bash
# Crea (o actualiza) el conjunto fijo de labels usado por el workflow claude-issue-triage.
# Uso: ./.github/labels.sh [owner/repo]
set -euo pipefail

REPO="${1:-$(gh repo view --json nameWithOwner -q .nameWithOwner)}"

# Usa la API REST (compatible con versiones antiguas de gh sin `gh label`).
label() {
  if gh api "repos/$REPO/labels" -f name="$1" -f color="$2" -f description="$3" >/dev/null 2>&1; then
    echo "creado:       $1"
  else
    gh api -X PATCH "repos/$REPO/labels/$(printf %s "$1" | jq -sRr @uri)" \
      -f color="$2" -f description="$3" >/dev/null
    echo "actualizado:  $1"
  fi
}

# Tipo
label "bug"             "d73a4a" "Algo no funciona como debería"
label "enhancement"     "a2eeef" "Nueva funcionalidad o mejora"
label "question"        "d876e3" "Pregunta o consulta"
label "documentation"   "0075ca" "Mejoras o agregados a la documentación"

# Área
label "area:gameplay"   "1d76db" "Mecánicas: piezas, colisiones, rotación, caída"
label "area:controles"  "1d76db" "Teclado y entrada del jugador"
label "area:render"     "1d76db" "Dibujo en canvas, colores, pieza fantasma, preview"
label "area:puntuacion" "1d76db" "Puntaje, líneas y niveles"
label "area:ui"         "1d76db" "HUD, overlay, HTML/CSS"
label "area:ci"         "1d76db" "GitHub Actions y automatización"

# Prioridad
label "prioridad:alta"  "b60205" "Bloquea el juego o es urgente"
label "prioridad:media" "fbca04" "Importante pero no bloqueante"
label "prioridad:baja"  "0e8a16" "Detalle menor"

# Estado
label "needs-info"      "ededed" "Falta información para diagnosticar"
