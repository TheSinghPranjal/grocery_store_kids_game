"""Equipment, furniture, props, activity pieces, icons, badges and buildings."""
import os, sys, zlib
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import product_art as A
from product_art import *
from sketch import *
ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/art")
R = {}   # path -> (w, h, scale, fn)


def reg(folder, name, w=100, h=100, scale=2.6):
    def d(fn): R[f"{folder}/{name}.webp"] = (w, h, scale, fn); return fn
    return d


def add(folder, name, fn, w=100, h=100, scale=2.6): R[f"{folder}/{name}.webp"] = (w, h, scale, fn)


# --- shelves: 320x200, two rows, products stand on y=92 and y=182 -------------
def frame_shelf(back, wood, side=None, lip=None):
    B(6, 6, 308, 190, wood, 6); B(16, 14, 288, 174, back, 3, lw=1.2)
    for y in (92, 182): B(12, y, 296, 10, lip or light(wood, .25), 2)
def sh_grocery(): frame_shelf("cream", "wood"); [L([(a, 16), (a, 88)], "tan", 1.2) for a in range(50, 300, 40)]; [L([(a, 104), (a, 180)], "tan", 1.2) for a in range(50, 300, 40)]
def sh_fridge(): B(2, 2, 316, 196, "blue", 14); B(14, 14, 292, 172, "#E4F5FB", 6); [B(10, y, 300, 9, "white", 2) for y in (92, 182)]; [L([(a, 24), (a + 26, 24)], "white", 4) for a in (30, 150, 262)]; [L(q, "white", 5) for q in ([(40, 80), (70, 30)], [(54, 82), (82, 36)], [(250, 170), (280, 118)])]
def sh_freezer(): B(2, 2, 316, 196, "teal", 14); B(14, 14, 292, 172, "#EDF8FF", 6); [B(10, y, 300, 9, "sky", 2) for y in (92, 182)]; [S([(20 + i * 24, 14), (30 + i * 24, 14), (25 + i * 24, 24 + (i % 3) * 6)], "white", lw=1) for i in range(12)]; [emblem("snow", a, b, .9) for a, b in ((36, 44), (284, 130), (160, 118))]
def sh_produce():
    B(4, 40, 312, 156, "dwood", 6); 
    for y in (62, 152):
        B(10, y, 300, 40, "wood", 5); [L([(14, y + d), (306, y + d)], "dwood", 1.6) for d in (13, 26)]; [L([(a, y + 2), (a, y + 38)], "dwood", 1.4) for a in range(30, 310, 20)]
    S([(0, 42), (12, 6), (308, 6), (320, 42)], "white"); [S([(i * 40 + 4, 42), (12 + i * 37.4, 6), (30.7 + i * 37.4, 6), (24 + i * 40, 42)], "green", lw=1) for i in range(8)]
def sh_bakery(): B(4, 4, 312, 192, "peach", 12); B(14, 14, 292, 80, "#FFF3DC", 5); B(14, 104, 292, 80, "#FFF3DC", 5); [B(10, y, 300, 10, "coral", 2) for y in (92, 182)]; [LC([(16 + i * 24, 14), (28 + i * 24, 28), (40 + i * 24, 14)], "coral", 2.4) for i in range(12)]; [L(q, "white", 5) for q in ([(36, 84), (60, 34)], [(262, 172), (286, 124)])]
def sh_rack(): B(8, 180, 304, 12, "wood", 4); L([(20, 14), (20, 182)], "dgrey", 6); L([(300, 14), (300, 182)], "dgrey", 6); L([(14, 14), (306, 14)], "silver", 6); L([(14, 104), (306, 104)], "silver", 6); [E(a, b, 6, 6, "gold") for a in (20, 300) for b in (12, 103)]
def sh_toy(): B(4, 4, 312, 192, "yellow", 10); cs = ("sky", "pink", "mint", "peach", "lav"); [B(14 + i * 59, 14 + j * 90, 55, 78, light(cs[(i + j * 2) % 5], .45), 4) for i in range(5) for j in range(2)]; [B(10, y, 300, 10, "coral", 3) for y in (92, 182)]
def sh_book(): frame_shelf("#EBCFA6", "brown", lip="dwood"); [B(26 + i * 60, 0, 40, 9, "red", 3) for i in range(5)]
def sh_gift(): B(4, 4, 312, 192, "rose", 10); B(14, 14, 292, 174, "#FFE9EE", 5); [LC([(14 + i * 49, 14), (38 + i * 49, 36), (63 + i * 49, 14)], "purple", 3) for i in range(6)]; [B(10, y, 300, 10, "lav", 3) for y in (92, 182)]
def sh_flower():
    B(10, 88, 300, 14, "wood", 3); B(2, 178, 316, 16, "wood", 3); L([(18, 100), (10, 180)], "dwood", 7); L([(302, 100), (310, 180)], "dwood", 7); [LC([(i * 32, 8), (16 + i * 32, 18), (32 + i * 32, 8)], "green", 4) for i in range(10)]; [S(leaf(8 + i * 26, 12, 15, 9, 60 + (i % 3) * 25), "sage", lw=1) for i in range(12)]
def sh_home(): frame_shelf("#DDF0EC", "teal", lip="white"); [g.dot(30 + i * 26, 30 + (i % 2) * 26, 2.4, "white") for i in range(11)]; [g.dot(30 + i * 26, 120 + (i % 2) * 26, 2.4, "white") for i in range(11)]
for n, f in dict(grocery_shelf=sh_grocery, fridge=sh_fridge, freezer=sh_freezer, produce_basket=sh_produce, bakery_counter=sh_bakery, clothing_rack=sh_rack, toy_shelf=sh_toy, bookcase=sh_book, gift_display=sh_gift, flower_stand=sh_flower, homeware_shelf=sh_home).items():
    add("furniture", "furniture_" + n, f, 320, 200, 2.6)


# --- equipment -------------------------------------------------------------------
def basket(c="coral"):
    LC([(16, 44), (50, 6), (84, 44)], "red", 6); S([(6, 42), (94, 42), (82, 92), (18, 92)], c); [L([(18 + i * 13, 48), (25 + i * 10.5, 88)], "white", 2.6) for i in range(6)]; [L([(10 + d, y), (90 - d, y)], "white", 2.6) for y, d in ((58, 2), (74, 5))]
add("equipment", "equipment_basket", basket)


def trolley():  # 200x150; opening spans x 40..178 at y 34
    LC([(4, 16), (22, 16), (38, 40)], "coral", 7); S([(32, 34), (190, 34), (174, 100), (50, 100)], "#EAF3F6"); [L([(36 + i * 15.5, 36), (52 + i * 13, 99)], "dgrey", 2) for i in range(1, 10)]; [L([(36 + d, y), (186 - d, y)], "dgrey", 2) for y, d in ((52, 4), (68, 8), (84, 12))]
    L([(30, 34), (192, 34)], "coral", 6); LC([(50, 100), (44, 118), (60, 122), (172, 122)], "dgrey", 5); [(E(a, 134, 10, 10, "black"), E(a, 134, 4, 4, "silver", lw=1)) for a in (68, 160)]
add("equipment", "equipment_trolley", trolley, 200, 150)


@reg("equipment", "equipment_cash_register", 140, 120)
def _():
    g.shadow(70, 112, 60, 5); B(40, 6, 60, 34, "teal", 6); B(47, 12, 46, 20, "mint", 3, lw=1.1); B(64, 38, 12, 12, "dgrey", 1); S([(24, 50), (116, 50), (130, 84), (10, 84)], "coral"); [B(34 + i * 14, 56 + j * 9, 10, 6.5, ("white", "yellow", "sky", "white")[i], 1.5, lw=.8) for i in range(4) for j in range(3)]; B(96, 56, 18, 24, "green", 3, lw=1); B(8, 84, 124, 26, "red", 4); B(54, 92, 32, 9, "butter", 3, lw=1.1)
@reg("equipment", "equipment_scanner", 120, 110)
def _(): g.shadow(60, 102, 50, 5); S([(8, 40), (112, 40), (118, 98), (2, 98)], "dgrey"); B(16, 48, 88, 40, "black", 5); [L(p, "red", 2.4) for p in ([(24, 68), (96, 68)], [(36, 54), (84, 82)], [(84, 54), (36, 82)])]; B(38, 8, 44, 32, "teal", 6); E(60, 24, 9, 9, "mint")
@reg("equipment", "equipment_scale", 160, 130)
def _(): g.shadow(80, 122, 66, 5); E(80, 36, 66, 13, "silver"); E(80, 33, 56, 9, "white", lw=1); L([(80, 48), (80, 62)], "dgrey", 9); S([(38, 60), (122, 60), (140, 118), (20, 118)], "green"); B(48, 70, 64, 28, "white", 5); [E(a, 108, 4.4, 4.4, c, lw=1) for a, c in ((56, "red"), (72, "yellow"), (88, "sky"), (104, "coral"))]
@reg("equipment", "equipment_payment_terminal")
def _(): g.shadow(50, 94, 28, 4); B(24, 14, 52, 78, "purple", 9); B(31, 22, 38, 20, "mint", 3); [B(32 + i * 13, 48 + j * 10, 10, 7, "white", 2, lw=.9) for i in range(3) for j in range(3)]; B(34, 80, 32, 6, "black", 2, lw=1); [LC([(44 - d, 10 - d), (50, 6 - d * 1.2), (56 + d, 10 - d)], "blue", 2) for d in (0, 4)]
@reg("equipment", "equipment_receipt_printer")
def _(): g.shadow(50, 92, 38, 4); S([(32, 8), (68, 8), (68, 52), (32, 52)], "white"); [L([(38, y), (62, y)], "dgrey", 1.3) for y in (16, 23, 30)]; B(14, 44, 72, 46, "blue", 8); B(26, 46, 48, 7, "black", 2); E(74, 74, 4, 4, "green", lw=1)
@reg("equipment", "equipment_label_printer")
def _(): g.shadow(50, 92, 36, 4); B(16, 34, 68, 54, "orange", 8); B(26, 22, 48, 16, "white", 6); B(30, 62, 40, 6, "black", 2); S([(34, 66), (66, 66), (66, 92), (34, 92)], "white"); [L([(39 + i * 4.4, 72), (39 + i * 4.4, 84)], w=1.5) for i in range(6)]
def paperbag(c="tan", em="heart", open_=True):
    g.shadow(50, 94, 30, 4); S([(18, 24), (78, 24), (82, 92), (22, 92)], c); S([(78, 24), (88, 30), (90, 88), (82, 92)], dark(c, .2)); [S([(18 + i * 10, 24), (23 + i * 10, 19), (28 + i * 10, 24)], c, lw=1) for i in range(6)]; emblem(em, 51, 60, 1.7)
add("equipment", "equipment_shopping_bag", paperbag)
add("equipment", "equipment_produce_bag", lambda: (g.shadow(50, 92, 28, 4), C([(26, 22), (50, 28), (74, 22), (82, 60), (74, 90), (26, 90), (18, 60)], "#E6F6E4"), L([(26, 24), (74, 24)], "green", 5), emblem("leaf", 50, 58, 1.4)))
def carton_box(op, c="wood"):
    g.shadow(60, 104, 50, 5); B(14, 42, 92, 62, c, 2)
    if op: S([(14, 42), (2, 24), (46, 28), (54, 42)], light(c)); S([(106, 42), (118, 24), (74, 28), (66, 42)], light(c)); S([(18, 42), (102, 42), (96, 50), (24, 50)], "choc", lw=1)
    else: S([(14, 42), (26, 28), (94, 28), (106, 42)], light(c)); B(52, 28, 16, 38, "butter", 0, lw=1)
    B(22, 76, 26, 18, "white", 2, lw=1.1); [L([(26 + i * 4, 80), (26 + i * 4, 90)], w=1.4) for i in range(5)]; emblem("heart", 84, 84, .9)
add("equipment", "equipment_delivery_box_closed", lambda: carton_box(0), 120, 112); add("equipment", "equipment_delivery_box_open", lambda: carton_box(1), 120, 112)
add("equipment", "equipment_crate", lambda: (g.shadow(60, 84, 54, 5), B(4, 20, 112, 62, "wood", 3), [B(4, y, 112, 16, light("wood", .2), 2, lw=1.2) for y in (22, 42, 62)], [B(a, 18, 10, 66, "dwood", 2) for a in (8, 102)]), 120, 92)
add("equipment", "equipment_warehouse_rack", lambda: ([L([(a, 6), (a, 194)], "blue", 8) for a in (12, 228)], [B(6, y, 228, 9, "orange", 2) for y in (62, 124, 186)], [(B(a, y - h, w, h, c, 2), B(a + w / 2 - 5, y - h, 10, h * .5, "butter", 0, lw=.9)) for a, y, w, h, c in ((26, 62, 52, 40, "wood"), (86, 62, 44, 30, "tan"), (140, 62, 70, 46, "wood"), (30, 124, 66, 44, "tan"), (110, 124, 50, 36, "wood"), (166, 124, 46, 48, "tan"), (28, 186, 50, 46, "wood"), (90, 186, 60, 38, "tan"), (160, 186, 56, 50, "wood"))]), 240, 200, 2)
add("equipment", "equipment_clothing_rail", lambda: (L([(20, 18), (20, 140)], "dgrey", 6), L([(140, 18), (140, 140)], "dgrey", 6), L([(12, 18), (148, 18)], "silver", 6), [L([(a - 14, 142), (a + 14, 142)], "dgrey", 6) for a in (20, 140)]), 160, 150)
add("equipment", "equipment_conveyor", lambda: (B(4, 30, 392, 46, "wood", 5), B(2, 10, 396, 26, "black", 10), [L([(20 + i * 24, 13), (14 + i * 24, 33)], "dgrey", 2) for i in range(16)], [E(a, 23, 8, 8, "silver") for a in (16, 384)]), 400, 80, 2.2)
add("equipment", "equipment_counter", lambda: (B(4, 6, 392, 16, "tan", 5), B(12, 22, 376, 92, "teal", 3), [B(24 + i * 74, 34, 62, 68, light("teal", .3), 5, lw=1.2) for i in range(5)], [emblem("star", 55 + i * 74, 68, 1.3) for i in range(5)]), 400, 118, 2.2)
add("equipment", "equipment_mop", lambda: (L([(66, 4), (46, 62)], "wood", 5), S(curve([(36, 60), (56, 64), (64, 92), (44, 86), (30, 94), (22, 84)]), "sky"), [LC([(42 + i * 5, 66), (36 + i * 7, 84)], "white", 2) for i in range(3)], L([(35, 60), (58, 66)], "coral", 5)))
add("equipment", "equipment_mannequin", lambda: (g.shadow(60, 194, 34, 5), L([(60, 120), (60, 188)], "dwood", 6), E(60, 190, 26, 6, "wood"), E(60, 26, 17, 20, "#F2DEC4"), L([(60, 44), (60, 56)], "#F2DEC4", 10), C([(34, 60), (60, 54), (86, 60), (80, 88), (84, 122), (60, 130), (36, 122), (40, 88)], "#F2DEC4"), L([(60, 60), (60, 126)], "tan", 1.4)), 120, 200, 2.6)
add("equipment", "equipment_mirror", lambda: (E(60, 86, 46, 80, "wood"), E(60, 86, 37, 70, "#DDF1F7"), [L(q, "white", 6) for q in ([(40, 100), (72, 44)], [(56, 116), (84, 66)])], S(star(60, 8, 9), "yellow")), 120, 176, 2.4)
add("equipment", "equipment_flower_bucket", lambda: bucket("teal")); add("equipment", "equipment_bakery_tray", lambda: (g.shadow(100, 70, 84, 5), S([(8, 30), (192, 30), (180, 64), (20, 64)], "silver"), B(4, 24, 192, 9, "grey", 4)), 200, 80)
add("equipment", "equipment_demo_table", lambda: (g.shadow(120, 128, 100, 6), [L([(a, 50), (a, 124)], "dwood", 9) for a in (34, 206)], B(8, 34, 224, 20, "wood", 6), B(20, 54, 200, 24, "coral", 2), [LC([(20 + i * 25, 78), (32 + i * 25, 90), (45 + i * 25, 78)], "coral", 3) for i in range(8)], B(180, 14, 34, 22, "dgrey", 4), E(197, 25, 7, 7, "red")), 240, 136, 2.2)
add("equipment", "equipment_cleaning_spray", lambda: pump("sky", "bubble", "coral")); add("equipment", "equipment_shop_door", lambda: (B(6, 6, 108, 186, "wood", 6), B(18, 18, 84, 96, "#CFEAF4", 4), L([(60, 20), (60, 112)], "wood", 5), L([(30, 90), (54, 36)], "white", 5), B(18, 124, 84, 58, light("wood", .2), 4), E(98, 118, 5, 5, "gold")), 120, 196, 2.2)


# --- packing containers, open and closed ----------------------------------------------
def pbox(c, rib, op):
    g.shadow(80, 122, 66, 5)
    if op: B(12, 50, 136, 70, c, 3); S([(16, 50), (144, 50), (134, 62), (26, 62)], dark(c, .4), lw=1.1)
    else:
        B(14, 50, 132, 70, c, 3); B(8, 36, 144, 20, light(c, .25), 4)
def windowbox(c, op):
    pbox(c, None, op)
    if not op: B(40, 66, 80, 40, "#E8F6FB", 5); L([(52, 100), (72, 72)], "white", 4)
for k, c in dict(coral="coral", teal="teal", yellow="yellow", purple="purple", pink="pink", blue="blue").items():
    for op in (0, 1): add("props", f"prop_box_{k}_{'open' if op else 'closed'}", (lambda c=c, op=op: pbox(c, None, op)), 160, 130)
for op in (0, 1):
    add("props", f"prop_bakery_box_{'open' if op else 'closed'}", (lambda op=op: windowbox("pink", op)), 160, 130)
    add("props", f"prop_padded_box_{'open' if op else 'closed'}", (lambda op=op: (pbox("wood", None, op), [E(24 + i * 14, 54, 7, 5, "white", lw=.9) for i in range(9)] if op else emblem("bolt", 80, 86, 1.7))), 160, 130)
    add("props", f"prop_kit_bag_{'open' if op else 'closed'}", (lambda op=op: (g.shadow(80, 122, 60, 5), LC([(52, 44), (58, 14), (102, 14), (108, 44)], "dwood", 5), S([(16, 44), (144, 44), (136, 120), (24, 120)], "sage"), S([(16, 44), (144, 44), (138, 56), (22, 56)], "dgreen", lw=1.1) if op else B(14, 36, 132, 18, "yellow", 5), emblem("star", 80, 88, 2))), 160, 130)
def bow(c): S(leaf(50, 50, 46, 34, -155), c); S(leaf(50, 50, 46, 34, -25), c); S(leaf(50, 52, 36, 14, 115), c); S(leaf(50, 52, 36, 14, 65), c); E(50, 50, 9, 9, dark(c, .12))
for c in ("red", "blue", "yellow", "purple", "green"): add("props", f"prop_bow_{c}", (lambda c=c: bow(c)))
for n, c in dict(pink="pink", mint="mint", butter="butter", sky="sky").items():
    add("props", f"prop_wrap_{n}", (lambda c=c: (S([(8, 20), (60, 44), (112, 20), (78, 122), (42, 122)], c), S([(8, 20), (60, 44), (50, 122), (42, 122)], light(c, .35), lw=1.2), [g.dot(a, b, 2.6, "white") for a, b in ((82, 52), (74, 74), (90, 40), (70, 96))])), 120, 130)
add("props", "prop_label_heart", lambda: (S([(10, 34), (26, 16), (92, 16), (92, 72), (26, 72), (10, 54)], "white"), E(24, 44, 4, 4, "coral", lw=1), S(heart(58, 44, 17), "coral")))
add("props", "prop_label_star", lambda: (S([(10, 34), (26, 16), (92, 16), (92, 72), (26, 72), (10, 54)], "white"), E(24, 44, 4, 4, "blue", lw=1), S(star(58, 45, 20), "yellow")))
add("props", "prop_label_smile", lambda: (S([(10, 34), (26, 16), (92, 16), (92, 72), (26, 72), (10, 54)], "white"), E(24, 44, 4, 4, "green", lw=1), E(58, 44, 19, 19, "butter"), face(58, 41, 1)))

# --- cake pieces, shared 200x170 registration ------------------------------------------------
def cbase(c, inner): g.shadow(100, 158, 90, 7); E(100, 146, 92, 14, "sky"); S([(28, 72)] + ell(100, 138, 72, 14, 0, 0, 180)[::-1] + [(172, 72)], c); L([(30, 106), (170, 106)], inner, 6); E(100, 72, 72, 17, light(c, .2))
for n, a in dict(vanilla=("butter", "coral"), cocoa=("brown", "cream"), berry=("pink", "rose")).items(): add("props", f"prop_cake_base_{n}", (lambda a=a: cbase(*a)), 200, 170)
for n, c in dict(pink="#F9B9CB", white="white", cocoa="choc", mint="mint", lemon="#FFE27A").items():
    add("props", f"prop_cake_icing_{n}", (lambda c=c: S(curve([(26, 72), (40, 58), (72, 53), (100, 52), (130, 53), (160, 58), (174, 72), (170, 96), (160, 84), (150, 104), (138, 88), (124, 110), (110, 90), (96, 108), (84, 90), (70, 106), (58, 88), (46, 102), (38, 86), (30, 96)]), c)), 200, 170)
T = "topping"
add("props", "prop_topping_strawberry", lambda: (strawberry(),)); add("props", "prop_topping_cherry", lambda: (E(50, 60, 26, 25, "red"), LC([(50, 38), (56, 20), (68, 12)], "dgreen", 3.5), shine(38, 50, 9)))
add("props", "prop_topping_star", lambda: S(star(50, 52, 40), "yellow")); add("props", "prop_topping_flower", lambda: emblem("flower", 50, 50, 4)); add("props", "prop_topping_heart", lambda: S(heart(50, 50, 36), "coral"))
add("props", "prop_topping_blueberry", lambda: (E(50, 54, 30, 29, "blue"), S(star(50, 40, 11), "navy", lw=1))); add("props", "prop_topping_choc", lambda: (B(18, 34, 64, 40, "choc", 6), L([(50, 36), (50, 72)], "brown", 3)))
add("props", "prop_topping_candle", lambda: (B(40, 34, 20, 58, "sky", 3), [L([(41, y + 8), (59, y)], "coral", 4) for y in (44, 60, 76)], L([(50, 34), (50, 26)], w=2.4), C([(50, 2), (60, 16), (50, 27), (40, 16)], "orange")))

# --- mess and sparkle -----------------------------------------------------------------------------
add("props", "prop_spill_mud", lambda: C([(10, 52), (26, 34), (46, 40), (62, 26), (84, 40), (90, 60), (70, 72), (50, 66), (28, 76)], "brown")); add("props", "prop_spill_juice", lambda: (C([(12, 56), (30, 36), (54, 42), (74, 32), (90, 54), (66, 72), (38, 68)], "orange"), E(82, 78, 5, 4, "orange")))
add("props", "prop_spill_jam", lambda: (C([(14, 50), (34, 34), (58, 38), (80, 34), (86, 58), (60, 74), (30, 68)], "rose"), E(20, 76, 5, 4, "rose"))); add("props", "prop_spill_leaves", lambda: [S(leaf(a, b, 28, 14, r), c) for a, b, r, c in ((14, 44, -20, "orange"), (44, 34, 30, "yellow"), (34, 66, 10, "coral"), (62, 62, -30, "sage"))])
add("props", "prop_sparkle", lambda: [S(star(a, b, r, 4, .3), "yellow", lw=1.2) for a, b, r in ((40, 46, 32), (76, 26, 15), (74, 76, 17))])

# --- money -------------------------------------------------------------------------------------------
for v, c, rr in ((1, "wood", 28), (2, "silver", 32), (5, "gold", 37)): add("props", f"prop_coin_{v}", (lambda c=c, rr=rr: (g.shadow(50, 54 + rr, rr * .8, 4), E(50, 50, rr, rr, c), E(50, 50, rr * .76, rr * .76, light(c, .25), lw=1.2))))
for v, c in ((10, "sage"), (20, "sky"), (50, "pink")): add("props", f"prop_note_{v}", (lambda c=c: (B(4, 8, 132, 60, c, 4), B(11, 15, 118, 46, light(c, .35), 3, lw=1.1), E(70, 38, 18, 18, light(c, .6), lw=1.1), emblem("star", 24, 38, .7), emblem("star", 116, 38, .7))), 140, 76)
add("props", "prop_bank_card", lambda: (B(4, 8, 132, 78, "purple", 9), B(4, 22, 132, 14, "black", 0, lw=1), B(16, 46, 22, 16, "gold", 3), L([(16, 74), (76, 74)], "white", 3), S(heart(114, 64, 11), "pink")), 140, 94)
add("props", "prop_pay_phone", phone); add("props", "prop_receipt", lambda: (S([(20, 6), (80, 6), (80, 88), (74, 94), (68, 88), (62, 94), (56, 88), (50, 94), (44, 88), (38, 94), (32, 88), (26, 94), (20, 88)], "white"), S(heart(50, 20, 8), "coral", lw=1), [L([(28, y), (72, y)], "dgrey", 1.6) for y in (36, 46, 56)], L([(28, 70), (72, 70)], w=3)))
add("props", "prop_shopping_list", lambda: (S([(14, 8), (86, 8), (86, 94), (14, 94)], "butter"), [L([(38, y), (76, y)], "dgrey", 2) for y in (32, 50, 68)], [B(22, y - 6, 11, 11, "white", 2, lw=1.2) for y in (32, 50, 68)], L([(24, 30), (27, 34), (34, 24)], "green", 3), B(36, 2, 28, 12, "coral", 4)))
add("props", "prop_delivery_truck", lambda: (g.shadow(110, 126, 100, 6), B(8, 26, 128, 82, "yellow", 6), S(curve([(136, 48), (176, 48), (204, 78), (206, 108), (136, 108)]), "coral"), S([(148, 56), (172, 56), (188, 78), (148, 78)], "sky"), emblem("apple", 72, 64, 2.6), [(E(a, 110, 17, 17, "black"), E(a, 110, 8, 8, "silver")) for a in (44, 172)], E(204, 92, 4, 5, "butter", lw=1)), 220, 134, 2.2)

# --- decorations a player can place ------------------------------------------------------------------
D = lambda n, f, w=100, h=100: add("furniture", "decor_" + n, f, w, h)
D("plant_leafy", lambda: potted("green", "coral")); D("plant_cactus", cactus); D("plant_flowers", lambda: (bucket("sky"), [emblem("flower", a, b, 1.3) for a, b in ((30, 30), (50, 20), (70, 30), (42, 40), (62, 40))]))
D("plant_tree", lambda: (g.shadow(50, 146, 26, 4), L([(50, 60), (50, 118)], "brown", 7), E(50, 44, 34, 38, "green"), [E(a, b, 5, 5, "orange", lw=1) for a, b in ((36, 34), (62, 28), (54, 56), (32, 58), (70, 50))], S([(30, 114), (70, 114), (64, 146), (36, 146)], "yellow")), 100, 152)
def bunting(cs): LC([(4, 10), (100, 34), (196, 10)], "dwood", 2); [S([(12 + i * 22, 13 + 20 * math.sin((i + .5) / 8 * math.pi)), (30 + i * 22, 13 + 20 * math.sin((i + .9) / 8 * math.pi)), (21 + i * 22, 36 + 20 * math.sin((i + .7) / 8 * math.pi))], cs[i % len(cs)]) for i in range(8)]
D("banner_rainbow", lambda: bunting(("coral", "yellow", "green", "blue", "purple")), 200, 66); D("banner_sweet", lambda: bunting(("pink", "white", "lav")), 200, 66)
D("banner_lights", lambda: (LC([(4, 10), (100, 34), (196, 10)], "dgreen", 2.4), [E(16 + i * 21, 24 + 22 * math.sin((i + .5) / 9 * math.pi), 6, 8, ("yellow", "coral", "sky")[i % 3]) for i in range(9)]), 200, 66)
D("banner_stars", lambda: (LC([(4, 10), (100, 34), (196, 10)], "purple", 2), [S(star(20 + i * 23, 24 + 20 * math.sin((i + .5) / 8 * math.pi), 11), ("yellow", "white")[i % 2]) for i in range(8)]), 200, 66)
D("display_balloons", lambda: (balloon("coral", 30, 40, .8), balloon("yellow", 70, 36, .8), balloon("blue", 50, 28, .8)), 100, 100); D("display_bench", lambda: (g.shadow(80, 92, 70, 5), [L([(a, 62), (a, 90)], "dwood", 7) for a in (22, 138)], [B(8, y, 144, 12, c, 4) for y, c in ((18, "sky"), (34, "coral"), (54, "yellow"))]), 160, 98)
D("display_bear", teddy); D("display_lamp", lamp); D("display_clock", wallclock); D("display_rug", rug)
D("event_snowman", lambda: (g.shadow(50, 94, 28, 4), E(50, 72, 27, 23, "white"), E(50, 38, 20, 19, "white"), face(50, 38, .9), S([(50, 40), (66, 44), (50, 46)], "orange", lw=1), B(34, 10, 32, 14, "black", 2), L([(28, 24), (72, 24)], "black", 5), LC([(34, 56), (50, 60), (66, 56)], "red", 7)))
D("event_pumpkin", lambda: (pumpkin(), face(50, 58, 1.4))); D("event_beach", lambda: (E(50, 88, 42, 8, "tan"), L([(50, 30), (56, 88)], "wood", 5), S(curve([(8, 42), (24, 16), (50, 8), (76, 16), (92, 42), (50, 36)]), "coral"), E(26, 80, 9, 9, "yellow")))
D("event_blossom", lambda: (g.shadow(50, 94, 24, 4), LC([(50, 92), (48, 60), (38, 40)], "brown", 7), LC([(49, 62), (64, 44)], "brown", 5), [E(a, b, 13, 12, "pink") for a, b in ((34, 32), (54, 22), (70, 36), (24, 48), (50, 42))], [emblem("flower", a, b, .5) for a, b in ((34, 32), (54, 22), (70, 36))]))

# --- icons -----------------------------------------------------------------------------------------------
I = lambda n, f: add("icons", "icon_" + n, f, 100, 100, 1.6)
def arrow(rot, c="coral"): S(turn([(16, 40), (52, 40), (52, 18), (88, 50), (52, 82), (52, 60), (16, 60)], 50, 50, rot), c, lw=3)
def ring_ic(f, c="white"): E(50, 50, 42, 42, c, lw=2.6); f()
I("back", lambda: arrow(180)); I("next", lambda: arrow(0, "green")); I("up", lambda: arrow(-90, "green"))
I("home", lambda: (B(22, 46, 56, 44, "butter", 2, lw=2.4), S([(8, 50), (50, 12), (92, 50)], "coral", lw=2.6), B(42, 62, 16, 28, "dwood", 2, lw=2)))
I("world", lambda: (S([(8, 22), (36, 12), (64, 22), (92, 12), (92, 78), (64, 88), (36, 78), (8, 88)], "sage", lw=2.6), S([(36, 12), (64, 22), (64, 88), (36, 78)], "butter", lw=2), C([(50, 74), (34, 48), (40, 34), (50, 30), (60, 34), (66, 48)], "red", lw=2.2), E(50, 46, 6, 6, "white", lw=1.6)))
I("missions", lambda: (B(18, 14, 64, 78, "wood", 6, lw=2.6), B(26, 24, 48, 60, "white", 2, lw=1.8), B(36, 8, 28, 14, "silver", 4, lw=2), [(L([(32, y), (36, y + 5), (43, y - 5)], "green", 3), L([(50, y), (68, y)], "dgrey", 2.6)) for y in (38, 54, 70)]))
I("inventory", lambda: (B(10, 48, 40, 40, "wood", 2, lw=2.4), B(50, 48, 40, 40, "tan", 2, lw=2.4), B(30, 10, 40, 38, "yellow", 2, lw=2.4), [B(a, b, 10, 14, "white", 0, lw=1.4) for a, b in ((25, 48), (65, 48), (45, 10))]))
I("decor", lambda: (B(14, 14, 62, 24, "coral", 6, lw=2.6), LC([(76, 26), (88, 28), (86, 48), (52, 52), (50, 62)], "dgrey", 4), B(42, 60, 16, 32, "wood", 5, lw=2.4)))
I("collection", lambda: (S([(8, 20), (48, 28), (48, 88), (8, 78)], "purple", lw=2.6), S([(92, 20), (52, 28), (52, 88), (92, 78)], "lav", lw=2.6), S(star(50, 40, 20), "yellow", lw=2.2)))
I("settings", lambda: (S([(50 + (42 if i % 4 in (0, 1) else 32) * math.cos(i * math.pi / 16 + .1), 50 + (42 if i % 4 in (0, 1) else 32) * math.sin(i * math.pi / 16 + .1)) for i in range(32)], "sky", lw=2.6), E(50, 50, 14, 14, "white", lw=2.4)))
I("coin", lambda: (E(50, 50, 41, 41, "gold", lw=2.8), E(50, 50, 31, 31, "yellow", lw=1.8), S(heart(50, 51, 17), "orange", lw=1.8)))
I("star", lambda: S(star(50, 54, 46, 5, .5), "yellow", lw=3)); I("star_empty", lambda: S(star(50, 54, 46, 5, .5), "#EADFCB", lw=2.4, ink="grey"))
I("xp", lambda: ring_ic(lambda: S([(56, 14), (28, 54), (46, 54), (42, 86), (72, 44), (54, 44)], "yellow", lw=2.2), "blue")); I("token", lambda: (S(star(50, 50, 46, 10, .82), "purple", lw=2.6), S(star(50, 50, 22), "white", lw=1.8)))
I("lock", lambda: (LC([(30, 48), (30, 22), (50, 10), (70, 22), (70, 48)], "dgrey", 9), B(18, 44, 64, 46, "gold", 9, lw=2.8), E(50, 62, 7, 7, "choc", lw=1.4), L([(50, 64), (50, 76)], "choc", 5)))
I("check", lambda: ring_ic(lambda: L([(28, 52), (44, 68), (74, 32)], "white", 10), "green")); I("cross", lambda: ring_ic(lambda: (L([(32, 32), (68, 68)], "white", 9), L([(68, 32), (32, 68)], "white", 9)), "coral"))
I("plus", lambda: ring_ic(lambda: (L([(50, 28), (50, 72)], "white", 9), L([(28, 50), (72, 50)], "white", 9)), "green")); I("minus", lambda: ring_ic(lambda: L([(28, 50), (72, 50)], "white", 9), "orange"))
I("hint", bulb); I("pause", lambda: ring_ic(lambda: (B(32, 30, 12, 40, "coral", 3, lw=2), B(56, 30, 12, 40, "coral", 3, lw=2)))); I("play", lambda: ring_ic(lambda: S([(38, 28), (74, 50), (38, 72)], "white", lw=2.2), "green"))
I("retry", lambda: (LC([(76, 34), (54, 18), (26, 30), (20, 56), (36, 80), (62, 80), (78, 62)], "blue", 9), S([(62, 40), (90, 44), (84, 16)], "blue", lw=2)))
I("sound", lambda: (S([(10, 38), (28, 38), (52, 16), (52, 84), (28, 62), (10, 62)], "coral", lw=2.6), [LC([(62 + d, 34 - d * .6), (70 + d * 1.4, 50), (62 + d, 66 + d * .6)], "blue", 4) for d in (0, 12)])); I("music", lambda: (L([(36, 72), (36, 20), (78, 12), (78, 62)], "purple", 5), E(26, 74, 13, 10, "purple", -15, lw=2.4), E(68, 64, 13, 10, "purple", -15, lw=2.4)))
I("language", lambda: (B(8, 12, 56, 44, "sky", 8, lw=2.6), S([(20, 54), (20, 70), (36, 54)], "sky", lw=2), L([(24, 46), (36, 22), (48, 46)], w=3), L([(29, 38), (43, 38)], w=2.6), B(44, 46, 48, 38, "yellow", 8, lw=2.6), LC([(56, 66), (62, 58), (68, 66), (74, 74), (80, 66)], w=3)))
I("access", lambda: ring_ic(lambda: (E(50, 26, 7, 7, "white", lw=1.6), L([(28, 40), (72, 40)], "white", 6), L([(50, 40), (50, 58)], "white", 9), L([(50, 56), (38, 80)], "white", 6), L([(50, 56), (62, 80)], "white", 6)), "blue"))
I("save", lambda: (B(12, 12, 76, 76, "blue", 7, lw=2.6), B(30, 12, 40, 26, "silver", 2, lw=2), B(24, 50, 52, 38, "white", 3, lw=2), S(heart(50, 68, 12), "coral", lw=1.6))); I("parent", lambda: (E(38, 28, 15, 15, "peach", lw=2.4), C([(14, 88), (18, 54), (38, 46), (58, 54), (62, 88)], "teal", lw=2.4), E(72, 50, 11, 11, "tan", lw=2.2), C([(54, 90), (58, 70), (72, 64), (86, 70), (90, 90)], "yellow", lw=2.4)))
I("privacy", lambda: (C([(50, 8), (84, 20), (82, 56), (50, 92), (18, 56), (16, 20)], "green", lw=2.8), L([(34, 48), (46, 62), (68, 34)], "white", 8))); I("info", lambda: ring_ic(lambda: (g.dot(50, 28, 6, "white"), L([(50, 44), (50, 74)], "white", 9)), "sky"))
I("heart", lambda: S(heart(50, 50, 42), "coral", lw=2.8)); I("cart", lambda: (LC([(6, 18), (22, 18), (34, 62), (80, 62)], "dgrey", 5), S([(24, 28), (92, 28), (80, 58), (34, 58)], "coral", lw=2.6), E(42, 78, 8, 8, "black", lw=2), E(74, 78, 8, 8, "black", lw=2)))
I("scan", lambda: (B(6, 22, 88, 56, "white", 5, lw=2.6), [L([(16 + i * 8.4, 32), (16 + i * 8.4, 68)], w=(2, 4, 2, 5, 3)[i % 5]) for i in range(9)], L([(2, 50), (98, 50)], "red", 4))); I("cash", lambda: (B(4, 24, 92, 52, "sage", 5, lw=2.6), E(50, 50, 16, 16, "butter", lw=2)))
I("card", lambda: (B(6, 20, 88, 60, "purple", 8, lw=2.6), B(6, 32, 88, 12, "black", 0, lw=1.6), B(16, 56, 18, 12, "gold", 2, lw=1.6))); I("tap", lambda: (B(18, 14, 38, 74, "coral", 7, lw=2.6), B(24, 24, 26, 48, "sky", 2, lw=1.6), [LC([(66 + d, 34 - d * .5), (72 + d * 1.3, 50), (66 + d, 66 + d * .5)], "blue", 4.2) for d in (0, 12)]))
I("calendar", lambda: (B(12, 18, 76, 72, "white", 6, lw=2.6), B(12, 18, 76, 20, "coral", 5, lw=2.4), [L([(a, 10), (a, 26)], w=4) for a in (32, 68)], S(star(50, 64, 18), "yellow", lw=2))); I("trophy", lambda: (LC([(26, 24), (8, 26), (14, 48), (32, 50)], "gold", 5), LC([(74, 24), (92, 26), (86, 48), (68, 50)], "gold", 5), C([(24, 12), (50, 16), (76, 12), (70, 48), (50, 62), (30, 48)], "yellow", lw=2.8), L([(50, 62), (50, 78)], "gold", 8), B(28, 78, 44, 13, "wood", 3, lw=2.4), S(star(50, 36, 11), "white", lw=1.6)))
I("gift", lambda: gift("purple", "yellow")); I("staff", lambda: (E(50, 30, 18, 18, "peach", lw=2.6), C([(16, 92), (20, 60), (50, 50), (80, 60), (84, 92)], "green", lw=2.6), S(curve([(31, 26), (36, 10), (64, 10), (69, 26), (50, 18)]), "choc", lw=2), S(star(66, 74, 9), "yellow", lw=1.6)))
I("truck", lambda: (B(4, 30, 56, 42, "yellow", 4, lw=2.6), S([(60, 42), (80, 42), (96, 58), (96, 72), (60, 72)], "coral", lw=2.6), E(26, 76, 11, 11, "black", lw=2), E(78, 76, 11, 11, "black", lw=2))); I("clean", lambda: (broom(),))
I("upgrade", lambda: (S([(50, 6), (90, 46), (66, 46), (66, 70), (34, 70), (34, 46), (10, 46)], "green", lw=2.8), B(34, 78, 32, 12, "yellow", 3, lw=2.4))); I("expand", lambda: (B(26, 26, 48, 48, "sky", 4, lw=2.6), [S(turn([(50, 2), (62, 18), (38, 18)], 50, 50, a), "coral", lw=2) for a in (0, 90, 180, 270)]))
I("bag", lambda: paperbag()); I("help", lambda: ring_ic(lambda: (LC([(36, 36), (50, 24), (64, 36), (52, 50), (50, 60)], "white", 8), g.dot(50, 74, 5, "white")), "purple")); I("summary", lambda: (B(12, 12, 76, 76, "white", 5, lw=2.6), [B(a, b, 14, 78 - b, c, 2, lw=2) for a, b, c in ((22, 54, "coral"), (43, 38, "yellow"), (64, 24, "green"))]))
I("smile", lambda: (E(50, 50, 42, 42, "yellow", lw=2.8), face(50, 44, 2))); I("oops", lambda: (E(50, 50, 42, 42, "peach", lw=2.8), g.dot(36, 44, 4.4), g.dot(64, 44, 4.4), E(50, 66, 6, 7, "coral", lw=1.8))); I("event", lambda: (balloon("rose", 36, 34, .8), S(star(72, 40, 20), "yellow", lw=2.2)))
I("customers", lambda: ([(E(a, b, 13, 13, sk, lw=2.2), C([(a - 18, b + 46), (a - 14, b + 20), (a, b + 15), (a + 14, b + 20), (a + 18, b + 46)], c, lw=2.2)) for a, b, sk, c in ((28, 36, "#C48A60", "yellow"), (72, 36, "#FBD3B4", "teal"), (50, 28, "#E8B58E", "coral"))])); I("hand", lambda: C([(40, 92), (22, 66), (14, 50), (24, 46), (36, 58), (36, 14), (46, 8), (52, 16), (52, 42), (66, 42), (80, 50), (82, 70), (72, 92)], "peach", lw=3))
I("weigh", lambda: (E(50, 28, 38, 9, "silver", lw=2.4), S([(24, 40), (76, 40), (88, 88), (12, 88)], "green", lw=2.6), B(32, 50, 36, 20, "white", 4, lw=2))); I("shelf", lambda: (B(8, 10, 84, 82, "wood", 4, lw=2.6), B(16, 18, 68, 28, "cream", 1, lw=1.6), B(16, 54, 68, 30, "cream", 1, lw=1.6), [E(a, 38, 8, 8, c, lw=1.8) for a, c in ((28, "red"), (50, "orange"), (72, "green"))], [B(a, 64, 12, 20, c, 1, lw=1.8) for a, c in ((24, "sky"), (62, "purple"))]))
I("skip", lambda: (S([(12, 20), (46, 50), (12, 80)], "sky", lw=2.6), S([(48, 20), (82, 50), (48, 80)], "sky", lw=2.6), L([(88, 20), (88, 80)], "blue", 6)))

# --- badges and feedback --------------------------------------------------------------------------------
def medal(c, em): S([(30, 4), (48, 4), (56, 44), (40, 48)], "blue"); S([(70, 4), (52, 4), (44, 44), (60, 48)], "coral"); S(star(50, 62, 34, 12, .86), c); E(50, 62, 23, 23, light(c, .35), lw=1.2); emblem(em, 50, 62, 1.4)
for n, c, e in (("bronze", "wood", "leaf"), ("silver", "silver", "heart"), ("gold", "gold", "star")): add("ui", f"ui_badge_{n}", (lambda c=c, e=e: medal(c, e)))
add("ui", "ui_level_badge", lambda: (S(star(50, 50, 48, 8, .84), "coral", lw=2), E(50, 50, 31, 31, "butter", lw=1.8)))
add("ui", "ui_reward_ribbon", lambda: (S([(10, 24), (60, 30), (60, 66), (10, 60), (26, 42)], "red"), S([(390, 24), (340, 30), (340, 66), (390, 60), (374, 42)], "red"), S(curve([(44, 14), (200, 6), (356, 14), (356, 56), (200, 48), (44, 56)]), "coral")), 400, 72, 2)
add("ui", "ui_success", lambda: (S(star(60, 60, 54, 12, .78), "butter"), E(60, 60, 34, 34, "yellow"), face(60, 55, 1.6)), 120, 120); add("ui", "ui_try_again", lambda: (E(60, 60, 42, 42, "sky"), face(60, 55, 1.7), C([(96, 30), (103, 44), (96, 52), (89, 44)], "blue")), 120, 120)

# --- buildings for the district map and home ---------------------------------------------------------------
def building(wall, roof, em, extra=None, win="sky"):
    g.shadow(100, 176, 92, 7); B(20, 56, 160, 120, wall, 3); [L([(26 + (i * 37) % 130, 66 + i * 9), (40 + (i * 37) % 130, 66 + i * 9)], dark(wall), 1) for i in range(5)]
    B(12, 44, 176, 16, light(roof, .2), 4); E(100, 30, 27, 25, "white", lw=2); emblem(em, 100, 30, 1.9)
    [S([(14 + i * 21.5, 84), (18 + i * 20.5, 62), (38.5 + i * 20.5, 62), (35.5 + i * 21.5, 84)] + ell(24.7 + i * 21.5, 84, 10.7, 8, 0, 0, 180)[1:-1][::-1][::-1], roof if i % 2 == 0 else "white", lw=1.4) for i in range(8)]
    B(32, 100, 52, 46, win, 3); L([(58, 101), (58, 145)], "white", 2.6); B(28, 146, 60, 8, "wood", 2); B(108, 98, 46, 78, "wood", 4); B(115, 105, 32, 38, "#CFEAF4", 3); E(147, 142, 3, 3, "gold", lw=1)
    if extra: extra()
BL = {"grocery": ("cream", "green", "apple", lambda: [E(36 + i * 11, 142, 6, 6, c, lw=1.1) for i, c in enumerate(("red", "orange", "yellow", "sage"))]),
 "mini_mart": ("#DDF0F7", "blue", "bolt", lambda: B(160, 130, 16, 44, "red", 3)), "bakery": ("#FFE6CF", "coral", "cookie", lambda: [E(42 + i * 16, 140, 8, 6, "wood", lw=1.1) for i in range(3)]),
 "toy_store": ("#FFF0B8", "red", "rocket", lambda: (E(46, 136, 8, 8, "wood", lw=1), B(64, 128, 14, 14, "blue", 2, lw=1))), "bookstore": ("#EBD9C0", "navy", "star", lambda: [B(36 + i * 9, 118, 7, 26, c, 1, lw=1) for i, c in enumerate(("red", "green", "yellow", "purple", "teal"))]),
 "flower_gift": ("#FDE3EA", "pink", "flower", lambda: [emblem("flower", a, 160, .9) for a in (32, 52, 72, 92)]), "fashion": ("#EADFF5", "purple", "heart", lambda: S([(50, 112), (66, 112), (74, 144), (42, 144)], "rose", lw=1.2)),
 "pet_store": ("#E3F2D6", "orange", "paw", lambda: emblem("cat", 58, 130, 1.3)), "home_kitchen": ("#DDF0EC", "teal", "cup", lambda: B(46, 126, 24, 18, "yellow", 3, lw=1.1)), "electronics": ("#E2E6EE", "navy", "bolt", lambda: B(40, 116, 36, 24, "black", 3, lw=1.1))}
for n, a in BL.items(): add("illustrations", f"illustration_building_{n}", (lambda a=a: building(*a)), 200, 184, 2)
add("illustrations", "illustration_building_warehouse", lambda: (g.shadow(110, 156, 100, 6), S([(10, 60), (110, 14), (210, 60), (210, 156), (10, 156)], "#D8C2A8"), S([(2, 62), (110, 10), (218, 62), (210, 68), (110, 22), (10, 68)], "blue"), B(40, 82, 84, 74, "silver", 2), [L([(41, y), (123, y)], "dgrey", 1.5) for y in range(92, 154, 10)], B(146, 100, 34, 56, "wood", 3), B(150, 68, 26, 18, "sky", 2)), 220, 164, 2)
add("illustrations", "illustration_empty_box", lambda: (carton_box(1), emblem("star", 60, 14, .8)), 120, 112); add("illustrations", "illustration_loading_cart", lambda: (trolley(), [E(a, b, 15, 15, c) for a, b, c in ((70, 26, "red"), (100, 22, "orange"), (130, 26, "green"))]), 200, 150)


def one(k):
    w, h, sc, fn = R[k]; s = Sketch(w, h, sc, zlib.crc32(k.encode()) % 99999, lw=1.6); A.use(s); fn(); os.makedirs(os.path.dirname(f"{ART}/{k}"), exist_ok=True); s.save(f"{ART}/{k}")


if __name__ == "__main__":
    ks = list(R)
    with Pool(6) as p: p.map(one, ks, 4)
    print(len(ks), "props")
    if len(sys.argv) > 1:
        im = Image.new("RGB", (1600, (len(ks) + 13) // 14 * 114), "#FFF6E1")
        for i, k in enumerate(ks):
            a = Image.open(f"{ART}/{k}"); a.thumbnail((108, 108)); im.paste(a, (i % 14 * 114 + 3, i // 14 * 114 + 3), a)
        im.save(sys.argv[1] + "/props.png")
