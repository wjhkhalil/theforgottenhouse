"""Puts the Library pictures into the game. Run from the project folder: python3 -B tools/install_library_art.py"""
from PIL import Image, ImageDraw, ImageFilter
from room_art import Room, ease_join, melt_join, visible_box

SEAM, HEIGHT = 1672, 941
K = SEAM / 1280  # picture pixels for one room pixel
room = Room("library")

# The right half was painted a little lower than the left one. Heights in the right half, and where they must go.
HEIGHTS = [(0, 0), (38, 35), (60, 58), (269, 265), (281, 276), (377, 367), (495, 475), (529, 521), (543, 535), (657, 659), (683, 687), (720, 720)]


def fit(y):
    """Where a height in the painted right half ends up in the room."""
    for (a, b), (c, d) in zip(HEIGHTS, HEIGHTS[1:]):
        if a <= y <= c:
            return round(b + (d - b) * (y - a) / (c - a))


def hang_bell_pull(right):
    """The first bell pull looked like a chilli pepper. Only the new one is taken from the repainted picture."""
    new = Image.open(room.source + "Damaged Crimson Bell Pull in Library.png").convert("RGB").resize(right.size, Image.LANCZOS)
    mask = Image.new("L", right.size, 0)
    ImageDraw.Draw(mask).rectangle((78, 84, 128, 254), fill=255)
    right.paste(new, (0, 0), mask.filter(ImageFilter.GaussianBlur(4)))


def make_background():
    right = room.load("library_background_right").convert("RGB")
    hang_bell_pull(right)
    whole = Image.new("RGB", (SEAM * 2, HEIGHT))
    whole.paste(room.load("library_background_left").convert("RGB"), (0, 0))
    for (a, b), (c, d) in zip(HEIGHTS, HEIGHTS[1:]):
        top, bottom = round(b * K), HEIGHT if d == 720 else round(d * K)
        whole.paste(right.resize((SEAM, bottom - top), Image.BICUBIC, (0, a * K, SEAM, min(HEIGHT, c * K))), (SEAM, top))
    ease_join(whole, SEAM)
    melt_join(whole, SEAM, round(476 * K), HEIGHT)
    whole.save("assets/backgrounds/library_background_v1.png", optimize=True)


def lie_down(image, state):
    """The open urn lies on its side: put it down on the same shelf."""
    if state == "closed":
        return image
    moved = Image.new("RGBA", image.size)
    moved.paste(image, (0, visible_box(room.load("library_urn_closed"))[3] - visible_box(image)[3]))
    return moved


def books_only(image, state):
    """The bookcase has shelves already: cut off the shelf under the books."""
    cut = Image.new("RGBA", image.size)
    cut.paste(image.crop((0, 0, image.width, 720)), (0, 0))
    return cut


def clean_books(image, state):
    """The open picture has a dark mist around the books: take it away, and make the gap behind them dark."""
    if state == "closed":
        return image
    image.putalpha(image.getchannel("A").point(lambda a: 255 if a > 225 else 0).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1)))
    back = Image.new("RGBA", image.size)
    ImageDraw.Draw(back).rectangle((560, 112, 900, 896), fill=(14, 9, 7, 255))
    back.alpha_composite(image)
    return back


make_background()
room.container("waste_basket", 187, 487, height=66, inside=(0, -14))
room.container("book_row", 456, 273, width=112, floor=False, change=clean_books, light=0.65)
room.container("window_seat", 652, 478, width=180, inside=(0, -8))
room.container("desk_drawer", 908, 423, width=146, floor=False, inside=(0, -8), light=0.75)
room.container("urn", 1240, 270, height=88, floor=False, inside=(10, 22), change=lie_down)
room.container("leather_stool", 1190, 548, width=108, inside=(-12, -4))
room.container("coal_box", 1350, 486, width=72, inside=(0, -6))
room.container("deed_box", 1560, fit(457), width=112, floor=False, inside=(0, 2), light=0.75)
room.container("cigar_box", 2092, 302, width=78, floor=False, inside=(0, 0))
room.container("map_drawer", 1686, fit(562), width=206, floor=False, inside=(0, -4), light=0.7)
room.container("gap_in_shelf", 318, 359, width=146, floor=False, change=books_only, light=0.65)
room.container("ladder_shelf", 1560, fit(186), width=112, floor=False, inside=(0, 4), light=0.7)
room.container("tall_clock", 1426, 485, height=310, inside=(0, 25))
room.container("globe", 1952, 487, height=164, inside=(0, -26))
room.container("card_drawers", 2092, 487, height=188, inside=(0, -10))
room.container("wall_safe", 892, 290, width=88, floor=False, inside=(-14, 0))
room.container("steel_cupboard", 1770, fit(357), height=72, floor=False, inside=(-9, 0), light=0.7)
room.objects({
    "flag_pin": (1986, 184, 0), "page_of_workings": (1010, 602, -0.2), "bell_pull": (1440, 560, 0.1),
    "library_plaque": (370, 110, 0), "chess_king": (536, 507, 1.35),
}, {}, resting={
    "cipher_wheel": (946, 386), "ink_blotter": (850, 386), "wax_stick": (1018, 386), "crane_bookmark": (462, 456),
    "ear_trumpet": (1132, 270), "family_history": (1744, fit(186)),
})
room.finish()
