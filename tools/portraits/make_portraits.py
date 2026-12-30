"""Draws Afterbell's character portraits as vector art (SVG) and renders them to PNG.

Run:  python3 tools/portraits/make_portraits.py            (all characters, all moods)
      python3 tools/portraits/make_portraits.py Juno        (one character)
Writes assets/portraits/<Who>_<mood>.svg and .png (600 x 660, transparent background).
Needs rsvg-convert for the PNGs. Everything here is original art, drawn in code: ink line art, two-tone
cel shading, highlights. Notebook Riot style (DESIGN.md). Isaac: "we really need to elicit swag and style".

The canvas is 300 x 330. Each character is a list of layers (back to front) plus a face for each mood.
"""
import os
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "portraits")
MOODS = ["normal", "smirk", "worried", "shocked"]

INK = "#1B1530"
PAPER = "#FFF6E4"
LINE = 3.6  # ink line weight


def path(d, fill, stroke=INK, width=LINE, extra=""):
    s = f'stroke="{stroke}" stroke-width="{width}"' if stroke else 'stroke="none"'
    return f'<path d="{d}" fill="{fill}" {s} stroke-linejoin="round" stroke-linecap="round" {extra}/>'


def line(d, color=INK, width=LINE, extra=""):
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def ellipse(cx, cy, rx, ry, fill, stroke=INK, width=LINE, extra=""):
    s = f'stroke="{stroke}" stroke-width="{width}"' if stroke else 'stroke="none"'
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}" {s} {extra}/>'


def mirror_x(points, cx=150):
    return [(2 * cx - x, y) for x, y in points]


# ---------------------------------------------------------------- faces (shared, styled per character)


def eye(cx, cy, iris, mood, side, liner=False, lid_color="#F2DCC6"):
    """An almond eye in the cel-shaded portrait style: a heavy upper lid line that sits over the top of the
    iris (no white above it), white showing only at the sides, a tall iris with a darker top band, a pupil,
    two catchlights, and a short flick at the outer corner. Moods change the lid shapes, not the size:
      normal  - relaxed almond
      smirk   - smug: lower lid pushed up, upper lid flatter (both eyes), iris glancing to the side
      worried - upper lid lifts at the inner corner, iris looks down
      shocked - the only one with white all round: tall, round, a small iris
    `side` is "L" (the viewer's left eye) or "R". The outer corner is away from the nose."""
    sgn = -1 if side == "L" else 1  # direction of the outer corner
    w = 17  # half width
    inner = (cx - sgn * w, cy + 2)
    outer = (cx + sgn * w, cy - 1)
    top, low = 20, 13  # how high the upper lid arcs, how low the lower lid dips
    iris_rx, iris_ry, look_x, look_y = 10, 12.5, 0, 2
    if mood == "smirk":
        top, low, look_x, look_y = 16, 7, -sgn * 3, 0
    elif mood == "worried":
        top, low, look_y = 19, 12, 4
    elif mood == "shocked":
        top, low, iris_rx, iris_ry, look_y = 24, 18, 6.5, 7.5, 0
    # Upper lid: from the inner corner up and over to the outer corner. Worried lifts the inner side.
    inner_lift = 6 if mood == "worried" else 0
    c1 = (cx - sgn * 8, cy - top - inner_lift)
    c2 = (cx + sgn * 9, cy - top + (2 if mood != "shocked" else 0))
    upper = f"M{inner[0]} {inner[1]} C{c1[0]} {c1[1]} {c2[0]} {c2[1]} {outer[0]} {outer[1]}"
    lower = f"Q{cx} {cy + low} {inner[0]} {inner[1]}"
    shape = upper + " " + lower + " Z"
    out = [f'<clipPath id="eye{side}{mood}"><path d="{shape}"/></clipPath>']
    out.append(path(shape, "#FFFFFF", None))
    out.append(f'<g clip-path="url(#eye{side}{mood})">')
    icx, icy = cx + look_x, cy + look_y
    out.append(ellipse(icx, icy, iris_rx, iris_ry, iris, INK, 1.6))
    out.append(ellipse(icx, icy - iris_ry * 0.62, iris_rx * 1.2, iris_ry * 0.42, INK, None, 'opacity="0.3"'))
    out.append(ellipse(icx, icy + iris_ry * 0.45, iris_rx * 0.75, iris_ry * 0.32, "#FFFFFF", None, 'opacity="0.3"'))
    out.append(ellipse(icx, icy + 1, iris_rx * 0.42, iris_ry * 0.45, INK, None))
    out.append(ellipse(icx + 3.5, icy - 4.5, 3.4, 3, "#FFFFFF", None))
    out.append(ellipse(icx - 3, icy + 4, 1.4, 1.4, "#FFFFFF", None))
    # The lid's shadow across the top of the eye.
    out.append(path(f"{upper} L{outer[0]} {outer[1] - 30} L{inner[0]} {inner[1] - 30} Z", INK, None, 0, 'opacity="0.08"'))
    out.append("</g>")
    # Heavy upper lash line with a flick past the outer corner; a short lower lash at the outer third.
    out.append(line(upper, INK, 5.2))
    flick = 10 if liner else 6
    out.append(line(f"M{outer[0]} {outer[1]} l{sgn * flick} {-5 if liner else -3}", INK, 4.4 if liner else 3.6))
    out.append(line(f"M{cx + sgn * 5} {cy + low * 0.75} Q{cx + sgn * 12} {cy + low * 0.5} {outer[0]} {outer[1] + 1}", INK, 2))
    if mood == "smirk":  # the cheek pushing up under a smug eye
        out.append(line(f"M{cx - 8} {cy + low + 6} Q{cx} {cy + low + 3} {cx + 8} {cy + low + 6}", INK, 1.6, 'opacity="0.45"'))
    return "".join(out)


def brows(mood, y, color, thick=5.5):
    """Tapered brows: thick at the inner end, thin at the outer. The left brow's inner end is on its right."""
    shapes = {
        "normal": ((108, y + 2), (122, y - 3), (139, y + 1)),
        "smirk": ((108, y + 4), (122, y + 1), (139, y + 4)),  # the low, unbothered one
        "worried": ((108, y + 3), (125, y + 1), (139, y - 7)),
        "shocked": ((108, y - 5), (122, y - 11), (139, y - 7)),
    }
    shapes_r = {
        "normal": ((161, y + 1), (178, y - 3), (192, y + 2)),
        "smirk": ((161, y - 4), (176, y - 13), (192, y - 7)),  # cocked up: the cocky one
        "worried": ((161, y - 7), (175, y + 1), (192, y + 3)),
        "shocked": ((161, y - 7), (178, y - 11), (192, y - 5)),
    }
    out = []
    for (outer_pt, mid, inner_pt) in (shapes[mood], tuple(reversed(shapes_r[mood]))):
        ox, oy = outer_pt
        mx, my = mid
        ix, iy = inner_pt
        # A filled taper: thin at the outer end, thick at the inner end.
        d = (f"M{ox} {oy} Q{mx} {my - thick * 0.5} {ix} {iy - thick * 0.6} "
             f"L{ix} {iy + thick * 0.6} Q{mx} {my + thick * 0.5} {ox} {oy + 1} Z")
        out.append(path(d, color, color, 1.2))
    return "".join(out)


def mouth(mood, y=198, teeth=False):
    if mood == "normal":
        return line(f"M138 {y} Q150 {y + 5} 162 {y - 1}", INK, 3.4)
    if mood == "smirk":
        # One corner hitched up, the other flat, and a dimple at the high corner.
        if teeth:
            return (path(f"M138 {y} Q154 {y + 6} 168 {y - 8} Q158 {y - 1} 138 {y} Z", "#FFFFFF", INK, 3)
                    + line(f"M168 {y - 8} q5 -1 6 3", INK, 2.4))
        return line(f"M139 {y + 1} Q155 {y + 4} 167 {y - 7}", INK, 3.6) + line(f"M167 {y - 7} q5 -1 6 3", INK, 2.4)
    if mood == "worried":
        return line(f"M140 {y + 2} Q145 {y - 3} 150 {y + 1} Q155 {y - 3} 160 {y + 2}", INK, 3.2)
    return path(f"M142 {y - 6} Q150 {y - 10} 158 {y - 6} Q161 {y + 8} 150 {y + 10} Q139 {y + 8} 142 {y - 6} Z", "#5A1E36", INK, 3) + ellipse(150, y + 6, 5, 3, "#FF7FA8", None)


def extras(mood, accent):
    """Little manga marks: a sparkle for smirk, a sweat drop for worried, shock lines for shocked."""
    if mood == "smirk":
        return path("M232 96 l4 10 l10 4 l-10 4 l-4 10 l-4 -10 l-10 -4 l10 -4 Z", "#FFFFFF", INK, 2.2)
    if mood == "worried":
        return path("M226 118 Q234 132 230 140 Q222 146 218 138 Q216 130 226 118 Z", "#BFE9FF", INK, 2.4)
    if mood == "shocked":
        return (line("M62 92 L46 80", INK, 4) + line("M60 112 L40 108", INK, 4) + line("M238 92 L254 80", INK, 4)
                + line("M240 112 L260 108", INK, 4))
    return ""


def blush(mood, color="#FF8FB8", strength=0.45):
    o = f'opacity="{strength}"'
    base = ellipse(112, 184, 12, 6, color, None, extra=o) + ellipse(188, 184, 12, 6, color, None, extra=o)
    if mood in ("worried", "shocked"):
        hatch = "".join(line(f"M{x} 180 l-4 9", "#E2557F", 1.8) for x in (108, 114, 120, 184, 190, 196))
        return base + hatch
    return base


def face_base(skin, shade):
    """Jaw and cheeks, a soft shadow under the hair line, ears."""
    out = [
        ellipse(84, 154, 11, 17, skin), ellipse(216, 154, 11, 17, skin),
        line("M82 148 q5 6 0 12", shade, 2.4), line("M218 148 q-5 6 0 12", shade, 2.4),
        path("M88 118 C86 168 104 204 150 214 C196 204 214 168 212 118 C196 90 104 90 88 118 Z", skin),
        path("M90 120 C120 108 180 108 210 120 L211 144 C180 132 120 132 90 144 Z", shade, None),
        path("M150 214 C178 207 198 190 206 166 C200 192 182 206 150 214 Z", shade, None),
    ]
    return "".join(out)


def nose(shade):
    return line("M152 168 Q148 180 145 184 Q149 186 153 185", shade, 2.6)


# ---------------------------------------------------------------- the crew


def juno(mood):
    skin, shade = "#F2DCC6", "#DDB394"
    hair, hair_d, hair_l = "#3A1F4D", "#24122F", "#6E4590"
    teal, teal_d = "#12B5B0", "#0B807C"
    mustard, mustard_d = "#FFC24A", "#D9922A"
    pink, pink_d = "#FF4F9A", "#C9306F"
    L = []
    # Back hair: a shaggy wolf cut, longer at the nape, teal-dyed tips.
    L.append(path("M70 130 C58 70 100 34 152 34 C206 34 246 70 236 132 L246 214 L226 204 L232 236 L208 214 L200 238 L186 210 "
                  "L114 210 L100 238 L92 214 L68 236 L74 204 L54 214 Z", hair))
    for tip in ("M246 214 L226 204 L232 236 Z", "M54 214 L74 204 L68 236 Z", "M208 214 L200 238 L193 222 Z", "M92 214 L100 238 L107 222 Z"):
        L.append(path(tip, teal, INK, 2.6))
    # Oversized mustard bomber with pink lining, white tee.
    L.append(path("M18 330 C22 268 62 238 110 230 L190 230 C238 238 278 268 282 330 Z", mustard))
    L.append(path("M18 330 C22 290 40 264 70 250 L84 330 Z", mustard_d, None))
    L.append(path("M282 330 C278 290 260 264 230 250 L216 330 Z", mustard_d, None))
    L.append(path("M112 232 L188 232 L178 330 L122 330 Z", "#FFFFFF"))
    L.append(path("M112 232 L132 330 L120 330 L100 240 Z", pink))
    L.append(path("M188 232 L168 330 L180 330 L200 240 Z", pink))
    L.append(line("M130 300 l8 -10 l6 8 l8 -12", pink, 3))  # tee doodle
    # Pins: a lightning bolt and a little cassette.
    L.append(path("M64 282 l10 -14 l-2 10 l8 -2 l-10 14 l2 -10 Z", teal, INK, 2.2))
    L.append(path("M222 276 h22 v14 h-22 Z", "#FFFFFF", INK, 2.2) + ellipse(229, 283, 2.5, 2.5, INK, None) + ellipse(237, 283, 2.5, 2.5, INK, None))
    # Chunky headphones worn around the neck: the band goes up behind the neck (the neck covers it),
    # and the cups rest on her collarbones in front, a star sticker on one.
    L.append(line("M98 244 C100 190 200 190 202 244", INK, 20))
    L.append(line("M98 244 C100 190 200 190 202 244", pink, 12))
    L.append(line("M104 220 C112 200 188 200 196 220", "#FFFFFF", 3, 'opacity="0.5"'))
    # Neck.
    L.append(path("M130 196 L170 196 L172 236 C158 246 142 246 128 236 Z", skin))
    L.append(path("M130 200 L170 200 L170 220 C158 228 142 228 130 220 Z", shade, None))
    L.append(ellipse(100, 250, 19, 24, pink, extra='transform="rotate(-18 100 250)"')
             + ellipse(100, 250, 10, 14, pink_d, None, 'transform="rotate(-18 100 250)"'))
    L.append(ellipse(200, 250, 19, 24, pink, extra='transform="rotate(18 200 250)"')
             + ellipse(200, 250, 10, 14, pink_d, None, 'transform="rotate(18 200 250)"'))
    L.append(path("M200 238 l3 7 l7 1 l-5 5 l1 7 l-6 -3 l-6 3 l1 -7 l-5 -5 l7 -1 Z", "#FFE14D", INK, 1.6))
    # Head.
    L.append(face_base(skin, shade))
    # Hoops and a stud.
    L.append(ellipse(84, 174, 6, 7, "none", "#FFD34D", 2.6) + ellipse(216, 176, 6, 7, "none", "#FFD34D", 2.6) + ellipse(214, 162, 2, 2, "#FFFFFF", INK, 1.2))
    # Face.
    L.append(blush(mood))
    L.append(eye(124, 158, "#D88A1E", mood, "L", liner=True, lid_color=skin))
    L.append(eye(176, 158, "#D88A1E", mood, "R", liner=True, lid_color=skin))
    L.append(ellipse(190, 178, 1.6, 1.6, INK, None))  # beauty mark
    L.append(nose(shade))
    L.append(mouth(mood))
    # Front hair: curtain bangs, choppy, one long lock swooping across, teal tips.
    L.append(path("M80 146 C70 92 104 54 154 54 C204 54 234 92 222 148 L210 122 L204 150 L190 110 L178 136 L168 100 "
                  "L154 128 L146 96 L132 130 L124 102 L112 140 L100 114 L94 152 Z", hair))
    L.append(path("M146 96 C130 120 116 150 104 178 L98 172 C108 142 122 116 140 92 Z", hair))
    L.append(path("M104 178 L98 172 L94 190 Z", teal, INK, 2.2))
    L.append(path("M100 76 C122 62 176 60 204 78 L198 86 C176 72 130 72 108 88 Z", hair_l, None))
    L.append(path("M84 128 C78 160 82 188 96 214 L104 176 Z", hair))
    L.append(path("M216 128 C222 160 218 188 204 214 L196 176 Z", hair))
    L.append(line("M120 70 L114 96", hair_d, 2.4) + line("M186 72 L194 98", hair_d, 2.4))
    for tip in ("M210 122 L204 150 L214 140 Z", "M100 114 L94 152 L88 138 Z"):
        L.append(path(tip, teal, INK, 2.2))
    L.append(brows(mood, 132, hair_d))
    L.append(extras(mood, teal))
    return L, "#FF4F9A"


def theo(mood):
    skin, shade = "#8D5A3B", "#6B4127"
    hair, hair_l = "#24150F", "#4E3326"
    mint, mint_d = "#6EC8A0", "#4AA07B"
    cream, cream_d = "#FFF3D6", "#E3CFA6"
    gold = "#FFC24D"
    L = []
    # Varsity jacket: mint body, cream sleeves, striped collar, a hoodie under it.
    L.append(path("M14 330 C18 270 56 240 104 232 L196 232 C244 240 282 270 286 330 Z", mint))
    L.append(path("M14 330 C16 296 30 268 56 252 L78 330 Z", cream))
    L.append(path("M286 330 C284 296 270 268 244 252 L222 330 Z", cream))
    L.append(path("M14 330 C16 306 24 286 38 272 L46 330 Z", cream_d, None))
    L.append(path("M108 232 C122 262 178 262 192 232 L184 330 L116 330 Z", "#7F8AA8"))  # hoodie
    L.append(line("M138 256 L134 300", PAPER, 3) + line("M162 256 L166 300", PAPER, 3))
    L.append(path("M102 234 L120 228 L132 262 L114 270 Z", cream) + line("M106 240 L124 236", mint_d, 3) + line("M110 250 L127 246", mint_d, 3))
    L.append(path("M198 234 L180 228 L168 262 L186 270 Z", cream) + line("M194 240 L176 236", mint_d, 3) + line("M190 250 L173 246", mint_d, 3))
    # Chenille "B" patch.
    L.append(path("M206 272 h40 v44 h-40 Z", cream, INK, 3, 'transform="rotate(-6 226 294)"'))
    L.append(f'<text x="226" y="310" font-family="Arial Black, Arial, sans-serif" font-weight="900" font-size="34" text-anchor="middle" fill="{mint_d}" stroke="{INK}" stroke-width="2" transform="rotate(-6 226 294)">B</text>')
    # Gold chain.
    L.append(line("M120 236 C130 276 170 276 180 236", INK, 7) + line("M120 236 C130 276 170 276 180 236", gold, 4))
    L.append(ellipse(150, 272, 8, 9, gold, INK, 2.4))
    # Neck.
    L.append(path("M130 196 L170 196 L172 238 C158 248 142 248 128 238 Z", skin))
    L.append(path("M130 200 L170 200 L170 222 C158 230 142 230 130 222 Z", shade, None))
    L.append(face_base(skin, shade))
    L.append(ellipse(216, 170, 2.6, 2.6, "#FFFFFF", INK, 1.4))  # stud
    # Loose curly locs: a full crown, then locs falling around the face in loose waves, each one a thick
    # ink-edged rope with a light highlight, a few with gold cuffs.
    L.append(path("M86 132 C76 70 110 34 152 34 C196 34 228 70 216 132 C196 104 108 104 86 132 Z", hair))
    locs = [
        # (start x, start y, list of (dx, dy) wave steps)
        (92, 96, [(-10, 26), (6, 26), (-8, 28), (4, 24)]),
        (104, 84, [(-8, 30), (8, 28), (-6, 26)]),
        (208, 96, [(10, 26), (-6, 26), (8, 28), (-4, 24)]),
        (196, 84, [(8, 30), (-8, 28), (6, 26)]),
        (122, 70, [(-6, 22), (6, 20)]),
        (178, 70, [(6, 22), (-6, 20)]),
        (150, 62, [(-4, 20), (4, 16)]),
        (84, 120, [(-12, 30), (8, 30), (-6, 34)]),
        (216, 120, [(12, 30), (-8, 30), (6, 34)]),
    ]
    for x, y, steps in locs:
        d = f"M{x} {y}"
        cx, cy = x, y
        for dx, dy in steps:
            d += f" q{dx * 1.6} {dy / 2} {dx} {dy}"
            cx, cy = cx + dx, cy + dy
        L.append(line(d, INK, 15))
        L.append(line(d, hair, 10))
        L.append(line(d, hair_l, 4, 'opacity="0.55" stroke-dasharray="3 9"'))
    for cx, cy in ((86, 160), (212, 160), (100, 152)):
        L.append(path(f"M{cx - 7} {cy - 4} h14 v8 h-14 Z", gold, INK, 2))
    # Shades pushed up: gold frames, teal mirrored lenses with a glint.
    L.append(line("M98 104 L202 104", INK, 6))
    L.append(path("M104 94 h38 v20 q-19 8 -38 0 Z", "#12B5B0", INK, 3) + path("M158 94 h38 v20 q-19 8 -38 0 Z", "#12B5B0", INK, 3))
    L.append(line("M142 100 L158 100", gold, 3))
    L.append(line("M110 98 l10 12", "#FFFFFF", 3, 'opacity="0.8"') + line("M164 98 l10 12", "#FFFFFF", 3, 'opacity="0.8"'))
    L.append(blush(mood, "#E27A6A", 0.15))
    L.append(eye(124, 158, "#8A5A2E", mood, "L", lid_color=skin))
    L.append(eye(176, 158, "#8A5A2E", mood, "R", lid_color=skin))
    L.append(nose("#5A3420"))
    L.append(mouth(mood, teeth=True))
    L.append(brows(mood, 132, hair))
    L.append(extras(mood, mint))
    return L, "#6EC8A0"


def priya(mood):
    skin, shade = "#C68B5E", "#A26A40"
    hair, hair_l = "#1E1424", "#4A3656"
    navy, navy_d = "#4D63D6", "#3546A8"
    red = "#FF4D5E"
    gold = "#FFC24D"
    L = []
    # High ponytail with a ribbon, swinging out behind.
    L.append(path("M190 52 C238 46 262 90 250 150 C244 190 252 216 262 236 C236 226 222 196 224 160 C226 120 214 86 186 74 Z", hair))
    L.append(path("M200 70 C226 70 240 100 236 140", hair_l, None, 0, 'fill-opacity="0"') + line("M204 70 C228 74 240 102 236 140", hair_l, 3))
    L.append(path("M180 44 l20 -14 l6 18 Z", red, INK, 2.6) + path("M196 52 l22 4 l-10 16 Z", red, INK, 2.6) + ellipse(194, 50, 7, 7, red, INK, 2.6))
    # Tailored blazer, crisp collar, loosened tie, council armband, star pin.
    L.append(path("M20 330 C24 270 62 240 110 232 L190 232 C238 240 276 270 280 330 Z", navy))
    L.append(path("M20 330 C22 296 36 268 62 252 L80 330 Z", navy_d, None))
    L.append(path("M280 330 C278 296 264 268 238 252 L220 330 Z", navy_d, None))
    L.append(path("M112 232 L150 290 L188 232 Z", "#FFFFFF"))
    L.append(path("M112 232 L132 262 L120 276 L100 240 Z", "#FFFFFF") + path("M188 232 L168 262 L180 276 L200 240 Z", "#FFFFFF"))
    L.append(path("M142 252 L158 252 L162 266 L154 330 L146 330 L138 266 Z", red))
    L.append(path("M100 240 L136 300 L118 330 L84 330 L74 262 Z", navy, INK, LINE))  # lapel
    L.append(path("M200 240 L164 300 L182 330 L216 330 L226 262 Z", navy, INK, LINE))
    L.append(path("M232 282 l5 -11 l5 11 l11 0 l-9 7 l4 11 l-11 -7 l-11 7 l4 -11 l-9 -7 Z", gold, INK, 2))
    L.append(path("M26 300 L76 290 L80 312 L30 322 Z", red, INK, 2.6))
    L.append(f'<text x="53" y="312" font-family="Arial Black, Arial, sans-serif" font-size="11" text-anchor="middle" fill="#FFFFFF" transform="rotate(-11 53 306)">COUNCIL</text>')
    # Neck and head.
    L.append(path("M130 196 L170 196 L172 236 C158 246 142 246 128 236 Z", skin))
    L.append(path("M130 200 L170 200 L170 220 C158 228 142 228 130 220 Z", shade, None))
    L.append(face_base(skin, shade))
    # A pen tucked behind her ear.
    L.append(path("M204 116 L232 186 L226 188 L198 118 Z", "#FFD34D", INK, 2.6) + path("M198 118 L204 116 L201 108 Z", "#FF8FB8", INK, 2) + path("M226 188 L232 186 L231 196 Z", INK, None))
    L.append(blush(mood, "#E8708A"))
    L.append(eye(124, 160, "#5A3220", mood, "L", liner=True, lid_color=skin))
    L.append(eye(176, 160, "#5A3220", mood, "R", liner=True, lid_color=skin))
    # Round gold glasses with a glint.
    L.append(ellipse(124, 160, 21, 19, "#BFE9FF", gold, 3.2, 'fill-opacity="0.18"') + ellipse(176, 160, 21, 19, "#BFE9FF", gold, 3.2, 'fill-opacity="0.18"'))
    L.append(line("M145 158 Q150 154 155 158", gold, 3) + line("M112 150 l8 -6", "#FFFFFF", 3) + line("M164 150 l8 -6", "#FFFFFF", 3))
    L.append(nose(shade))
    L.append(mouth(mood))
    # Sleek hair: neat swept bangs, two face-framing strands.
    L.append(path("M84 140 C76 90 104 52 154 50 C204 50 228 88 218 136 C196 108 158 98 126 104 C108 110 94 122 84 140 Z", hair))
    L.append(path("M100 74 C124 58 178 56 204 74 L198 82 C176 68 128 68 106 84 Z", hair_l, None))
    L.append(path("M86 132 C80 168 86 196 98 220 L102 180 Z", hair) + path("M214 128 C220 166 214 196 202 220 L198 180 Z", hair))
    L.append(brows(mood, 134, hair, 5))
    L.append(extras(mood, navy))
    return L, "#7896FF"


CREW = {"Juno": juno, "Theo": theo, "Priya": priya}


# ---------------------------------------------------------------- side Bond people


TORSO = "M18 330 C22 268 62 238 110 230 L190 230 C238 238 278 268 282 330 Z"


def torso(fill, shade):
    return (path(TORSO, fill)
            + path("M18 330 C22 290 40 264 70 250 L84 330 Z", shade, None)
            + path("M282 330 C278 290 260 264 230 250 L216 330 Z", shade, None))


def neck(skin, shade):
    return (path("M130 196 L170 196 L172 236 C158 246 142 246 128 236 Z", skin)
            + path("M130 200 L170 200 L170 220 C158 228 142 228 130 220 Z", shade, None))


def face(L, mood, skin, shade, iris, brow, liner=False, eye_y=158, blush_color="#FF8FB8", blush_strength=0.45, lines=False):
    L.append(face_base(skin, shade))
    if lines:  # smile lines and crow's feet for the grown-ups
        L.append(line("M120 192 q-6 6 -4 12", shade, 2.2) + line("M180 192 q6 6 4 12", shade, 2.2))
    L.append(blush(mood, blush_color, blush_strength))
    L.append(eye(124, eye_y, iris, mood, "L", liner=liner, lid_color=skin))
    L.append(eye(176, eye_y, iris, mood, "R", liner=liner, lid_color=skin))
    L.append(nose(shade))


def rosa(mood):
    skin, shade = "#E8B48C", "#C98F66"
    hair, hair_l, tips = "#4A2A1E", "#7A4A34", "#FF8FC8"
    L = []
    # Big curls, pink at the ends, under a slouchy beanie.
    for cx, cy, r in ((82, 150, 30), (218, 150, 30), (74, 196, 26), (226, 196, 26), (92, 232, 22), (208, 232, 22)):
        L.append(ellipse(cx, cy, r, r, hair))
    for cx, cy in ((92, 246), (208, 246), (66, 206), (234, 206)):
        L.append(ellipse(cx, cy, 12, 10, tips, INK, 2.4))
    # Paint-splattered denim overalls over a striped tee.
    L.append(torso("#F4F0E8", "#D9D2C4"))
    for y, half in ((266, 92), (286, 108), (306, 118), (324, 124)):
        L.append(line(f"M{150 - half} {y} L{150 + half} {y}", "#FF7FA8", 5, 'opacity="0.8"'))
    L.append(path("M96 250 L204 250 L214 330 L86 330 Z", "#5B7FC4"))
    L.append(path("M96 250 L108 234 L120 250 Z", "#5B7FC4") + path("M204 250 L192 234 L180 250 Z", "#5B7FC4"))
    L.append(ellipse(110, 262, 5, 5, "#FFD34D", INK, 2) + ellipse(190, 262, 5, 5, "#FFD34D", INK, 2))
    for cx, cy, r, c in ((120, 290, 7, "#FF4F9A"), (176, 300, 9, "#12B5B0"), (150, 318, 6, "#FFE14D"), (196, 282, 5, "#A983E8")):
        L.append(ellipse(cx, cy, r, r * 0.8, c, None))
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#5A3A2A", hair, liner=True)
    L.append(mouth(mood))
    # A paint smudge on her cheek.
    L.append(ellipse(196, 192, 6, 3.5, "#12B5B0", None, 'opacity="0.85"'))
    # Slouchy beanie with a fold and a pom.
    L.append(path("M84 120 C82 70 120 40 160 44 C206 48 228 82 220 124 C190 108 116 108 84 120 Z", "#FF4F9A"))
    L.append(path("M80 116 C120 100 184 100 224 118 L222 134 C184 116 120 116 82 132 Z", "#C9306F"))
    L.append(ellipse(196, 46, 16, 16, "#FFF6E4"))
    L.append(path("M96 132 C110 120 130 120 140 134 L120 150 Z", hair) + path("M204 132 C190 120 170 120 160 134 L180 150 Z", hair))
    # A brush tucked behind her ear.
    L.append(path("M206 112 L244 176 L238 180 L200 116 Z", "#C98F4A", INK, 2.4) + path("M238 180 L244 176 L252 192 L246 196 Z", "#12B5B0", INK, 2.2))
    L.append(brows(mood, 134, hair))
    L.append(extras(mood, "#FF4F9A"))
    return L, "#F078AA"


def okafor(mood):
    skin, shade = "#6E4630", "#54331F"
    wrap, wrap_d = "#E8772E", "#B85418"
    L = []
    L.append(torso("#3E8F86", "#2C6B64"))  # cardigan
    L.append(path("M112 232 L150 284 L188 232 Z", "#F4E2C4"))  # blouse
    L.append(path("M112 232 L150 284 L130 330 L96 330 L84 260 Z", "#3E8F86", INK, LINE) + path("M188 232 L150 284 L170 330 L204 330 L216 260 Z", "#3E8F86", INK, LINE))
    for y in (290, 310):
        L.append(ellipse(140, y, 4, 4, "#FFD34D", INK, 1.6))
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#3A2216", "#2A1A12", lines=True, blush_color="#C46A5A", blush_strength=0.25)
    L.append(mouth(mood))
    # Cat-eye glasses on a beaded chain.
    L.append(path("M100 150 Q124 140 146 150 L144 170 Q124 176 104 170 Z", "#BFE9FF", "#8A2A4A", 3.2, 'fill-opacity="0.2"'))
    L.append(path("M154 150 Q176 140 200 150 L196 170 Q176 176 156 170 Z", "#BFE9FF", "#8A2A4A", 3.2, 'fill-opacity="0.2"'))
    L.append(line("M146 154 L154 154", "#8A2A4A", 3))
    L.append(line("M100 156 C84 190 96 230 120 244", "#FFD34D", 2, 'stroke-dasharray="2 5"') + line("M200 156 C216 190 204 230 180 244", "#FFD34D", 2, 'stroke-dasharray="2 5"'))
    # A tall wrap in warm patterns, with a pencil stuck in it.
    L.append(path("M80 132 C66 70 110 20 154 22 C206 24 236 70 222 134 C196 112 108 112 80 132 Z", wrap))
    L.append(path("M96 112 C120 70 170 60 206 96", "none") + line("M96 112 C120 70 170 60 206 96", wrap_d, 6))
    for cx, cy in ((120, 60), (160, 48), (190, 72), (110, 96), (150, 86), (200, 110)):
        L.append(ellipse(cx, cy, 5, 5, "#FFD34D", None))
    L.append(path("M196 28 L222 84 L216 87 L190 31 Z", "#FFD34D", INK, 2.4) + path("M190 31 L196 28 L192 20 Z", "#FF8FB8", INK, 2))
    L.append(brows(mood, 136, "#2A1A12", 4.5))
    L.append(extras(mood, wrap))
    return L, "#78AAF0"


def dale(mood):
    skin, shade = "#F0C8A8", "#D4A07C"
    L = []
    L.append(torso("#D9442E", "#A8301E"))  # tracksuit
    L.append(line("M60 262 L84 330", "#FFFFFF", 6) + line("M240 262 L216 330", "#FFFFFF", 6))
    L.append(path("M120 232 L150 260 L180 232 L176 330 L124 330 Z", "#A8301E"))
    L.append(line("M150 260 L150 330", "#C8C8D0", 3))  # zip
    L.append(neck(skin, shade))
    # Whistle on a lanyard.
    L.append(line("M126 236 C132 270 168 270 174 236", "#1E7BD9", 4) + path("M140 268 h22 v12 h-22 Z", "#C8C8D0", INK, 2.4) + ellipse(140, 274, 7, 7, "#C8C8D0", INK, 2.4))
    face(L, mood, skin, shade, "#3A6EA8", "#5A3A22", lines=True)
    L.append(mouth(mood, teeth=True))
    # Big mustache.
    L.append(path("M124 190 C134 178 146 182 150 188 C154 182 166 178 176 190 C168 196 156 194 150 190 C144 194 132 196 124 190 Z", "#7A4A26"))
    # Cap with the brim turned forward and a buzz cut under it.
    L.append(path("M86 126 C84 72 118 46 154 46 C194 46 222 74 216 126 Z", "#1E7BD9"))
    L.append(path("M82 124 C120 112 186 112 224 124 L250 134 C200 130 130 130 80 136 Z", "#14569A"))
    L.append(f'<text x="152" y="102" font-family="Arial Black, Arial, sans-serif" font-size="24" text-anchor="middle" fill="#FFFFFF" stroke="{INK}" stroke-width="1.5">K</text>')
    L.append(brows(mood, 136, "#5A3A22", 6.5))
    L.append(extras(mood, "#D9442E"))
    return L, "#F0963C"


def pip(mood):
    skin, shade = "#D9A27A", "#BC8058"
    L = []
    # An oversized hoodie with the hood up and little cat ears on it.
    L.append(path("M70 150 C56 70 100 30 150 30 C200 30 244 70 230 150 L238 236 L62 236 Z", "#96D25A"))
    L.append(path("M82 60 L70 20 L106 44 Z", "#96D25A") + path("M218 60 L230 20 L194 44 Z", "#96D25A"))
    L.append(path("M84 54 L78 32 L98 46 Z", "#FF8FB8", None) + path("M216 54 L222 32 L202 46 Z", "#FF8FB8", None))
    L.append(torso("#96D25A", "#6FA83A"))
    L.append(path("M110 280 h80 v30 h-80 Z", "#6FA83A", INK, 2.8))  # pocket
    L.append(line("M136 240 L132 276", "#FFF6E4", 3) + line("M164 240 L168 276", "#FFF6E4", 3))
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#3A8A6A", "#3A2A1E")
    L.append(mouth(mood))
    # A bandage on the nose, and messy bangs poking out of the hood.
    L.append(path("M138 176 h26 v8 h-26 Z", "#FFE9D2", INK, 2, 'transform="rotate(-12 151 180)"'))
    L.append(path("M90 128 C100 96 130 84 150 86 C176 84 204 98 210 130 L196 116 L188 136 L174 112 L160 132 L146 108 L132 132 L120 112 L108 136 Z", "#3A2A1E"))
    L.append(path("M76 150 C80 100 116 70 150 70 C184 70 220 100 224 150 L232 146 C228 90 190 54 150 54 C110 54 72 90 68 146 Z", "#6FA83A", INK, 3))
    L.append(brows(mood, 134, "#3A2A1E", 4.5))
    L.append(extras(mood, "#96D25A"))
    return L, "#96D25A"


def hollis(mood):
    skin, shade = "#F2C9A0", "#D6A276"
    L = []
    L.append(torso("#B478F0", "#8A52C8"))  # bowling shirt
    L.append(path("M150 232 L150 330", "none") + line("M150 236 L150 330", INK, 3))
    L.append(path("M60 262 L110 252 L104 330 L70 330 Z", "#FFE14D", None, 0, 'opacity="0.9"'))  # side panel
    L.append(path("M112 232 L150 256 L128 266 Z", "#FFF6E4") + path("M188 232 L150 256 L172 266 Z", "#FFF6E4"))
    L.append(path("M96 280 h108 v50 h-108 Z", "#2A2440"))  # token apron
    for x in (116, 140, 164, 188):
        L.append(ellipse(x, 300, 7, 7, "#FFD34D", INK, 2))
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#6A4A8A", "#C8C8D0", lines=True)
    L.append(mouth(mood, teeth=True))
    # Bald on top, grey sides, round tinted shades.
    L.append(path("M84 150 C78 120 86 100 98 96 L104 150 Z", "#C8C8D0") + path("M216 150 C222 120 214 100 202 96 L196 150 Z", "#C8C8D0"))
    L.append(path("M92 116 C100 70 200 70 208 116 C190 96 110 96 92 116 Z", skin))
    L.append(path("M120 84 C140 76 162 76 180 84", "none") + line("M118 86 C138 78 162 78 182 86", "#FFFFFF", 4, 'opacity="0.6"'))
    L.append(ellipse(124, 158, 19, 16, "#A983E8", INK, 3.2, 'fill-opacity="0.55"') + ellipse(176, 158, 19, 16, "#A983E8", INK, 3.2, 'fill-opacity="0.55"'))
    L.append(line("M143 156 L157 156", INK, 3) + line("M114 150 l8 -5", "#FFFFFF", 3) + line("M166 150 l8 -5", "#FFFFFF", 3))
    L.append(brows(mood, 132, "#C8C8D0", 5))
    L.append(extras(mood, "#B478F0"))
    return L, "#B478F0"


def lim(mood):
    skin, shade = "#EFCDA6", "#D3A87E"
    L = []
    L.append(torso("#F05A46", "#C43E2C"))
    L.append(path("M96 244 L204 244 L214 330 L86 330 Z", "#FFF6E4"))  # apron
    L.append(path("M126 290 h48 v26 h-48 Z", "#FFE9D2", INK, 2.4))
    L.append(line("M96 244 L120 232 M204 244 L180 232", INK, 3))
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#3A2A1E", "#2A2020", lines=True, liner=True)
    L.append(mouth(mood))
    # Hair in a bun under a hairnet, chopsticks through it.
    L.append(path("M84 132 C78 76 116 46 152 46 C192 46 224 80 216 134 C190 112 112 112 84 132 Z", "#2A2020"))
    L.append(ellipse(196, 46, 28, 24, "#2A2020"))
    L.append(line("M176 14 L214 80", "#C98F4A", 5) + line("M186 10 L222 72", "#C98F4A", 5))
    L.append(path("M84 132 C78 76 116 46 152 46 C192 46 224 80 216 134", "none") + line("M90 110 C120 60 190 56 214 112", "#FFFFFF", 1.6, 'opacity="0.5" stroke-dasharray="4 4"'))
    L.append(line("M100 90 C130 70 180 68 206 96", "#FFFFFF", 1.6, 'opacity="0.5" stroke-dasharray="4 4"'))
    # A ladle resting on her shoulder.
    L.append(line("M234 330 L262 200", INK, 9) + line("M234 330 L262 200", "#C8C8D0", 5) + ellipse(264, 192, 20, 14, "#C8C8D0", INK, 3))
    L.append(brows(mood, 134, "#2A2020", 4.5))
    L.append(extras(mood, "#F05A46"))
    return L, "#F0785A"


def joe(mood):
    skin, shade = "#F0C4A0", "#D49E78"
    L = []
    L.append(torso("#5A6A8A", "#435068"))  # jacket
    L.append(path("M70 250 L120 236 L132 330 L80 330 Z", "#FF8A1E") + path("M230 250 L180 236 L168 330 L220 330 Z", "#FF8A1E"))  # vest
    L.append(line("M84 270 L124 262 M90 300 L128 294", "#E8FF4D", 5) + line("M216 270 L176 262 M210 300 L172 294", "#E8FF4D", 5))
    L.append(path("M196 284 l10 -6 l12 0 l10 6 l0 12 l-10 6 l-12 0 l-10 -6 Z", "#E8392E", INK, 2.4))  # stop sign pin
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#4A7AA8", "#F4F4F4", lines=True)
    L.append(mouth(mood))
    L.append(path("M118 192 C130 176 146 180 150 188 C154 180 170 176 182 192 C176 206 160 200 150 194 C140 200 124 206 118 192 Z", "#F4F4F4"))
    L.append(ellipse(124, 158, 18, 15, "none", INK, 2.6) + ellipse(176, 158, 18, 15, "none", INK, 2.6) + line("M142 156 L158 156", INK, 2.6))
    # Crossing guard cap, white hair at the sides.
    L.append(path("M84 150 C80 128 88 112 98 110 L104 150 Z", "#F4F4F4") + path("M216 150 C220 128 212 112 202 110 L196 150 Z", "#F4F4F4"))
    L.append(path("M88 122 C88 76 118 54 152 54 C190 54 218 78 214 122 Z", "#FF8A1E"))
    L.append(path("M84 120 C120 108 186 108 222 120 L240 132 C196 126 126 126 82 134 Z", "#C86410"))
    L.append(line("M96 98 L208 98", "#E8FF4D", 6))
    L.append(brows(mood, 134, "#F4F4F4", 6))
    L.append(extras(mood, "#FF8A1E"))
    return L, "#FF8A1E"


def dex(mood):
    skin, shade = "#B07A52", "#92603C"
    L = []
    L.append(torso("#4A5A6E", "#36424F"))  # tee
    L.append(path("M70 250 L118 238 L126 330 L76 330 Z", "#C8A040") + path("M230 250 L182 238 L174 330 L224 330 Z", "#C8A040"))  # gadget vest
    for x, y in ((90, 280), (96, 306), (206, 284), (200, 308)):
        L.append(path(f"M{x - 10} {y - 8} h20 v16 h-20 Z", "#A8842C", INK, 2.2))
    L.append(line("M206 270 L206 252", "#C8C8D0", 4) + ellipse(206, 250, 4, 4, "#C8C8D0", INK, 1.6))  # screwdriver
    L.append(path("M134 270 h32 v24 h-32 Z", "#12B5B0", INK, 2.4) + ellipse(144, 282, 3, 3, "#FFE14D", None) + ellipse(156, 282, 3, 3, "#FFE14D", None))  # robot badge
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#5A3A2A", "#2A1A12")
    L.append(mouth(mood))
    # Messy curls, goggles pushed up, a bolt clip.
    for cx, cy, r in ((96, 112, 22), (122, 86, 24), (152, 76, 26), (182, 86, 24), (206, 112, 22), (88, 140, 16), (214, 140, 16), (136, 100, 20), (168, 100, 20)):
        L.append(ellipse(cx, cy, r, r, "#2A1A12"))
    L.append(line("M90 108 L212 108", INK, 7))
    L.append(ellipse(124, 104, 18, 14, "#FFD34D", INK, 3) + ellipse(176, 104, 18, 14, "#FFD34D", INK, 3))
    L.append(ellipse(124, 104, 10, 7, "#BFE9FF", INK, 2) + ellipse(176, 104, 10, 7, "#BFE9FF", INK, 2))
    L.append(path("M210 126 l-8 12 l8 0 l-6 12 l14 -16 l-8 0 l6 -8 Z", "#FFE14D", INK, 2))
    L.append(brows(mood, 136, "#2A1A12", 5))
    L.append(extras(mood, "#C8A040"))
    return L, "#12B5B0"


def hale(mood):
    """Ms. Hale (Data/StoryCast): tight ash-blonde bun, thin square glasses, slate blazer, a pale Stillwater
    pin, and one old fleck of teal paint on her collar."""
    skin, shade = "#ECD0BA", "#CFAE94"
    hair, hair_d = "#C4B084", "#A08C62"
    L = []
    L.append(torso("#4A5266", "#363C4C"))  # blazer
    L.append(path("M112 232 L150 284 L188 232 Z", "#FFF6E4"))  # blouse
    L.append(path("M112 232 L150 284 L130 330 L96 330 L84 260 Z", "#4A5266", INK, LINE)
             + path("M188 232 L150 284 L170 330 L204 330 L216 260 Z", "#4A5266", INK, LINE))
    L.append(ellipse(196, 268, 10, 10, "#D6DEE6", INK, 2.6))  # Stillwater pin
    L.append(line("M190 268 q6 -4 12 0", "#8A96A8", 2))
    L.append(ellipse(128, 262, 5, 4, "#12B5B0", None))  # the teal fleck
    L.append(neck(skin, shade))
    face(L, mood, skin, shade, "#5A6A7A", hair_d, lines=True)
    L.append(mouth(mood))
    # Smooth hair pulled back hard, a neat bun on top.
    L.append(ellipse(150, 50, 34, 28, hair))
    L.append(line("M130 44 q20 -14 40 0", hair_d, 2.4))
    L.append(path("M86 140 C80 84 116 62 150 62 C186 62 222 84 214 140 C200 112 100 112 86 140 Z", hair))
    L.append(line("M112 80 C130 70 170 70 188 80", hair_d, 2.2) + line("M100 100 C126 88 174 88 200 100", hair_d, 2.2))
    # Thin square glasses.
    L.append(path("M104 146 h38 v22 h-38 Z", "#BFE9FF", INK, 3, 'fill-opacity="0.2"')
             + path("M158 146 h38 v22 h-38 Z", "#BFE9FF", INK, 3, 'fill-opacity="0.2"'))
    L.append(line("M142 154 L158 154", INK, 3))
    L.append(brows(mood, 134, hair_d, 4.5))
    L.append(extras(mood, "#12B5B0"))
    return L, "#8A96B4"


CREW.update({"Rosa": rosa, "Okafor": okafor, "Dale": dale, "Pip": pip, "Hollis": hollis, "Lim": lim, "Joe": joe, "Dex": dex})
CREW["Hale"] = hale


def backdrop(color):
    """A jagged sticker burst in the character's color behind them, with an ink edge."""
    import math

    pts = []
    for i in range(22):
        a = i / 22 * 2 * math.pi
        r = 128 if i % 2 == 0 else 104
        pts.append((150 + r * math.cos(a), 168 + r * 1.02 * math.sin(a)))
    d = "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts) + " Z"
    return path(d, color, INK, 4)


def svg(who, mood, with_backdrop=True):
    layers, color = CREW[who](mood)
    body = "".join(layers)
    back = backdrop(color) if with_backdrop else ""
    # The whole bust leans a little: attitude.
    lean = {"Juno": -4, "Theo": 5, "Priya": -2, "Dale": 3, "Pip": -3, "Hollis": 2, "Dex": -3}.get(who, 0)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 330" width="600" height="660">'
            f'{back}<g transform="rotate({lean} 150 300)">{body}</g></svg>')


def main():
    os.makedirs(OUT, exist_ok=True)
    which = sys.argv[1:] or list(CREW)
    for who in which:
        for mood in MOODS:
            name = f"{who}_{mood}"
            svg_path = os.path.join(OUT, name + ".svg")
            with open(svg_path, "w") as f:
                f.write(svg(who, mood))
            subprocess.run(["rsvg-convert", "-w", "600", "-h", "660", "-o", os.path.join(OUT, name + ".png"), svg_path], check=True)
            print("wrote", os.path.relpath(os.path.join(OUT, name + ".png"), ROOT))


if __name__ == "__main__":
    main()
