#!/usr/bin/env python3
"""生成 Demo 用的占位图片，写入 Assets.xcassets。

只依赖 Python 标准库（zlib / struct），不需要 Pillow。
用法：python3 Tools/make_assets.py
"""

import math
import os
import random
import struct
import zlib

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ASSETS = os.path.join(ROOT, "MoveDemo", "Resources", "Assets.xcassets")


# ---------------------------------------------------------------- PNG 编码

def write_png(path, w, h, buf):
    """buf 为 w*h*4 的 RGBA bytearray。"""
    raw = bytearray()
    stride = w * 4
    for y in range(h):
        raw.append(0)
        raw.extend(buf[y * stride:(y + 1) * stride])

    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(png)


def write_asset(name, w, h, buf):
    folder = os.path.join(ASSETS, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    write_png(os.path.join(folder, name + ".png"), w, h, buf)
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        f.write('{\n  "images" : [\n    {\n      "filename" : "%s.png",\n'
                '      "idiom" : "universal",\n      "scale" : "3x"\n    }\n  ],\n'
                '  "info" : {\n    "author" : "xcode",\n    "version" : 1\n  }\n}\n' % name)


# ---------------------------------------------------------------- 工具

def clamp(v, lo=0.0, hi=255.0):
    return lo if v < lo else hi if v > hi else v


def mix(a, b, t):
    return (a[0] + (b[0] - a[0]) * t,
            a[1] + (b[1] - a[1]) * t,
            a[2] + (b[2] - a[2]) * t)


def ramp(stops, t):
    """stops: [(pos, (r,g,b)), ...] 升序。"""
    if t <= stops[0][0]:
        return stops[0][1]
    for i in range(1, len(stops)):
        p0, c0 = stops[i - 1]
        p1, c1 = stops[i]
        if t <= p1:
            k = (t - p0) / max(1e-6, p1 - p0)
            k = k * k * (3 - 2 * k)  # smoothstep，避免色带
            return mix(c0, c1, k)
    return stops[-1][1]


def smoothstep(e0, e1, x):
    t = clamp((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- 风景

def render_landscape(p, w, h):
    """天空渐变 + 太阳 + 双层山脊剪影 + 水面反光 + 颗粒 + 暗角。"""
    rng = random.Random(p["seed"])
    sky = p["sky"]                     # [(pos, color)]
    sun_x, sun_y = p["sun_xy"]
    sun_col = p["sun"]
    sun_r = p.get("sun_radius", 0.0)   # 0 表示只留光晕
    glow = p.get("glow", 0.45)
    horizon = p["horizon"]
    ground = p.get("ground")           # [(pos, color)] 水面/沙地渐变
    glitter = p.get("glitter", 0.0)
    ridges = p.get("ridges", [])       # [(color, base, amp, freq, phase, sharp)]

    ridge_maps = []
    for color, base, amp, freq, phase, sharp in ridges:
        heights = []
        for x in range(w):
            t = x / w
            yv = (base + amp * math.sin(freq * t * math.tau + phase)
                  + amp * 0.35 * math.sin(freq * 2.7 * t * math.tau + phase * 1.7))
            heights.append(yv)
        ridge_maps.append((color, heights, sharp))

    buf = bytearray(w * h * 4)
    state = rng.randint(1, 1 << 30)
    for y in range(h):
        ty = y / (h - 1)
        sky_c = ramp(sky, clamp(ty / horizon, 0, 1))
        for x in range(w):
            tx = x / w
            r, g, b = sky_c

            # 太阳：光晕 + 实心圆盘
            dx, dy = (tx - sun_x) * 1.4, (ty - sun_y)
            d2 = dx * dx + dy * dy
            halo = glow * max(0.0, 1.0 - d2 * 6.0) ** 3
            r, g, b = mix((r, g, b), sun_col, min(1.0, halo))
            if sun_r > 0:
                d = math.hypot(tx - sun_x, ty - sun_y)
                disc = smoothstep(sun_r, sun_r * 0.72, d)
                r, g, b = mix((r, g, b), sun_col, disc * 0.95)

            # 山脊：清晰的剪影 + 极窄的过渡
            for color, heights, sharp in ridge_maps:
                hf = heights[x]
                if ty > hf:
                    edge = smoothstep(hf, hf + sharp, ty)
                    depth = clamp((ty - hf) / max(0.001, 1.0 - hf))
                    rc = mix(color, (color[0] * 0.72, color[1] * 0.72, color[2] * 0.72), depth * 0.8)
                    r, g, b = mix((r, g, b), rc, edge)
                    break

            # 水面
            if ground and ty > horizon:
                k = (ty - horizon) / max(0.001, 1.0 - horizon)
                wr, wg, wb = ramp(ground, k)
                # 太阳倒影：靠近地平线更宽更亮
                col_w = 0.055 + 0.30 * k
                streak = max(0.0, 1.0 - abs(tx - sun_x) / col_w) ** 2
                ripple = (0.70 + 0.22 * math.sin(y * 0.18 + x * 0.03)
                          + 0.08 * math.sin(x * 0.09 + y * 0.05))
                depth_fade = (1.0 - k) ** 0.6
                refl = streak * ripple * depth_fade * glitter
                wr, wg, wb = mix((wr, wg, wb), sun_col, min(0.9, refl))
                edge = smoothstep(horizon, horizon + 0.012, ty)
                r, g, b = mix((r, g, b), (wr, wg, wb), edge)

            state = (state * 1103515245 + 12345) & 0x7FFFFFFF
            noise = ((state >> 16) % 7) - 3

            vx, vy = tx - 0.5, ty - 0.5
            v = 1.0 - 0.42 * (vx * vx * 1.3 + vy * vy) * 1.6

            i = (y * w + x) * 4
            buf[i] = int(clamp(r * v + noise))
            buf[i + 1] = int(clamp(g * v + noise))
            buf[i + 2] = int(clamp(b * v + noise))
            buf[i + 3] = 255
    return buf


# ---------------------------------------------------------------- 室内（焦外光斑）

def render_bokeh(p, w, h):
    rng = random.Random(p["seed"])
    bg = p["bg"]
    dots = []
    for _ in range(p.get("count", 14)):
        cx = rng.uniform(-0.1, 1.1)
        cy = rng.uniform(-0.05, 1.05)
        rad = rng.uniform(0.05, 0.22)
        col = rng.choice(p["palette"])
        a = rng.uniform(0.18, 0.55)
        dots.append((cx, cy, rad, col, a))
    buf = bytearray(w * h * 4)
    state = rng.randint(1, 1 << 30)
    for y in range(h):
        ty = y / (h - 1)
        base = ramp(bg, ty)
        for x in range(w):
            tx = x / w
            r, g, b = base
            for cx, cy, rad, col, a in dots:
                d = math.hypot((tx - cx) * (w / h), (ty - cy))
                k = smoothstep(rad, rad * 0.55, d) * a
                if k > 0.002:
                    r, g, b = mix((r, g, b), col, min(1.0, k))
            state = (state * 1103515245 + 12345) & 0x7FFFFFFF
            noise = ((state >> 16) % 7) - 3
            vx, vy = tx - 0.5, ty - 0.5
            v = 1.0 - 0.35 * (vx * vx + vy * vy) * 1.4
            i = (y * w + x) * 4
            buf[i] = int(clamp(r * v + noise))
            buf[i + 1] = int(clamp(g * v + noise))
            buf[i + 2] = int(clamp(b * v + noise))
            buf[i + 3] = 255
    return buf


# ---------------------------------------------------------------- 头像

def render_avatar(c1, c2, w, h, seed):
    rng = random.Random(seed)
    buf = bytearray(w * h * 4)
    state = rng.randint(1, 1 << 30)
    hx, hy, hr = 0.5, 0.40, 0.175
    sx, sy, srx, sry = 0.5, 1.04, 0.37, 0.34
    for y in range(h):
        ty = y / (h - 1)
        for x in range(w):
            tx = x / w
            c = mix(c1, c2, tx * 0.35 + ty * 0.75)
            d_head = math.hypot(tx - hx, ty - hy)
            d_body = math.hypot((tx - sx) / srx, (ty - sy) / sry)
            a = 0.0
            if d_head < hr:
                a = smoothstep(hr, hr * 0.9, d_head)
            if d_body < 1.0:
                a = max(a, smoothstep(1.0, 0.92, d_body))
            c = mix(c, (255, 255, 255), a * 0.86)
            hi = max(0.0, 1.0 - math.hypot(tx - 0.28, ty - 0.18) * 2.2) ** 2
            c = mix(c, (255, 255, 255), hi * 0.16)
            state = (state * 1103515245 + 12345) & 0x7FFFFFFF
            n = ((state >> 16) % 7) - 3
            i = (y * w + x) * 4
            buf[i] = int(clamp(c[0] + n))
            buf[i + 1] = int(clamp(c[1] + n))
            buf[i + 2] = int(clamp(c[2] + n))
            buf[i + 3] = 255
    return buf


def round_mask(buf, w, h, radius):
    for y in range(h):
        for x in range(w):
            dx = radius - x if x < radius else (x - (w - 1 - radius) if x > w - 1 - radius else 0)
            dy = radius - y if y < radius else (y - (h - 1 - radius) if y > h - 1 - radius else 0)
            if dx or dy:
                d = math.hypot(dx, dy)
                if d > radius:
                    buf[(y * w + x) * 4 + 3] = 0
                else:
                    buf[(y * w + x) * 4 + 3] = int(255 * (1.0 - max(0.0, d - radius + 1)))
    return buf


def circle_mask(buf, w, h):
    r = min(w, h) / 2.0
    cx, cy = w / 2.0, h / 2.0
    for y in range(h):
        for x in range(w):
            d = math.hypot(x - cx + 0.5, y - cy + 0.5)
            a = 255 if d <= r - 1 else int(max(0.0, (r - d)) * 255)
            buf[(y * w + x) * 4 + 3] = min(255, a)
    return buf


# ---------------------------------------------------------------- 场景

SCENES = {
    "photo-sunset": dict(
        kind="landscape", seed=11, glow=0.75, sun_radius=0.055,
        sky=[(0.0, (86, 78, 118)), (0.45, (206, 128, 132)), (1.0, (255, 198, 146))],
        sun=(255, 240, 206), sun_xy=(0.63, 0.30), horizon=0.60,
        ridges=[((74, 54, 72), 0.50, 0.045, 1.3, 0.6, 0.004),
                ((48, 38, 56), 0.56, 0.030, 2.1, 2.4, 0.004)],
        ground=[(0.0, (252, 186, 140)), (0.35, (206, 128, 116)), (1.0, (74, 58, 78))],
        glitter=0.85),
    "photo-surf": dict(
        kind="landscape", seed=23, glow=0.32, sun_radius=0.0,
        sky=[(0.0, (150, 186, 196)), (0.5, (206, 228, 230)), (1.0, (238, 244, 240))],
        sun=(255, 252, 244), sun_xy=(0.22, 0.16), horizon=0.44,
        ridges=[((56, 104, 100), 0.40, 0.022, 0.9, 1.2, 0.003)],
        ground=[(0.0, (176, 214, 210)), (0.25, (92, 152, 152)), (1.0, (28, 76, 84))],
        glitter=0.30),
    "photo-beach": dict(
        kind="landscape", seed=31, glow=0.42, sun_radius=0.045,
        sky=[(0.0, (168, 198, 214)), (0.5, (226, 236, 236)), (1.0, (250, 240, 220))],
        sun=(255, 248, 226), sun_xy=(0.735, 0.20), horizon=0.52,
        ridges=[((72, 118, 118), 0.46, 0.018, 1.1, 2.0, 0.003)],
        ground=[(0.0, (206, 232, 228)), (0.22, (128, 190, 190)), (0.62, (92, 158, 164)),
                (0.72, (232, 214, 184)), (1.0, (204, 180, 148))],
        glitter=0.35),
    "photo-jungle": dict(
        kind="landscape", seed=43, glow=0.22, sun_radius=0.0,
        sky=[(0.0, (196, 216, 196)), (0.5, (150, 186, 158)), (1.0, (208, 222, 196))],
        sun=(255, 250, 224), sun_xy=(0.34, 0.22), horizon=0.42,
        ridges=[((80, 120, 92), 0.40, 0.05, 0.9, 0.8, 0.004),
                ((44, 82, 62), 0.60, 0.07, 1.6, 2.6, 0.004),
                ((22, 52, 40), 0.80, 0.05, 2.4, 4.1, 0.004)]),
    "photo-temple": dict(
        kind="landscape", seed=57, glow=0.26, sun_radius=0.0,
        sky=[(0.0, (150, 158, 172)), (0.5, (198, 202, 208)), (1.0, (232, 226, 214))],
        sun=(255, 246, 228), sun_xy=(0.60, 0.26), horizon=0.55,
        ridges=[((132, 134, 140), 0.50, 0.03, 1.2, 1.6, 0.004),
                ((92, 92, 98), 0.62, 0.05, 1.9, 0.3, 0.004),
                ((58, 58, 64), 0.76, 0.03, 2.6, 3.2, 0.004)]),
    "photo-cliff": dict(
        kind="landscape", seed=67, glow=0.3, sun_radius=0.0,
        sky=[(0.0, (128, 152, 180)), (0.5, (176, 194, 210)), (1.0, (232, 228, 220))],
        sun=(255, 248, 232), sun_xy=(0.18, 0.24), horizon=0.58,
        ridges=[((86, 96, 108), 0.44, 0.04, 1.3, 2.8, 0.004),
                ((52, 62, 76), 0.60, 0.05, 2.0, 0.9, 0.004)],
        ground=[(0.0, (150, 172, 186)), (0.3, (78, 102, 124)), (1.0, (24, 36, 52))],
        glitter=0.35),
}

BOKEH = {
    "photo-restaurant": dict(
        kind="bokeh", seed=79, count=16,
        bg=[(0.0, (58, 38, 30)), (0.55, (36, 24, 20)), (1.0, (18, 14, 13))],
        palette=[(255, 196, 128), (255, 168, 96), (230, 208, 176), (196, 120, 72), (255, 226, 180)]),
    "photo-cafe": dict(
        kind="bokeh", seed=83, count=14,
        bg=[(0.0, (62, 50, 42)), (0.5, (40, 32, 28)), (1.0, (20, 17, 16))],
        palette=[(246, 214, 160), (214, 176, 120), (255, 232, 194), (168, 126, 84), (238, 198, 150)]),
}

AVATAR_PALETTE = [
    ((244, 186, 158), (198, 104, 96)),
    ((176, 206, 226), (86, 124, 168)),
    ((198, 220, 186), (88, 134, 108)),
    ((240, 214, 168), (192, 144, 92)),
    ((214, 196, 226), (124, 104, 156)),
    ((236, 190, 176), (164, 104, 100)),
    ((176, 214, 208), (74, 130, 126)),
    ((200, 200, 208), (100, 102, 114)),
]


# ---------------------------------------------------------------- App 图标

def make_app_icon():
    """1024x1024 图标：深墨底 + 白色圆环与圆点（品牌字标里的 o）。"""
    w = h = 1024
    buf = bytearray(w * h * 4)
    top, bot = (36, 46, 44), (10, 11, 12)
    cx, cy = w / 2.0, h / 2.0
    for y in range(h):
        ty = y / (h - 1)
        base = mix(top, bot, ty ** 0.9)
        for x in range(w):
            tx = x / w
            c = base
            g = max(0.0, 1.0 - ((tx - 0.28) ** 2 + (ty - 0.22) ** 2) * 2.6) ** 2
            c = mix(c, (255, 236, 212), g * 0.10)
            d = math.hypot(x - cx, y - cy)
            ring = smoothstep(38.0, 30.0, abs(d - 252.0))
            dot = smoothstep(58.0, 48.0, d)
            c = mix(c, (255, 255, 255), max(ring, dot) * 0.98)
            i = (y * w + x) * 4
            buf[i] = int(clamp(c[0]))
            buf[i + 1] = int(clamp(c[1]))
            buf[i + 2] = int(clamp(c[2]))
            buf[i + 3] = 255

    folder = os.path.join(ASSETS, "AppIcon.appiconset")
    os.makedirs(folder, exist_ok=True)
    write_png(os.path.join(folder, "AppIcon.png"), w, h, buf)
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        f.write("""{
  "images" : [
    {
      "filename" : "AppIcon.png",
      "idiom" : "universal",
      "platform" : "ios",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
""")
    print("icon AppIcon")


def main():
    os.makedirs(ASSETS, exist_ok=True)
    with open(os.path.join(ASSETS, "Contents.json"), "w") as f:
        f.write('{\n  "info" : {\n    "author" : "xcode",\n    "version" : 1\n  }\n}\n')

    all_scenes = dict(SCENES)
    all_scenes.update(BOKEH)
    for name, scene in all_scenes.items():
        w, h = 400, 520
        if scene["kind"] == "landscape":
            buf = render_landscape(scene, w, h)
        else:
            buf = render_bokeh(scene, w, h)
        write_asset(name, w, h, buf)
        print("photo", name)

    for idx, (c1, c2) in enumerate(AVATAR_PALETTE, start=1):
        name = "avatar-%d" % idx
        w = h = 210
        buf = render_avatar(c1, c2, w, h, seed=idx * 97)
        circle_mask(buf, w, h)
        write_asset(name, w, h, buf)
        print("avatar", name)

    # 大标题里的内嵌图：80pt @3x
    buf = render_landscape(SCENES["photo-sunset"], 132, 132)
    round_mask(buf, 132, 132, 30)
    write_asset("chip-bali", 132, 132, buf)

    # 副标题里的小圆图
    buf = render_landscape(SCENES["photo-temple"], 60, 60)
    circle_mask(buf, 60, 60)
    write_asset("chip-mini", 60, 60, buf)

    # 头像叠图（三个圆，透明底）
    cw, ch, d, ring = 312, 132, 120, 3
    buf = bytearray(cw * ch * 4)
    for i, pal in enumerate([AVATAR_PALETTE[0], AVATAR_PALETTE[2], AVATAR_PALETTE[5]]):
        ax = 66 + i * 90
        sub = render_avatar(pal[0], pal[1], d, d, seed=300 + i)
        circle_mask(sub, d, d)
        # 先铺一层白色圆环，形成叠头像的白边
        for y in range(-ring, d + ring):
            for x in range(-ring, d + ring):
                if math.hypot(x - d / 2 + 0.5, y - d / 2 + 0.5) > d / 2 + ring:
                    continue
                px, py = ax - d // 2 + x, 6 + y
                if 0 <= px < cw and 0 <= py < ch:
                    di = (py * cw + px) * 4
                    buf[di:di + 4] = b"\xff\xff\xff\xff"
        for y in range(d):
            for x in range(d):
                sidx = (y * d + x) * 4
                a = sub[sidx + 3]
                if not a:
                    continue
                dx, dy = ax - d // 2 + x, 6 + y
                if not (0 <= dx < cw and 0 <= dy < ch):
                    continue
                didx = (dy * cw + dx) * 4
                if a == 255:
                    buf[didx:didx + 4] = sub[sidx:sidx + 4]
                else:
                    k = a / 255.0
                    for c in range(3):
                        buf[didx + c] = int(buf[didx + c] * (1 - k) + sub[sidx + c] * k)
                    buf[didx + 3] = max(buf[didx + 3], a)
    write_asset("chip-travelers", cw, ch, buf)

    make_app_icon()

    print("done ->", ASSETS)


if __name__ == "__main__":
    main()
