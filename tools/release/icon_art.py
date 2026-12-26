"""assets/icon.png: the port's own icon, drawn here from shapes (nothing from the game, no logos):
a little island of studded blocks with a palm, in the sea.
    .venv/bin/python tools/release/icon_art.py assets/icon.png        (needs Pillow)"""
import sys

from PIL import Image, ImageDraw

S = 4                       # drawn four times as large, then reduced
N = 512 * S


def c(v):
    return int(round(v * S))


img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
d = ImageDraw.Draw(img)


def box(x0, y0, x1, y1, fill, r=0):
    d.rounded_rectangle([c(x0), c(y0), c(x1), c(y1)], c(r), fill=fill)


# sky to sea, in a rounded square
sky = Image.new("RGBA", (N, N))
sd = ImageDraw.Draw(sky)
for y in range(N):
    t = y / N
    a, b = ((92, 190, 240), (190, 232, 250)) if t < .66 else ((22, 128, 190), (10, 84, 150))
    k = t / .66 if t < .66 else (t - .66) / .34
    sd.line([(0, y), (N, y)], fill=tuple(int(p + (q - p) * k) for p, q in zip(a, b)) + (255,))
mask = Image.new("L", (N, N), 0)
ImageDraw.Draw(mask).rounded_rectangle([c(16), c(16), c(496), c(496)], c(96), fill=255)
img.paste(sky, (0, 0), mask)
d.ellipse([c(350), c(64), c(430), c(144)], fill=(255, 214, 64, 255))            # the sun


def block(x, y, studs, col, h=52, u=48):
    """a block of `studs` studs, its top left corner at x, y"""
    dark = tuple(int(v * .72) for v in col) + (255,)
    light = tuple(min(255, int(v * 1.18 + 12)) for v in col) + (255,)
    for i in range(studs):
        cx = x + u * i + u / 2
        box(cx - 15, y - 13, cx + 15, y + 6, dark, 4)
        box(cx - 15, y - 13, cx + 15, y - 5, light, 4)
    box(x, y, x + u * studs, y + h, tuple(col) + (255,), 5)
    box(x, y + h - 9, x + u * studs, y + h, dark, 4)
    box(x + 4, y + 3, x + u * studs - 4, y + 9, light, 3)


SAND, GRASS, GRASS2, RED = (232, 200, 128), (76, 168, 72), (56, 140, 60), (208, 48, 40)
# the palm, behind the top blocks: a stepped trunk and leaves
for i in range(7):
    box(268 + i * 4, 246 - i * 22, 294 + i * 4, 270 - i * 22, (146, 98, 56, 255) if i % 2 else (122, 80, 44, 255), 5)
top = (307, 112)
for dx, dy, w in ((-112, 4, 22), (-92, -42, 22), (-28, -66, 20), (46, -58, 20), (100, -26, 22), (112, 26, 22)):
    ex, ey = top[0] + dx, top[1] + dy
    nx, ny = -dy, dx
    q = (nx * nx + ny * ny) ** .5
    nx, ny = nx / q * w, ny / q * w
    mx, my = top[0] + dx * .5, top[1] + dy * .5 - 16
    d.polygon([(c(px), c(py)) for px, py in (top, (mx + nx, my + ny), (ex, ey), (mx - nx, my - ny))],
              fill=GRASS2 + (255,))
    d.line([c(top[0]), c(top[1]), c(mx), c(my), c(ex), c(ey)], fill=(120, 196, 92, 255), width=c(4))
for dx, dy in ((-10, 8), (10, 10), (0, 20)):
    d.ellipse([c(top[0] + dx - 10), c(top[1] + dy - 10), c(top[0] + dx + 10), c(top[1] + dy + 10)], fill=(112, 70, 36, 255))
block(184, 214, 2, RED)
block(184, 266, 4, GRASS)
block(136, 318, 5, GRASS2)
block(88, 370, 7, SAND)
# the sea over the island's foot
wave = Image.new("RGBA", (N, N), (0, 0, 0, 0))
wd = ImageDraw.Draw(wave)
wd.rectangle([0, c(408), N, N], fill=(16, 108, 172, 255))
for i in range(9):
    wd.ellipse([c(i * 64 - 32), c(392), c(i * 64 + 32), c(424)], fill=(16, 108, 172, 255))
for i in range(8):
    wd.arc([c(i * 64), c(436), c(i * 64 + 64), c(466)], 200, 340, fill=(150, 214, 244, 255), width=c(5))
full = Image.new("RGBA", (N, N), (0, 0, 0, 0))
full.paste(wave, (0, 0), Image.composite(wave.getchannel("A"), Image.new("L", (N, N), 0), mask))
img.alpha_composite(full)
img.resize((512, 512), Image.LANCZOS).save(sys.argv[1], optimize=True)
