"""Puts the Nursery pictures into the game. Run from the project folder: python3 -B tools/install_nursery_art.py"""
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from room_art import DETAIL, OUT, Room, darken, melt_join, visible_box

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
SEAM = 1448
room = Room("nursery")


def match_join(whole, reach=640):
    """The left half ends in an orange glow that the right half does not have: fade it to the right half's colours."""
    def rows(xs, bands):
        # The middle colour of each band, so the shelves do not count.
        out = []
        for y0, y1 in bands:
            pixels = [whole.getpixel((x, y)) for x in xs for y in range(y0, y1, 3)]
            out.append([max(4, sorted(p[i] for p in pixels)[len(pixels) // 2]) for i in range(3)])
        return out
    edges = [0, 60, 150, 250, 350, 450, 545, 560, 605, 645, 670, 700, 740, 780, 860, 960, 975, 1010, 1086]
    bands = list(zip(edges, edges[1:]))
    a, b = rows(range(SEAM - 60, SEAM, 4), bands), rows(range(SEAM + 4, SEAM + 90, 4), bands)
    gains = [[min(2.0, max(0.35, q[i] / p[i])) for i in range(3)] for p, q in zip(a, b)]
    centres = [(y0 + y1) / 2 for y0, y1 in bands]
    pixels = whole.load()
    for y in range(whole.height):
        k = next((n for n, c in enumerate(centres) if c > y), len(centres))
        if k in (0, len(centres)):
            gain = gains[min(k, len(centres) - 1)]
        else:
            t = (y - centres[k - 1]) / (centres[k] - centres[k - 1])
            gain = [gains[k - 1][i] * (1 - t) + gains[k][i] * t for i in range(3)]
        for d in range(reach):
            t = 1 - d / reach
            t = t * t * (3 - 2 * t)
            x = SEAM - 1 - d
            pixels[x, y] = tuple(min(255, round(pixels[x, y][i] * (1 + (gain[i] - 1) * t))) for i in range(3))


def make_background():
    whole = Image.new("RGB", (SEAM * 2, 1086))
    whole.paste(room.load("nursery_background_left").convert("RGB"), (0, 0))
    whole.paste(room.load("nursery_background_right").convert("RGB"), (SEAM, 0))

    def patch(source, place, size=None):
        piece = whole.crop(source)
        if size:
            piece = piece.resize(size, Image.LANCZOS)
        mask = Image.new("L", piece.size, 0)
        ImageDraw.Draw(mask).rectangle((5, 0, piece.width - 6, piece.height), fill=255)
        whole.paste(piece, place, mask.filter(ImageFilter.GaussianBlur(2)))
    # The painted bed goes: the bed that opens stands here instead.
    patch((630, 330, 1048, 441), (630, 435))
    patch((1180, 543, 1290, 712), (630, 543), (418, 169))
    match_join(whole)
    # Two ends of shelves that do not fit the other half: wallpaper from higher up, in the light of its new place.
    for y0, y1, up in ((352, 396, 106), (464, 508, 212)):
        def light(y):
            return [sum(whole.getpixel((x, yy))[i] for x in range(1396, 1410) for yy in range(y, y + y1 - y0)) for i in range(3)]
        here, there = light(y0), light(y0 - up)
        piece = whole.crop((1412, y0 - up, SEAM, y1 - up))
        piece = Image.merge("RGB", [c.point(lambda v, k=here[i] / there[i]: min(255, round(v * k))) for i, c in enumerate(piece.split())])
        mask = Image.new("L", (piece.width + 20, piece.height), 0)
        ImageDraw.Draw(mask).rectangle((6, 6, mask.width, piece.height - 7), fill=255)
        whole.paste(piece, (1412, y0), mask.filter(ImageFilter.GaussianBlur(3)).crop((0, 0, piece.width, piece.height)))
    for top, bottom in ((0, 300), (345, 430), (472, 1086)):
        melt_join(whole, SEAM, top, bottom, 10)
    # A shelf for the toy theatre, like the others.
    shelf = whole.crop((1452, 432, 1840, 478)).resize((250, 46), Image.LANCZOS)
    mask = Image.new("L", shelf.size, 0)
    pen = ImageDraw.Draw(mask)
    pen.rectangle((0, 5, 250, 19), fill=255)
    for x0, x1 in ((10, 24), (221, 236)):
        pen.rectangle((x0, 16, x1, 40), fill=0)
    whole.paste(shelf, (1862, 478), mask.filter(ImageFilter.GaussianBlur(1)))
    whole.save("assets/backgrounds/nursery_background_v1.png", optimize=True)


def drawer_only(image, state):
    """The picture is a whole little cabinet, but ours has one already: keep the drawer and make it deeper."""
    mask = Image.new("L", image.size, 0)
    pen = ImageDraw.Draw(mask)
    pen.rectangle((60, 172, 1712, 690), fill=255)
    if state == "open":
        pen.rectangle((122, 600, 1652, 806), fill=255)
    cut = Image.new("RGBA", image.size)
    cut.paste(image, (0, 0), mask)
    return cut.resize((image.width, round(image.height * 1.3)), Image.LANCZOS)


def words(image, name):
    pen = ImageDraw.Draw(image)
    if name == "alphabet_blocks":
        for letter, x, colour in zip("HELP", (344, 836, 1330, 1826), ((150, 36, 26), (34, 56, 84), (44, 76, 34), (164, 108, 14))):
            pen.text((x, 392), letter, font=ImageFont.truetype(FONT, 300), fill=colour, anchor="mm")
    if name == "managers_badge":
        for text, y, size in (("CRANE'S MILL", 420, 104), ("W. CRANE", 565, 128), ("MANAGER", 705, 104)):
            pen.text((700, y), text, font=ImageFont.truetype(FONT, size), fill=(222, 186, 104), anchor="mm")
    return image


make_background()
room.container("window_seat", 230, 466, width=204, inside=(0, -13))
room.container("bedcovers", 550, 464, width=268, inside=(0, 6))
room.container("bedside_drawer", 733, 401, width=70, floor=False, inside=(0, -4), change=drawer_only, light=0.7)
room.container("wardrobe", 878, 452, height=236, inside=(0, 4))
room.container("noahs_ark", 1010, 209, width=104, floor=False, inside=(0, -8))
room.container("button_tin", 1099, 209, width=54, floor=False, inside=(0, -7))
room.container("money_box", 1172, 209, height=58, floor=False, inside=(-7, 0))
room.container("toy_drum", 1000, 293, width=68, floor=False, inside=(0, -13))
room.container("toy_box", 1000, 470, width=142, inside=(0, -14))
room.container("dolls_house", 1152, 466, height=120, inside=(0, 18))
room.container("school_desk", 1300, 393, width=128, floor=False, inside=(0, -7))
room.container("toy_theatre", 1302, 322, width=144, floor=False, inside=(0, 8))
room.container("rocking_horse", 1470, 372, width=92, floor=False, inside=(0, 9))
room.container("dolls_pram", 1608, 427, width=90, floor=False, inside=(0, -10))
room.container("strongbox", 1611, 295, width=76, floor=False, inside=(-7, 5))
room.objects({
    "alphabet_blocks": (230, 324, 0), "height_chart": (402, 238, 0), "dead_fern": (733, 330, 0),
    "kite_string": (1085, 274, 0), "button_hook": (1156, 286, 0),
}, {"button_hook": 0.8, "dead_fern": 1.1, "toybox_key": 0.8}, words=words)

# The toys face right and stand on the bottom of their pictures.
# name: height, how high it carries its object, how far from the middle (to the front)
TOYS = {"mouse": (46, 46, -5), "duck": (62, 50, -20), "elephant": (68, 77, -11), "drummer": (90, 103, -4), "clown": (90, 98, 3), "engine": (62, 72, -25)}
textures = []
for name, (height, _carry, _shift) in TOYS.items():
    image = room.load(f"nursery_toy_{name}")
    image = image.crop(visible_box(image))
    image = image.resize((round(image.width * height * DETAIL / image.height), round(height * DETAIL)), Image.LANCZOS)
    darken(image, 0.88).save(f"{OUT}nursery_toy_{name}_v1.png", optimize=True)
    textures.append(room.object_texture(f"nursery_toy_{name}"))
room.set_values("ClockworkToys", {
    "textures": 'Array[Texture2D]([%s])' % ", ".join(textures), "texture_scale": f"{1 / DETAIL:g}",
    "cargo_heights": "PackedFloat32Array(%s)" % ", ".join(str(t[1]) for t in TOYS.values()),
    "cargo_shifts": "PackedFloat32Array(%s)" % ", ".join(str(t[2]) for t in TOYS.values()),
})
room.finish()
