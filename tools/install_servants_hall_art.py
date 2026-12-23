"""Puts the Servants' Hall pictures into the game. Run from the project folder: python3 tools/install_servants_hall_art.py"""
from PIL import Image, ImageFilter
from room_art import OUT, Room, ease_join, melt_join

SEAM = 1448
room = Room("servants_hall")


def make_background():
    whole = Image.new("RGB", (SEAM * 2, 1086))
    whole.paste(room.load("servants_hall_background_left").convert("RGB"), (0, 0))
    whole.paste(room.load("servants_hall_background_right").convert("RGB"), (SEAM, 0))
    ease_join(whole, SEAM)
    melt_join(whole, SEAM, 0, 1086, 14)
    whole.save("assets/backgrounds/servants_hall_background_v1.png", optimize=True)


def clean_basket(image, state):
    """The open basket came with a blurry glow round it: cut it out with the outline of the closed one."""
    if state == "open":
        image.putalpha(room.load("servants_hall_laundry_basket_closed").getchannel("A").filter(ImageFilter.MaxFilter(3)))
    return image


make_background()
room.container("flour_bin", 414, 438, height=84, inside=(0, -14))
room.container("boot_box", 304, 443, width=106, inside=(0, -6))
room.container("sugar_crock", 336, 223, height=36, floor=False, inside=(-3, -14))
room.container("bread_crock", 912, 506, width=100, inside=(0, -8))
room.container("warming_oven", 779, 397, width=124, floor=False, inside=(0, 6))
room.container("table_drawer", 820, 555, width=116, floor=False, inside=(0, -5), light=0.6)
room.container("laundry_basket", 420, 590, width=122, inside=(0, -16), change=clean_basket)
room.container("linen_press", 584, 440, height=244, inside=(0, 5))
room.container("butlers_cupboard", 1177, 437, width=178, inside=(0, 2))
room.container("tin_trunk", 1540, 545, width=132, inside=(0, -14))
room.container("hearthstone", 775, 462, width=146, floor=False, inside=(0, -2))
room.container("food_lift", 1535, 372, height=142, floor=False, inside=(0, -4))
room.container("housekeepers_desk", 1375, 372, width=132, floor=False, inside=(0, -2))
room.container("key_cupboard", 1376, 266, height=118, floor=False)
room.objects({
    "jelly_mould": (735, 186, 0), "maids_cap": (223, 158, 0), "servants_bell": (1424, 312, 0), "boot_brush": (250, 498, 0.1),
    "rolling_pin": (722, 498, 0), "chamber_candlestick": (922, 184, 0), "feeding_cup": (1085, 486, 0),
    "kitchen_poker": (1042, 386, 0.08), "staff_photograph": (1050, 262, 0), "walking_stick": (200, 376, 0.06), "jam_jar": (408, 281, 0),
}, {"staff_photograph": 0.95})
# Long, thin and dark: brighter in the room, and a thicker slanting picture for the shadow list.
for name in ("kitchen_poker", "walking_stick"):
    room.set_values("".join(word.capitalize() for word in name.split("_")), {"modulate": "Color(1.6, 1.6, 1.65, 1)", "click_padding": "10.0"})
    icon = room.load(name)
    icon = icon.crop(icon.getchannel("A").getbbox())
    icon = icon.resize((round(icon.width * 0.36), round(icon.height * 0.18)), Image.LANCZOS).rotate(-42, Image.BICUBIC, expand=True)
    icon = icon.crop(icon.getchannel("A").getbbox())
    icon.save(f"{OUT}{name}_icon_v1.png", optimize=True)
    resource = f"resources/objects/{name}.tres"
    text = open(resource).read()
    if "_icon_v1.png" not in text:
        text = text.replace("\n[resource]", f'[ext_resource type="Texture2D" path="res://{OUT}{name}_icon_v1.png" id="icon"]\n\n[resource]', 1)
        text = text.replace('icon_texture = ExtResource("tex")', 'icon_texture = ExtResource("icon")')
        open(resource, "w").write(text)
room.finish()
