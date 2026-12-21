import math
import random
import pygame

COLS, ROWS = 100, 98  #[span_0](start_span)[span_0](end_span)
CX = COLS // 2  #[span_1](start_span)[span_1](end_span)

LX, LY, LZ = -0.55, -0.5, 0.67  #[span_2](start_span)[span_2](end_span)
_n = math.sqrt(LX * LX + LY * LY + LZ * LZ)  #[span_3](start_span)[span_3](end_span)
LX, LY, LZ = LX / _n, LY / _n, LZ / _n  #[span_4](start_span)[span_4](end_span)


def lambert(nx, ny, nz):  #[span_5](start_span)[span_5](end_span)
    m = math.sqrt(nx * nx + ny * ny + nz * nz) or 1  #[span_6](start_span)[span_6](end_span)
    return max(0.0, (nx * LX + ny * LY + nz * LZ) / m)  #[span_7](start_span)[span_7](end_span)


def shade(c, f):  #[span_8](start_span)[span_8](end_span)
    return tuple(max(0, min(255, int(v * f))) for v in c)  #[span_9](start_span)[span_9](end_span)


def mix(c1, c2, t):  #[span_10](start_span)[span_10](end_span)
    t = max(0, min(1, t))  #[span_11](start_span)[span_11](end_span)
    return tuple(int(a + (b - a) * t) for a, b in zip(c1, c2))  #[span_12](start_span)[span_12](end_span)


ARBOL_BLANCO = True  #[span_13](start_span)[span_13](end_span)

VERDE = [  #[span_14](start_span)[span_14](end_span)
    (0, (6, 35, 18)),  #[span_15](start_span)[span_15](end_span)
    (0.4, (25, 110, 45)),  #[span_16](start_span)[span_16](end_span)
    (0.75, (55, 180, 75)),  #[span_17](start_span)[span_17](end_span)
    (1.0, (140, 235, 120)),  #[span_18](start_span)[span_18](end_span)
    (1.25, (215, 255, 175)),  #[span_19](start_span)[span_19](end_span)
]
BLANCO = [  #[span_20](start_span)[span_20](end_span)
    (0, (22, 28, 48)),  #[span_21](start_span)[span_21](end_span)
    (0.4, (105, 120, 165)),  #[span_22](start_span)[span_22](end_span)
    (0.75, (210, 222, 242)),  #[span_23](start_span)[span_23](end_span)
    (1.0, (248, 251, 255)),  #[span_24](start_span)[span_24](end_span)
    (1.25, (255, 255, 255)),  #[span_25](start_span)[span_25](end_span)
]
GREEN_STOPS = BLANCO if ARBOL_BLANCO else VERDE  #[span_26](start_span)[span_26](end_span)
RAMP = " .:-=+*#%@"  #[span_27](start_span)[span_27](end_span)


def green(b):  #[span_28](start_span)[span_28](end_span)[span_29](start_span)[span_29](end_span)
    b = max(0, min(1.25, b))  #[span_30](start_span)[span_30](end_span)
    for (b0, c0), (b1, c1) in zip(GREEN_STOPS, GREEN_STOPS[1:]):  #[span_31](start_span)[span_31](end_span)
        if b <= b1:  #[span_32](start_span)[span_32](end_span)[span_33](start_span)[span_33](end_span)
            return mix(c0, c1, (b - b0) / (b1 - b0))  #[span_34](start_span)[span_34](end_span)[span_35](start_span)[span_35](end_span)
    return GREEN_STOPS[-1][1]  #[span_36](start_span)[span_36](end_span)[span_37](start_span)[span_37](end_span)


def char_for(b):  #[span_38](start_span)[span_38](end_span)[span_39](start_span)[span_39](end_span)
    i = int(max(0, min(0.999, b / 1.2)) * len(RAMP)) + random.choice((-1, 0, 0, 1))  #[span_40](start_span)[span_40](end_span)[span_41](start_span)[span_41](end_span)
    return RAMP[max(0, min(len(RAMP) - 1, i))]  #[span_42](start_span)[span_42](end_span)


def inside(poly, x, y):  #[span_43](start_span)[span_43](end_span)
    c = False  #[span_44](start_span)[span_44](end_span)
    n = len(poly)  #[span_45](start_span)[span_45](end_span)
    for i in range(n):  #[span_46](start_span)[span_46](end_span)
        x1, y1 = poly[i]  #[span_47](start_span)[span_47](end_span)
        x2, y2 = poly[(i + 1) % n]  #[span_48](start_span)[span_48](end_span)
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:  #[span_49](start_span)[span_49](end_span)
            c = not c  #[span_50](start_span)[span_50](end_span)
    return c  #[span_51](start_span)[span_51](end_span)


def cx_f(x):  #[span_52](start_span)[span_52](end_span)
    return CX  #[span_53](start_span)[span_53](end_span)


def build_star(ev):  #[span_54](start_span)[span_54](end_span)
    cy, ro, ri = 8, 7.5, 3.2  #[span_55](start_span)[span_55](end_span)
    poly = []  #[span_56](start_span)[span_56](end_span)
    for i in range(10):  #[span_57](start_span)[span_57](end_span)
        a = -math.pi / 2 + i * math.pi / 5  #[span_58](start_span)[span_58](end_span)
        r = ro if i % 2 == 0 else ri  #[span_59](start_span)[span_59](end_span)
        poly.append((CX + r * math.cos(a), cy + r * math.sin(a)))  #[span_60](start_span)[span_60](end_span)
    for y in range(0, 16):  #[span_61](start_span)[span_61](end_span)
        row = []  #[span_62](start_span)[span_62](end_span)
        for x in range(CX - 9, CX + 10):  #[span_63](start_span)[span_63](end_span)
            if inside(poly, x, y):  #[span_64](start_span)[span_64](end_span)
                ang = (math.atan2(y - cy, x - cx_f(x)) + math.pi / 2) % (2 * math.pi)  #[span_65](start_span)[span_65](end_span)
                facet = int(ang / (math.pi / 5)) % 2  #[span_66](start_span)[span_66](end_span)
                base = (255, 225, 90) if facet == 0 else (205, 140, 25)  #[span_67](start_span)[span_67](end_span)
                d = math.hypot(x - CX, y - cy) / ro  #[span_68](start_span)[span_68](end_span)
                row.append((x, y, mix((255, 250, 200), base, d * 1.3), random.choice("*+")))  #[span_69](start_span)[span_69](end_span)
        random.shuffle(row)  #[span_70](start_span)[span_70](end_span)
        ev += row  #[span_71](start_span)[span_71](end_span)


def build_tree_profile():
    # Reconstrucción de sel: {y: (capa_l, semiancho_r, factor_u)} para el perfil escalonado.
    tiers = [
        (16, 22, 3.5, 11.5),
        (22, 34, 11.5, 20.5),
        (34, 48, 20.5, 29.5),
        (48, 64, 29.5, 38.0),
        (64, 84, 38.0, 46.5),
    ]
    sel = {}
    for tier_idx, (y_start, y_end, r_start, r_end) in enumerate(tiers):
        span = max(1, y_end - y_start)
        for y in range(y_start, y_end):
            t = (y - y_start) / span
            r = r_start + (r_end - r_start) * (t ** 0.92)
            sel[y] = (tier_idx, r, t)
    return sel


def build_tree(ev, surf, sel):  #[span_72](start_span)[span_72](end_span)
    for y, (l, r, u) in sel.items():  #[span_73](start_span)[span_73](end_span)
        row = []  #[span_74](start_span)[span_74](end_span)
        for x in range(int(CX - r), int(CX + r) + 1):  #[span_75](start_span)[span_75](end_span)
            dx = x - CX  #[span_76](start_span)[span_76](end_span)
            if abs(dx) >= r - 1 and random.random() < 0.3:  #[span_77](start_span)[span_77](end_span)
                continue  #[span_78](start_span)[span_78](end_span)

            shadow = 1.0  #[span_79](start_span)[span_79](end_span)
            for d in (1, 2, 3):  #[span_80](start_span)[span_80](end_span)
                s = sel.get(y - d)  #[span_81](start_span)[span_81](end_span)
                if s and s[0] < l and abs(dx) <= s[1]:  #[span_82](start_span)[span_82](end_span)
                    shadow = min(shadow, 0.4 + 0.15 * (d - 1))  #[span_83](start_span)[span_83](end_span)
            ux = max(-1, min(1, dx / max(r, 1)))  #[span_84](start_span)[span_84](end_span)
            uz = math.sqrt(max(0.0, 1 - ux * ux))  #[span_85](start_span)[span_85](end_span)
            b = 0.32 + 0.95 * lambert(ux, -0.5, uz)  #[span_86](start_span)[span_86](end_span)
            b *= shadow  #[span_87](start_span)[span_87](end_span)
            b *= 0.85 + 0.3 * random.random() + 0.1 * math.sin(math.asin(ux) * 9 + y * 0.5)  #[span_88](start_span)[span_88](end_span)
            if u > 0.88:  #[span_89](start_span)[span_89](end_span)
                b *= 0.75  #[span_90](start_span)[span_90](end_span)
            surf[(x, y)] = (ux, uz)  #[span_91](start_span)[span_91](end_span)
            row.append((abs(dx) + random.uniform(0, 6), (x, y, green(b), char_for(b))))  #[span_92](start_span)[span_92](end_span)
        row.sort(key=lambda t: t[0])  #[span_93](start_span)[span_93](end_span)
        ev += [e for _, e in row]  #[span_94](start_span)[span_94](end_span)


def build_snow(ev, surf):  #[span_95](start_span)[span_95](end_span)
    cyy, rx, ry = 87, 46, 7  #[span_96](start_span)[span_96](end_span)
    for y in range(80, 95):  #[span_97](start_span)[span_97](end_span)
        row = []  #[span_98](start_span)[span_98](end_span)
        for x in range(CX - rx, CX + rx + 1):  #[span_99](start_span)[span_99](end_span)
            v = ((x - CX) / rx) ** 2 + ((y - cyy) / ry) ** 2  #[span_100](start_span)[span_100](end_span)
            if v <= 1 and (x, y) not in surf:  #[span_101](start_span)[span_101](end_span)
                light = 0.5 - 0.25 * (x - CX) / rx - 0.25 * (y - cyy) / ry  #[span_102](start_span)[span_102](end_span)
                c = mix((120, 150, 205), (205, 222, 245), light + 0.45)  #[span_103](start_span)[span_103](end_span)
                c = mix(c, (130, 155, 205), max(0, v - 0.7) / 0.3)  #[span_104](start_span)[span_104](end_span)
                row.append((x, y, shade(c, 0.95 + random.uniform(-0.07, 0.07)), random.choice(".:-+")))  #[span_105](start_span)[span_105](end_span)
        random.shuffle(row)  #[span_106](start_span)[span_106](end_span)
        ev += row  #[span_107](start_span)[span_107](end_span)


def build_garland(ev, surf):  #[span_108](start_span)[span_108](end_span)[span_109](start_span)[span_109](end_span)
    seen = set()  #[span_110](start_span)[span_110](end_span)[span_111](start_span)[span_111](end_span)

    def spiral(phase, step, color, beads):  #[span_112](start_span)[span_112](end_span)
        y = 18.0  #[span_113](start_span)[span_113](end_span)
        k = 0  #[span_114](start_span)[span_114](end_span)
        while y < 83:  #[span_115](start_span)[span_115](end_span)
            th = (y - 18) * 0.36 + phase  #[span_116](start_span)[span_116](end_span)
            cz = math.cos(th)  #[span_117](start_span)[span_117](end_span)
            if cz > 0.05:  #[span_118](start_span)[span_118](end_span)
                x = CX + int(round((y - 12) * 0.62 * 0.8 * math.sin(th)))  #[span_119](start_span)[span_119](end_span)
                for yy in (int(y), int(y) + 1) if not beads else (int(y),):  #[span_120](start_span)[span_120](end_span)
                    if (x, yy) in surf and (x, yy, color) not in seen:  #[span_121](start_span)[span_121](end_span)
                        if beads and k % 3:  #[span_122](start_span)[span_122](end_span)
                            continue  #[span_123](start_span)[span_123](end_span)
                        seen.add((x, yy, color))  #[span_124](start_span)[span_124](end_span)
                        c = shade(color, 0.45 + 0.75 * cz)  #[span_125](start_span)[span_125](end_span)
                        ev.append((x, yy, c, "-" if not beads else "o"))  #[span_126](start_span)[span_126](end_span)
            y += step  #[span_127](start_span)[span_127](end_span)
            k += 1  #[span_128](start_span)[span_128](end_span)

    spiral(0.0, 0.2, (215, 40, 55), False)  #[span_129](start_span)[span_129](end_span)
    spiral(0.6, 0.2, (255, 205, 80), True)  #[span_130](start_span)[span_130](end_span)


def build_baubles(ev, surf):  #[span_131](start_span)[span_131](end_span)[span_132](start_span)[span_132](end_span)
    palette = [(225, 45, 55), (245, 185, 45), (65, 125, 225), (245, 120, 135)]  #[span_133](start_span)[span_133](end_span)
    placed, tries, occ = [], 0, set()  #[span_134](start_span)[span_134](end_span)
    while len(placed) < 48 and tries < 12000:  #[span_135](start_span)[span_135](end_span)
        tries += 1  #[span_136](start_span)[span_136](end_span)
        x = CX + random.randint(-44, 44)  #[span_137](start_span)[span_137](end_span)
        y = random.randint(22, 78)  #[span_138](start_span)[span_138](end_span)
        r = random.choice((2, 3, 3)) if y < 55 else random.choice((3, 3, 4))  #[span_139](start_span)[span_139](end_span)
        pts = [(x, y), (x + r, y), (x - r, y), (x, y + r), (x, y - r - 1)]  #[span_140](start_span)[span_140](end_span)
        if not all(p in surf for p in pts):  #[span_141](start_span)[span_141](end_span)
            continue  #[span_142](start_span)[span_142](end_span)
        if all((x - px) ** 2 + (y - py) ** 2 > (r + pr + 2) ** 2 for px, py, pr, _ in placed):  #[span_143](start_span)[span_143](end_span)
            placed.append((x, y, r, random.choice(palette)))  #[span_144](start_span)[span_144](end_span)
    random.shuffle(placed)  #[span_145](start_span)[span_145](end_span)
    for x, y, r, col in placed:  #[span_146](start_span)[span_146](end_span)[span_147](start_span)[span_147](end_span)
        ev.append((x, y - r - 1, (200, 200, 200), "|"))  #[span_148](start_span)[span_148](end_span)[span_149](start_span)[span_149](end_span)
        for dy in range(-r, r + 1):  #[span_150](start_span)[span_150](end_span)[span_151](start_span)[span_151](end_span)
            for dx in range(-r, r + 1):  #[span_152](start_span)[span_152](end_span)[span_153](start_span)[span_153](end_span)
                d2 = (dx * dx + dy * dy) / (r * r + 1)  #[span_154](start_span)[span_154](end_span)[span_155](start_span)[span_155](end_span)
                if d2 <= 1:  #[span_156](start_span)[span_156](end_span)[span_157](start_span)[span_157](end_span)
                    sx, sy = dx / (r + 0.5), dy / (r + 0.5)  #[span_158](start_span)[span_158](end_span)[span_159](start_span)[span_159](end_span)
                    sz = math.sqrt(max(0, 1 - sx * sx - sy * sy))  #[span_160](start_span)[span_160](end_span)[span_161](start_span)[span_161](end_span)
                    dif = lambert(sx, sy, sz)  #[span_162](start_span)[span_162](end_span)[span_163](start_span)[span_163](end_span)
                    spec = max(0, (sx * -0.3 + sy * -0.3 + sz * 0.9)) ** 12  #[span_164](start_span)[span_164](end_span)
                    c = shade(col, 0.3 + 0.95 * dif)  #[span_165](start_span)[span_165](end_span)
                    c = mix(c, (255, 255, 255), spec * 0.9)  #[span_166](start_span)[span_166](end_span)
                    ev.append((x + dx, y + dy, c, "O"))  #[span_167](start_span)[span_167](end_span)
                    occ.add((x + dx, y + dy))  #[span_168](start_span)[span_168](end_span)
    return occ  #[span_169](start_span)[span_169](end_span)


def build_lights(ev, surf, occ):  #[span_170](start_span)[span_170](end_span)
    lights = []  #[span_171](start_span)[span_171](end_span)
    cells = [p for p in surf if p not in occ and 20 < p[1] < 80]  #[span_172](start_span)[span_172](end_span)
    count = min(55, len(cells))  # Evita ValueError si quedan menos de 55 celdas libres.
    for p in random.sample(cells, count):  #[span_173](start_span)[span_173](end_span)
        ev.append((p[0], p[1], (255, 245, 170), "*"))  #[span_174](start_span)[span_174](end_span)
        lights.append(p)  #[span_175](start_span)[span_175](end_span)
    return lights  #[span_176](start_span)[span_176](end_span)


def build_gifts(ev):  #[span_177](start_span)[span_177](end_span)[span_178](start_span)[span_178](end_span)[span_179](start_span)[span_179](end_span)
    gold, red_r = (255, 210, 70), (225, 55, 60)  #[span_180](start_span)[span_180](end_span)
    gifts = [  #[span_181](start_span)[span_181](end_span)[span_182](start_span)[span_182](end_span)
        (14, 83, 9, 9, (140, 70, 190), gold),  #[span_183](start_span)[span_183](end_span)
        (24, 80, 12, 12, (50, 175, 80), red_r),  #[span_184](start_span)[span_184](end_span)[span_185](start_span)[span_185](end_span)
        (38, 87, 8, 6, (220, 55, 55), gold),  #[span_186](start_span)[span_186](end_span)[span_187](start_span)[span_187](end_span)
        (56, 84, 10, 9, (60, 120, 220), gold),  #[span_188](start_span)[span_188](end_span)[span_189](start_span)[span_189](end_span)
        (68, 79, 12, 13, (220, 55, 55), gold),  #[span_190](start_span)[span_190](end_span)[span_191](start_span)[span_191](end_span)
        (82, 85, 8, 7, (30, 170, 170), red_r),  #[span_192](start_span)[span_192](end_span)[span_193](start_span)[span_193](end_span)
    ]
    d = 3  #[span_194](start_span)[span_194](end_span)[span_195](start_span)[span_195](end_span)
    for x0, y0, w, h, col, rib in sorted(gifts, key=lambda g: g[1] + g[3]):  #[span_196](start_span)[span_196](end_span)[span_197](start_span)[span_197](end_span)
        mid = x0 + w // 2  #[span_198](start_span)[span_198](end_span)[span_199](start_span)[span_199](end_span)
        for k in range(d, 0, -1):  #[span_200](start_span)[span_200](end_span)[span_201](start_span)[span_201](end_span)
            for x in range(x0 + k, x0 + w + k):  #[span_202](start_span)[span_202](end_span)[span_203](start_span)[span_203](end_span)
                c = shade(col, 1.35 + random.uniform(-0.05, 0.05))  #[span_204](start_span)[span_204](end_span)[span_205](start_span)[span_205](end_span)
                if x in (mid - 1 + k, mid + k):  #[span_206](start_span)[span_206](end_span)[span_207](start_span)[span_207](end_span)
                    c = shade(rib, 1.15)  #[span_208](start_span)[span_208](end_span)
                ev.append((x, y0 - k, c, "#"))  #[span_209](start_span)[span_209](end_span)

        for k in range(1, d + 1):  #[span_210](start_span)[span_210](end_span)
            for j in range(h):  #[span_211](start_span)[span_211](end_span)
                c = shade(col, 0.6 + random.uniform(-0.05, 0.05))  #[span_212](start_span)[span_212](end_span)
                if j == h // 3:  #[span_213](start_span)[span_213](end_span)
                    c = shade(rib, 0.65)  #[span_214](start_span)[span_214](end_span)
                ev.append((x0 + w - 1 + k, y0 - k + 1 + j, c, "#"))  #[span_215](start_span)[span_215](end_span)

        for y in range(y0, y0 + h):  #[span_216](start_span)[span_216](end_span)
            row = []  #[span_217](start_span)[span_217](end_span)
            for x in range(x0, x0 + w):  #[span_218](start_span)[span_218](end_span)
                f = 1.1 - 0.25 * (x - x0) / w + random.uniform(-0.06, 0.06)  #[span_219](start_span)[span_219](end_span)
                c, ch = shade(col, f), "#"  #[span_220](start_span)[span_220](end_span)
                if x in (mid, mid - 1) or y == y0 + h // 3:  #[span_221](start_span)[span_221](end_span)
                    c, ch = shade(rib, 1 + random.uniform(-0.08, 0.08)), "+"  #[span_222](start_span)[span_222](end_span)
                if x in (x0, x0 + w - 1) or y in (y0, y0 + h - 1):  #[span_223](start_span)[span_223](end_span)
                    c = shade(c, 0.7)  #[span_224](start_span)[span_224](end_span)
                row.append((x, y, c, ch))  #[span_225](start_span)[span_225](end_span)
            ev += row  #[span_226](start_span)[span_226](end_span)

        bx, by = mid + 1, y0 - 2  #[span_227](start_span)[span_227](end_span)[span_228](start_span)[span_228](end_span)
        for ox, oy in [(-3, 0), (-2, -1), (-1, 0), (0, 0), (1, 0), (2, -1), (3, 0), (0, -1)]:  #[span_229](start_span)[span_229](end_span)[span_230](start_span)[span_230](end_span)
            ev.append((bx + ox, by + oy, rib, "@"))  #[span_231](start_span)[span_231](end_span)[span_232](start_span)[span_232](end_span)


def build_events():  #[span_233](start_span)[span_233](end_span)[span_234](start_span)[span_234](end_span)
    ev, surf = [], {}  #[span_235](start_span)[span_235](end_span)[span_236](start_span)[span_236](end_span)
    sel = build_tree_profile()
    build_star(ev)  #[span_237](start_span)[span_237](end_span)[span_238](start_span)[span_238](end_span)
    build_tree(ev, surf, sel)  #[span_239](start_span)[span_239](end_span)[span_240](start_span)[span_240](end_span)
    build_snow(ev, surf)  #[span_241](start_span)[span_241](end_span)
    build_garland(ev, surf)  #[span_242](start_span)[span_242](end_span)
    occ = build_baubles(ev, surf)  #[span_243](start_span)[span_243](end_span)
    lights = build_lights(ev, surf, occ)  #[span_244](start_span)[span_244](end_span)
    build_gifts(ev)  #[span_245](start_span)[span_245](end_span)
    return ev, lights  #[span_246](start_span)[span_246](end_span)


def draw_cell(layer, font, e, cw, ch):  #[span_247](start_span)[span_247](end_span)
    x, y, col, c = e  #[span_248](start_span)[span_248](end_span)
    rect = pygame.Rect(x * cw, y * ch, cw, ch)  #[span_249](start_span)[span_249](end_span)
    layer.fill((0, 0, 0, 0), rect)  #[span_250](start_span)[span_250](end_span)
    pygame.draw.rect(layer, shade(col, 0.55) + (255,), rect)  #[span_251](start_span)[span_251](end_span)
    g = font.render(c, True, shade(col, 1.12))  #[span_252](start_span)[span_252](end_span)
    layer.blit(g, g.get_rect(center=rect.center))  #[span_253](start_span)[span_253](end_span)


def main():  #[span_254](start_span)[span_254](end_span)[span_255](start_span)[span_255](end_span)[span_256](start_span)[span_256](end_span)[span_257](start_span)[span_257](end_span)
    pygame.init()  #[span_258](start_span)[span_258](end_span)[span_259](start_span)[span_259](end_span)
    screen = pygame.display.set_mode((0, 0), pygame.FULLSCREEN)  #[span_260](start_span)[span_260](end_span)[span_261](start_span)[span_261](end_span)
    pygame.display.set_caption("Christmas Tree")  #[span_262](start_span)[span_262](end_span)[span_263](start_span)[span_263](end_span)
    pygame.mouse.set_visible(False)  #[span_264](start_span)[span_264](end_span)[span_265](start_span)[span_265](end_span)
    sw, sh = screen.get_size()  #[span_266](start_span)[span_266](end_span)[span_267](start_span)[span_267](end_span)

    ch = max(4, (sh - 80) // ROWS)  #[span_268](start_span)[span_268](end_span)[span_269](start_span)[span_269](end_span)
    cw = max(4, int(ch * 0.9))  #[span_270](start_span)[span_270](end_span)[span_271](start_span)[span_271](end_span)
    ox = (sw - COLS * cw) // 2  #[span_272](start_span)[span_272](end_span)[span_273](start_span)[span_273](end_span)
    font = pygame.font.SysFont("consolas,couriernew,dejavusansmono,monospace", int(ch * 1.35), bold=True)  #[span_274](start_span)[span_274](end_span)[span_275](start_span)[span_275](end_span)
    big = pygame.font.SysFont("arial,helvetica", max(24, int(ch * 3.6)), bold=True)  #[span_276](start_span)[span_276](end_span)[span_277](start_span)[span_277](end_span)
    clock = pygame.time.Clock()  #[span_278](start_span)[span_278](end_span)[span_279](start_span)[span_279](end_span)

    stars = [(random.randrange(sw), random.randrange(ROWS * ch), random.randint(40, 110)) for _ in range(160)]  #[span_280](start_span)[span_280](end_span)[span_281](start_span)[span_281](end_span)
    flakes = [  #[span_282](start_span)[span_282](end_span)[span_283](start_span)[span_283](end_span)
        [random.uniform(0, sw), random.uniform(0, sh), random.uniform(0.8, 2.6), random.uniform(0, 6)]  #[span_284](start_span)[span_284](end_span)[span_285](start_span)[span_285](end_span)
        for _ in range(220)  #[span_286](start_span)[span_286](end_span)[span_287](start_span)[span_287](end_span)
    ]
    msg = "¡FELIZ NAVIDAD!"  #[span_288](start_span)[span_288](end_span)

    def reset():  #[span_289](start_span)[span_289](end_span)
        events, lights = build_events()  #[span_290](start_span)[span_290](end_span)
        layer = pygame.Surface((COLS * cw, ROWS * ch), pygame.SRCALPHA)  #[span_291](start_span)[span_291](end_span)
        return events, lights, layer, 0, 0.0, 0, 0  #[span_292](start_span)[span_292](end_span)

    events, lights, layer, shown, acc, msg_t, tick = reset()  #[span_293](start_span)[span_293](end_span)
    speed = max(2.0, len(events) / 1500)  #[span_294](start_span)[span_294](end_span)
    running = True  #[span_295](start_span)[span_295](end_span)
    while running:  #[span_296](start_span)[span_296](end_span)
        for e in pygame.event.get():  #[span_297](start_span)[span_297](end_span)
            if e.type == pygame.QUIT:  #[span_298](start_span)[span_298](end_span)
                running = False  #[span_299](start_span)[span_299](end_span)
            elif e.type == pygame.KEYDOWN:  #[span_300](start_span)[span_300](end_span)
                if e.key == pygame.K_ESCAPE:  #[span_301](start_span)[span_301](end_span)
                    running = False  #[span_302](start_span)[span_302](end_span)
                elif e.key == pygame.K_SPACE:  #[span_303](start_span)[span_303](end_span)
                    events, lights, layer, shown, acc, msg_t, tick = reset()  #[span_304](start_span)[span_304](end_span)
                elif e.key == pygame.K_UP:  #[span_305](start_span)[span_305](end_span)[span_306](start_span)[span_306](end_span)
                    speed = min(200, speed * 1.25)  #[span_307](start_span)[span_307](end_span)[span_308](start_span)[span_308](end_span)
                elif e.key == pygame.K_DOWN:  #[span_309](start_span)[span_309](end_span)[span_310](start_span)[span_310](end_span)
                    speed = max(0.5, speed / 1.25)  #[span_311](start_span)[span_311](end_span)[span_312](start_span)[span_312](end_span)

        acc += speed  #[span_313](start_span)[span_313](end_span)[span_314](start_span)[span_314](end_span)
        n = int(acc)  #[span_315](start_span)[span_315](end_span)[span_316](start_span)[span_316](end_span)
        acc -= n  #[span_317](start_span)[span_317](end_span)[span_318](start_span)[span_318](end_span)[span_319](start_span)[span_319](end_span)
        for _ in range(n):  #[span_320](start_span)[span_320](end_span)[span_321](start_span)[span_321](end_span)[span_322](start_span)[span_322](end_span)
            if shown < len(events):  #[span_323](start_span)[span_323](end_span)[span_324](start_span)[span_324](end_span)[span_325](start_span)[span_325](end_span)
                draw_cell(layer, font, events[shown], cw, ch)  #[span_326](start_span)[span_326](end_span)[span_327](start_span)[span_327](end_span)
                shown += 1  #[span_328](start_span)[span_328](end_span)[span_329](start_span)[span_329](end_span)

        done = shown >= len(events)  #[span_330](start_span)[span_330](end_span)[span_331](start_span)[span_331](end_span)
        if done:  #[span_332](start_span)[span_332](end_span)[span_333](start_span)[span_333](end_span)
            tick += 1  #[span_334](start_span)[span_334](end_span)[span_335](start_span)[span_335](end_span)
            if tick % 10 == 0 and lights:  #[span_336](start_span)[span_336](end_span)[span_337](start_span)[span_337](end_span)
                for (lx, ly) in random.sample(lights, min(14, len(lights))):  #[span_338](start_span)[span_338](end_span)[span_339](start_span)[span_339](end_span)
                    on = random.random() < 0.5  #[span_340](start_span)[span_340](end_span)[span_341](start_span)[span_341](end_span)
                    col = (255, 245, 170) if on else (150, 120, 40)  #[span_342](start_span)[span_342](end_span)[span_343](start_span)[span_343](end_span)
                    draw_cell(layer, font, (lx, ly, col, "*"), cw, ch)  #[span_344](start_span)[span_344](end_span)[span_345](start_span)[span_345](end_span)

        screen.fill((0, 0, 0))  #[span_346](start_span)[span_346](end_span)[span_347](start_span)[span_347](end_span)
        for sx, sy, b in stars:  #[span_348](start_span)[span_348](end_span)[span_349](start_span)[span_349](end_span)
            screen.set_at((sx, sy), (b, b, b))  #[span_350](start_span)[span_350](end_span)[span_351](start_span)[span_351](end_span)
        screen.blit(layer, (ox, 0))  #[span_352](start_span)[span_352](end_span)[span_353](start_span)[span_353](end_span)

        for f in flakes:  #[span_354](start_span)[span_354](end_span)[span_355](start_span)[span_355](end_span)
            f[1] += f[2]  #[span_356](start_span)[span_356](end_span)[span_357](start_span)[span_357](end_span)
            f[0] += math.sin(f[1] / 25 + f[3]) * 0.6  #[span_358](start_span)[span_358](end_span)[span_359](start_span)[span_359](end_span)
            if f[1] > sh:  #[span_360](start_span)[span_360](end_span)[span_361](start_span)[span_361](end_span)
                f[0], f[1] = random.uniform(0, sw), -4  #[span_362](start_span)[span_362](end_span)[span_363](start_span)[span_363](end_span)
            pygame.draw.circle(screen, (255, 255, 255), (int(f[0]), int(f[1])), 1 if f[2] < 1.7 else 2)  #[span_364](start_span)[span_364](end_span)[span_365](start_span)[span_365](end_span)

        if done:  #[span_366](start_span)[span_366](end_span)[span_367](start_span)[span_367](end_span)
            msg_t += 1  #[span_368](start_span)[span_368](end_span)[span_369](start_span)[span_369](end_span)
            txt = msg[: msg_t // 6]  #[span_370](start_span)[span_370](end_span)[span_371](start_span)[span_371](end_span)
            if txt:  #[span_372](start_span)[span_372](end_span)[span_373](start_span)[span_373](end_span)
                s = big.render(txt, True, (255, 210, 70))  #[span_374](start_span)[span_374](end_span)[span_375](start_span)[span_375](end_span)
                screen.blit(s, s.get_rect(center=(sw // 2, ROWS * ch + (sh - ROWS * ch) // 2)))  #[span_376](start_span)[span_376](end_span)[span_377](start_span)[span_377](end_span)

        pygame.display.flip()  #[span_378](start_span)[span_378](end_span)[span_379](start_span)[span_379](end_span)
        clock.tick(60)  #[span_380](start_span)[span_380](end_span)[span_381](start_span)[span_381](end_span)

    pygame.quit()  #[span_382](start_span)[span_382](end_span)


if __name__ == "__main__":  #[span_383](start_span)[span_383](end_span)
    main()  #[span_384](start_span)[span_384](end_span)