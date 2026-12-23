"""Joins the two halves of the Long Gallery background and hides the join.
Needs Pillow. Run from the project folder."""
from PIL import Image

SRC = "art_source/house_four/long_gallery/"
OUT = "assets/backgrounds/long_gallery_background_v1.png"
SEAM = 1672


def between(points, v):
    for (a, b), (c, d) in zip(points, points[1:]):
        if a <= v <= c:
            return b + (d - b) * (v - a) / (c - a)
    return points[0][1] if v < points[0][0] else points[-1][1]


left = Image.open(SRC + "long_gallery_background_left_v1.png").convert("RGB")
right = Image.open(SRC + "long_gallery_background_right_v1.png").convert("RGB")
whole = Image.new("RGB", (left.width + right.width, left.height))
whole.paste(left, (0, 0))
whole.paste(right, (SEAM, 0))

# The bars of the middle window sit at different heights in the two halves: bend the right part to fit.
at = lambda y4: 60 + y4 / 4
bars = [(at(a), at(b)) for a, b in [(272, 272), (493, 487), (720, 690), (950, 890), (1187, 1098), (1360, 1310), (1552, 1547)]]
curtain = [(at(y), 1522 + x / 4) for y, x in [(272, 686), (500, 700), (690, 720), (890, 744), (1552, 744)]]
before = whole.copy()
for y in range(int(at(272)), int(at(1552))):
    source_y = between(bars, y)
    for x in range(SEAM, int(between(curtain, y))):
        sx = min(x, int(between(curtain, source_y)) - 1)
        y0 = int(source_y)
        t = source_y - y0
        p, q = before.getpixel((sx, y0)), before.getpixel((sx, min(y0 + 1, whole.height - 1)))
        whole.putpixel((x, y), tuple(round(p[i] * (1 - t) + q[i] * t) for i in range(3)))

# Ease the small difference in brightness over 160 pixels on each side.
REACH = 160
def rows(x0, x1):
    strip = whole.crop((x0, 0, x1, whole.height)).resize((1, whole.height), Image.BOX)
    small = strip.resize((1, 24), Image.BOX).resize((1, whole.height), Image.BICUBIC)
    return [small.getpixel((0, y)) for y in range(whole.height)]
a, b = rows(SEAM - 30, SEAM), rows(SEAM, SEAM + 30)
pixels = whole.load()
for y in range(whole.height):
    shift = [(b[y][i] - a[y][i]) / 2 for i in range(3)]
    for d in range(REACH):
        k = 1 - d / REACH
        for x, sign in ((SEAM - 1 - d, 1), (SEAM + d, -1)):
            pixels[x, y] = tuple(max(0, min(255, round(pixels[x, y][i] + sign * shift[i] * k))) for i in range(3))

# Below the panels, melt a mirrored strip of each side into the other so that no line is left.
MELT = 36
copy = whole.copy()
for y in range(int(whole.height * 0.66), whole.height):
    for d in range(MELT):
        k = 0.5 * (1 - d / MELT)
        l, r = copy.getpixel((SEAM - 1 - d, y)), copy.getpixel((SEAM + d, y))
        pixels[SEAM - 1 - d, y] = tuple(round(l[i] * (1 - k) + r[i] * k) for i in range(3))
        pixels[SEAM + d, y] = tuple(round(r[i] * (1 - k) + l[i] * k) for i in range(3))
whole.save(OUT, optimize=True)
