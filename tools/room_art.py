"""Shared helpers: turn full-size room pictures into game pictures and put them into the scene.
Used by tools/install_<room>_art.py. Needs Pillow. Run from the project folder."""
import os
import re
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

OUT = "assets/objects/"
DETAIL = 2.5  # picture pixels for one room pixel, so that zooming in stays sharp


def visible_box(image):
    return image.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()


def vector(x, y):
    return f"Vector2({x:g}, {y:g})"


def node_name(name):
    return "".join(word.capitalize() for word in name.split("_"))


def darken(image, amount):
    colour = ImageEnhance.Brightness(image.convert("RGB")).enhance(amount)
    colour.putalpha(image.getchannel("A"))
    return colour


def ease_join(whole, seam, reach=160):
    """Spreads a small difference in brightness at the join over `reach` pixels on each side."""
    def rows(x0, x1):
        strip = whole.crop((x0, 0, x1, whole.height)).resize((1, 24), Image.BOX).resize((1, whole.height), Image.BICUBIC)
        return [strip.getpixel((0, y)) for y in range(whole.height)]
    a, b = rows(seam - 30, seam), rows(seam, seam + 30)
    pixels = whole.load()
    for y in range(whole.height):
        shift = [(b[y][i] - a[y][i]) / 2 for i in range(3)]
        for d in range(reach):
            k = 1 - d / reach
            for x, sign in ((seam - 1 - d, 1), (seam + d, -1)):
                pixels[x, y] = tuple(max(0, min(255, round(pixels[x, y][i] + sign * shift[i] * k))) for i in range(3))


def melt_join(whole, seam, top, bottom, width=36):
    """Melts a mirrored strip of each side into the other, for floors and ground."""
    copy, pixels = whole.copy(), whole.load()
    for y in range(top, bottom):
        for d in range(width):
            k = 0.5 * (1 - d / width)
            l, r = copy.getpixel((seam - 1 - d, y)), copy.getpixel((seam + d, y))
            pixels[seam - 1 - d, y] = tuple(round(l[i] * (1 - k) + r[i] * k) for i in range(3))
            pixels[seam + d, y] = tuple(round(r[i] * (1 - k) + l[i] * k) for i in range(3))


class Room:
    def __init__(self, room):
        self.room = room
        self.source = f"art_source/house_four/{room}/"
        self.path = f"scenes/{room}.tscn"
        self.scene = open(self.path).read()
        self.content_place = {}

    def has(self, name):
        return os.path.exists(f"{self.source}{name}_v1.png")

    def load(self, name):
        return Image.open(f"{self.source}{name}_v1.png").convert("RGBA")

    def texture(self, path, key):
        if path not in self.scene:
            at = self.scene.index("\n", self.scene.rindex("[ext_resource")) + 1
            self.scene = self.scene[:at] + f'[ext_resource type="Texture2D" path="{path}" id="art_{key}"]\n' + self.scene[at:]
        return f'ExtResource("art_{key}")'

    def object_texture(self, name):
        return self.texture(f"res://{OUT}{name}_v1.png", name)

    def set_values(self, node, values):
        match = re.search(r'\[node name="%s"[^\]]*\]\n(.*?)(?=\n\[|\Z)' % node, self.scene, re.S)
        body = match[1]
        for key, value in values.items():
            line = f"{key} = {value}"
            body, count = re.subn(r"^%s = .*$" % key, lambda _m: line, body, flags=re.M)
            if not count:
                body = body.rstrip("\n") + "\n" + line + "\n"
        self.scene = self.scene[:match.start(1)] + body + self.scene[match.end(1):]

    def container(self, name, x, bottom, width=None, height=None, floor=True, inside=(0, 0), light=0.8, change=None, node=None):
        """x and bottom: where it stands in the room. inside: where its contents lie, from its middle.
        change(image, state): extra painting on the full-size picture.
        node: its name in the scene, when several of them share one picture."""
        node = node or node_name(name)
        pictures = {state: self.load(f"{self.room}_{name}_{state}") for state in ("closed", "open")}
        if change:
            pictures = {state: change(image, state) for state, image in pictures.items()}
        c, o = visible_box(pictures["closed"]), visible_box(pictures["open"])
        scale = (width / (c[2] - c[0]) if width else height / (c[3] - c[1])) * DETAIL
        # The same crop for both, with the closed picture exactly in the middle.
        mx, my = (c[0] + c[2]) / 2, (c[1] + c[3]) / 2
        pad = 25 / scale if floor else 2
        hx = max(mx - o[0], o[2] - mx, mx - c[0]) + pad
        hy = max(my - o[1], o[3] - my, my - c[1]) + pad
        size = (2 * round(hx * scale), 2 * round(hy * scale))
        for state, image in pictures.items():
            big = Image.new("RGBA", (round(2 * hx), round(2 * hy)))
            big.paste(image, (round(hx - mx), round(hy - my)))
            small = big.resize(size, Image.LANCZOS)
            picture = Image.new("RGBA", size)
            if floor:
                foot = size[1] / 2 + (c[3] - my) * scale
                half = (c[2] - c[0]) * scale / 2
                ImageDraw.Draw(picture).ellipse((size[0] / 2 - half - 4, foot - 15, size[0] / 2 + half + 4, foot + 9), fill=(0, 0, 0, 170))
                picture = picture.filter(ImageFilter.GaussianBlur(6))
            picture.alpha_composite(darken(small, light))
            picture.save(f"{OUT}{self.room}_{name}_{state}_v1.png", optimize=True)
        w, h = (c[2] - c[0]) * scale / DETAIL, (c[3] - c[1]) * scale / DETAIL
        y = round(bottom - h / 2, 1)
        self.set_values(node, {
            "position": vector(x, y), "scale": vector(1 / DETAIL, 1 / DETAIL),
            "size": vector(round(w * DETAIL), round(max(h, 26) * DETAIL)),
            "closed_texture": self.object_texture(f"{self.room}_{name}_closed"),
            "open_texture": self.object_texture(f"{self.room}_{name}_open"),
        })
        inner = re.search(r'\[node name="%s".*?contents = NodePath\("\.\./(\w+)"\)' % node, self.scene, re.S)[1]
        self.content_place[inner] = (round(x + inside[0]), round(y + inside[1]))

    def objects(self, places, bigger, words=None, modulate="Color(0.88, 0.87, 0.88, 1)", resting={}):
        """places: id -> (x, middle y, rotation) for objects that move. Objects in containers follow their container.
        resting: id -> (x, bottom y) for objects that stand on something."""
        code = open(f"scripts/object_art/{self.room}_objects.gd").read()
        sizes = {s.lower(): (int(w), int(h)) for s, w, h in re.findall(r"Style\.(\w+): Vector2\((\d+), (\d+)\)", code)}
        for name in re.findall(r'path="res://resources/objects/(\w+)\.tres"', self.scene):
            if not self.has(name):  # no picture yet: only put the stand-in in its place
                if node_name(name) in self.content_place:
                    self.set_values(node_name(name), {"position": vector(*self.content_place[node_name(name)])})
                continue
            image = self.load(name)
            if words:
                image = words(image, name)
            image = image.crop(visible_box(image))
            w, h = sizes[name]
            scale = (w * h / (image.width * image.height)) ** 0.5 * 1.12 * bigger.get(name, 1.0) * DETAIL
            image = image.resize((round(image.width * scale), round(image.height * scale)), Image.LANCZOS)
            image.save(f"{OUT}{name}_v1.png", optimize=True)
            values = {"texture_scale": vector(1 / DETAIL, 1 / DETAIL), "modulate": modulate}
            if name in places:
                x, y, turn = places[name]
                values.update({"position": vector(x, y), "rotation": str(float(turn))})
            elif name in resting:
                x, bottom = resting[name]
                values.update({"position": vector(x, round(bottom - image.height / DETAIL / 2)), "rotation": "0.0"})
            elif node_name(name) in self.content_place:
                values["position"] = vector(*self.content_place[node_name(name)])
            self.set_values(node_name(name), values)
            resource = f"resources/objects/{name}.tres"
            text = open(resource).read()
            if "Texture2D" not in text:
                text = text.replace("\n[resource]", f'[ext_resource type="Texture2D" path="res://{OUT}{name}_v1.png" id="tex"]\n\n[resource]', 1)
                open(resource, "w").write(text.rstrip("\n") + '\ntexture = ExtResource("tex")\nicon_texture = ExtResource("tex")\n')

    def finish(self):
        background = self.texture(f"res://assets/backgrounds/{self.room}_background_v1.png", "background")
        self.set_values("RoomBackground", {"replacement_texture": background})
        self.set_values("RoomForeground", {"visible": "false"})
        open(self.path, "w").write(self.scene)
