#!/usr/bin/env python3
"""Write the element list, the names and the icons of the 0.2 chemistry into the mod.

usage: tools/generate.py [icons-sheet.png]   Needs Pillow. The tables are in elements.py and materials.py.
"""
import colorsys, math, os, random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from elements import ELEMENTS, COLOURS, family, position
from materials import MATERIALS, DECAY

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "refractorio")
ICONS = os.path.join(ROOT, "graphics", "icons")
# Items that 0.1 already had, with their own icons.
OLD = {"aluminium-plate", "silicon", "magnesium", "gallium", "silver", "gold", "lead-plate"}
FONT = "/usr/share/fonts/truetype/crosextra/Carlito-Bold.ttf"
if not os.path.exists(FONT):
    import subprocess
    FONT = subprocess.run(["fc-match", "-f", "%{file}", "Carlito:bold"], capture_output=True, text=True).stdout

# Real colours where the element has a clear one; the rest take a grey tinted by their family.
REAL = dict(hydrogen=(220, 236, 255), helium=(255, 214, 170), nitrogen=(120, 150, 255), oxygen=(150, 200, 255), chlorine=(190, 220, 90), neon=(255, 110, 70),
            argon=(190, 120, 255), krypton=(220, 240, 220), xenon=(110, 150, 255), phosphorus=(196, 70, 50), bromine=(150, 52, 30), iodine=(84, 58, 120),
            boron=(74, 64, 60), titanium=(180, 176, 190), chromium=(200, 214, 226), cobalt=(92, 116, 178), nickel=(206, 198, 168), zinc=(170, 186, 200),
            calcium=(224, 220, 206), sodium=(222, 220, 212), potassium=(206, 206, 220), manganese=(150, 138, 140), vanadium=(140, 160, 176),
            caesium=(226, 204, 120), bismuth=(206, 150, 178), mercury=(214, 220, 228), osmium=(136, 160, 200), tantalum=(130, 134, 160),
            niobium=(130, 140, 190), zirconium=(196, 196, 186), hafnium=(180, 184, 178), thorium=(120, 128, 116), plutonium=(150, 148, 122),
            radium=(150, 230, 160), radon=(140, 210, 120), polonium=(120, 200, 220), actinium=(130, 190, 240), protactinium=(190, 190, 150),
            platinum=(218, 216, 208), neodymium=(190, 150, 200), arsenic=(116, 118, 112), selenium=(140, 60, 56), tin_plate=(196, 198, 192))

def shade(c, f): return tuple(max(0, min(255, int(v * f))) for v in c)
def new():
    image = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    return image, ImageDraw.Draw(image)
def rock(d, cx, cy, r, c, rng):
    n = rng.randint(7, 9); start = rng.random() * 6.28
    points = [(cx + math.cos(start + i * 6.283 / n) * r * rng.uniform(.82, 1.08), cy + math.sin(start + i * 6.283 / n) * r * rng.uniform(.72, .98)) for i in range(n)]
    d.polygon(points, fill=shade(c, .35))
    top = (cx - r * .18, cy - r * .25)
    for i in range(n):
        p, q = points[i], points[(i + 1) % n]
        light = .78 - .5 * (((p[0] + q[0]) / 2 - cx) * .6 + ((p[1] + q[1]) / 2 - cy) * .8) / r
        p, q = [(cx + (x - cx) * .93, cy + (y - cy) * .93) for x, y in (p, q)]
        d.polygon([p, q, top], fill=shade(c, light * rng.uniform(.92, 1.08)))
def ore(d, c, rng):
    rock(d, 88, 92, 62, c, rng); rock(d, 172, 112, 58, shade(c, .92), rng); rock(d, 118, 172, 64, shade(c, 1.06), rng)
def gravel(d, c, rng):
    spots = sorted([(128 + rng.gauss(0, 48), 140 + rng.gauss(0, 38)) for _ in range(34)], key=lambda p: p[1])
    for x, y in spots: rock(d, min(226, max(30, x)), min(226, max(40, y)), rng.uniform(17, 26), shade(c, rng.uniform(.85, 1.12)), rng)
def powder(d, c, rng):
    d.polygon([(22, 205), (60, 140), (105, 82), (130, 66), (158, 84), (200, 146), (236, 205), (190, 224), (70, 224)], fill=shade(c, .7))
    d.polygon([(22, 205), (60, 140), (105, 82), (130, 66), (140, 150), (110, 224), (70, 224)], fill=c)
    for _ in range(420):
        x = rng.uniform(30, 228); y = rng.uniform(max(72, 205 - (1 - abs(x - 130) / 108) * 130), 220); r = rng.uniform(2, 4.5)
        d.ellipse([x - r, y - r, x + r, y + r], fill=shade(c, rng.uniform(.65, 1.2)))
def ingot(d, c, rng):
    for ox, oy in ((20, -52), (-34, 14), (48, 30)):
        x, y = 128 + ox, 128 + oy
        d.polygon([(x - 62, y + 24), (x - 44, y - 22), (x + 48, y - 22), (x + 66, y + 24)], fill=shade(c, .85))
        d.polygon([(x - 44, y - 22), (x - 28, y - 38), (x + 36, y - 38), (x + 48, y - 22)], fill=shade(c, 1.28))
        d.polygon([(x - 62, y + 24), (x + 66, y + 24), (x + 62, y + 36), (x - 56, y + 36)], fill=shade(c, .5))
def vial(d, c, rng):
    d.rounded_rectangle([74, 40, 182, 226], 26, fill=(60, 64, 72)); d.rounded_rectangle([84, 50, 172, 216], 20, fill=(176, 188, 200))
    d.rounded_rectangle([84, 112, 172, 216], 20, fill=c); d.rectangle([84, 108, 172, 128], fill=shade(c, 1.25))
    d.rounded_rectangle([88, 20, 168, 56], 8, fill=(92, 96, 104)); d.rectangle([96, 66, 108, 204], fill=(236, 242, 248))
def ring(d, c, rng):
    d.ellipse([28, 34, 228, 234], fill=shade(c, .5)); d.ellipse([28, 24, 228, 224], fill=c); d.ellipse([58, 54, 198, 194], fill=shade(c, .6))
    for i in range(9):
        x, y = 128 + math.cos(i * .698) * 56, 124 + math.sin(i * .698) * 56
        d.ellipse([x - 16, y - 16, x + 16, y + 16], fill=(214, 220, 226))
    d.ellipse([90, 86, 166, 162], fill=shade(c, 1.1)); d.ellipse([102, 98, 154, 150], fill=(0, 0, 0, 0))
def drop(d, c, rng):
    d.polygon([(128, 18), (186, 124), (70, 124)], fill=shade(c, .75)); d.ellipse([58, 84, 198, 232], fill=shade(c, .75))
    d.polygon([(128, 34), (174, 128), (82, 128)], fill=c); d.ellipse([68, 92, 188, 222], fill=c); d.ellipse([88, 130, 118, 184], fill=shade(c, 1.35))
def gas(d, c, rng):
    for x, y, r in ((92, 150, 60), (164, 148, 62), (128, 98, 60), (74, 108, 40), (186, 102, 38)): d.ellipse([x - r, y - r, x + r, y + r], fill=shade(c, .72))
    for x, y, r in ((92, 144, 52), (164, 142, 54), (128, 92, 52), (74, 102, 33), (186, 96, 31)): d.ellipse([x - r, y - r, x + r, y + r], fill=c)
    d.ellipse([104, 62, 140, 92], fill=shade(c, 1.3))
STYLES = dict(ore=ore, gravel=gravel, powder=powder, ingot=ingot, vial=vial, ring=ring, drop=drop, gas=gas)

def label(image, text):
    d = ImageDraw.Draw(image); font = ImageFont.truetype(FONT, 104)
    box = d.textbbox((0, 0), text, font=font)
    d.text((250 - box[2], 252 - box[3]), text, font=font, fill=(255, 255, 255), stroke_width=9, stroke_fill=(24, 26, 32))
def save(image, name):
    soft = image.getchannel("A").filter(ImageFilter.GaussianBlur(5)).point(lambda v: int(v * .55))
    under = Image.new("RGBA", image.size, (0, 0, 0, 0)); under.paste((0, 0, 0, 255), (6, 8), soft); under.alpha_composite(image)
    under.resize((64, 64), Image.LANCZOS).save(os.path.join(ICONS, name + ".png"))
def draw(name, style, colour, text=None):
    image, d = new(); STYLES[style](d, colour, random.Random(name))
    if text: label(image, text)
    save(image, name)

def colour_of(e):
    if e["key"] in REAL: return REAL[e["key"]]
    base, rng = COLOURS[family(e["z"])], random.Random(e["name"])
    h, _, s = colorsys.rgb_to_hls(*[v / 255 for v in base])
    return tuple(int(v * 255) for v in colorsys.hls_to_rgb((h + rng.uniform(-.04, .04)) % 1, rng.uniform(.58, .74), s * .55))
def style_of(e):
    if e["fluid"]: return "gas"
    if e["key"] in ("bromine", "iodine", "mercury", "radon", "phosphorus", "caesium", "rubidium", "polonium", "einsteinium"): return "vial"
    if e["key"] in ("arsenic", "selenium", "boron", "tellurium", "antimony", "germanium"): return "ore"
    return "ingot"

items, names, texts = [], [], []
HEADS = {"noble": "Noble gases", "nonmetal": "Non-metals", "alkali": "Alkali metals", "earth": "Alkaline earths", "lanthanide": "Rare earths",
         "actinide": "Actinides", "metalloid": "Metalloids", "post": "Other metals", "transition": "Transition metals"}
for e in ELEMENTS:
    e["row"], e["column"] = position(e["z"]); e["family"] = family(e["z"])
    if not e["proto"].startswith("ds-"): continue
    short = e["proto"][3:]
    if short not in OLD:
        draw(short, style_of(e), colour_of(e), e["sym"])
        items.append(dict(name=e["proto"], kind="fluid" if e["fluid"] else "item", subgroup="ds-element-" + e["family"], order="%03d" % e["z"], colour=colour_of(e), gas=e["fluid"]))
        shown = {"ds-tin-plate": "Tin plate"}.get(e["proto"], e["name"])
        names.append((e["fluid"], e["proto"], shown))
        texts.append((e["fluid"], e["proto"], f'Element {e["z"]}, {e["sym"]}. {e["job"]}.'))
SUBGROUP = dict(mineral="ds-minerals", crushed="ds-crushed", stage="ds-refined", mix="ds-mixes", part="ds-parts", fluid="ds-mixes")
for index, m in enumerate(MATERIALS):
    draw(m["name"], m["style"], m["colour"])
    fluid = m["group"] == "fluid"
    items.append(dict(name="ds-" + m["name"], kind="fluid" if fluid else "item", subgroup=SUBGROUP[m["group"]], order="z%03d" % index, colour=m["colour"], gas=m["style"] == "gas"))
    names.append((fluid, "ds-" + m["name"], m["shown"]))
    if m["text"]: texts.append((fluid, "ds-" + m["name"], m["text"]))

# Elements known in name only: an atom with its symbol
for e in ELEMENTS:
    if e["level"] == "name":
        image, d = new(); c = colour_of(e)
        for tilt in (0, 60, 120):
            ring_ = Image.new("RGBA", image.size, (0, 0, 0, 0)); ImageDraw.Draw(ring_).ellipse([22, 88, 234, 168], outline=shade(c, 1.2), width=9)
            image.alpha_composite(ring_.rotate(tilt, center=(128, 128)))
        ImageDraw.Draw(image).ellipse([98, 98, 158, 158], fill=c)
        label(image, e["sym"]); save(image, "discovery-" + e["key"])

# The tab of the crafting menu
image, d = new()
for i, (x, y) in enumerate([(0, 0), (0, 1), (1, 1), (2, 1), (3, 1), (3, 0), (0, 2), (1, 2), (2, 2), (3, 2)]):
    d.rounded_rectangle([18 + x * 56, 40 + y * 60, 66 + x * 56, 92 + y * 60], 8, fill=list(COLOURS.values())[i % 9])
save(image, "elements-tab")

# Overclocking: two arrows, one behind the other
image, d = new()
for x, c in ((34, (255, 150, 30)), (124, (255, 214, 70))):
    d.polygon([(x, 36), (x + 98, 128), (x, 220)], fill=c, outline=(60, 34, 8), width=10)
save(image, "overclock")

def lua(v):
    if v is True or v is False: return str(v).lower()
    if isinstance(v, (int, float)): return str(v)
    if isinstance(v, tuple): return "{" + ", ".join(map(str, v)) + "}"
    return '"' + v + '"'
note = "-- Written by tools/generate.py from tools/elements.py and tools/materials.py. Do not edit here.\n"
with open(os.path.join(ROOT, "elements.lua"), "w") as f:
    f.write(note + "-- level: full (a production chain), by (a byproduct with one job) or name (known only from the accelerator)\nreturn\n{\n")
    for e in ELEMENTS:
        f.write("  {" + ", ".join(f"{k} = {lua(v)}" for k, v in (("number", e["z"]), ("symbol", e["sym"]), ("key", e["key"]), ("level", e["level"]), ("prototype", e["proto"]),
                ("fluid", e["fluid"]), ("family", e["family"]), ("row", e["row"]), ("column", e["column"])) if v not in ("", False)) + "},\n")
    f.write("}\n")
with open(os.path.join(ROOT, "materials.lua"), "w") as f:
    f.write(note + "return\n{\n")
    for i in items:
        minutes, left = DECAY.get(i["name"], (None, None))
        row = dict(i)
        if minutes: row.update(minutes=minutes, decays_to=left)
        f.write("  {" + ", ".join(f"{k} = {lua(v)}" for k, v in row.items() if v is not False) + "},\n")
    f.write("}\n")
with open(os.path.join(ROOT, "locale", "en", "elements.cfg"), "w") as f:
    for fluid, head in ((False, "item"), (True, "fluid")):
        f.write(f"[{head}-name]\n" + "".join(f"{n}={s}\n" for g, n, s in names if g == fluid) + f"\n[{head}-description]\n" + "".join(f"{n}={s}\n" for g, n, s in texts if g == fluid) + "\n")
    for section, field in (("name", "name"), ("source", "source"), ("home", "home"), ("job", "job")):
        f.write(f"[ds-element-{section}]\n" + "".join(f'{e["key"]}={e[field]}\n' for e in ELEMENTS) + "\n")
    f.write("[ds-element-family]\n" + "".join(f"{k}={v}\n" for k, v in HEADS.items()))
if len(sys.argv) > 1:
    listed = ["elements-tab"] + [i["name"][3:] for i in items]
    sheet = Image.new("RGBA", (16 * 70, math.ceil(len(listed) / 16) * 70), (90, 90, 84, 255))
    for i, n in enumerate(listed): sheet.alpha_composite(Image.open(os.path.join(ICONS, n + ".png")), (i % 16 * 70 + 3, i // 16 * 70 + 3))
    sheet.save(sys.argv[1])
print(len(items), "items and fluids")
