"""Builds the big outlined "VS" (4x2 tiles) for the DraftKingdras versus screen.

Usage: python3 tools/gen_draft_kingdras_vs.py .   (from the repo root)
Writes data/events/draft_kingdras_vs.asm from gfx/font/bold.png (scaled 2x, outlined).
"""
import sys
from PIL import Image
root = sys.argv[1]
font = Image.open(root + '/gfx/font/bold.png').convert('L')
def glyph(code):
    i = code - 0x80
    gx, gy = (i % 16) * 8, (i // 16) * 8
    return [[1 if font.getpixel((gx + x, gy + y)) < 128 else 0 for x in range(8)] for y in range(8)]
W, H = 32, 16
fill = [[0] * W for _ in range(H)]
for code, ox in ((0x95, 1), (0x92, 16)):
    g = glyph(code)
    for y in range(8):
        for x in range(8):
            if g[y][x]:
                for dy in (0, 1):
                    for dx in (0, 1):
                        X, Y = ox + 2 * x + dx, 1 + 2 * y + dy
                        if 0 <= X < W and 0 <= Y < H:
                            fill[Y][X] = 1
px = [[0] * W for _ in range(H)]
for y in range(H):
    for x in range(W):
        if fill[y][x]:
            px[y][x] = 1 if y < 8 else 2  # gold top, red bottom
        elif any(0 <= y + dy < H and 0 <= x + dx < W and fill[y + dy][x + dx]
                 for dy in (-1, 0, 1) for dx in (-1, 0, 1)):
            px[y][x] = 3  # black outline
# tiles in PlaceGraphic order (column-major): 4 columns x 2 rows
out = ['; Big "VS" for the DraftKingdras versus screen (4x2 tiles, column-major).',
       '; Made from gfx/font/bold.png, scaled 2x and outlined.',
       'DK_VersusGFX:']
for tx in range(4):
    for ty in range(2):
        b = []
        for y in range(8):
            lo = hi = 0
            for x in range(8):
                c = px[ty * 8 + y][tx * 8 + x]
                lo = (lo << 1) | (c & 1)
                hi = (hi << 1) | (c >> 1)
            b += [lo, hi]
        out.append('\tdb ' + ', '.join('$%02x' % v for v in b))
out.append('DK_VersusGFXEnd:')
open(root + '/data/events/draft_kingdras_vs.asm', 'w').write('\n'.join(out) + '\n')
pal = [(255, 255, 255), (248, 192, 48), (208, 32, 32), (0, 0, 0)]
img = Image.new('RGB', (W, H))
for y in range(H):
    for x in range(W):
        img.putpixel((x, y), pal[px[y][x]])
img.resize((W * 10, H * 10), Image.NEAREST).save("/tmp/dk_vs_preview.png")
