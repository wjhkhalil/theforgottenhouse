"""Puts the Crane Halt pictures into the game. Run from the project folder: python3 tools/install_crane_halt_art.py"""
import math
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from room_art import DETAIL, OUT, Room, darken, ease_join, melt_join, vector, visible_box

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
SEAM = 1672
room = Room("crane_halt")


def make_background():
    whole = Image.new("RGB", (SEAM * 2, 941))
    whole.paste(room.load("crane_halt_background_left").convert("RGB"), (0, 0))
    whole.paste(room.load("crane_halt_background_right").convert("RGB"), (SEAM, 0))
    # The roof is 3 pixels lower on the right: lift it at the join, less and less further on.
    copy, pixels = whole.copy(), whole.load()
    for d in range(240):
        lift = 3 * (1 - d / 240)
        for y in range(90, 190):
            fade = min(1, (y - 90) / 15, (190 - y) / 40)
            source = y + lift * fade
            low, t = int(source), source % 1
            p, q = copy.getpixel((SEAM + d, low)), copy.getpixel((SEAM + d, low + 1))
            pixels[SEAM + d, y] = tuple(round(p[i] * (1 - t) + q[i] * t) for i in range(3))
    # Half a puddle is cut off at the join: cover it with plain wet paving from just above it.
    patch = whole.crop((1562, 584, 1682, 628))
    mask = Image.new("L", patch.size, 0)
    ImageDraw.Draw(mask).rectangle((8, 7, 120, 36), fill=255)
    whole.paste(patch, (1562, 620), mask.filter(ImageFilter.GaussianBlur(4)))
    ease_join(whole, SEAM)
    melt_join(whole, SEAM, 552, 941)
    # The wall trim does not meet: hide the join behind a copy of the painted brick post.
    post = whole.crop((1506, 186, 1534, 568))
    shade = Image.new("L", post.size, 0)
    ImageDraw.Draw(shade).rectangle((3, 0, 24, post.height), fill=255)
    whole.paste(post, (SEAM - 14, 186), shade.filter(ImageFilter.GaussianBlur(1)))
    # The station name.
    scale = whole.width / 2560
    words = Image.new("RGBA", whole.size, (0, 0, 0, 0))
    ImageDraw.Draw(words).text((1667 * scale, 202 * scale), "CRANE HALT", font=ImageFont.truetype(FONT, 32), fill=(206, 186, 138, 215), anchor="mm")
    whole.paste(words, (0, 0), words)
    whole.save("assets/backgrounds/crane_halt_background_v1.png", optimize=True)


def stopped_clock(image, state):
    """The story says that the clock stopped at ten to three. The closed face is too dirty to read."""
    cx, cy = (512, 471) if state == "closed" else (511, 471)
    copy, pixels = image.copy(), image.load()
    for y in range(cy - 142, cy + 1):
        for x in range(cx - 142, cx + 143):
            if (x - cx) ** 2 + (y - cy) ** 2 < 139 ** 2:
                pixels[x, y] = copy.getpixel((x, 2 * cy - y + 18 if 2 * cy - y < cy + 18 else 2 * cy - y))
    pen = ImageDraw.Draw(image)
    for angle, length, width in ((85, 84, 15), (300, 122, 10)):
        a = math.radians(angle)
        dx, dy = math.sin(a), -math.cos(a)
        tip, wide = (cx + dx * length, cy + dy * length), (cx + dx * length * 0.7, cy + dy * length * 0.7)
        pen.line((cx, cy, *wide), fill=(28, 24, 22, 255), width=7)
        pen.polygon([tip, (wide[0] - dy * width, wide[1] + dx * width), (cx + dx * length * 0.55, cy + dy * length * 0.55),
                     (wide[0] + dy * width, wide[1] - dx * width)], fill=(28, 24, 22, 255))
    pen.ellipse((cx - 14, cy - 14, cx + 14, cy + 14), fill=(30, 26, 23, 255))
    pen.ellipse((cx - 7, cy - 7, cx + 7, cy + 7), fill=(150, 112, 58, 255))
    if state == "closed":
        dirt = Image.new("RGBA", image.size, (0, 0, 0, 0))
        ImageDraw.Draw(dirt).ellipse((cx - 146, cy - 146, cx + 146, cy + 146), fill=(46, 36, 26, 226))
        image.alpha_composite(dirt.filter(ImageFilter.GaussianBlur(3)))
    return image


def make_train():
    # Fit each picture to the exact shape that ShuntingTrain draws it in.
    back = room.load("crane_halt_wagon_back")
    back = back.crop(visible_box(back))
    canvas = Image.new("RGBA", (675, 222))
    canvas.paste(back.resize((625, 222), Image.LANCZOS), (25, 0))
    darken(canvas, 0.62).save(f"{OUT}crane_halt_wagon_back_v1.png", optimize=True)
    front = room.load("crane_halt_wagon_front")
    darken(front.crop(visible_box(front)).resize((675, 228), Image.LANCZOS), 0.72).save(f"{OUT}crane_halt_wagon_front_v1.png", optimize=True)
    engine = room.load("crane_halt_engine")
    engine = engine.crop(visible_box(engine))
    engine = engine.resize((750, round(750 * engine.height / engine.width)), Image.LANCZOS)
    canvas = Image.new("RGBA", (750, 425))
    canvas.paste(engine, (0, 425 - engine.height))
    darken(canvas, 0.75).save(f"{OUT}crane_halt_engine_v1.png", optimize=True)
    room.set_values("ShuntingTrain", {
        "wagon_size": vector(270, 63), "rail_y": "662.0",
        "wagon_back_texture": room.object_texture("crane_halt_wagon_back"),
        "wagon_front_texture": room.object_texture("crane_halt_wagon_front"),
        "engine_texture": room.object_texture("crane_halt_engine"),
    })


make_background()
make_train()
room.container("bench_locker", 450, 447, width=172, inside=(0, -12))
room.container("sand_bucket", 880, 454, height=62, inside=(0, -26))
room.container("ticket_drawer", 955, 366, width=100, floor=False, inside=(0, -5))
room.container("trolley_trunk", 588, 492, width=138, floor=False, inside=(0, -14))
room.container("lamp_cupboard", 220, 400, height=146, floor=False)
room.container("lever_cabinet", 1952, 296, height=84, floor=False)
room.container("milk_churn", 2140, 455, height=94, inside=(0, -36))
room.container("office_door", 1221, 434, height=230, floor=False, inside=(10, 0), light=0.72)
room.container("desk_drawer", 1420, 366, width=100, floor=False, inside=(0, -5))
room.container("parcels_safe", 1090, 450, height=80, inside=(-5, 0))
room.container("property_cage", 1667, 448, height=126, inside=(0, 28))
room.container("clock_case", 772, 330, height=146, floor=False, inside=(-1, 22), change=stopped_clock)
room.container("parcel_hamper", 1480, 500, width=122, inside=(0, -14))
room.objects({
    "special_train_pass": (1700, 487, 0.12), "plaque_rubbing": (526, 272, 0.1), "arrivals_slate": (752, 424, 0.05),
    "gas_lamp_key": (356, 330, 0.1), "tyre_cast": (2190, 482, 0), "kid_glove": (1330, 494, -0.2),
    "mill_badge": (1002, 557, 0.15), "bale_hook": (1112, 555, -0.2), "coffin_plate": (1278, 557, -0.1),
    "mail_sack_tag": (1386, 556, 0.2), "folded_blankets": (1600, 556, 0),
}, {"gas_lamp_key": 1.2, "stationmasters_log": 0.8})
# Hard to see on the wet platform.
room.set_values("BaleHook", {"modulate": "Color(1.5, 1.5, 1.55, 1)"})
room.set_values("KidGlove", {"modulate": "Color(1.12, 1.12, 1.18, 1)"})
room.finish()
