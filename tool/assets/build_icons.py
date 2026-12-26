"""Builds the two icon proposals of Shudian as SVG.

1. 书 (U+4E66): the outline of the character taken from Noto Serif SC (SIL Open Font
   License) with fontTools, so the strokes are the font's own, with a small
   bookmark in the accent colour.
2. Shelf: three spines and a fourth one leaning, in the accent colour.

Both use the 108 x 108 canvas of an Android adaptive icon. What matters is
kept inside the central 66 x 66 circle that every launcher mask shows.

    python tool/assets/build_fonts.py   # downloads Noto Serif SC into tool/.cache
    python tool/assets/build_icons.py
"""

from __future__ import annotations

import json
import math
import pathlib

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parents[2]
CACHE = ROOT / "tool" / ".cache"
OUT = ROOT / "assets" / "branding"

BACKGROUND = "#020106"
INK = "#F2EFEA"
ACCENT = "#FF2E8A"

CANVAS = 108
GLYPH = "\u4e66"  # 书
GLYPH_WEIGHT = 700
# Height of the character on the canvas. The safe circle is 66 wide.
GLYPH_SIZE = 44.0
# The character moves left to leave room for the bookmark on its right.
GLYPH_SHIFT = -4.0
SAFE_RADIUS = 33.0


def glyph_path() -> tuple[str, tuple[float, float, float, float]]:
    """SVG path of 书 in canvas units, and its bounds."""
    src = CACHE / "notoserifsc" / "NotoSerifSC[wght].ttf"
    font = instancer.instantiateVariableFont(TTFont(src), {"wght": GLYPH_WEIGHT})
    glyph_set = font.getGlyphSet()
    name = font.getBestCmap()[ord(GLYPH)]
    glyph = glyph_set[name]

    bounds = BoundsPen(glyph_set)
    glyph.draw(bounds)
    x_min, y_min, x_max, y_max = bounds.bounds
    scale = GLYPH_SIZE / max(x_max - x_min, y_max - y_min)
    width = (x_max - x_min) * scale
    height = (y_max - y_min) * scale
    dx = (CANVAS - width) / 2 - x_min * scale + GLYPH_SHIFT
    # Font units grow upwards; SVG grows downwards.
    dy = (CANVAS - height) / 2 + y_max * scale

    pen = SVGPathPen(glyph_set, ntos=lambda v: f"{v:.2f}".rstrip("0").rstrip("."))
    glyph.draw(TransformPen(pen, (scale, 0, 0, -scale, dx, dy)))
    left = (CANVAS - width) / 2 + GLYPH_SHIFT
    top = (CANVAS - height) / 2
    return pen.getCommands(), (left, top, left + width, top + height)


def bookmark(x: float, top: float, width: float, length: float) -> str:
    """A ribbon hanging from [top] with a notch at the bottom."""
    notch = width * 0.55
    return (
        f"M{x:.2f} {top:.2f}h{width:.2f}v{length:.2f}"
        f"l{-width / 2:.2f} {-notch:.2f}l{-width / 2:.2f} {notch:.2f}z"
    )


def svg(body: str, background: bool) -> str:
    bg = f'<rect width="{CANVAS}" height="{CANVAS}" fill="{BACKGROUND}"/>' if background else ""
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {CANVAS} {CANVAS}" '
        f'width="{CANVAS * 4}" height="{CANVAS * 4}">{bg}{body}</svg>\n'
    )


def shu_icon() -> dict[str, str]:
    path, (left, top, right, bottom) = glyph_path()
    # The ribbon hangs on the right of 书, just below its top, and stays
    # inside the safe circle.
    x, y, width, length = right + 1.0, top + 4.0, 6.0, 18.0
    ribbon = bookmark(x, y, width, length)
    for cx, cy in ((x, y), (x + width, y), (x + width, y + length)):
        distance = ((cx - CANVAS / 2) ** 2 + (cy - CANVAS / 2) ** 2) ** 0.5
        assert distance <= SAFE_RADIUS, f"bookmark outside the safe circle: {distance:.1f}"
    char = f'<path d="{path}" fill="{INK}"/>'
    mark = f'<path d="{ribbon}" fill="{ACCENT}"/>'
    return {
        "path": path,
        "ribbon": ribbon,
        "full": svg(char + mark, True),
        "foreground": svg(char + mark, False),
        "monochrome": svg(f'<path d="{path}" fill="#000"/><path d="{ribbon}" fill="#000"/>', False),
    }


def shelf_icon() -> dict[str, str]:
    # Three upright spines and a fourth one leaning on them, on a plank.
    base = 76.0
    spines = [  # x, width, height
        (31.0, 9.0, 36.0),
        (41.5, 11.0, 42.0),
        (54.0, 8.0, 32.0),
    ]
    rects = "".join(
        f'<rect x="{x}" y="{base - h}" width="{w}" height="{h}" rx="1.2" fill="{INK}"/>'
        for x, w, h in spines
    )
    # The fourth one leans left onto the top corner of the third one. It
    # rests on its left foot, so it pivots there: the left edge crosses the
    # height of the third spine (32) at its right side (62), minus a little
    # so the rounded corners touch.
    angle, height = 16, 38.0
    pivot = 62.0 + 32.0 * math.tan(math.radians(angle)) - 0.8
    leaning = (
        f'<rect x="{pivot:.2f}" y="{base - height}" width="9" height="{height}" rx="1.2" '
        f'fill="{ACCENT}" transform="rotate(-{angle} {pivot:.2f} {base})"/>'
    )
    plank = f'<rect x="27" y="{base + 1.5}" width="54" height="3.5" rx="1.2" fill="{INK}"/>'
    body = f'<g transform="translate(-2 0)">{rects}{leaning}{plank}</g>'
    mono = body.replace(INK, "#000").replace(ACCENT, "#000")
    return {
        "full": svg(body, True),
        "foreground": svg(body, False),
        "monochrome": svg(mono, False),
    }


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    shu = shu_icon()
    shelf = shelf_icon()
    for name, icon in (("shu", shu), ("shelf", shelf)):
        for variant in ("full", "foreground", "monochrome"):
            target = OUT / f"icon_{name}_{variant}.svg"
            target.write_text(icon[variant], encoding="utf-8")
            print(target.relative_to(ROOT))
    # The paths in canvas units, for the Android vector drawables.
    (OUT / "icon_shu_paths.json").write_text(
        json.dumps({"glyph": shu["path"], "ribbon": shu["ribbon"]}, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
