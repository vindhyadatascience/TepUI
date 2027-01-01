#!/usr/bin/env python3
"""Makes Sources/TepGTK/SymbolIcons.swift: icons for the symbols that GNOME's icon theme has nothing fitting for.

They are outlines of the Fluent UI System Icons, whose fonts the Windows host has. Needs python3-fonttools and
glib-compile-resources (libglib2.0-dev-bin). Run it after adding a name below, or after a change of the fonts.
"""
import base64, os, re, subprocess, tempfile, textwrap

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

NAMES = """
ant antenna.radiowaves.left.and.right archivebox bag barcode banknote bicycle birthday.cake
books.vertical briefcase bubble.left.and.bubble.right building.2 building.columns bus car cart chart.bar chart.pie
chart.line.uptrend.xyaxis checklist chevron.left.forwardslash.chevron.right cpu creditcard crop cross.case cube
cup.and.saucer dial.medium ferry figure.fencing figure.run figure.walk flag flame fork.knife fuelpump gauge gift graduationcap
hammer hand.thumbsdown hand.thumbsup laptopcomputer lightbulb line.3.horizontal.decrease list.clipboard map megaphone
newspaper paintbrush paintpalette party.popper pin.slash point.topleft.down.to.point.bottomright.curvepath qrcode
rectangle.split.3x1 shippingbox sparkle sparkles square.stack.3d.up stethoscope stopwatch tablecells tag target
textformat thermometer.medium timer tram tray tray.full trophy waveform.path waveform.path.ecg wrench wrench.and.screwdriver
""".split()

# Of these GNOME has only the filled form, or a faint one.
OUTLINES = ["star"]

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../..")
FONTS = os.path.join(ROOT, "Sources/TepWinUI/WinUIHost/TepWinUI.Host/Assets/Fonts")
FOLDER = "/com/tepui/icons/scalable/actions"

with open(os.path.join(ROOT, "Sources/TepCore/Symbols/SemanticSymbol.swift")) as file:
    entries = dict(re.findall(r'"([^"]+)",[^\n]*filled: (0x\w+)', file.read()))
icons = {}
for name in NAMES:
    if name not in entries:
        print("no symbol", name)
        continue
    code = int(entries[name], 16)
    icons[f"tepui-{code:x}-symbolic"] = code

with open(os.path.join(ROOT, "Sources/TepCore/Symbols/SemanticSymbol.swift")) as file:
    outlines = dict(re.findall(r'"([^"]+)",[^\n]*fluent: (0x\w+)', file.read()))
outlined = {f"tepui-{int(outlines[name], 16):x}-symbolic": int(outlines[name], 16) for name in OUTLINES}

# The filled ones are as heavy as GNOME's icons. Theirs have less room around them, too.
filled_font = TTFont(os.path.join(FONTS, "FluentSystemIcons-Filled.ttf"))
outline_font = TTFont(os.path.join(FONTS, "FluentSystemIcons-Regular.ttf"))
SIZE = 18
with tempfile.TemporaryDirectory() as folder:
    for icon, code in (icons | outlined).items():
        font = outline_font if icon in outlined else filled_font
        scale = SIZE / font["head"].unitsPerEm
        glyphs, name = font.getGlyphSet(), font.getBestCmap()[code]
        pen = SVGPathPen(glyphs, lambda value: f"{value:.2f}".rstrip("0").rstrip("."))
        glyphs[name].draw(TransformPen(pen, (scale, 0, 0, -scale, (16 - SIZE) / 2, (16 - SIZE) / 2 + scale * font["hhea"].ascent)))
        with open(os.path.join(folder, icon + ".svg"), "w") as file:
            file.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><path d="{pen.getCommands()}"/></svg>')
    with open(os.path.join(folder, "icons.xml"), "w") as file:
        listed = "".join(f"<file>{icon}.svg</file>" for icon in sorted(icons | outlined))
        file.write(f'<gresources><gresource prefix="{FOLDER}">{listed}</gresource></gresources>')
    subprocess.run(["glib-compile-resources", "icons.xml", "--target=icons.gresource"], cwd=folder, check=True)
    # Compressed as a whole, which is half the size of compressed files.
    with open(os.path.join(folder, "icons.gresource"), "rb") as file:
        data = subprocess.run(["gzip", "-9n"], input=file.read(), capture_output=True, check=True).stdout

with open(os.path.join(FONTS, "FluentSystemIcons-LICENSE.txt")) as file:
    license = "".join(f"// {line}".rstrip() + "\n" for line in file.read().strip().splitlines())
lines = "\n".join("    " + line for line in textwrap.wrap(base64.b64encode(data).decode(), 160))
with open(os.path.join(ROOT, "Sources/TepGTK/SymbolIcons.swift"), "w") as file:
    file.write(f'''// Made by Tools/symbols/linux_icons.py. Outlines of the Fluent UI System Icons:
//
{license}
/// Icons for the symbols that GNOME's icon theme has nothing fitting for: a GResource, compressed with gzip.
let symbolIcons = """
{lines}
    """
''')
print(len(icons | outlined), "icons,", len(data), "bytes")
