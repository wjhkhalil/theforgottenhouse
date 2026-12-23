"""Puts the pictures of Lavinia's Rooms into the game. Run from the project folder:
python3 -B tools/install_lavinias_rooms_art.py   (the Library first: the wall safe comes from there)"""
import re
from PIL import Image, ImageDraw, ImageFilter
from room_art import Room, ease_join, melt_join, node_name, vector, visible_box

SEAM, HEIGHT = 1672, 941
K = SEAM / 1280  # picture pixels for one room pixel
DOOR = "Rect2(2232, 194, 128, 323)"  # the painted bedroom door: it lights up when she wakes
room = Room("lavinias_rooms")


def box(*values):
    return tuple(round(v * K) for v in values)


def fix_window(right):
    """The right half has a second moon and chimney, and its window is too wide: keep a strip of
    clear sky, and bring the curtain in. Then the window is even on both sides of its middle bar."""
    old = right.copy()
    for (a, b), (c, d) in (((45, 61), (0, 26)), ((61, 116), (26, 94)), ((116, 132), (94, 132))):
        place = box(c, 72, d, 428)
        right.paste(old.resize((place[2] - place[0], place[3] - place[1]), Image.BICUBIC, box(a, 72, b, 428)), place[:2])
    # The end of the curtain rail was stretched: plain wallpaper there, and the rail again as it was.
    right.paste(right.crop(box(94, 106, 132, 126)), box(94, 85, 132, 105)[:2])
    right.paste(old.crop(box(0, 85, 128, 105)).crop(box(28, 0, 128, 20)), box(0, 85))


def remove_strip(right):
    """A flat lilac strip near the right end: the wallpaper from two stripes further on covers it."""
    piece = right.crop(box(1233, 71, 1279, 417))
    mask = Image.new("L", piece.size, 0)
    ImageDraw.Draw(mask).rectangle((4, 0, piece.width - 5, piece.height), fill=255)
    right.paste(piece, box(1140, 71), mask.filter(ImageFilter.GaussianBlur(2)))


def make_background():
    right = room.load("lavinias_rooms_background_right").convert("RGB")
    fix_window(right)
    remove_strip(right)
    whole = Image.new("RGB", (SEAM * 2, HEIGHT))
    whole.paste(room.load("lavinias_rooms_background_left").convert("RGB"), (0, 0))
    whole.paste(right, (SEAM, 0))
    ease_join(whole, SEAM, 34)
    melt_join(whole, SEAM, 0, round(425 * K), 18)
    melt_join(whole, SEAM, round(425 * K), HEIGHT)
    whole.save("assets/backgrounds/lavinias_rooms_background_v1.png", optimize=True)


def lie_down(image, state):
    if state == "closed":
        return image
    moved = Image.new("RGBA", image.size)
    moved.paste(image, (0, visible_box(room.load("lavinias_rooms_grey_urn_closed"))[3] - visible_box(image)[3]))
    return moved


def library_safe(x, y, inside):
    """The same safe as in the Library."""
    size = re.search(r'name="WallSafe".*?\nsize = (Vector2\(.*?\))', open("scenes/library.tscn").read(), re.S)[1]
    room.set_values("WallSafe", {
        "position": vector(x, y), "scale": "Vector2(0.4, 0.4)", "size": size,
        "closed_texture": room.object_texture("library_wall_safe_closed"), "open_texture": room.object_texture("library_wall_safe_open"),
    })
    room.content_place[node_name("safety_report")] = (x + inside[0], y + inside[1])


make_background()
room.container("lamp_table", 191, 487, width=84, floor=False, inside=(0, -4))
room.container("powder_box", 340, 425, height=42, floor=False, inside=(-5, -4))
room.container("wardrobe", 560, 520, height=312, inside=(0, -10))
room.container("hat_box", 695, 476, width=94, floor=False, inside=(-6, -8))
room.container("letter_tray", 846, 426, width=80, floor=False, inside=(0, -4))
room.container("writing_desk", 884, 463, width=132, floor=False, inside=(0, -6))
room.container("work_basket", 800, 602, width=84, inside=(0, -2))
room.container("footstool", 1130, 610, width=106, inside=(-10, -8))
room.container("window_chest", 1240, 523, width=172, inside=(0, -10))
room.container("grey_urn", 1664, 304, height=84, floor=False, inside=(16, 24), change=lie_down)
room.container("tea_caddy", 2012, 439, width=74, floor=False, inside=(0, -6))
room.container("paper_rack", 2164, 523, width=84, inside=(0, -8))
room.container("jewel_case", 440, 425, width=80, floor=False, inside=(0, -2))
room.container("bureau", 1046, 521, height=196, inside=(0, 0))
room.container("dressing_table", 368, 465, width=152, floor=False, inside=(0, -6))
room.container("prayer_stool", 1596, 526, width=100, inside=(0, -4))
room.container("mirror", 360, 336, height=172, floor=False, inside=(8, 4))
room.container("telephone_cupboard", 1474, 519, width=130, inside=(0, 2))
library_safe(1462, 212, (-14, 0))
room.objects({"telephone_card": (1398, 318, 0)}, {}, resting={
    "silver_handbell": (158, 457), "mourning_brooch": (288, 426), "custody_telegram": (690, 612), "family_bible": (934, 426),
    "field_glasses": (1284, 419), "place_card": (1730, 304), "white_lily": (1886, 304), "silk_slippers": (1790, 604),
    "milk_glass": (2080, 440), "travelling_case": (2150, 604),
})
room.set_values("NoiseMeter", {"door_rect": DOOR})
room.finish()
