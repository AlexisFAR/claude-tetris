# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

A falling-block puzzle game in vanilla JavaScript + HTML5 Canvas. No dependencies, no `package.json`, no build step, no test suite, no linter. UI text and the README are in Spanish; keep user-facing strings in Spanish.

## Running

Serve the directory statically and open `http://localhost:8000`:

```bash
python3 -m http.server 8000
```

(Opening `index.html` directly with `xdg-open` also works.) Verification is manual in the browser.

## Architecture

Three files: `index.html` (DOM: `#board` canvas, `#next-canvas` preview, HUD spans `#score`/`#lines`/`#level`, and a single `#overlay` reused for both PAUSA and GAME OVER), `style.css`, and `game.js`, which holds all logic as top-level functions sharing module-level mutable state (`board`, `current`, `next`, `score`, `lines`, `level`, `paused`, `gameOver`, `dropInterval`, `animId`, …). `init()` resets all of it and is also the restart handler.

Key conventions in `game.js`:

- **Board** is a `ROWS × COLS` matrix; each cell is `0` or a piece type index `1–7`, which indexes directly into `COLORS`. Piece matrices in `PIECES` store their own type index as cell values, so `merge()` copies values straight into the board and rendering needs no lookup table.
- **Pieces** are `{ type, shape, x, y }`; `shape` is a square matrix copied from `PIECES`. Rotation is `rotateCW` (transpose + reverse) with simple horizontal kicks `[0, -1, 1, -2, 2]` in `tryRotate` — not SRS.
- **`collide(shape, ox, oy)`** is the single source of truth for legality (walls, floor, settled blocks; cells with `y < 0` are allowed). Movement, rotation, ghost piece (`ghostY`), drops and game-over detection all go through it.
- **Lock path**: `lockPiece()` → `merge()` → `clearLines()` (scoring, level, `dropInterval` update) → `spawn()`, which ends the game if the new piece collides immediately.
- **Loop**: `requestAnimationFrame`-driven `loop(ts)` accumulates `dt` into `dropAccum` and applies gravity when it exceeds `dropInterval` (`max(100, 1000 − (level−1)·90)`). Pause/game over stop it via `cancelAnimationFrame(animId)`; resuming calls `loop` directly after resetting `lastTime`.
- **Scoring**: `LINE_SCORES[cleared] * level`; soft drop +1 per row, hard drop +2 per row. Level = `floor(lines / 10) + 1`.

If you change `COLS`, `ROWS` or `BLOCK`, update the `<canvas id="board">` `width`/`height` in `index.html` to match (`COLS×BLOCK` × `ROWS×BLOCK`). The next-piece preview assumes a 4×4 grid of 30px cells on a 120×120 canvas.
