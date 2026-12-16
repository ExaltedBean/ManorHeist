"""Draws the manor tileset atlas: 4 x 2 tiles of 32 px."""
from PIL import Image, ImageDraw
import sys

T = 32
img = Image.new("RGBA", (T * 4, T * 2), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

FLOOR = (52, 52, 58)
FLOOR_SEAM = (44, 44, 50)
WALL = (10, 10, 13)
WALL_EDGE = (24, 24, 30)
WOOD = (74, 54, 38)
STEP_DARK = (40, 40, 46)
STEP_LIGHT = (78, 78, 86)
STEEL = (70, 76, 88)
STEEL_DARK = (38, 42, 50)
GOLD = (214, 172, 52)
MAT = (46, 70, 56)


def box(tx, ty, x0, y0, x1, y1, c):
    d.rectangle([tx * T + x0, ty * T + y0, tx * T + x1, ty * T + y1], fill=c)


def floor(tx, ty):
    box(tx, ty, 0, 0, 31, 31, FLOOR)
    # floorboards: seams every 8 px, staggered joints
    for y in (7, 15, 23, 31):
        box(tx, ty, 0, y, 31, y, FLOOR_SEAM)
    for i, y in enumerate((0, 8, 16, 24)):
        x = 12 if i % 2 else 26
        box(tx, ty, x, y, x, y + 6, FLOOR_SEAM)


def wall(tx, ty):
    box(tx, ty, 0, 0, 31, 31, WALL)
    box(tx, ty, 2, 2, 29, 29, WALL_EDGE)
    box(tx, ty, 4, 4, 27, 27, WALL)


# (0,0) floor
floor(0, 0)
# (1,0) wall
wall(1, 0)
# (2,0) door in a horizontal wall (walk up/down through it): jambs left & right, door leaf swung open
floor(2, 0)
box(2, 0, 0, 0, 5, 31, WALL)
box(2, 0, 26, 0, 31, 31, WALL)
box(2, 0, 6, 2, 9, 29, WOOD)
# (3,0) door in a vertical wall (walk left/right through it)
floor(3, 0)
box(3, 0, 0, 0, 31, 5, WALL)
box(3, 0, 0, 26, 31, 31, WALL)
box(3, 0, 2, 6, 29, 9, WOOD)
# (0,1) stairs up: steps getting lighter towards the top
for i in range(8):
    shade = tuple(int(STEP_DARK[k] + (STEP_LIGHT[k] - STEP_DARK[k]) * (7 - i) / 7) for k in range(3))
    box(0, 1, 0, i * 4, 31, i * 4 + 3, shade)
    box(0, 1, 0, i * 4 + 3, 31, i * 4 + 3, WALL_EDGE)
# (1,1) stairs down: steps getting darker towards the top
for i in range(8):
    shade = tuple(int(STEP_DARK[k] + (STEP_LIGHT[k] - STEP_DARK[k]) * i / 7) for k in range(3))
    box(1, 1, 0, i * 4, 31, i * 4 + 3, shade)
    box(1, 1, 0, i * 4 + 3, 31, i * 4 + 3, WALL_EDGE)
ARROW = (150, 150, 160)
for tx, up in ((0, True), (1, False)):
    cx, cy = tx * T + 16, 1 * T + 16
    pts = [(cx, cy - 8), (cx + 8, cy + 2), (cx - 8, cy + 2)] if up else [(cx, cy + 8), (cx + 8, cy - 2), (cx - 8, cy - 2)]
    d.polygon(pts, fill=ARROW)
# (2,1) safe: steel box with a gold dial
floor(2, 1)
box(2, 1, 3, 3, 28, 28, STEEL_DARK)
box(2, 1, 5, 5, 26, 26, STEEL)
d.ellipse([2 * T + 10, 1 * T + 10, 2 * T + 21, 1 * T + 21], fill=GOLD)
d.ellipse([2 * T + 13, 1 * T + 13, 2 * T + 18, 1 * T + 18], fill=STEEL_DARK)
box(2, 1, 23, 13, 25, 18, GOLD)  # handle
# (3,1) entrance: floor with a doormat (player start / exit)
floor(3, 1)
box(3, 1, 4, 8, 27, 23, MAT)
box(3, 1, 6, 10, 25, 21, (58, 88, 70))

out = sys.argv[1]
img.save(out)
img.resize((T * 4 * 4, T * 2 * 4), Image.NEAREST).save(out.replace(".png", "_preview.png"))
