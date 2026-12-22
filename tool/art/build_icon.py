"""App icons and launch images for Android and iOS, built from the game's own pictures."""
import json, os
from PIL import Image, ImageDraw
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
art = lambda p: Image.open(f"{ROOT}/assets/art/{p}").convert("RGBA")


def fit(im, w, h):
    im = im.crop(im.getbbox()); k = min(w / im.width, h / im.height); return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)


def paste(base, im, cx, bottom): base.alpha_composite(im, (round(cx - im.width / 2), round(bottom - im.height)))


def scene(scale=1.0):
    """Shop between sky and grass; scale shrinks it into Android's safe zone."""
    n = 1024; im = Image.new("RGBA", (n, n), "#BFE3F5"); d = ImageDraw.Draw(im)
    d.ellipse((-380, 640, n + 380, 1900), fill="#8CCB7E", outline="#4B3A30", width=12)
    tex = art("backgrounds/shared/background_shared_wall.webp").convert("L").resize((n, n)); grain = Image.merge("RGBA", (tex, tex, tex, Image.new("L", (n, n), 26))); im.alpha_composite(grain)
    shop = fit(art("illustrations/illustration_building_grocery.webp"), 800 * scale, 830 * scale)
    paste(im, shop, n / 2, n / 2 + 425 * scale)
    return im


full, safe = scene().convert("RGB"), scene(.72).convert("RGB")
res = f"{ROOT}/android/app/src/main/res"
for name, px in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
    os.makedirs(f"{res}/mipmap-{name}", exist_ok=True)
    full.resize((px, px), Image.LANCZOS).save(f"{res}/mipmap-{name}/ic_launcher.png")
    a = round(px * 108 / 48); safe.resize((a, a), Image.LANCZOS).save(f"{res}/mipmap-{name}/ic_launcher_art.png")
os.makedirs(f"{res}/mipmap-anydpi-v26", exist_ok=True)
open(f"{res}/mipmap-anydpi-v26/ic_launcher.xml", "w").write('<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n    <background android:drawable="@mipmap/ic_launcher_art" />\n    <foreground android:drawable="@android:color/transparent" />\n</adaptive-icon>\n')
ios = f"{ROOT}/ios/Runner/Assets.xcassets"
for e in json.load(open(f"{ios}/AppIcon.appiconset/Contents.json"))["images"]:
    if "filename" in e:
        px = round(float(e["size"].split("x")[0]) * int(e["scale"][0])); full.resize((px, px), Image.LANCZOS).save(f"{ios}/AppIcon.appiconset/{e['filename']}")
cart = fit(art("illustrations/illustration_loading_cart.webp"), 540, 420)
for k, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
    cart.resize((cart.width * k // 3, cart.height * k // 3), Image.LANCZOS).save(f"{ios}/LaunchImage.imageset/LaunchImage{suffix}.png")
for name, k in dict(mdpi=1, hdpi=1.5, xhdpi=2, xxhdpi=3).items():
    cart.resize((round(cart.width * k / 3), round(cart.height * k / 3)), Image.LANCZOS).save(f"{res}/mipmap-{name}/launch_image.png")
print("icons and launch images written")
