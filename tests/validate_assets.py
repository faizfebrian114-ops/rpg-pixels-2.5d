"""Run from project root with Python 3 and Pillow."""
from pathlib import Path
from PIL import Image

files = list(Path("assets/environment").glob("*/*.png"))
assert len(files) == 32
edges = {}
checks = 0
for path in files:
    image = Image.open(path)
    assert all(n % 32 == 0 for n in image.size), path
    if path.parent.name != "terrain":
        assert image.mode == "RGBA"
        assert set(image.getchannel("A").tobytes()) == {0, 255}, path
        continue
    names = path.stem.rstrip("12").split("_")
    size = 32 if len(names) == 1 else 128
    assert image.size == (size, size)
    for m in range((size // 32)**2):
        x, y = m % 4 * 32, m // 4 * 32
        corners = [names[(m >> bit) & 1] for bit in range(4)]
        for axis, a, b, box in [
            ("h",0,1,(x,y,x+32,y+1)), ("h",3,2,(x,y+31,x+32,y+32)),
            ("v",0,3,(x,y,x+1,y+32)), ("v",1,2,(x+31,y,x+32,y+32))
        ]:
            key = axis, corners[a], corners[b]
            pixels = image.crop(box).tobytes()
            assert edges.setdefault(key, pixels) == pixels, (path, m, key)
            checks += 1
print(len(files), "PNGs,", checks, "edges OK")
