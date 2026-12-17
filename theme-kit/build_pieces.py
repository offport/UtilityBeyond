"""Flat-colour pieces of the boot theme (frame ticks, rules, selection bar, scrollbar, terminal box). Writes into out/."""
from PIL import Image

BG, PANEL, LINE, DIM, RED = (10, 10, 11), (16, 16, 18), (59, 57, 54), (143, 140, 135), (240, 24, 24)
OUT = "out/"


def solid(name, size, colour):
    Image.new("RGB", size, colour).save(OUT + name, optimize=True)


def corner(name, arm, thick, colour, flip_x, flip_y):
    img = Image.new("RGB", (arm, arm), BG)
    px = img.load()
    for i in range(arm):
        for t in range(thick):
            px[i, t] = colour          # top arm
            px[t, i] = colour          # left arm
    if flip_x:
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
    if flip_y:
        img = img.transpose(Image.FLIP_TOP_BOTTOM)
    img.save(OUT + name, optimize=True)


# Corner ticks that frame the menu, as on the Field Guide hero.
corner("tick_tl.png", 30, 2, DIM, False, False)
corner("tick_tr.png", 30, 2, DIM, True, False)
corner("tick_bl.png", 30, 2, DIM, False, True)
corner("tick_br.png", 30, 2, DIM, True, True)

solid("rule.png", (8, 1), LINE)            # hairline, stretched by the theme

# Selected row: solid red bar with a brighter leading edge.
solid("select_c.png", (8, 8), RED)
cap = Image.new("RGB", (16, 8), RED)
for x in range(4):
    for y in range(8):
        cap.putpixel((x, y), (255, 110, 110))
cap.save(OUT + "select_w.png", optimize=True)
solid("select_e.png", (10, 8), RED)

# Scrollbar.
solid("sb_frame_c.png", (6, 8), (28, 28, 31))
solid("sb_thumb_c.png", (6, 8), RED)

# Timeout bar.
solid("bar_c.png", (8, 8), (28, 28, 31))
solid("barhl_c.png", (8, 8), RED)

# Terminal box (GRUB console / messages): panel fill with a 1px line border.
solid("terminal_box_c.png", (8, 8), PANEL)
for side, size in (("n", (8, 1)), ("s", (8, 1)), ("e", (1, 8)), ("w", (1, 8)),
                   ("nw", (1, 1)), ("ne", (1, 1)), ("sw", (1, 1)), ("se", (1, 1))):
    solid(f"terminal_box_{side}.png", size, LINE)

print("pieces written")
