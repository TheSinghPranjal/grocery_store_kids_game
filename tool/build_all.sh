#!/bin/sh
# Rebuilds every image, sound, content file and the asset bible. Needs python3 with numpy + pillow, and ffmpeg.
set -e
cd "$(dirname "$0")"
python3 art/build_products.py & python3 art/build_props.py & wait
python3 art/build_characters.py & python3 art/build_backgrounds.py & wait
python3 audio/build_audio.py
python3 content/build_content.py
python3 assets/build_asset_bible.py
python3 art/build_icon.py
