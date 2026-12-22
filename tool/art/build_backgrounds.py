"""Backgrounds. Shop interiors are three layers (wall, floor, details) so the
player's paint choices can tint the first two. No text, products or people."""
import os, sys, zlib, random
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import product_art as A
from product_art import *
from sketch import *
from build_props import building, BL, bunting
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/art/backgrounds")
W, H, HZ = 480, 270, 168
R = {}


def bg(path, h=H):
    def d(f): R[path] = (h, f); return f
    return d


def flat_fill(x, y, w, h, c, sh=.15): g.fill(box(x, y, w, h), c, 1, sh, wob=0)
def tree(x, y, k=1, c="green"):
    with g.at(x - 50 * k, y - 100 * k, k):
        g.shadow(50, 100, 24, 4); S([(45, 58), (55, 58), (57, 100), (43, 100)], "brown"); C([(50, 4), (72, 14), (84, 36), (74, 60), (50, 66), (26, 60), (16, 36), (28, 14)], c); [LC([(a, b), (a + 5, b + 4), (a + 10, b)], dark(c, .3), 1.2) for a, b in ((32, 30), (54, 22), (44, 46), (62, 42))]
def cloud(x, y, k=1):
    with g.at(x, y, k): S(curve([(4, 26), (8, 14), (22, 13), (32, 3), (48, 7), (56, 15), (70, 16), (74, 27), (40, 30)]), "white", ink="#9DB9C9", lw=1.1)
def sky(c="#CDEAF6", h=H): flat_fill(-4, -4, W + 8, h + 8, c, .05); E(432, 34, 19, 19, "yellow", ink="orange")
def hill(p, c): g.fill(curve(p + [(W + 20, H + 20), (-20, H + 20)]), c, 1, .1); g.line(curve(p, False), dark(c, .3), 1.3)
def bush(x, y, k=1, c="green"): 
    with g.at(x, y, k): S(curve([(0, 24), (4, 10), (16, 9), (24, 1), (38, 4), (46, 12), (56, 13), (58, 24), (30, 27)]), c)
def flowers(pts): [emblem("flower", x, y, .42) for x, y in pts]
def window(x, y, w, h, c="wood"):
    B(x, y, w, h, "#CDEAF6", 3, lw=1.2); g.fill(curve([(x + 1, y + h * .7), (x + w * .3, y + h * .55), (x + w * .7, y + h * .68), (x + w - 1, y + h * .58), (x + w - 1, y + h - 1), (x + 1, y + h - 1)]), "sage", 1, .1); cloud(x + w * .5, y + h * .14, w / 190)
    for q in ([(x, y), (x + w, y)], [(x, y + h), (x + w, y + h)], [(x, y), (x, y + h)], [(x + w, y), (x + w, y + h)], [(x + w / 2, y), (x + w / 2, y + h)]): L(q, c, 4.6)
def pic(x, y, em, c, k=1): B(x, y, 38 * k, 38 * k, "wood", 2, lw=1.3); B(x + 4 * k, y + 4 * k, 30 * k, 30 * k, c, 1, lw=1); emblem(em, x + 19 * k, y + 19 * k, 1.05 * k)
def pendant(x, y, c): L([(x, 0), (x, y)], "dgrey", 1.6); S(curve([(x - 14, y + 14), (x - 9, y + 2), (x + 9, y + 2), (x + 14, y + 14)], False), c); E(x, y + 15, 5, 3.4, "butter", lw=1)


@bg("shared/background_shared_wall.webp", 170)
def _():
    flat_fill(-4, -4, W + 8, 180, "#FFFFFF", .05)
    for x in range(0, W + 1, 40): g.line([(x, -2), (x, 128)], "#D8D3CC", 1, passes=1, alpha=.6)
    flat_fill(-4, 128, W + 8, 44, "#F1EDE6", .05); L([(-4, 128), (W + 4, 128)], "#B9B0A4", 3); [L([(x, 132), (x, 164)], "#C9C1B6", 1.4) for x in range(10, W, 24)]; L([(-4, 166), (W + 4, 166)], "#B0A698", 4, passes=1)
def floor(kind):
    flat_fill(-4, -4, W + 8, 112, "#FAF7F2", .05); ln = "#BDB3A6"
    if kind == "planks":
        ys = [0, 11, 25, 43, 67, 102]; [L([(-4, y), (W + 4, y)], ln, 1.4) for y in ys]; r = random.Random(3)
        for a, b in zip(ys, ys[1:]): [L([(x, a), (x + (x - 240) * .05, b)], ln, 1.2) for x in range(r.randrange(40), W, 90 + r.randrange(30))]; [L([(x, (a + b) / 2), (x + 18, (a + b) / 2)], "#DAD2C6", 1) for x in range(r.randrange(60), W, 70)]
    if kind in ("tiles", "checks"):
        ys = [0, 13, 30, 54, 87, 130]; f = lambda i, y: 240 + (i * 34 - 240) * (1 + y / 90) if False else 240 + (i - 9) * (34 + y * .42)
        if kind == "checks": [g.fill([(f(i, a), a), (f(i + 1, a), a), (f(i + 1, b), b), (f(i, b), b)], "#CFC6BA", 1, .1, wob=.1) for j, (a, b) in enumerate(zip(ys, ys[1:])) for i in range(-2, 20) if (i + j) % 2]
        [L([(-4, y), (W + 4, y)], ln, 1.3) for y in ys]; [L([(f(i, 0), 0), (f(i, 110), 110)], ln, 1.3) for i in range(-2, 21)]
    if kind == "stone":
        r = random.Random(5)
        for j, y in enumerate((-2, 12, 30, 52, 78)): 
            h = 12 + j * 5; [C([(x + 2, y + h * .5), (x + 8, y + 2), (x + 34 + j * 4, y + 1), (x + 41 + j * 6, y + h * .5), (x + 34 + j * 5, y + h - 1), (x + 8, y + h)], ("#EFE9E0", "#E3DBD0", "#F7F3EC")[r.randrange(3)], lw=1.1, ink=ln) for x in range(-20 + (j % 2) * 18, W, 45 + j * 7)]
    if kind == "carpet": [LC([(x, y), (x + 4, y - 3), (x + 8, y)], "#D5CCC0", 1.2) for y in range(8, 110, 12) for x in range((y // 12 % 2) * 11, W, 22)]
for k in ("planks", "tiles", "checks", "stone", "carpet"): R[f"shared/background_shared_floor_{k}.webp"] = (102, lambda k=k: floor(k))


def arch(x, y, w, h):
    """Round-topped wooden window with a garden outside"""
    r = w * .3; out = [(x, y + h)] + [(x, y + r)] + ell(x + w / 2, y + r, w / 2, r, 0, 180, 360) + [(x + w, y + r), (x + w, y + h)]
    S(out, "wood", lw=2); q = 6; X, Y, WW, HH = x + q, y + q, w - 2 * q, h - q; r2 = r - 2
    S([(X, Y + HH)] + ell(X + WW / 2, Y + r2, WW / 2, r2, 0, 180, 360) + [(X + WW, Y + HH)], "#6CC8FA", lw=1.4)
    cloud(X + 8, Y + 12, .42); cloud(X + WW * .58, Y + 9, .42)
    for a, b, k, c in ((0, .52, .72, "sage"), (.55, .46, .72, "sage"), (.22, .66, .7, "green"), (.0, .72, .5, "green"), (.62, .7, .56, "green")): bush(X + WW * a, Y + HH * b, k, c)
    flat_fill(X, Y + HH - 7, WW, 8, "green"); L([(X + WW / 2, Y), (X + WW / 2, Y + HH)], "white", 4); L([(X, Y + HH * .55), (X + WW, Y + HH * .55)], "white", 4); B(x - 5, y + h - 4, w + 10, 8, "wood", 3, lw=1.8)
def plant(x, y, k=1, pot="yellow"):
    with g.at(x, y, k):
        [S(leaf(0, 0, n, 17, a), c, lw=1.5) for a, n, c in ((-160, 34, "green"), (-20, 34, "green"), (-138, 44, "sage"), (-42, 44, "sage"), (-115, 52, "green"), (-65, 52, "green"), (-90, 56, "sage"))]
        S([(-15, 0), (15, 0), (11, 30), (-11, 30)], pot, lw=1.8); B(-18, -4, 36, 9, pot, 3, lw=1.8)
def vine(x, side):
    r = random.Random(x + 9)
    for i in range(22):
        t = i / 22; a = x + side * r.random() * 42 * (1 - t); b = 18 + t * 66
        S(leaf(a, b, 17, 11, (60 if side > 0 else 120) + r.randrange(-35, 35)), ("green", "sage", "dgreen")[i % 3], lw=1.2)
def details(c, ems, lamp, n):
    """valance on top, arched windows, pictures, lit lamps, plants; the app draws the sign and its name"""
    vine(-6, 1); vine(486, -1)
    arch(26, 44, 88, 66); arch(366, 44, 88, 66); plant(126, 84, .56, c if c != "green" else "yellow"); plant(354, 84, .56, c if c != "green" else "yellow")
    for x in (112, 340): B(x, 99, 28, 6, "wood", 2, lw=1.6)
    pic(143, 60, ems[0], "butter", .82); pic(306, 60, ems[1], "#CFF3F0", .82)
    for x in (174, 306):
        for q, a in ((30, .16), (21, .2), (13, .26)): g.fill(ell(x, 44, q, q * .9), "#FFE66B", a, 0, wob=.05)
        pendant(x, 26, lamp)
    for i in range(16):
        x = i * 30; q = c if i % 2 == 0 else "white"; S([(x, -4), (x + 30, -4), (x + 30, 15)] + ell(x + 15, 15, 15, 8, 0, 0, 180) + [(x, 15)], q, lw=1.7)
    plant(166, 143, .72); plant(314, 143, .72)
DT = {"grocery": ("green", ("apple", "carrot"), "yellow"), "mini_mart": ("blue", ("bolt", "cup"), "coral"), "bakery": ("coral", ("cookie", "wheat"), "yellow"), "toy_store": ("red", ("rocket", "star"), "blue"), "fashion": ("purple", ("heart", "flower"), "pink"),
      "bookstore": ("navy", ("star", "sun"), "coral"), "flower_gift": ("pink", ("flower", "leaf"), "lav"), "pet_store": ("orange", ("paw", "dog"), "teal"), "home_kitchen": ("teal", ("cup", "heart"), "yellow"), "electronics": ("navy", ("bolt", "bird"), "teal")}
for k, a in DT.items(): R[f"{k}/background_store_{k}_details.webp"] = (170, lambda k=k, a=a: details(*a, k))


@bg("home/background_home.webp")
def _():
    sky(); cloud(60, 26, 1); cloud(206, 14, .8); cloud(330, 40, .9)
    hill([(-20, 150), (60, 118), (150, 140), (250, 112), (350, 138), (500, 112)], "mint"); hill([(-20, 172), (90, 150), (210, 166), (330, 146), (500, 164)], "sage")
    [tree(x, y, k, c) for x, y, k, c in ((30, 186, .5, "green"), (452, 180, .55, "green"), (404, 172, .4, "sage"), (84, 176, .36, "sage"))]
    g.fill(box(-4, 206, W + 8, 70), "#EBD8B8", 1, .1); L([(-4, 206), (W + 4, 206)], "dwood", 2); [L([(x, 206), (x - 14, 272)], "tan", 1.3) for x in range(20, 520, 38)]; L([(-4, 230), (W + 4, 230)], "tan", 1.3)
    [bush(x, 186, k) for x, k in ((-10, .9), (120, .6), (330, .6), (440, .9))]; flowers([(16, 212), (30, 214), (464, 212), (450, 215), (136, 208), (352, 209)])
@bg("home/background_splash.webp")
def _():
    sky("#BFE3F5"); cloud(40, 30, 1.1); cloud(180, 16, .8); cloud(310, 44, 1); hill([(-20, 200), (120, 176), (260, 196), (380, 174), (500, 190)], "sage"); hill([(-20, 232), (160, 216), (320, 232), (500, 214)], "green"); [tree(x, y, k) for x, y, k in ((40, 218, .6), (440, 212, .7), (92, 210, .4))]; flowers([(60, 250), (120, 240), (210, 252), (300, 246), (380, 250), (430, 240)])
@bg("world_map/background_world_map.webp")
def _():
    flat_fill(-4, -4, W + 8, H + 8, "#BFDD9F", .05); r = random.Random(2)
    C([(-20, 214), (40, 206), (84, 226), (70, 262), (20, 290), (-20, 280)], "#A9D8EE"); [LC([(a, b), (a + 6, b - 3), (a + 12, b)], "white", 1.6) for a, b in ((8, 232), (34, 246), (30, 222))]
    P = [[(-10, 96), (90, 92), (240, 98), (390, 92), (490, 96)], [(-10, 184), (110, 188), (240, 182), (380, 188), (490, 184)], [(150, 96), (146, 140), (152, 186)], [(334, 96), (338, 140), (332, 186)]]
    [g.line(curve(p, False), "#C7A67C", 21, passes=1, alpha=1) for p in P]; [g.line(curve(p, False), "#F4E3C1", 18, passes=1, alpha=1) for p in P]; [g.line(curve(p, False)[i:i + 3], "white", 1.6, passes=1) for p in P[:2] for i in range(2, 36, 5)]
    [tree(x, y, k, c) for x, y, k, c in ((14, 82, .3, "green"), (470, 80, .32, "green"), (100, 262, .34, "green"), (464, 262, .36, "green"), (242, 150, .3, "sage"), (222, 158, .24, "green"), (264, 156, .24, "green"), (14, 168, .3, "sage"), (468, 166, .3, "green"))]
    [bush(x, y, .3) for x, y in ((60, 104), (190, 104), (300, 104), (420, 104), (200, 192), (300, 194), (420, 192))]; flowers([(r.randrange(W), r.choice([114, 122, 160, 170, 200, 262])) for _ in range(26)])
@bg("grocery/background_grocery_exterior.webp")
def _():
    sky(); cloud(40, 30); cloud(360, 60, .8); hill([(-20, 160), (120, 140), (300, 156), (500, 138)], "sage"); g.fill(box(-4, 214, W + 8, 60), "#EBD8B8", 1, .1); L([(-4, 214), (W + 4, 214)], "dwood", 2)
    with g.at(130, 30, 1.1): building(*BL["grocery"])
    tree(70, 222, .8); tree(420, 222, .9)
@bg("warehouse/background_warehouse.webp")
def _():
    flat_fill(-4, -4, W + 8, 180, "#E9DDCB", .05); [L([(-4, y), (W + 4, y)], "#D3C2A9", 1.3) for y in range(14, 168, 22)]; [L([(x + (j % 2) * 24, 14 + j * 22 - 22), (x + (j % 2) * 24, 14 + j * 22)], "#D3C2A9", 1.2) for j in range(8) for x in range(0, W, 48)]
    flat_fill(-4, HZ, W + 8, 110, "#D9CDBB", .05); L([(-4, HZ), (W + 4, HZ)], "dgrey", 3); [L([(x, HZ), (240 + (x - 240) * 1.7, 274)], "#C3B49E", 1.3) for x in range(0, W + 1, 48)]; L([(-4, 206), (W + 4, 206)], "#C3B49E", 1.3)
    B(180, 34, 120, 134, "silver", 3); [L([(182, y), (298, y)], "dgrey", 1.4) for y in range(46, 166, 12)]; B(172, 24, 136, 12, "orange", 3); [L([(174 + i * 12, 35), (182 + i * 12, 25)], "yellow", 3.6) for i in range(11)]; window(40, 40, 70, 44, "blue"); window(370, 40, 70, 44, "blue"); pendant(140, 16, "blue"); pendant(340, 16, "blue")
@bg("warehouse/background_delivery_entrance.webp")
def _():
    sky(); cloud(60, 24); hill([(-20, 150), (150, 132), (320, 148), (500, 130)], "sage"); g.fill(box(-4, 190, W + 8, 90), "#D5CBBB", 1, .1); L([(-4, 190), (W + 4, 190)], "dgrey", 2.4); [L([(x, 236), (x + 34, 236)], "white", 4) for x in range(10, W, 70)]
    B(268, 30, 230, 160, "#D8C2A8", 2); [L([(270, y), (490, y)], "wood", 1.1) for y in range(46, 188, 18)]; B(300, 66, 130, 124, "silver", 3); [L([(302, y), (428, y)], "dgrey", 1.4) for y in range(80, 188, 13)]; S([(286, 62), (444, 62), (456, 82), (274, 82)], "blue"); tree(40, 194, .7)
@bg("shared/background_shared_checkout.webp")
def _():
    flat_fill(-4, -4, W + 8, 190, "#FFF0D2", .05); [flat_fill(x, -4, 16, 192, "#FBE3BC", .05) for x in range(12, W, 40)]
    for i in range(16): S([(i * 30, -4), (i * 30 + 30, -4), (i * 30 + 30, 12)] + ell(i * 30 + 15, 12, 15, 8, 0, 0, 180) + [(i * 30, 12)], "coral" if i % 2 == 0 else "white", lw=1.2)
    window(30, 44, 86, 60, "wood"); pic(150, 50, "heart", "#FDE3EA", .9); pic(292, 50, "star", "#DDF0EC", .9); window(364, 44, 86, 60, "wood"); flat_fill(-4, 186, W + 8, 90, "#DDB98A", .05); L([(-4, 186), (W + 4, 186)], "dwood", 3); [L([(-4, y), (W + 4, y)], "wood", 1.4) for y in (206, 234)]
@bg("shared/background_shared_workshop.webp")
def _():
    flat_fill(-4, -4, W + 8, 170, "#E3F1EC", .05); [g.dot(x + (y // 20 % 2) * 15, y, 1.5, "#BFDDD4") for y in range(16, 160, 20) for x in range(8, W, 30)]
    with g.at(0, 4, 2.4): bunting(("coral", "yellow", "green", "blue", "purple"))
    flat_fill(-4, 160, W + 8, 120, "#E2BD8B", .08); L([(-4, 160), (W + 4, 160)], "dwood", 4); [L([(-4, y), (W + 4, y)], "wood", 1.5) for y in (182, 208, 240)]; [LC([(x, y), (x + 14, y - 3), (x + 30, y)], "wood", 1.2) for x, y in ((50, 172), (180, 196), (330, 224), (420, 172), (90, 254), (260, 256))]


def one(k):
    h, f = R[k]; s = Sketch(W, h, 10 / 3, zlib.crc32(k.encode()) % 9999, lw=1.35, wobble=.4); A.use(s); f(); p = f"{OUT}/{k}"; os.makedirs(os.path.dirname(p), exist_ok=True); im = s.image()
    if not k.endswith("details.webp"): im = im.convert("RGB")
    im.save(p, quality=84, method=4)
def paper():
    n = 512; t = crop("wash", 0, 0, 1024, 1024); k = crop("grain", 0, 0, 1024, 1024)
    a = np.clip(rgb("#FFF8E8") * (1 + .018 * t + .02 * k)[..., None], 0, 1); os.makedirs(OUT + "/../ui", exist_ok=True)
    Image.fromarray((a * 255).astype(np.uint8)).resize((n, n), Image.LANCZOS).save(OUT + "/../ui/ui_paper_texture.webp", quality=88)


if __name__ == "__main__":
    with Pool(6) as p: p.map(one, list(R), 1)
    paper(); print(len(R) + 1, "backgrounds")
    if len(sys.argv) > 1:
        im = Image.new("RGB", (1600, 1500), "#FFF6E1")
        for i, k in enumerate(R):
            a = Image.open(f"{OUT}/{k}").convert("RGBA"); a.thumbnail((396, 224)); im.paste(a, (i % 4 * 400, i // 4 * 228), a)
        im.save(sys.argv[1] + "/bgs.png")
