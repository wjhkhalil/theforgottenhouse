"""Puts the Orangery pictures into the game. Run from the project folder: python3 -B tools/install_orangery_art.py"""
from PIL import Image, ImageChops, ImageDraw, ImageFilter
from room_art import DETAIL, OUT, Room, darken, ease_join, melt_join, visible_box

SEAM, HEIGHT = 1672, 941
K = SEAM / 1280  # picture pixels for one room pixel
STOVE = (1645, 493, 312)  # x, bottom, height
# Pots that were painted into the background: middle, top of the leaves, bottom of the pot.
FERNS = [(178, 482, 583), (336, 497, 589), (408, 470, 571), (567, 487, 584), (734, 503, 604), (905, 484, 585), (1244, 487, 588),
         (1410, 474, 572), (1615, 461, 559), (1804, 461, 559), (1985, 463, 559), (2128, 467, 559)]
room = Room("orangery")


def neutral(image, dark, colour):
    """White where a picture is bright and grey: the plain or chequered paper behind an object."""
    r, g, b = image.convert("RGB").split()
    low, high = ImageChops.darker(ImageChops.darker(r, g), b), ImageChops.lighter(ImageChops.lighter(r, g), b)
    return ImageChops.multiply(low.point(lambda v: 255 * (v > dark)), ImageChops.subtract(high, low).point(lambda v: 255 * (v < colour)))


def cut_out(image, holes=()):
    """Takes away the paper that reaches the edge, and the paper seen through each hole."""
    paper = Image.new("L", (image.width + 2, image.height + 2), 255)
    paper.paste(neutral(image, 190, 16), (1, 1))
    ImageDraw.floodfill(paper, (0, 0), 128)
    for x, y in holes:
        # Start at the nearest piece of paper: the middle of a hole can lie on a leaf.
        near = [(abs(u - x) + abs(v - y), u, v) for u in range(x - 40, x + 41) for v in range(max(0, y - 40), y + 41)
                if u < paper.width and paper.getpixel((u, v)) == 255]
        if near:
            ImageDraw.floodfill(paper, min(near)[1:], 128)
    keep = paper.crop((1, 1, image.width + 1, image.height + 1)).point(lambda v: 0 if v == 128 else 255)
    image.putalpha(keep.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1)))
    return image


def paper(*holes):
    return lambda image, state: cut_out(image, holes) if state == "open" else image


def shape(*outlines):
    """Keeps only what lies inside the outlines of the open picture."""
    def change(image, state):
        if state == "open":
            mask = Image.new("L", image.size, 0)
            for outline in outlines:
                ImageDraw.Draw(mask).polygon(outline, fill=255)
            image.putalpha(mask.filter(ImageFilter.GaussianBlur(1)))
        return image
    return change


def lie_down(image, state):
    if state == "closed":
        return image
    image = cut_out(image)
    moved = Image.new("RGBA", image.size)
    moved.paste(image, (0, visible_box(room.load("orangery_flower_pot_closed"))[3] - visible_box(image)[3]))
    return moved


def grate(image, state):
    if state == "closed":
        # It is dark under the bars.
        box = visible_box(image)
        dark = Image.new("RGBA", image.size)
        ImageDraw.Draw(dark).rectangle((box[0] + 40, box[1] + 40, box[2] - 40, box[3] - 40), fill=(6, 7, 7, 255))
        dark.alpha_composite(image)
        return dark
    white = neutral(image, 170, 20).filter(ImageFilter.MaxFilter(5))
    image = shape([(30, 2), (1750, 2), (1665, 262), (1748, 262), (1748, 796), (22, 796), (22, 262), (118, 262)])(image, state)
    image.putalpha(ImageChops.subtract(image.getchannel("A"), white))
    return image


def make_background():
    left, right = (room.load(f"orangery_background_{side}").convert("RGB") for side in ("left", "right"))
    # Both halves have a moon. The panes are the same in both, so the left half covers the moon in the right one.
    box = [round(v * K) for v in (250, 0, 600, 300)]
    mask = Image.new("L", (box[2] - box[0], box[3]), 0)
    ImageDraw.Draw(mask).rectangle((50, -200, mask.width - 50, mask.height - 90), fill=255)
    right.paste(left.crop(box), box[:2], mask.filter(ImageFilter.GaussianBlur(24)))
    whole = Image.new("RGB", (SEAM * 2, HEIGHT))
    whole.paste(left, (0, 0))
    whole.paste(right, (SEAM, 0))
    ease_join(whole, SEAM)
    melt_join(whole, SEAM, round(488 * K), HEIGHT, 20)
    make_ferns(whole)
    # The stove pipe goes on up behind the leaves.
    stove = room.load("orangery_stove_closed")
    x, bottom, height = STOVE
    top = visible_box(stove)[1]
    scale = height / (visible_box(stove)[3] - top) * K
    pipe = darken(stove.crop((0, top + 60, stove.width, top + 330)), 0.8)
    middle = (visible_box(stove)[0] + visible_box(stove)[2]) / 2
    pipe = pipe.resize((round(pipe.width * scale), round((bottom - height + 12) * K)), Image.LANCZOS)
    at = (round(x * K - middle * scale), 0)
    under = whole.crop((*at, at[0] + pipe.width, pipe.height))
    whole.paste(ImageChops.darker(under, pipe.convert("RGB")), at, pipe.getchannel("A"))
    whole.save("assets/backgrounds/orangery_background_v1.png", optimize=True)


def make_ferns(whole):
    """The painted pots again on their own, to stand in front of the furniture."""
    r, g, b = whole.split()
    green = ImageChops.subtract(g, r).point(lambda v: min(255, max(0, v - 3) * 40))
    green = ImageChops.multiply(green, ImageChops.subtract(g, b).point(lambda v: min(255, max(0, v - 2) * 40)))
    mask = Image.new("L", whole.size, 0)
    for x, top, bottom in FERNS:
        area = Image.new("L", whole.size, 0)
        pen = ImageDraw.Draw(area)
        pen.ellipse([v * K for v in (x - 58, top - 8, x + 58, top + 84)], fill=255)
        mask = ImageChops.lighter(mask, ImageChops.multiply(area, green))
        pen = ImageDraw.Draw(mask)
        pen.polygon([(u * K, v * K) for u, v in ((x - 25, bottom - 46), (x + 25, bottom - 46), (x + 18, bottom - 2), (x - 18, bottom - 2))], fill=255)
    ferns = whole.convert("RGBA")
    ferns.putalpha(mask.filter(ImageFilter.GaussianBlur(0.6)))
    empty = Image.new("RGBA", whole.size)
    empty.paste(ferns, (0, 0), mask.point(lambda v: 255 * (v > 0)).filter(ImageFilter.MaxFilter(3)))
    empty.save("assets/backgrounds/orangery_foreground_v1.png", optimize=True)


def clean(image, name):
    if name == "wire_crane":  # a white mist around the head
        image.putalpha(ImageChops.subtract(image.getchannel("A").point(lambda a: 255 if a > 150 else 0), neutral(image, 150, 30)))
    if name == "wedding_glass":  # clear glass: too thin to see, or to throw a whole shadow
        image.putalpha(image.getchannel("A").point(lambda a: 0 if a < 24 else min(255, 150 + a // 2)))
    return image


make_background()
room.container("seed_box", 184, 466, width=82, floor=False, inside=(0, -4), change=paper())
room.container("flower_pot", 312, 467, height=86, floor=False, inside=(14, 22), change=lie_down)
room.container("bench_drawer", 285, 501, width=98, floor=False, inside=(0, -6), change=shape([(16, 66), (2156, 66), (2156, 700), (16, 700)]))
room.container("glove_box", 410, 467, width=74, floor=False, inside=(0, -4), change=paper())
room.container("flower_bucket", 540, 502, height=78, inside=(0, -10), change=paper(
    (642, 228), (1026, 654), (872, 57), (219, 646), (799, 299), (289, 110), (1190, 342), (722, 46), (520, 55), (588, 100), (173, 468), (974, 108), (100, 337), (1027, 101)))
room.container("wicker_chair", 888, 494, width=128, inside=(0, -4), change=paper())
room.container("hamper", 1385, 503, width=92, inside=(0, -10), change=paper())
room.container("tool_chest", 1958, 500, width=124, inside=(0, -8), change=paper())
room.container("soil_bin", 2084, 500, width=76, inside=(0, -8), change=paper())
room.container("plant_stand", 2196, 456, width=76, floor=False, inside=(0, -5), change=paper())
room.container("nest_box", 2076, 268, width=68, floor=False, inside=(0, 12), change=paper())
room.container("orange_tub", 700, 504, height=304, inside=(0, 55), change=paper((559, 537), (576, 612), (183, 358), (289, 435)))
room.container("fountain", 1200, 495, width=208, inside=(-45, 18), change=paper())
room.container("floor_grate", 1010, 620, width=126, floor=False, inside=(0, 2), change=grate)
room.container("seed_cabinet", 1810, 492, height=176, inside=(0, -6), change=paper())
room.container("stove", STOVE[0], STOVE[1], height=STOVE[2], inside=(0, 92), change=paper())
room.container("vanity_box", 1471, 434, width=88, floor=False, inside=(0, 0), change=paper((884, 104)))
room.container("fruit_box", 1048, 498, width=80, inside=(0, -26), change=shape(
    [(238, 5), (1305, 5), (1292, 232), (255, 232)], [(205, 307), (262, 230), (1275, 230), (1330, 307), (1330, 996), (205, 996)]))
room.objects({"orangery_thermometer": (985, 262, 0), "tub_label": (806, 508, 0.1)}, {}, words=clean)

lamp = room.load("orangery_lamp")
lamp = lamp.crop(visible_box(lamp))
lamp = lamp.resize((round(lamp.width * 84 * DETAIL / lamp.height), round(84 * DETAIL)), Image.LANCZOS)
lamp.save(f"{OUT}orangery_lamp_v1.png", optimize=True)
room.set_values("ShadowPlay", {"lamp_texture": room.object_texture("orangery_lamp"), "lamp_texture_scale": f"{1 / DETAIL:g}"})
room.finish()
front = room.texture("res://assets/backgrounds/orangery_foreground_v1.png", "foreground")
room.set_values("RoomForeground", {"replacement_texture": front, "visible": "true"})
open(room.path, "w").write(room.scene)
