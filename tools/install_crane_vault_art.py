"""Puts the Crane Vault pictures into the game. Run from the project folder: python3 -B tools/install_crane_vault_art.py
Things whose pictures are not in art_source/house_four/crane_vault/ yet keep their stand-in, in the right place.
Add the pictures there and run this again."""
import re
from PIL import Image, ImageDraw, ImageFilter
from room_art import Room, ease_join, melt_join, vector, visible_box

SEAM, HEIGHT = 1672, 941
K = SEAM / 1280  # picture pixels for one room pixel
room = Room("crane_vault")


def make_background():
    right = room.load("crane_vault_background_right").convert("RGB")
    # The top of the second trestle is two pixels lower in the right half.
    right.paste(right.crop((0, 555, 104, 582)), (0, 553))
    whole = Image.new("RGB", (SEAM * 2, HEIGHT))
    whole.paste(room.load("crane_vault_background_left").convert("RGB"), (0, 0))
    whole.paste(right, (SEAM, 0))
    ease_join(whole, SEAM, 60)
    melt_join(whole, SEAM, round(530 * K), HEIGHT)
    whole.save("assets/backgrounds/crane_vault_background_v1.png", optimize=True)


def clean(image, name):
    """The stone crane came with a pale mist behind its head: keep only the solid bird."""
    if name != "stone_crane":
        return image
    solid = image.getchannel("A").point(lambda a: 255 if a > 200 else 0)
    # Only what hangs together with the base; loose specks go.
    marked = solid.copy()
    box = solid.getbbox()
    row = box[3] - 40
    start = next(x for x in range(box[0], box[2]) if solid.getpixel((x, row)))
    ImageDraw.floodfill(marked, (start, row), 128)
    image.putalpha(marked.point(lambda a: 255 if a == 128 else 0).filter(ImageFilter.GaussianBlur(1)))
    return image


def lie_down(image, state):
    """The open urn lies on its side: put it down on the same floor."""
    if state == "closed":
        return image
    moved = Image.new("RGBA", image.size)
    moved.paste(image, (0, visible_box(room.load("crane_vault_flower_urn_closed"))[3] - visible_box(image)[3]))
    return moved


def drawer_only(image, state):
    """The painted desk has a top already: cut off the one in the picture."""
    cut = Image.new("RGBA", image.size)
    cut.paste(image.crop((0, 294, image.width, image.height)), (0, 294))
    return cut


def place(node, x, bottom, width, height, picture=None, inside=(0, 0), by_height=False, **more):
    """Uses the picture if both the closed and the open one are there; if not, moves the stand-in."""
    name = picture or re.sub(r"(?<!^)([A-Z])", r"_\1", node).lower()
    if all(room.has(f"crane_vault_{name}_{state}") for state in ("closed", "open")):
        size = {"height": height} if by_height else {"width": width}
        room.container(name, x, bottom, inside=inside, node=node, **size, **more)
        return
    room.set_values(node, {"position": vector(x, bottom - height / 2), "size": vector(width, height)})
    contents = re.search(r'\[node name="%s".*?contents = NodePath\("\.\./(\w+)"\)' % node, room.scene, re.S)[1]
    room.content_place[contents] = (x, round(bottom - height / 2))


make_background()
for x, names in ((534, ("Ruth", "Albert", "Ivy")), (1017, ("Samuel", "Dora", "Winifred"))):
    for shelf, name in zip((204, 296, 391), names):
        # No wider than this: the open lid must fit under the shelf above.
        place(f"Coffin{name}", x, shelf, 178, 62, picture="coffin", floor=False, inside=(0, -6))
place("SmallCoffin", 755, 429, 150, 54, floor=False, inside=(0, -6))
place("EighthCoffin", 1251, 429, 196, 62, floor=False, inside=(0, -10))
place("FlowerUrn", 1376, 514, 52, 86, by_height=True, change=lie_down, inside=(30, 14))
place("StoneTomb", 1512, 516, 206, 96, inside=(-64, -30))
place("SteelCupboard", 1440, 262, 92, 92, floor=False, inside=(6, 0))
place("Grille", 1764, 290, 148, 152, floor=False, inside=(-6, 0))
place("IronBox", 1752, 499, 92, 62, floor=False, inside=(-4, 0))
place("PoorBox", 1914, 445, 66, 100, floor=False, by_height=True, inside=(-1, 18))
place("LampCupboard", 1945, 306, 96, 112, floor=False, by_height=True)
place("PrayerDesk", 2048, 464, 100, 41, floor=False, change=drawer_only, inside=(0, -2))
place("Kneeler", 2216, 514, 98, 48, inside=(-14, -2))
place("CandleBox", 860, 619, 90, 46, inside=(0, -6))
place("ToolBag", 1040, 619, 84, 58, inside=(0, -10))
room.objects({
    "black_umbrella": (252, 474, 0.12), "long_cutters": (470, 592, 0.2), "roll_of_names": (620, 600, -0.15),
    "wilted_wreath": (758, 316, 0), "masons_tally": (1346, 300, 0), "mill_inspection": (2200, 240, 0.06),
    "order_of_service": (2120, 602, 0.2),
}, {"pennys_statement": 0.7, "fire_door_order": 0.85}, words=clean, resting={
    "guards_lamp": (196, 404), "sand_bag": (1500, 622), "vault_candle": (1250, 578), "stone_crane": (1646, 614), "walters_shoes": (1800, 616),
})
# The painted doorway is a little further right and taller than the stand-in was.
room.set_values("VaultFinale", {"doorway": "Rect2(70, 98, 132, 236)", "lantern_drop": "150.0"})
room.finish()
