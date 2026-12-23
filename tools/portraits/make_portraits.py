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
    """An anime eye: white, iris with a darker top, pupil, two catchlights, a thick upper lash line."""
    out = []
    rx, ry = 15, 12
    iris_r, look_y = 9.5, 1
    if mood == "shocked":
        rx, ry, iris_r, look_y = 16, 15, 6.5, 0
    if mood == "worried":
        ry, look_y = 11, 3
    out.append(ellipse(cx, cy, rx, ry, "#FFFFFF", INK, 2.4))
    clip = f'clip-path="url(#eye{side})"'
    out.append(f'<clipPath id="eye{side}"><ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}"/></clipPath>')
    out.append(f'<g {clip}>')
    out.append(ellipse(cx + (1 if side == "L" else -1), cy + look_y, iris_r, iris_r * 1.12, iris, None))
    out.append(ellipse(cx, cy + look_y - iris_r * 0.55, iris_r * 1.1, iris_r * 0.55, INK, None, extra='opacity="0.35"'))
    out.append(ellipse(cx + (1 if side == "L" else -1), cy + look_y + 1, iris_r * 0.42, iris_r * 0.5, INK, None))
    out.append(ellipse(cx + 3.5, cy + look_y - 3.5, 3, 3, "#FFFFFF", None))
    out.append(ellipse(cx - 3, cy + look_y + 4, 1.4, 1.4, "#FFFFFF", None))
    if mood == "smirk" and side == "R":
        # A lazy half-closed lid on one eye.
        out.append(path(f"M{cx - rx - 2} {cy - ry - 2} L{cx + rx + 2} {cy - ry - 2} L{cx + rx + 2} {cy + 1} Q{cx} {cy - 4} {cx - rx - 2} {cy + 1} Z", lid_color, None))
    out.append("</g>")
    top = cy - ry + (13 if (mood == "smirk" and side == "R") else 0)
    sgn = -1 if side == "L" else 1
    # Upper lash line (thick), with a flick at the outer corner.
    out.append(line(f"M{cx - rx - 1} {top + 3} Q{cx} {top - 6} {cx + rx + 1} {top + 3}", INK, 5))
    outer = cx + sgn * (rx + 1)
    flick = 9 if liner else 5
    out.append(line(f"M{outer} {top + 3} L{outer + sgn * flick} {top - 3 - (3 if liner else 0)}", INK, 4.2 if liner else 3.6))
    out.append(line(f"M{cx - rx + 3} {cy + ry - 1} Q{cx} {cy + ry + 2} {cx + rx - 3} {cy + ry - 1}", INK, 1.6, 'opacity="0.6"'))
    return "".join(out)


def brows(mood, y, color, thick=5.5):
    # Left brow from (106, y) to (138, y); inner end is the right end for the left brow.
    shapes = {
        "normal": ((108, y + 2), (122, y - 3), (138, y)),
        "smirk": ((108, y + 3), (122, y - 1), (138, y + 3)),
        "worried": ((108, y + 2), (124, y), (138, y - 7)),
        "shocked": ((108, y - 4), (122, y - 10), (138, y - 6)),
    }
    shapes_r = {
        "normal": ((162, y), (178, y - 3), (192, y + 2)),
        "smirk": ((162, y - 6), (178, y - 13), (192, y - 6)),  # one brow up: the cocky one
        "worried": ((162, y - 7), (176, y), (192, y + 2)),
        "shocked": ((162, y - 6), (178, y - 10), (192, y - 4)),
    }
    out = []
    for (a, b, c) in (shapes[mood], shapes_r[mood]):
        out.append(line(f"M{a[0]} {a[1]} Q{b[0]} {b[1]} {c[0]} {c[1]}", color, thick))
    return "".join(out)


def mouth(mood, y=198, teeth=False):
    if mood == "normal":
        return line(f"M138 {y} Q150 {y + 5} 162 {y - 1}", INK, 3.4)
    if mood == "smirk":
        if teeth:
            return path(f"M134 {y - 2} Q152 {y + 10} 170 {y - 10} Q156 {y - 2} 134 {y - 2} Z", "#FFFFFF", INK, 3) + line(f"M168 {y - 9} l5 -2", INK, 2.6)
        return line(f"M136 {y} Q154 {y + 4} 168 {y - 9}", INK, 3.6) + line(f"M168 {y - 9} l4 -1", INK, 2.6)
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
    # Neck.
    L.append(path("M130 196 L170 196 L172 236 C158 246 142 246 128 236 Z", skin))
    L.append(path("M130 200 L170 200 L170 220 C158 228 142 228 130 220 Z", shade, None))
    # Chunky headphones around the neck, a star sticker on one cup.
    L.append(line("M76 248 C88 214 212 214 224 248", INK, 20))
    L.append(line("M76 248 C88 214 212 214 224 248", pink, 12))
    L.append(line("M90 236 C110 222 190 222 210 236", "#FFFFFF", 3, 'opacity="0.6"'))
    L.append(ellipse(74, 254, 22, 28, pink) + ellipse(74, 254, 12, 17, pink_d, None))
    L.append(ellipse(226, 254, 22, 28, pink) + ellipse(226, 254, 12, 17, pink_d, None))
    L.append(path("M226 242 l3 7 l7 1 l-5 5 l1 7 l-6 -3 l-6 3 l1 -7 l-5 -5 l7 -1 Z", "#FFE14D", INK, 1.6))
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
    # High-top fade: tall, squared, a shaved part line, sharp lineup.
    L.append(path("M90 120 C88 80 92 30 112 18 C140 6 178 8 198 20 C214 34 214 84 210 120 C196 104 104 104 90 120 Z", hair))
    L.append(path("M104 40 C130 24 170 24 194 38 L192 48 C168 36 132 36 106 50 Z", hair_l, None))
    L.append(line("M124 104 L134 84", "#C28A6A", 2.6))  # the shaved part
    L.append(path("M90 120 L96 150 L100 122 Z", hair) + path("M210 120 L204 150 L200 122 Z", hair))
    # Shades pushed up: gold frames, teal mirrored lenses with a glint.
    L.append(line("M98 104 L202 104", INK, 6))
    L.append(path("M104 94 h38 v20 q-19 8 -38 0 Z", "#12B5B0", INK, 3) + path("M158 94 h38 v20 q-19 8 -38 0 Z", "#12B5B0", INK, 3))
    L.append(line("M142 100 L158 100", gold, 3))
    L.append(line("M110 98 l10 12", "#FFFFFF", 3, 'opacity="0.8"') + line("M164 98 l10 12", "#FFFFFF", 3, 'opacity="0.8"'))
    L.append(blush(mood, "#E27A6A", 0.25))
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
    lean = {"Juno": -4, "Theo": 5, "Priya": -2}[who]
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
