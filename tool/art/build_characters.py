"""Modular paper-doll characters: one body, many outfits, poses and moods."""
import os, sys, zlib
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import product_art as A
from product_art import *
from sketch import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/art/characters")
SK = {"a": "#FBD3B4", "b": "#E8B58E", "c": "#C48A60", "d": "#96623F"}
P = lambda **k: k
CAST = {
 "shopkeeper_mia": P(skin="b", hair="choc", style="bun", top="white", leg="navy", apron="green", k=1),
 "shopkeeper_leo": P(skin="c", hair="black", style="short", top="butter", leg="navy", apron="green", k=1),
 "assistant": P(skin="a", hair="orange", style="pony", top="sky", leg="wood", apron="coral", k=.97),
 "child_girl": P(skin="d", hair="black", style="puffs", top="yellow", leg="yellow", dress=1, k=.72),
 "child_boy": P(skin="a", hair="wood", style="messy", top="green", leg="navy", stripe="white", k=.72),
 "adult_man": P(skin="d", hair="black", style="short", top="coral", leg="grey", beard=1, k=1.02),
 "adult_woman": P(skin="a", hair="brown", style="long", top="teal", leg="purple", skirt=1, k=.98),
 "parent": P(skin="c", hair="choc", style="long", top="peach", leg="teal", k=.98, toddler=1),
 "family_dad": P(skin="b", hair="brown", style="messy", top="blue", leg="wood", glasses=1, k=1.02, toddler=2),
 "elder_woman": P(skin="b", hair="silver", style="bun", top="lav", leg="purple", dress=1, glasses=1, k=.9),
 "elder_man": P(skin="c", hair="white", style="bald", top="sage", leg="brown", glasses=1, beard=1, k=.93),
 "delivery": P(skin="c", hair="black", style="cap", hat="blue", top="blue", leg="navy", k=1),
 "baker": P(skin="a", hair="yellow", style="chef", top="white", leg="sky", apron="pink", k=1),
 "fashion": P(skin="d", hair="choc", style="curly", top="rose", leg="rose", dress=1, k=1, bag="yellow"),
 "toy_kid": P(skin="b", hair="black", style="bob", top="red", leg="blue", stripe="yellow", k=.74),
 "pet_owner": P(skin="a", hair="red", style="pony", top="mint", leg="navy", k=.95, dog=1),
}
POSES = "idle walk_a walk_b shop wait happy confused excited pay sad back".split()


def head(c, mood, x=60, y=44, r=22):
    sk, h, st = SK[c["skin"]], c["hair"], c["style"]
    hd = dark(h, .12)
    if st == "long": C([(x - 25, y - 6), (x - 27, y + 30), (x, y + 34), (x + 27, y + 30), (x + 25, y - 6), (x, y - 26)], h)
    if st == "curly": [E(x + 25 * math.cos(a), y - 2 + 25 * math.sin(a), 11, 11, h) for a in [math.pi * (i / 7) + math.pi * .95 for i in range(9)]]
    if st == "bob": C([(x - 26, y), (x - 25, y + 20), (x, y + 18), (x + 25, y + 20), (x + 26, y), (x, y - 26)], h)
    if st == "pony": C([(x + 16, y - 14), (x + 36, y - 10), (x + 38, y + 18), (x + 28, y + 26), (x + 24, y + 4)], h)
    if st == "bun": E(x, y - 27, 11, 10, h)
    if st == "puffs": E(x - 23, y - 16, 12, 12, h); E(x + 23, y - 16, 12, 12, h)
    E(x - r, y + 3, 4.5, 5.5, sk); E(x + r, y + 3, 4.5, 5.5, sk)
    E(x, y, r, r * .98, sk)
    if c.get("beard"): S(curve([(x - 21, y + 4), (x - 15, y + 11), (x, y + 9), (x + 15, y + 11), (x + 21, y + 4), (x + 15, y + 21), (x, y + 27), (x - 15, y + 21)]), h if st != "bald" else "silver")
    top = [(x - 23, y + 1), (x - 22, y - 16), (x - 8, y - 26), (x + 10, y - 26), (x + 22, y - 15), (x + 23, y + 1)]
    fr = {"messy": [(x + 14, y - 6), (x + 8, y - 13), (x + 2, y - 4), (x - 4, y - 13), (x - 12, y - 5)],
          "short": [(x + 17, y - 10), (x, y - 13), (x - 17, y - 10)], "bob": [(x + 18, y - 7), (x, y - 8), (x - 18, y - 7)]}.get(st, [(x + 14, y - 10), (x + 2, y - 15), (x - 12, y - 7)])
    if st == "bald": E(x - 21, y - 3, 5, 8, "silver"); E(x + 21, y - 3, 5, 8, "silver")
    elif st == "curly": [E(x + d, y - 19 - e, 8.5, 8, h) for d, e in ((-15, -2), (-5, 3), (6, 3), (16, -2))]
    elif st == "cap": E(x - 20.5, y - 5, 4.5, 8, h); E(x + 20.5, y - 5, 4.5, 8, h); S(curve([(x - 24, y - 8), (x - 22, y - 22), (x, y - 32), (x + 22, y - 22), (x + 24, y - 12), (x, y - 14)]), c["hat"]); S(curve([(x - 4, y - 14), (x + 22, y - 15), (x + 36, y - 11), (x + 20, y - 9)]), dark(c["hat"])); S(star(x - 2, y - 20, 5), "yellow", lw=.9)
    else: S(curve(top + fr), h)
    if st == "chef": B(x - 20, y - 32, 40, 13, "white", 3); [E(x + d, y - 39, 13, 11, "white") for d in (-13, 13, 0)]
    if st == "bun": LC([(x - 9, y - 21), (x, y - 18), (x + 9, y - 21)], "coral", 3)
    if st in ("pony", "bob"): S(heart(x + 17, y - 15, 5), "yellow", lw=.9)
    # face
    ex, ey = 8.5, y + 1
    if mood in ("happy", "excited"):
        [LC([(x + d - 4, ey + 1.5), (x + d, ey - 3), (x + d + 4, ey + 1.5)], w=2) for d in (-ex, ex)] if mood == "happy" else [(g.dot(x + d, ey, 3.6), g.dot(x + d + 1, ey - 1.2, 1.3, "white")) for d in (-ex, ex)]
        S(curve([(x - 7, y + 8), (x, y + 9.5), (x + 7, y + 8), (x + 4, y + 15), (x - 4, y + 15)]), "red", lw=1.1)
    else:
        [(g.dot(x + d, ey, 2.9), g.dot(x + d + .9, ey - 1, 1, "white")) for d in (-ex, ex)]
        if mood == "confused": E(x + 1, y + 11, 2.8, 3, "coral", lw=1.2); L([(x - 13, ey - 8), (x - 5, ey - 9)], w=1.6); L([(x + 5, ey - 12), (x + 13, ey - 10)], w=1.6)
        elif mood == "sad": LC([(x - 5, y + 13), (x, y + 10), (x + 5, y + 13)], w=1.7); L([(x - 13, ey - 7), (x - 6, ey - 10)], w=1.5); L([(x + 13, ey - 7), (x + 6, ey - 10)], w=1.5)
        else: LC([(x - 6, y + 9), (x, y + 12.5), (x + 6, y + 9)], w=1.7)
    g.dot(x - 14, y + 8, 3.6, "coral", .45); g.dot(x + 14, y + 8, 3.6, "coral", .45); LC([(x - 1, y + 4), (x + 1.4, y + 5.4), (x - .6, y + 6.4)], dark(sk, .35), 1.1)
    if c.get("glasses"): [E(x + d, ey, 7, 6.6, None, lw=1.6, ink="dgrey") for d in (-ex, ex)]; L([(x - 2, ey), (x + 2, ey)], "dgrey", 1.5)


def head_back(c, x=60, y=44, r=22):
    """The same head seen from behind"""
    sk, h, st = SK[c["skin"]], c["hair"], c["style"]
    if st == "puffs": E(x - 23, y - 16, 12, 12, h); E(x + 23, y - 16, 12, 12, h)
    E(x - r, y + 3, 4.5, 5.5, sk); E(x + r, y + 3, 4.5, 5.5, sk); B(x - 7, y + 14, 14, 14, sk, 4)
    if st == "bald":
        E(x, y, r, r * .98, sk); S(curve([(x - 23, y - 6), (x - 12, y - 2), (x, y - 1), (x + 12, y - 2), (x + 23, y - 6), (x + 20, y + 14), (x, y + 21), (x - 20, y + 14)]), "silver")
    else:
        low = 34 if st == "long" else 24 if st in ("bob", "curly") else 17
        C([(x - 23, y - 4), (x - 22, y + low * .7), (x - 9, y + low), (x, y + low - 3), (x + 9, y + low), (x + 22, y + low * .7), (x + 23, y - 4), (x + 13, y - 23), (x, y - 26), (x - 13, y - 23)], h)
        [LC([(x + d, y - 14), (x + d * 1.2, y - 2), (x + d, y + 9)], dark(h, .3), 1.3) for d in (-11, 0, 11)]
    if st == "curly": [E(x + 21 * math.cos(a), y - 2 + 23 * math.sin(a), 10, 10, h) for a in [math.pi * i / 6 for i in range(12)]]; E(x, y, 20, 21, h, lw=0)
    if st == "bun": E(x, y - 25, 12, 11, h); LC([(x - 9, y - 17), (x, y - 15), (x + 9, y - 17)], "coral", 3)
    if st == "pony": C([(x - 5, y - 10), (x + 7, y - 10), (x + 11, y + 16), (x + 2, y + 32), (x - 7, y + 16)], h); L([(x - 6, y - 10), (x + 7, y - 10)], "yellow", 4)
    if st == "cap": S(curve([(x - 24, y - 6), (x - 21, y - 22), (x, y - 32), (x + 21, y - 22), (x + 24, y - 6), (x, y - 3)]), c["hat"])
    if st == "chef": B(x - 20, y - 32, 40, 13, "white", 3); [E(x + d, y - 39, 13, 11, "white") for d in (-13, 13, 0)]
    if c.get("glasses"): L([(x - 25, y), (x - 19, y + 1)], "dgrey", 2); L([(x + 19, y + 1), (x + 25, y)], "dgrey", 2)


def limb(p, col, w):
    """A tapered sleeve or trouser leg, inked like every other shape."""
    pts = curve(p, False); left, right = [], []
    for i, (x, y) in enumerate(pts):
        (ax, ay), (bx, by) = pts[max(0, i - 1)], pts[min(len(pts) - 1, i + 1)]
        d = math.hypot(bx - ax, by - ay) or 1; nx, ny = -(by - ay) / d * w / 2, (bx - ax) / d * w / 2
        left.append((x + nx, y + ny)); right.append((x - nx, y - ny))
    S(left + right[::-1], col, lw=1.6)


def person(c, pose, mood):
    sk = SK[c["skin"]]
    legs = {"walk_a": [((52, 112), (44, 132), (36, 152)), ((68, 112), (76, 130), (84, 150))], "walk_b": [((54, 112), (56, 132), (54, 154)), ((66, 112), (64, 132), (70, 152))],
            "excited": [((52, 112), (46, 128), (40, 144)), ((68, 112), (74, 128), (80, 144))]}.get(pose, [((52, 112), (51, 134), (50, 154)), ((68, 112), (69, 134), (70, 154))])
    bare = c.get("dress") or c.get("skirt")
    for l in legs:
        limb(l, sk if bare else c["leg"], 7.5 if bare else 11); E(l[-1][0] + 3, l[-1][1] + 4, 9, 5.5, "choc" if not bare else c["top"])
    arm = {"walk_a": [((42, 76), (34, 90), (28, 102)), ((78, 76), (88, 88), (94, 100))], "walk_b": [((42, 76), (40, 92), (44, 104)), ((78, 76), (80, 92), (76, 106))],
           "shop": [((42, 76), (34, 90), (36, 104)), ((78, 76), (92, 88), (98, 98))], "pay": [((42, 76), (34, 92), (36, 104)), ((78, 76), (92, 82), (104, 76))],
           "happy": [((42, 76), (28, 66), (22, 50)), ((78, 76), (92, 66), (98, 50))], "excited": [((42, 76), (26, 60), (24, 40)), ((78, 76), (94, 60), (96, 40))],
           "confused": [((42, 76), (32, 92), (38, 104)), ((78, 76), (92, 82), (82, 66))], "wait": [((42, 76), (28, 88), (42, 100)), ((78, 76), (84, 92), (82, 106))]}.get(pose, [((42, 76), (36, 92), (36, 106)), ((78, 76), (84, 92), (84, 106))])
    t = c["top"]
    if pose not in ("confused",): pass
    S(curve([(60, 66), (74, 68), (80, 78), (78, 100), (79, 116), (60, 119), (41, 116), (42, 100), (40, 78), (46, 68)]), t)
    if c.get("stripe"): [L([(42, y), (78, y)], c["stripe"], 4, passes=1) for y in (84, 95, 106)]
    if c.get("dress") or c.get("skirt"): S(curve([(44, 98), (60, 100), (76, 98), (88, 132), (74, 138), (60, 136), (46, 138), (32, 132)]), c["leg"]); LC([(34, 130), (47, 135), (60, 133), (73, 135), (86, 130)], light(c["leg"], .6), 2)
    if c.get("apron") and pose == "back":
        L([(47, 70), (72, 92)], c["apron"], 3); L([(73, 70), (48, 92)], c["apron"], 3); L([(42, 94), (78, 94)], c["apron"], 4); S(leaf(60, 94, 13, 8, 200), c["apron"], lw=1); S(leaf(60, 94, 13, 8, -20), c["apron"], lw=1)
    elif c.get("apron"):
        S(curve([(48, 80), (60, 82), (72, 80), (76, 100), (78, 124), (60, 128), (42, 124), (44, 100)]), c["apron"]); L([(48, 80), (52, 67)], c["apron"], 3); L([(72, 80), (68, 67)], c["apron"], 3); B(51, 104, 18, 12, light(c["apron"]), 3, lw=1.1); S(heart(60, 93, 4.5), "yellow", lw=.9)
    if c.get("bag"): LC([(46, 70), (64, 92), (78, 108)], c["bag"], 3); B(72, 104, 20, 16, c["bag"], 5)
    for a in arm: limb(a, t, 9); E(*a[-1], 5.4, 5.4, sk)
    head_back(c) if pose == "back" else head(c, mood)
    if pose == "shop":
        with g.at(82, 96, .36): basket()
    if pose == "pay": B(98, 62, 16, 11, "purple", 2); L([(99, 66), (113, 66)], "yellow", 2.4)
    if pose == "confused":
        with g.at(94, 24, 1): LC([(-5, -4), (0, -10), (6, -5), (1, 1), (0, 5)], "purple", 3.4); g.dot(0, 11, 2, "purple")
    if pose == "excited": S(star(14, 30, 7), "yellow", lw=1); S(star(106, 24, 6), "yellow", lw=1)


def basket():
    LC([(16, 44), (50, 4), (84, 44)], "red", 7); S([(8, 42), (92, 42), (80, 90), (20, 90)], "coral"); [L([(18 + i * 13, 48), (24 + i * 11, 86)], "white", 2.4) for i in range(6)]; L([(14, 62), (86, 62)], "white", 2.4)


def dog(x, y):
    with g.at(x, y, .42):
        LC([(84, 60), (96, 48), (94, 34)], "wood", 7); C([(24, 52), (50, 46), (84, 56), (86, 82), (28, 82)], "wood"); [B(a, 76, 9, 18, "wood", 3) for a in (32, 74)]; E(24, 40, 21, 19, "tan"); E(8, 40, 6, 14, "brown", 14); E(40, 40, 6, 14, "brown", -14); g.dot(17, 37, 2.6); g.dot(31, 37, 2.6); E(24, 46, 5, 4, "black", lw=0); LC([(18, 52), (24, 55), (30, 52)], w=2); L([(14, 58), (36, 60)], "red", 5)


def one(a):
    cid, pose = a; c = CAST[cid]
    s = Sketch(134, 184, 2.2, zlib.crc32((cid + pose).encode()) % 9999); A.use(s); s.off = (4 * s.s / s.s, 12)
    mood = {"happy": "happy", "confused": "confused", "excited": "excited", "sad": "sad", "pay": "happy"}.get(pose, "idle")
    k = c["k"]; lift = -8 if pose == "excited" else 0
    s.shadow(60, 162, 30 * k, 5)
    if c.get("toddler"):
        t = dict(skin=c["skin"], hair=c["hair"], style="bun" if c["toddler"] == 1 else "messy", top="yellow" if c["toddler"] == 1 else "red", leg="coral" if c["toddler"] == 1 else "navy", dress=c["toddler"] == 1)
        s.shadow(102, 163, 14, 3)
        with s.at(102 - 60 * .46, 162 - 162 * .46, .46): person(t, "idle" if not pose.startswith(("walk", "back")) else pose, mood if mood != "confused" else "idle")
        with s.at(48 - 60 * k, 162 - 162 * k + lift, k): person(c, pose, mood)
    else:
        if c.get("dog"): dog(80, 124)
        with s.at((52 if c.get("dog") else 60) - 60 * k, 162 - 162 * k + lift, k): person(c, pose, mood)
    s.save(f"{OUT}/character_{cid}_{pose}.webp")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with Pool(6) as p: p.map(one, [(c, q) for c in CAST for q in POSES], 4)
    print(len(CAST) * len(POSES), "character images")
    if len(sys.argv) > 1:
        im = Image.new("RGB", (16 * 100, 11 * 132), "#FFF6E1")
        for i, c in enumerate(CAST):
            for j, q in enumerate(POSES):
                a = Image.open(f"{OUT}/character_{c}_{q}.webp").resize((97, 132)); im.paste(a, (i * 100, j * 132), a)
        im.save(sys.argv[1] + "/chars.png")
