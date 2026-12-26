"""Builds the bundled fonts of Shudian from the Google Fonts sources.

Downloads the variable fonts (SIL Open Font License) into tool/.cache,
pins them to static weights with fontTools' instancer and keeps only the
Latin characters, so the app carries small files and works offline.

It also writes a subset of Noto Serif SC with only the characters of the
splash screen (书店).

    python -m pip install --user fonttools
    python tool/assets/build_fonts.py
"""

from __future__ import annotations

import pathlib
import urllib.request

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parents[2]
CACHE = ROOT / "tool" / ".cache"
OUT = ROOT / "assets" / "fonts"
BASE = "https://raw.githubusercontent.com/google/fonts/main/ofl"

# Latin, Latin-1, Latin Extended-A, general punctuation, currency,
# arrows and the few symbols the interface uses.
LATIN = (
    "U+0000-024F,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,"
    "U+20A0-20CF,U+2122,U+2190-2193,U+2212,U+2215,U+FEFF,U+FFFD"
)

# family file name, google/fonts directory, source file, fixed axes, weights
FAMILIES = [
    ("Fraunces", "fraunces", "Fraunces[SOFT,WONK,opsz,wght].ttf",
     {"opsz": 48, "SOFT": 50, "WONK": 0}, [400, 600]),
    ("DMSans", "dmsans", "DMSans[opsz,wght].ttf", {"opsz": 14}, [400, 600]),
    ("Lora", "lora", "Lora[wght].ttf", {}, [400, 600]),
    ("NunitoSans", "nunitosans", "NunitoSans[YTLC,opsz,wdth,wght].ttf",
     {"opsz": 12, "wdth": 100, "YTLC": 500}, [400, 600]),
    ("SpaceGrotesk", "spacegrotesk", "SpaceGrotesk[wght].ttf", {}, [400, 600]),
    ("IBMPlexSans", "ibmplexsans", "IBMPlexSans[wdth,wght].ttf",
     {"wdth": 100}, [400, 600]),
]

WEIGHT_NAMES = {400: "Regular", 600: "SemiBold", 700: "Bold"}

NOTO_SC = ("notoserifsc", "NotoSerifSC[wght].ttf")
SPLASH_TEXT = "书店"


def fetch(directory: str, name: str) -> pathlib.Path:
    target = CACHE / directory / name
    if not target.exists():
        target.parent.mkdir(parents=True, exist_ok=True)
        url = f"{BASE}/{directory}/{urllib.request.quote(name)}"
        print(f"download {url}")
        urllib.request.urlretrieve(url, target)
    licence = CACHE / directory / "OFL.txt"
    if not licence.exists():
        urllib.request.urlretrieve(f"{BASE}/{directory}/OFL.txt", licence)
    return target


def copy_licence(directory: str) -> None:
    target = OUT / "licenses" / f"{directory}-OFL.txt"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes((CACHE / directory / "OFL.txt").read_bytes())


def subset_font(font: TTFont, *, unicodes=None, text=None) -> None:
    options = subset.Options()
    options.layout_features = ["kern", "liga", "calt", "ccmp", "locl", "mark", "mkmk"]
    options.name_IDs = ["*"]
    options.notdef_outline = True
    options.hinting = False
    sub = subset.Subsetter(options)
    sub.populate(unicodes=unicodes or [], text=text or "")
    sub.subset(font)


def parse_ranges(spec: str) -> list[int]:
    codes: list[int] = []
    for part in spec.split(","):
        part = part.strip().removeprefix("U+")
        if "-" in part:
            start, end = part.split("-")
            codes.extend(range(int(start, 16), int(end, 16) + 1))
        else:
            codes.append(int(part, 16))
    return codes


def build_static(src: pathlib.Path, axes: dict, weight: int) -> TTFont:
    font = TTFont(src)
    pinned = dict(axes, wght=weight)
    return instancer.instantiateVariableFont(font, pinned, updateFontNames=False)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    latin = parse_ranges(LATIN)
    for family, directory, name, axes, weights in FAMILIES:
        src = fetch(directory, name)
        copy_licence(directory)
        for weight in weights:
            font = build_static(src, axes, weight)
            subset_font(font, unicodes=latin)
            target = OUT / f"{family}-{WEIGHT_NAMES[weight]}.ttf"
            font.save(target)
            print(f"{target.relative_to(ROOT)}: {target.stat().st_size // 1024} KB")

    directory, name = NOTO_SC
    src = fetch(directory, name)
    copy_licence(directory)
    font = build_static(src, {}, 600)
    subset_font(font, text=SPLASH_TEXT)
    target = OUT / "NotoSerifSC-Splash.ttf"
    font.save(target)
    print(f"{target.relative_to(ROOT)}: {target.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
