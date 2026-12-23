"""Turns the full-size Long Gallery pictures into game pictures, and puts them into the scene.
Full-size originals: art_source/. Needs Pillow. Run from the project folder. Safe to run again."""
import re
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageFont

ROOM = "long_gallery"
SRC = f"art_source/house_four/{ROOM}/"
OUT = "assets/objects/"
SCENE = f"scenes/{ROOM}.tscn"
DETAIL = 2.5  # picture pixels for one room pixel, so that zooming in stays sharp
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"

# id: (middle x, bottom y, width or None, height or None, stands on the floor, where its contents lie from its middle)
CONTAINERS = {
    "umbrella_stand": (190, 481, None, 130, True, (0, -20)),
    "card_table": (413, 441, 106, None, False, (0, -3)),
    "blue_vase": (700, 483, None, 118, True, (11, 29)),
    "helmet": (818, 294, None, 66, False, (0, 0)),
    "red_sofa": (1177, 485, 215, None, True, (0, 4)),
    "plinth": (1342, 483, None, 126, True, (0, 8)),
    "piano_stool": (1712, 532, 98, None, True, (0, -8)),
    "writing_box": (1962, 391, 90, None, False, (0, -4)),
    "collection_box": (2193, 422, None, 94, False, (0, 8)),
    "high_picture": (538, 262, None, 152, False, (4, 0)),
    "papered_picture": (1416, 262, None, 140, False, (0, 0)),
    "glass_case": (1465, 484, None, 122, True, (22, 0)),
    "curio_cabinet": (1830, 482, None, 160, True, (0, 4)),
    "statue_base": (981, 483, None, 127, True, (0, -2)),
    "iron_chest": (590, 485, 130, None, True, (0, -6)),
    "black_box": (2068, 391, 82, None, False, (-6, 2)),
}
# Tipped over when open, so its open picture must reach the floor too.
LIES_DOWN = ["blue_vase"]
SEE_THROUGH = ["plinth", "curio_cabinet", "black_box"]
# Objects that lie on painted furniture: id: (x, bottom y). The rest keep their place.
RESTING = {
    "guidebook": (742, 357), "opera_glasses": (293, 571), "wreath_ribbon": (715, 588), "marble_hand": (1113, 614),
    "black_armband": (1441, 588), "lot_label": (1894, 589), "piano_key": (1665, 358),
}
BIGGER = {"picture_pole": 2.0, "spent_match": 1.25, "crane_feather": 1.2, "piano_key": 1.15}
# One rectangle for each dust sheet, and the picture that covers it.
SHEETS = [((314, 390, 200, 124), "table"), ((888, 180, 186, 308), "tall"), ((1056, 400, 242, 88), "sofa"),
          ((1538, 262, 248, 232), "piano"), ((1884, 326, 270, 168), "table"), ((228, 524, 130, 126), "small"),
          ((650, 534, 130, 120), "small"), ((1040, 556, 148, 112), "small"), ((1326, 474, 176, 206), "sofa"),
          ((1829, 532, 130, 122), "small")]


def load(name):
    return Image.open(f"{SRC}{name}_v1.png").convert("RGBA")


def visible_box(image):
    return image.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()


def fill_hole(image):
    """Paints a dark inside behind every see-through hole that does not reach the edge."""
    outside = image.getchannel("A").point(lambda a: 255 if a > 128 else 0)
    ImageDraw.floodfill(outside, (0, 0), 128)
    hole = outside.point(lambda v: 255 if v == 0 else 0).filter(ImageFilter.MaxFilter(7))
    dark = Image.new("RGBA", image.size, (0, 0, 0, 0))
    box = hole.getbbox()
    shade = Image.new("RGBA", image.size)
    pen = ImageDraw.Draw(shade)
    for y in range(box[1], box[3]):
        k = (y - box[1]) / (box[3] - box[1])
        pen.line((box[0], y, box[2], y), fill=(int(11 + 17 * k), int(8 + 11 * k), int(7 + 8 * k), 255))
    dark.paste(shade, (0, 0), hole)
    dark.alpha_composite(image)
    return dark


def write_words(image, name):
    pen = ImageDraw.Draw(image)
    if name == "prised_nameplate":
        lines, colour, light = [("EDITH", 150, 0.43), ("WIFE OF WALTER", 84, 0.63)], (58, 36, 12, 235), (255, 220, 140, 120)
    elif name == "lot_label":
        lines, colour, light = [("LOT 14", 190, 0.5)], (120, 26, 22, 225), None
    else:
        return image
    box = visible_box(image)
    middle = (box[0] + box[2]) / 2 + (40 if name == "lot_label" else 0)
    for text, size, k in lines:
        font = ImageFont.truetype(FONT, size)
        y = box[1] + (box[3] - box[1]) * k
        if light:
            pen.text((middle + 3, y + 4), text, font=font, fill=light, anchor="mm")
        pen.text((middle, y), text, font=font, fill=colour, anchor="mm")
    return image


scene = open(SCENE).read()


def texture(name):
    """Adds the picture to the scene file and returns how to refer to it."""
    global scene
    path = f"res://{OUT}{name}_v1.png"
    if path not in scene:
        line = f'[ext_resource type="Texture2D" path="{path}" id="art_{name}"]\n'
        at = scene.rindex("[ext_resource")
        at = scene.index("\n", at) + 1
        scene = scene[:at] + line + scene[at:]
    return f'ExtResource("art_{name}")'


def set_values(node, values):
    global scene
    match = re.search(r'\[node name="%s"[^\]]*\]\n(.*?)(?=\n\[|\Z)' % node, scene, re.S)
    body = match[1]
    for key, value in values.items():
        line = f"{key} = {value}"
        body, count = re.subn(r"^%s = .*$" % key, lambda _m: line, body, flags=re.M)
        if not count:
            body = body.rstrip("\n") + "\n" + line + "\n"
    scene = scene[:match.start(1)] + body + scene[match.end(1):]


def vector(x, y):
    return f"Vector2({x:g}, {y:g})"


def node_name(name):
    return "".join(word.capitalize() for word in name.split("_"))


content_place = {}
for name, (x, bottom, width, height, on_floor, inside) in CONTAINERS.items():
    closed, opened = load(f"{ROOM}_{name}_closed"), load(f"{ROOM}_{name}_open")
    if name in SEE_THROUGH:
        opened = fill_hole(opened)
    c, o = visible_box(closed), visible_box(opened)
    if name in LIES_DOWN:
        moved = Image.new("RGBA", opened.size)
        moved.paste(opened, (0, c[3] - o[3]))
        opened, o = moved, visible_box(moved)
    scale = (width / (c[2] - c[0]) if width else height / (c[3] - c[1])) * DETAIL
    # The same crop for both, with the closed picture exactly in the middle.
    mx, my = (c[0] + c[2]) / 2, (c[1] + c[3]) / 2
    pad = 10 / scale * DETAIL if on_floor else 2
    hx = max(mx - o[0], o[2] - mx, mx - c[0]) + pad
    hy = max(my - o[1], o[3] - my, my - c[1]) + pad
    size = (2 * round(hx * scale), 2 * round(hy * scale))
    for state, image in (("closed", closed), ("open", opened)):
        big = Image.new("RGBA", (round(2 * hx), round(2 * hy)))
        big.paste(image, (round(hx - mx), round(hy - my)))
        small = big.resize(size, Image.LANCZOS)
        colour = ImageEnhance.Brightness(small.convert("RGB")).enhance(0.8)
        colour.putalpha(small.getchannel("A"))
        picture = Image.new("RGBA", size)
        if on_floor:
            foot = size[1] / 2 + (c[3] - my) * scale
            box = visible_box(small)
            pen = ImageDraw.Draw(picture)
            pen.ellipse((box[0] - 6, foot - 15, box[2] + 6, foot + 9), fill=(0, 0, 0, 170))
            picture = picture.filter(ImageFilter.GaussianBlur(6))
        picture.alpha_composite(colour)
        picture.save(f"{OUT}{ROOM}_{name}_{state}_v1.png", optimize=True)
    w, h = (c[2] - c[0]) * scale / DETAIL, (c[3] - c[1]) * scale / DETAIL
    middle = (x, round(bottom - h / 2, 1))
    set_values(node_name(name), {
        "position": vector(*middle), "scale": vector(1 / DETAIL, 1 / DETAIL),
        "size": vector(round(w * DETAIL), round(max(h, 26) * DETAIL)),
        "closed_texture": texture(f"{ROOM}_{name}_closed"), "open_texture": texture(f"{ROOM}_{name}_open"),
    })
    inner = re.search(r'\[node name="%s".*?contents = NodePath\("\.\./(\w+)"\)' % node_name(name), scene, re.S)[1]
    content_place[inner] = (round(middle[0] + inside[0]), round(middle[1] + inside[1]))

sizes = {}
for line in open("scripts/object_art/long_gallery_objects.gd"):
    for style, w, h in re.findall(r"Style\.(\w+): Vector2\((\d+), (\d+)\)", line):
        sizes[style.lower()] = (int(w), int(h))
ids = re.findall(r'path="res://resources/objects/(\w+)\.tres"', scene)
for name in ids:
    image = write_words(load(name), name)
    image = image.crop(visible_box(image))
    w, h = sizes[name]
    scale = (w * h / (image.width * image.height)) ** 0.5 * 1.12 * BIGGER.get(name, 1.0) * DETAIL
    image = image.resize((round(image.width * scale), round(image.height * scale)), Image.LANCZOS)
    image.save(f"{OUT}{name}_v1.png", optimize=True)
    values = {"texture_scale": vector(1 / DETAIL, 1 / DETAIL), "modulate": "Color(0.88, 0.87, 0.88, 1)"}
    node = node_name(name)
    if name in RESTING:
        x, bottom = RESTING[name]
        values["position"] = vector(x, round(bottom - image.height / DETAIL / 2))
        values["rotation"] = "0.0"
    elif node in content_place:
        values["position"] = vector(*content_place[node])
    set_values(node, values)
    resource = f"resources/objects/{name}.tres"
    text = open(resource).read()
    if "Texture2D" not in text:
        text = text.replace("\n[resource]", f'[ext_resource type="Texture2D" path="res://{OUT}{name}_v1.png" id="tex"]\n\n[resource]', 1)
        text = text.rstrip("\n") + '\ntexture = ExtResource("tex")\nicon_texture = ExtResource("tex")\n'
        open(resource, "w").write(text)

for kind in {kind for _rect, kind in SHEETS}:
    image = load(f"{ROOM}_sheet_{kind}")
    image = image.crop(visible_box(image))
    image.thumbnail((620, 780), Image.LANCZOS)
    colour = ImageEnhance.Brightness(image.convert("RGB")).enhance(0.72)
    colour = Image.blend(colour, ImageChops.multiply(colour, Image.new("RGB", image.size, (190, 205, 235))), 0.6)
    colour.putalpha(image.getchannel("A"))
    colour.save(f"{OUT}{ROOM}_sheet_{kind}_v1.png", optimize=True)
set_values("DustSheets", {
    "sheets": "[" + ", ".join("Rect2(%d, %d, %d, %d)" % rect for rect, _kind in SHEETS) + "]",
    "textures": "[" + ", ".join(texture(f"{ROOM}_sheet_{kind}") for _rect, kind in SHEETS) + "]",
})

background = f"res://assets/backgrounds/{ROOM}_background_v1.png"
if background not in scene:
    at = scene.index("\n", scene.rindex("[ext_resource")) + 1
    scene = scene[:at] + f'[ext_resource type="Texture2D" path="{background}" id="art_background"]\n' + scene[at:]
set_values("RoomBackground", {"replacement_texture": 'ExtResource("art_background")'})
set_values("RoomForeground", {"visible": "false"})
open(SCENE, "w").write(scene)
