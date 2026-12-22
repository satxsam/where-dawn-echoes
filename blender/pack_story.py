"""Pack the two character renders for Godot using the gameplay pivot format."""

from pathlib import Path
import json
from PIL import Image, ImageFilter

root = Path(__file__).resolve().parent
src = root / "renders" / "story"
out = root.parent / "art"
sheet = Image.new("RGBA", (4096, 4096))
layout = {}
x = y = row = 0
for name, count in [
    ("red", 24),
    ("sea", 24),
    ("listen", 15),
    ("spirit", 16),
    ("perch", 10),
]:
    px, py = json.loads((src / (name + ".json")).read_text())
    frames = []
    for n in range(count):
        tile = Image.open(src / f"{name}-{n:02}.png").convert("RGBA")
        l, t, r, b = tile.getbbox()
        assert l > 3 and t > 3 and r < tile.width - 3 and b < tile.height - 3, (
            name,
            n,
            l,
            t,
            r,
            b,
        )
        tile = tile.crop((l - 4, t - 4, r + 4, b + 4))
        w, h = tile.size
        if x + w > sheet.width:
            x = 0
            y += row + 3
            row = 0
        assert y + h <= sheet.height
        ink = Image.new("RGBA", tile.size, (15, 15, 34))
        ink.putalpha(tile.getchannel("A").filter(ImageFilter.MaxFilter(5)))
        ink.alpha_composite(tile)
        sheet.paste(ink, (x, y))
        frames.append([x, y, w, h, l - 4 - px, t - 4 - py])
        x += w + 3
        row = max(row, h)
    layout[name] = frames
sheet.crop((0, 0, 4096, y + row)).save(out / "story.webp", quality=94, method=5)
(out / "story.json").write_text(json.dumps(layout, indent=1) + "\n")
print("Story atlas", y + row)
