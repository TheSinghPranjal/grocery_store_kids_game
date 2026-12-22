import os, sys, zlib
from multiprocessing import Pool
sys.path[:0] = [os.path.dirname(__file__), os.path.join(os.path.dirname(__file__), "../content")]
import product_art as A
from sketch import Sketch, Image
from catalogue import load, FOLDER
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/art/products")


def one(p):
    s = Sketch(100, 100, 2.4, zlib.crc32(p["id"].encode()) % 99999)
    A.use(s)
    try:
        eval(p["art"], A.__dict__)
    except Exception as e:
        return p["id"], repr(e)
    f = FOLDER[p["store"]]
    os.makedirs(f"{ROOT}/{f}", exist_ok=True)
    s.save(f"{ROOT}/{f}/product_{f}_{p['id']}.webp")
    return p["id"], None


if __name__ == "__main__":
    _, ps = load()
    with Pool(6) as pool:
        bad = [r for r in pool.map(one, ps, 8) if r[1]]
    print(len(ps), "drawn; errors:", bad)
    if len(sys.argv) > 1:
        cols = 16
        for part in range(0, len(ps), 96):
            sub = ps[part:part + 96]
            im = Image.new("RGB", (cols * 100, (len(sub) + cols - 1) // cols * 100), "#FFF6E1")
            for i, p in enumerate(sub):
                f = FOLDER[p["store"]]
                a = Image.open(f"{ROOT}/{f}/product_{f}_{p['id']}.webp").resize((96, 96))
                im.paste(a, (i % cols * 100 + 2, i // cols * 100 + 2), a)
            im.save(f"{sys.argv[1]}/sheet{part // 96}.png")
