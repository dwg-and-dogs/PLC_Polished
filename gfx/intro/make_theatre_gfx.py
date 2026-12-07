#!/usr/bin/env python3
"""Generate the theatre intro's stage graphics.

Outputs (run from the repo root: python3 gfx/intro/make_theatre_gfx.py):
  gfx/intro/theatre.png            curtain (4), lit floor (4), dark floor (1)
  gfx/intro/theatre_light_*.png    spotlight cone tiles per layout (VRAM bank 1)
  gfx/intro/theatre_floor_*.png    floor-pool edge tiles per layout (VRAM bank 0)
  data/movies/theatre_lights.asm   tilemaps/attrmaps for each layout (rows 4-13)

Palette indices (see TheatrePals in engine/movie/intro.asm):
  curtain  pal 0: 0 backdrop, 1 light, 2 mid, 3 dark
  beam     pal 1: 0 spot, 3 backdrop
  floor    pal 5: 0 dash, 1 plank, 2 shadow
  floor2   pal 6: 0 lit plank, 1 dark plank, 2 dark shadow, 3 lit shadow
With the lights down, palettes 5 and 6 agree on colors 0-2, so any floor tile
looks the same under either one: floor cells can change unseen in the dark.
Floor tiles all live in VRAM bank 0 so a floor cell never changes bank.
The right half of each cone/pool reuses the left half's tiles with X flip.
"""
import os
import numpy as np
from PIL import Image

GRAY = [255, 170, 85, 0]
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
EDGE = 6.0     # dither band, px
RY = 14.0      # floor pool depth, px (the floor is 2 rows)

# VRAM slots for light tiles: bank 1 $e0-$ff. Animated frontpics use bank 1
# $00-$7e and overflow from $80; Kleavor, the largest in the cast, ends at $dc
# (its base pic counts as 6x6, so more of its frames overflow).
LIGHT_TILE_START = 0xe0
SLOTS = [(1, t) for t in range(LIGHT_TILE_START, 0x100)]
FLOOR_TILE_START = 0x6b  # bank 0, after the trainer pic
FLOOR_SLOTS = [(0, t) for t in range(FLOOR_TILE_START, 0x7f)]

TILE_SPACE = 0x7f
TILE_FLOOR = 0x35   # 4 lit floor tiles: A0 A1 B0 B1
TILE_DARK_FLOOR = 0x39
PAL_BACK, PAL_BEAM, PAL_FLOOR, PAL_FLOOR2 = 0, 1, 5, 6
KEEP = None

def save_png(tiles, path):
    img = np.zeros((8, 8 * len(tiles)), np.uint8)
    for i, t in enumerate(tiles):
        img[:, i * 8:i * 8 + 8] = np.array(GRAY, np.uint8)[t]
    Image.fromarray(img, 'L').save(path)

def base_tiles():
    tiles = []
    # velvet curtain, 32-px period, every band 8 px: dark, mid, light, mid; dithered seams
    layout = [(3, 8), (2, 8), (1, 8), (2, 8)]
    base = sum([[c] * w for c, w in layout], [])
    bounds, x = [], 0
    for _, w in layout:
        x += w
        bounds.append(x % 32)
    strip = np.zeros((8, 32), int)
    for y in range(8):
        row = list(base)
        for b in bounds:
            if (y + b // 8 + (b % 8 > 0)) % 2 == 0:
                l, r = (b - 1) % 32, b % 32
                row[l], row[r] = row[r], row[l]
        strip[y] = row
    for t in range(4):
        tiles.append(strip[:, t * 8:t * 8 + 8])
    # lit floor: 4 plank rows, 2 dash rows, 2 shadow rows; dash pattern alternates per plank
    A, B = 'fllllffllfffffff', 'fffffllffffllllf'
    for pat in (A, B):
        t16 = np.zeros((8, 16), int)
        for y in range(8):
            for x in range(16):
                t16[y, x] = 1 if y < 4 else ({'f': 1, 'l': 0}[pat[x]] if y < 6 else 2)
        tiles += [t16[:, :8], t16[:, 8:]]
    # dark floor (pal 6): no dashes in the dark
    tiles.append(np.array([[1] * 8] * 6 + [[2] * 8] * 2))
    return tiles


FLOOR_TILE = {}  # (row, col) -> lit floor tile index offset

def lit_floor_tile(row, col):
    plank = (row - 12) % 2
    return TILE_FLOOR + plank * 2 + (col % 2)

def layout(name, lo_col, hi_col, keep):
    """Beam over tile columns lo_col..hi_col (inclusive). keep: set of (row, col) left alone."""
    lo, hi = lo_col * 8, hi_col * 8 + 8
    cx = (lo + hi) / 2
    half_top, half_bot = (hi - lo) / 2 + 2, (hi - lo) / 2 + 14

    def lit_px(x, y):
        # mirror so both halves dither identically (lets the right side use X flip)
        xm = x if x + 0.5 <= cx else int(2 * cx - 1 - x)
        if y < 96:
            half = half_top + (half_bot - half_top) * (y - 32) / 63.0
        else:
            u = (y - 96 + 0.5) / RY
            half = half_bot * np.sqrt(max(0.0, 1 - u * u))
        v = (half - abs(xm + 0.5 - cx)) / EDGE
        if v >= 1:
            return True
        if v <= 0:
            return False
        return v > BAYER[y % 4, xm % 4]

    uniq = []          # unique beam tiles (left-half orientation)
    funiq = []         # unique floor-edge tiles
    cells = {}
    for row in range(4, 14):
        for col in range(20):
            if (row, col) in keep:
                cells[(row, col)] = KEEP
                continue
            m = np.array([[lit_px(col * 8 + x, row * 8 + y) for x in range(8)] for y in range(8)])
            if row < 12:
                if m.all():
                    cells[(row, col)] = (TILE_SPACE, PAL_BEAM, False)
                    continue
                if not m.any():
                    cells[(row, col)] = (TILE_SPACE, PAL_BACK, False)
                    continue
                t = np.where(m, 0, 3)
                pal = PAL_BEAM
            else:
                if m.all():
                    cells[(row, col)] = (lit_floor_tile(row, col), PAL_FLOOR, False)
                    continue
                if not m.any():
                    cells[(row, col)] = (TILE_DARK_FLOOR, PAL_FLOOR2, False)
                    continue
                # edge: lit plank/shadow where lit, dark plank/shadow elsewhere (dashes drop out)
                plank_rows = np.array([[True] * 8] * 6 + [[False] * 8] * 2)
                t = np.where(m, np.where(plank_rows, 0, 3), np.where(plank_rows, 1, 2))
                pal = PAL_FLOOR2
            pool = funiq if row >= 12 else uniq
            flip = False
            key = t.tobytes()
            keyf = t[:, ::-1].tobytes()
            idx = next((i for i, u in enumerate(pool) if u.tobytes() == key), None)
            if idx is None:
                idx = next((i for i, u in enumerate(pool) if u.tobytes() == keyf), None)
                flip = idx is not None
            if idx is None:
                pool.append(t)
                idx = len(pool) - 1
            cells[(row, col)] = ('floor' if row >= 12 else 'light', idx, pal, flip)
    assert len(uniq) <= len(SLOTS), (name, len(uniq))
    assert len(funiq) <= len(FLOOR_SLOTS), (name, len(funiq))
    save_png(uniq, f'gfx/intro/theatre_light_{name}.png')
    save_png(funiq, f'gfx/intro/theatre_floor_{name}.png')
    out = [f'TheatreLightMap_{name.capitalize()}:',
           f'; rows 4-13, 20 columns; tile, attr ($ff, $ff = leave alone)']
    for row in range(4, 14):
        line = []
        for col in range(20):
            c = cells[(row, col)]
            if c is KEEP:
                line += ['$ff', '$ff']
                continue
            if c[0] in ('light', 'floor'):
                kind, i, pal, flip = c
                bank, tile = (SLOTS if kind == 'light' else FLOOR_SLOTS)[i]
                attr = pal | (8 if bank else 0) | (0x20 if flip else 0)
            else:
                tile, pal, flip = c
                attr = pal
            line += [f'${tile:02x}', f'${attr:02x}']
        out.append('\tdb ' + ', '.join(line))
    return out, len(uniq), len(funiq)

def box(col, row=5, w=7):
    return {(r, c) for r in range(row, row + 7) for c in range(col, col + w)}

if __name__ == '__main__':
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
    base = base_tiles()
    save_png(base, 'gfx/intro/theatre.png')
    asm = ['; Generated by gfx/intro/make_theatre_gfx.py. Do not edit by hand.', '']
    counts = []
    for name, lo, hi, keep in [
        ('kimono', 6, 12, box(6)),
        ('pair', 3, 16, box(10)),
        ('finale', 0, 18, box(6)),
    ]:
        lines, n, nf = layout(name, lo, hi, keep)
        asm += lines + [f'THEATRE_LIGHT_{name.upper()}_TILES EQU {n}',
                        f'THEATRE_FLOOR_{name.upper()}_TILES EQU {nf}', '']
        counts.append((name, n, nf))
    asm.insert(2, f'THEATRE_TILE_LIGHT EQU ${LIGHT_TILE_START:02x} ; VRAM bank 1')
    asm.insert(3, f'THEATRE_TILE_FLOOR_EDGE EQU ${FLOOR_TILE_START:02x} ; VRAM bank 0\n')
    os.makedirs('data/movies', exist_ok=True)
    open('data/movies/theatre_lights.asm', 'w').write('\n'.join(asm) + '\n')
    print('base tiles', len(base), counts)
