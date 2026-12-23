"""Makes the two typefaces of the interface from Averia Serif Libre and Caprasimo (both under the SIL Open Font License).
They are drawn a little smaller and narrower inside their box, so that a line of 18 is as tall and as wide as the layout expects.
Run: python3 tools/make_fonts.py <folder with the two original .woff2 files>"""
import sys, os
from fontTools.ttLib import TTFont
SRC = sys.argv[1]; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../assets/fonts/")
def make(src, out, name, sy, sx, up=0.0):
    f = TTFont(os.path.join(SRC, src)); g = f["glyf"]; k = sx / sy
    for n in f.getGlyphOrder():
        q = g[n]
        if q.isComposite():
            for c in q.components: c.x = round(c.x * k)
        elif q.numberOfContours > 0:
            q.coordinates.scale((k, 1.0)); q.coordinates.toInt()
        a, l = f["hmtx"][n]; f["hmtx"][n] = (round(a * k), round(l * k))
    for n in f.getGlyphOrder(): g[n].recalcBounds(g) if g[n].numberOfContours else None
    em = round(f["head"].unitsPerEm / sy); f["head"].unitsPerEm = em
    h, o = f["hhea"], f["OS/2"]
    h.ascent = o.sTypoAscender = o.usWinAscent = round(em * (0.778 + up)); h.descent = o.sTypoDescender = -round(em * (0.222 - up)); o.usWinDescent = round(em * (0.222 - up)); h.lineGap = o.sTypoLineGap = 0
    # The licence keeps the original names for the originals.
    for r in f["name"].names:
        if r.nameID in (1, 4, 16): r.string = name
        elif r.nameID == 6: r.string = name.replace(" ", "")
        elif r.nameID == 3: r.string = name + " 1"
    for t in ("DSIG", "hdmx", "VDMX", "LTSH", "fpgm", "prep", "cvt ", "gasp"):
        if t in f: del f[t]
    for n in f.getGlyphOrder():
        if hasattr(g[n], "program"): g[n].removeHinting()
    f.flavor = "woff2"; f.save(os.path.join(OUT, out)); print(out, os.path.getsize(os.path.join(OUT, out)))
make("averia-serif-libre-latin-700-normal.woff2", "hearth_text.woff2", "Hearth Text", 0.85, 0.80)
make("caprasimo-latin-400-normal.woff2", "hearth_title.woff2", "Hearth Title", 0.76, 0.75)
