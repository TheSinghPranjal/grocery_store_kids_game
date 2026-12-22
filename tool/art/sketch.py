"""Hand-drawn sketch renderer: bold pencil lines over bright crayon fills.

All artwork is made with this one module so every image shares the same paper
grain, pencil weight, light direction (top-left) and palette. Coordinates are
design units; `scale` turns them into pixels.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

INK = "#3E2618"
BOLD = 1.22   # outline weight
VIVID = 1.22  # colour strength of the finished picture
PAL = {
    "ink": INK, "cream": "#FFF6E1", "paper": "#FFFBF0", "white": "#FFFDF7",
    "coral": "#F4634C", "red": "#E5352F", "peach": "#FFAE73", "orange": "#FF8F1F",
    "yellow": "#FFCE2E", "butter": "#FFE684", "sage": "#9AD267", "green": "#4DB33D",
    "dgreen": "#2F8A35", "mint": "#93E3C0", "teal": "#22B5B5", "sky": "#8AD4F7",
    "blue": "#3D9BE0", "navy": "#2F62AE", "lav": "#C09CEE", "purple": "#8A55CC",
    "pink": "#FF97B8", "rose": "#EE4F87", "wood": "#E09F52", "dwood": "#A8682F",
    "brown": "#8E5329", "choc": "#66391F", "tan": "#F2C888", "grey": "#C9C6BF",
    "dgrey": "#8D8A86", "black": "#55504E", "silver": "#DDE3E6", "gold": "#F8B820",
}


def rgb(c):
    c = PAL.get(c, c).lstrip("#")
    return np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255


def mix(a, b, t):
    v = rgb(a) * (1 - t) + rgb(b) * t
    return "#%02x%02x%02x" % tuple(int(round(x * 255)) for x in v)


def dark(c, t=.25):
    return mix(c, INK, t)


def light(c, t=.4):
    return mix(c, "white", t)


# --- shared textures -------------------------------------------------------
_N = 1024


def _noise(seed, radius):
    r = np.random.default_rng(seed)
    a = Image.fromarray((r.random((_N, _N)) * 255).astype(np.uint8))
    # wrap before blurring so the tile repeats without a seam
    big = Image.new("L", (_N * 2, _N * 2))
    for x in (0, _N):
        for y in (0, _N):
            big.paste(a, (x, y))
    b = np.asarray(big.filter(ImageFilter.GaussianBlur(radius)), np.float32)
    b = b[_N // 2:_N // 2 + _N, _N // 2:_N // 2 + _N]
    return np.clip((b - b.mean()) / (b.std() + 1e-6) / 2.5, -1, 1)


_tex = {}


def tex(name):
    if not _tex:
        _tex["wash"] = _noise(1, 22) * .7 + _noise(2, 7) * .3
        _tex["grain"] = _noise(3, .8)
        y, x = np.mgrid[0:_N, 0:_N].astype(np.float32)
        bend = _noise(5, 30) * 5
        lines = np.sin((x + y + bend) * 2 * math.pi / 8.0)
        _tex["hatch"] = np.clip(lines * 1.3 - .25 + _noise(4, 1.5) * .8, 0, 1)
    return _tex[name]


def crop(name, ox, oy, w, h):
    t = tex(name)
    return t[np.ix_((np.arange(h) + oy) % _N, (np.arange(w) + ox) % _N)]


# --- geometry --------------------------------------------------------------
def ell(cx, cy, rx, ry=None, rot=0, a0=0, a1=360):
    ry = rx if ry is None else ry
    n = max(14, int(abs(a1 - a0) / 9))
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    out = []
    for i in range(n if a1 - a0 == 360 else n + 1):
        t = math.radians(a0 + (a1 - a0) * i / n)
        x, y = rx * math.cos(t), ry * math.sin(t)
        out.append((cx + x * c - y * s, cy + x * s + y * c))
    return out


def box(x, y, w, h, r=0):
    if r <= 0:
        return [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]
    r = min(r, w / 2, h / 2)
    p = []
    for cx, cy, a in ((x + w - r, y + r, -90), (x + w - r, y + h - r, 0),
                      (x + r, y + h - r, 90), (x + r, y + r, 180)):
        p += ell(cx, cy, r, r, 0, a, a + 90)[::2] + [ell(cx, cy, r, r, 0, a, a + 90)[-1]]
    return p


def curve(pts, closed=True, n=9):
    """Catmull-Rom through the points."""
    m = len(pts)
    out = []
    for i in range(m if closed else m - 1):
        if closed:
            p0, p1, p2, p3 = (pts[(i + k) % m] for k in (-1, 0, 1, 2))
        else:
            p0, p1, p2, p3 = (pts[min(max(i + k, 0), m - 1)] for k in (-1, 0, 1, 2))
        for j in range(n):
            t = j / n
            out.append(tuple(
                .5 * (2 * p1[k] + (p2[k] - p0[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t * t
                      + (3 * p1[k] - p0[k] - 3 * p2[k] + p3[k]) * t ** 3) for k in (0, 1)))
    if not closed:
        out.append(pts[-1])
    return out


def star(cx, cy, r, k=5, inner=.48, rot=-90):
    return [(cx + (r if i % 2 == 0 else r * inner) * math.cos(math.radians(rot + 180 * i / k)),
             cy + (r if i % 2 == 0 else r * inner) * math.sin(math.radians(rot + 180 * i / k)))
            for i in range(2 * k)]


def heart(cx, cy, r):
    return [(cx + r * 16 * math.sin(t) ** 3 / 17,
             cy - r * (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 17)
            for t in (2 * math.pi * i / 34 for i in range(34))]


def leaf(x, y, length, width, rot):
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    p = curve([(0, 0), (length * .3, -width * .5), (length * .7, -width * .4), (length, 0),
               (length * .7, width * .4), (length * .3, width * .5)], n=5)
    return [(x + a * c - b * s, y + a * s + b * c) for a, b in p]


def turn(pts, cx, cy, deg, sx=1, sy=1):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return [(cx + ((x - cx) * sx) * c - ((y - cy) * sy) * s,
             cy + ((x - cx) * sx) * s + ((y - cy) * sy) * c) for x, y in pts]


def _resample(pts, step, closed):
    p = np.array(pts + ([pts[0]] if closed else []), np.float32)
    d = np.hypot(*(p[1:] - p[:-1]).T)
    s = np.concatenate([[0], np.cumsum(d)])
    if s[-1] < 1e-3:
        return p
    n = max(3, int(s[-1] / step))
    t = np.linspace(0, s[-1], n + 1)
    return np.stack([np.interp(t, s, p[:, 0]), np.interp(t, s, p[:, 1])], 1)


class Sketch:
    """A transparent canvas of w x h design units."""

    def __init__(self, w=100, h=100, scale=2.56, seed=0, lw=1.5, wobble=.45):
        self.w, self.h, self.s = w, h, scale
        self.W, self.H = int(round(w * scale)), int(round(h * scale))
        self.c = np.zeros((self.H, self.W, 3), np.float32)
        self.a = np.zeros((self.H, self.W), np.float32)
        self.rnd = random.Random(seed)
        self.np = np.random.default_rng(seed + 7)
        self.lw, self.wob = lw, wobble
        self.off = (0, 0)
        self.zoom = 1.0

    # draw a sub-picture somewhere else: with s.at(x, y, k): ...
    def at(self, x, y, k=1.0):
        s = self

        class _Ctx:
            def __enter__(self_):
                self_.old = (s.off, s.zoom)
                s.off = (s.off[0] + x * s.zoom, s.off[1] + y * s.zoom)
                s.zoom *= k

            def __exit__(self_, *e):
                s.off, s.zoom = self_.old
        return _Ctx()

    def _px(self, pts):
        k = self.s * self.zoom
        return [(self.off[0] * self.s + x * k, self.off[1] * self.s + y * k) for x, y in pts]

    def _wobble(self, pts, closed, amt):
        q = _resample(pts, 2.2 * self.s, closed)
        n = len(q)
        if n < 4:
            return q
        r = self.np.normal(size=(n, 2))
        k = np.array([1, 2, 3, 2, 1]) / 9
        for a in (0, 1):
            e = np.concatenate([r[-2:, a], r[:, a], r[:2, a]])
            r[:, a] = np.convolve(e, k, "valid")
        if closed:
            r[-1] = r[0]
        return q + r * amt * self.s * 1.6

    def _mask(self, draw, x0, y0, x1, y1, q=3):
        m = Image.new("L", ((x1 - x0) * q, (y1 - y0) * q))
        draw(ImageDraw.Draw(m), q)
        return np.asarray(m.resize((x1 - x0, y1 - y0), Image.BOX), np.float32) / 255

    def _bbox(self, p, pad):
        a = np.array(p)
        x0, y0 = np.floor(a.min(0) - pad).astype(int)
        x1, y1 = np.ceil(a.max(0) + pad).astype(int)
        x0, y0, x1, y1 = max(0, x0), max(0, y0), min(self.W, x1), min(self.H, y1)
        return (x0, y0, x1, y1) if x1 > x0 and y1 > y0 else None

    def _over(self, b, col, m):
        x0, y0, x1, y1 = b
        a, c = self.a[y0:y1, x0:x1], self.c[y0:y1, x0:x1]
        na = m + a * (1 - m)
        w = np.where(na > 1e-4, m / np.maximum(na, 1e-4), 0)[..., None]
        c[:] = col * w + c * (1 - w)
        a[:] = na

    def fill(self, pts, col, alpha=1.0, shade=.55, wob=None):
        p = self._wobble(self._px(pts), True, self.wob * .6 if wob is None else wob)
        b = self._bbox(p, 2)
        if not b:
            return
        x0, y0, x1, y1 = b
        w, h = x1 - x0, y1 - y0
        m = self._mask(lambda d, q: d.polygon([((x - x0) * q, (y - y0) * q) for x, y in p], fill=255), *b)
        ox, oy = self.rnd.randrange(_N), self.rnd.randrange(_N)
        base = rgb(col)
        v = 1 + .045 * crop("wash", ox, oy, w, h) + .045 * crop("grain", ox, oy, w, h)
        # soft light from the top-left, pencil hatching in the shadow side
        gx = (np.arange(w) / max(w, 1))[None, :]
        gy = (np.arange(h) / max(h, 1))[:, None]
        g = (gx * .45 + gy * .55).astype(np.float32)
        out = base * v[..., None]
        lift = np.clip(.5 - g, 0, .5)[..., None] * .5 * shade
        out = out + (1 - out) * lift
        sh = np.clip(g - .52, 0, 1) * shade
        sh = sh * (.55 + 1.25 * crop("hatch", ox, oy, w, h))
        # pigment gathers at the edge of a wash
        rad = max(1.2, min(self.s * 1.5, min(w, h) / 9))
        bl = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(rad)), np.float32) / 255
        sh = np.clip(sh + np.clip(m - bl, 0, 1) * .32, 0, .6)[..., None]
        out = out * (1 - sh) + (base * rgb(INK) * .55 + base * .38) * sh
        self._over(b, np.clip(out, 0, 1), m * alpha)

    def line(self, pts, col=INK, lw=None, closed=False, alpha=.92, wob=None, passes=2):
        lw = (self.lw if lw is None else lw) * BOLD * self.s * min(1, max(self.zoom, .55))
        px = self._px(pts)
        for k in range(passes):
            p = self._wobble(px, closed, (self.wob if wob is None else wob) * (1 if k == 0 else 1.25))
            b = self._bbox(p, lw + 2)
            if not b:
                return
            x0, y0, x1, y1 = b
            n = len(p)
            ph = self.rnd.random() * 6
            wd = lw * (1 if k == 0 else .5) * (1 + .28 * np.sin(np.arange(n) * .55 + ph))
            if not closed and n > 6:
                wd[0] *= .55
                wd[-1] *= .5

            def draw(d, q):
                for i in range(n - 1):
                    a, c = p[i], p[i + 1]
                    t = max(1, wd[i] * q)
                    d.line([((a[0] - x0) * q, (a[1] - y0) * q), ((c[0] - x0) * q, (c[1] - y0) * q)], fill=255, width=int(round(t)))
                    r = t / 2 - .5
                    if r > .8:
                        X, Y = (c[0] - x0) * q, (c[1] - y0) * q
                        d.ellipse([X - r, Y - r, X + r, Y + r], fill=255)
            m = self._mask(draw, *b)
            g = crop("grain", self.rnd.randrange(_N), self.rnd.randrange(_N), x1 - x0, y1 - y0)
            m = m * np.clip(.86 + .3 * g, .35, 1) * alpha * (1 if k == 0 else .55)
            self._over(b, np.broadcast_to(rgb(col), (y1 - y0, x1 - x0, 3)), m)

    def shape(self, pts, col=None, lw=None, ink=None, shade=.55, alpha=1.0):
        if col is not None:
            self.fill(pts, col, alpha, shade)
        if lw != 0:
            self.line(pts, ink or (mix(INK, col, .05) if col else INK), lw, True)

    def dot(self, x, y, r, col=INK, alpha=1.0):
        self.fill(ell(x, y, r), col, alpha, 0, wob=.05)

    def shadow(self, cx, cy, rx, ry, alpha=.2):
        for k in (1, .8, .6):
            self.fill(ell(cx, cy, rx * k, ry * k), "#8A6A50", alpha / 2.2, 0, wob=.1)

    def shine(self, x, y, h, col="white", w=2.4):
        self.line([(x, y), (x - .4, y + h)], col, w, alpha=.75, passes=1)

    def image(self):
        grey = self.c.mean(2, keepdims=True)
        out = np.dstack([grey + (self.c - grey) * VIVID, self.a])
        return Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8), "RGBA")

    def save(self, path):
        im = self.image()
        if path.endswith(".webp"):
            im.save(path, quality=88, method=4)
        else:
            im.save(path, optimize=False, compress_level=6)
        return im
