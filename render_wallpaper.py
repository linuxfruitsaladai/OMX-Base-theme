#!/usr/bin/env python3
"""Render an ultra-compact indexed PixelField wallpaper PNG (5-100 colors + custom wordmark)."""

import argparse
import math
import os
import re
import struct
import sys
import zlib

BAYER_8X8 = (
    0, 32, 8, 40, 2, 34, 10, 42,
    48, 16, 56, 24, 50, 18, 58, 26,
    12, 44, 4, 36, 14, 46, 6, 38,
    60, 28, 52, 20, 62, 30, 54, 22,
    3, 35, 11, 43, 1, 33, 9, 41,
    51, 19, 59, 27, 49, 17, 57, 25,
    15, 47, 7, 39, 13, 45, 5, 37,
    63, 31, 55, 23, 61, 29, 53, 21,
)

VALUE_SIZE = 128
VALUE_SEED = 10407530
HASH_SEED = 663316
NOISE_SCALE = 9.0
ORB_REACH_CELLS = 12.0

WORDMARK_WIDTH = 81
WORDMARK_HEIGHT = 19
WORDMARK_ROWS = (
    "000000000000000001110000000000000000000000000000000000000000000000000000000000000",
    "001111100000011111111111000000111111100001111111000011111110000100010000001000100",
    "011111110000111111111111100001111111100011111111000111111110001100011000011000110",
    "111000111001110001110001110011100011100111000111001110001110011100011100111000111",
    "111000111001110001110001110011100011100111000111001110001110011100011100111000111",
    "111000111001110001110001110011100011100111000111001110001100011100011100111000111",
    "111000111001110001110001110011100011100111000111001110001000011100011100111000111",
    "111000111001110001110001110011100011100111000111001110000000011100011100111000111",
    "111000111001110001110001110111111111101111111110001110000000111111111110111111111",
    "111000111001110001110001110111111111101111111100001110000001111111111100111111111",
    "111000111001110001110001110011100011100111000000001110000000011100011100000000111",
    "111000111001110001110001110011100011101111111111001110001000011100011100011000111",
    "111000111001110001110001110011100011101111111111001110001100011100011100111000111",
    "111000111001110001110001110011100011100111000111001110001110011100011100111000111",
    "111000111001110001110001110011100011100111000111001110001110011100011100111000111",
    "011111110000110001110001100011100011000111000111001111111100011100011000011111110",
    "001111100000010001110001000011100010000111000111001111111000011100010000001111100",
    "000000000000000000000000000000000000000111000110000000000000000000000000000000000",
    "000000000000000000000000000000000000000111000100000000000000000000000000000000000",
)

WORDMARK_ROW_ROLES = (
    5, 5, 5, 5, 5,
    4, 4,
    3, 3, 3, 3,
    2, 2, 2,
    1, 1, 1, 1, 1,
)

PIXEL_FONT_H = 11
PIXEL_FONT = {
    "A": ("0111110", "1111111", "1100011", "1100011", "1111111", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011"),
    "B": ("1111110", "1111111", "1100011", "1100011", "1111110", "1111110", "1100011", "1100011", "1100011", "1111111", "1111110"),
    "C": ("0111110", "1111111", "1100011", "1100000", "1100000", "1100000", "1100000", "1100000", "1100011", "1111111", "0111110"),
    "D": ("1111100", "1111110", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1111110", "1111100"),
    "E": ("1111111", "1111111", "1100000", "1100000", "1111110", "1111110", "1100000", "1100000", "1100000", "1111111", "1111111"),
    "F": ("1111111", "1111111", "1100000", "1100000", "1111110", "1111110", "1100000", "1100000", "1100000", "1100000", "1100000"),
    "G": ("0111110", "1111111", "1100011", "1100000", "1100000", "1101111", "1101111", "1100011", "1100011", "1111111", "0111110"),
    "H": ("1100011", "1100011", "1100011", "1100011", "1111111", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011"),
    "I": ("0111110", "0111110", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0111110", "0111110"),
    "J": ("0011111", "0011111", "0000011", "0000011", "0000011", "0000011", "0000011", "1100011", "1100011", "1111111", "0111110"),
    "K": ("1100011", "1100011", "1100110", "1101100", "1111000", "1111000", "1101100", "1100110", "1100011", "1100011", "1100011"),
    "L": ("1100000", "1100000", "1100000", "1100000", "1100000", "1100000", "1100000", "1100000", "1100000", "1111111", "1111111"),
    "M": ("1100011", "1110111", "1111111", "1111111", "1101011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011"),
    "N": ("1100011", "1110011", "1111011", "1111111", "1101111", "1100111", "1100011", "1100011", "1100011", "1100011", "1100011"),
    "O": ("0111110", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1111111", "0111110"),
    "P": ("1111110", "1111111", "1100011", "1100011", "1111111", "1111110", "1100000", "1100000", "1100000", "1100000", "1100000"),
    "Q": ("0111110", "1111111", "1100011", "1100011", "1100011", "1100011", "1100011", "1101011", "1100111", "1111111", "0111101"),
    "R": ("1111110", "1111111", "1100011", "1100011", "1111110", "1111110", "1100110", "1100011", "1100011", "1100011", "1100011"),
    "S": ("0111110", "1111111", "1100011", "1100000", "1111110", "0111111", "0000011", "0000011", "1100011", "1111111", "0111110"),
    "T": ("1111111", "1111111", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100"),
    "U": ("1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1111111", "0111110"),
    "V": ("1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "1100011", "0110110", "0111110", "0011100", "0011100"),
    "W": ("1100011", "1100011", "1100011", "1100011", "1100011", "1101011", "1111111", "1111111", "1110111", "1100011", "1100011"),
    "X": ("1100011", "1100011", "0110110", "0011100", "0011100", "0011100", "0011100", "0110110", "1100011", "1100011", "1100011"),
    "Y": ("1100011", "1100011", "1100011", "0110110", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100"),
    "Z": ("1111111", "1111111", "0000111", "0001110", "0011100", "0011100", "0111000", "1110000", "1100000", "1111111", "1111111"),
    "0": ("0111110", "1111111", "1100011", "1100111", "1101011", "1110011", "1100011", "1100011", "1100011", "1111111", "0111110"),
    "1": ("0011100", "0111100", "1111100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100", "1111111", "1111111"),
    "2": ("0111110", "1111111", "1100011", "0000011", "0001110", "0111100", "1110000", "1100000", "1100000", "1111111", "1111111"),
    "3": ("0111110", "1111111", "1100011", "0000011", "0011110", "0011110", "0000011", "0000011", "1100011", "1111111", "0111110"),
    "4": ("1100011", "1100011", "1100011", "1100011", "1111111", "1111111", "0000011", "0000011", "0000011", "0000011", "0000011"),
    "5": ("1111111", "1111111", "1100000", "1100000", "1111110", "0111111", "0000011", "0000011", "1100011", "1111111", "0111110"),
    "6": ("0111110", "1111111", "1100011", "1100000", "1111110", "1111111", "1100011", "1100011", "1100011", "1111111", "0111110"),
    "7": ("1111111", "1111111", "0000011", "0000110", "0001100", "0011100", "0011100", "0011100", "0011100", "0011100", "0011100"),
    "8": ("0111110", "1111111", "1100011", "1100011", "0111110", "0111110", "1100011", "1100011", "1100011", "1111111", "0111110"),
    "9": ("0111110", "1111111", "1100011", "1100011", "1111111", "0111111", "0000011", "0000011", "1100011", "1111111", "0111110"),
    "-": ("00000", "00000", "00000", "00000", "11111", "11111", "00000", "00000", "00000", "00000", "00000"),
    "_": ("000000", "000000", "000000", "000000", "000000", "000000", "000000", "000000", "000000", "111111", "111111"),
    ".": ("00", "00", "00", "00", "00", "00", "00", "00", "00", "11", "11"),
    ":": ("00", "00", "11", "11", "00", "00", "00", "11", "11", "00", "00"),
    "/": ("000011", "000011", "000110", "000110", "001100", "001100", "011000", "011000", "110000", "110000", "110000"),
    "+": ("00000", "00000", "00100", "00100", "11111", "00100", "00100", "00000", "00000", "00000", "00000"),
    "!": ("11", "11", "11", "11", "11", "11", "11", "00", "00", "11", "11"),
    "?": ("011110", "111111", "110011", "000110", "001100", "001100", "001100", "000000", "000000", "001100", "001100"),
    "*": ("00100", "10101", "01110", "11111", "01110", "10101", "00100", "00000", "00000", "00000", "00000"),
    "#": ("01010", "01010", "11111", "01010", "01010", "11111", "01010", "01010", "00000", "00000", "00000"),
    " ": ("000",) * 11,
}


def parse_hex_rgb(value: str) -> tuple[int, int, int]:
    s = value.strip().lstrip("#")
    if len(s) == 3:
        s = "".join(ch * 2 for ch in s)
    if len(s) != 6:
        raise ValueError(f"Invalid hex color: {value}")
    n = int(s, 16)
    return (n >> 16) & 255, (n >> 8) & 255, n & 255


def sanitize_wordmark_text(raw: str) -> str:
    cleaned = re.sub(r"[^A-Z0-9\-_.:/+!?*# ]+", "", (raw or "").upper())
    cleaned = re.sub(r"\s+", " ", cleaned).strip()[:24].strip()
    return cleaned or "OMARCHY"


def build_wordmark_rows(raw_text: str) -> tuple[int, int, list[str]]:
    text = sanitize_wordmark_text(raw_text)
    if text == "OMARCHY":
        return WORDMARK_WIDTH, WORDMARK_HEIGHT, list(WORDMARK_ROWS)

    glyphs = []
    total_w = 0
    for idx, ch in enumerate(text):
        g = PIXEL_FONT.get(ch, PIXEL_FONT[" "])
        if idx > 0:
            total_w += 2
        glyphs.append((g, total_w, len(g[0])))
        total_w += len(g[0])

    wm_w = max(1, total_w)
    wm_h = PIXEL_FONT_H
    rows = []
    for r in range(wm_h):
        buf = ["0"] * wm_w
        for g, gx, gw in glyphs:
            grow = g[r]
            for c in range(gw):
                if grow[c] == "1":
                    buf[gx + c] = "1"
        rows.append("".join(buf))
    return wm_w, wm_h, rows


def build_value_noise(seed: int) -> list[float]:
    n = seed & 0xFFFFFFFF
    arr = [0.0] * (VALUE_SIZE * VALUE_SIZE)
    for i in range(len(arr)):
        n = (n * 1664525 + 1013904223) & 0xFFFFFFFF
        arr[i] = n / 4294967296.0

    for _ in range(2):
        nxt = [0.0] * (VALUE_SIZE * VALUE_SIZE)
        for y in range(VALUE_SIZE):
            for x in range(VALUE_SIZE):
                total = 0.0
                for dy in (-1, 0, 1):
                    row_off = ((y + dy) % VALUE_SIZE) * VALUE_SIZE
                    for dx in (-1, 0, 1):
                        total += arr[row_off + ((x + dx) % VALUE_SIZE)]
                nxt[y * VALUE_SIZE + x] = total / 9.0
        arr = nxt

    lo = min(arr)
    hi = max(arr)
    span = (hi - lo) or 1.0
    return [(v - lo) / span for v in arr]


def build_hash_noise(seed: int) -> list[float]:
    n = seed & 0xFFFFFFFF
    arr = [0.0] * 4096
    for i in range(4096):
        n = (n * 1664525 + 1013904223) & 0xFFFFFFFF
        arr[i] = n / 4294967296.0
    return arr


def role_from_norm(u: float, n_stops: int) -> int:
    u_c = min(1.0, max(0.0, u))
    return 1 + min(n_stops - 1, int(u_c * (n_stops - 1) + 0.5))


def render_grid(width: int, height: int, show_wordmark: bool, wordmark_text: str, n_stops: int) -> tuple[bytearray, int]:
    v_noise = build_value_noise(VALUE_SEED)
    h_noise = build_hash_noise(HASH_SEED)

    wm_w, wm_h, wm_rows = build_wordmark_rows(wordmark_text)

    wm_width = max(1.0, min(0.88 * (width - 48.0), 896.0))
    cell_size = max(4.0, min(18.0, wm_width / wm_w))
    wm_width_actual = cell_size * wm_w
    wm_height = cell_size * wm_h
    fx = (width - wm_width_actual) / 2.0
    fy = (height - wm_height) / 2.0

    z = -math.ceil(fx / cell_size) - 1
    b = -math.ceil(fy / cell_size) - 1
    cols = max(1, math.ceil((width - fx) / cell_size) - z + 1)
    rows = max(1, math.ceil((height - fy) / cell_size) - b + 1)

    t_sec = 2.4
    off_x1 = t_sec * 0.14
    off_y1 = -t_sec * 0.055 + 128.0
    off_x2 = -t_sec * 0.08 + 128.0
    off_y2 = t_sec * 0.06
    inv_scale = 1.0 / NOISE_SCALE

    orb1_x = width * (0.5 + 0.44 * (1.0 + 0.1 * math.sin(t_sec * 0.11)) * math.sin(t_sec * 0.65))
    orb1_y = height * (0.48 + 0.38 * (1.0 + 0.1 * math.sin(t_sec * 0.09 + 2.0)) * math.sin(t_sec * 0.39 + 1.1))
    orb2_x = width * (0.5 - 0.42 * (1.0 + 0.08 * math.cos(t_sec * 0.13)) * math.sin(t_sec * 0.47 + 2.4))
    orb2_y = height * (0.52 - 0.36 * (1.0 + 0.08 * math.sin(t_sec * 0.07 + 0.6)) * math.cos(t_sec * 0.31 + 0.7))
    reach1 = ORB_REACH_CELLS * cell_size
    reach2 = reach1 * 0.85
    reach1_sq = reach1 * reach1
    reach2_sq = reach2 * reach2

    grid_out = bytearray(cols * rows)
    for row_idx in range(rows):
        gr = b + row_idx
        cy = fy + (gr + 0.5) * cell_size
        ny = (cy / height) * 2.0 - 1.0
        bayer_row = (gr & 7) << 3
        hash_row = (gr & 63) << 6
        r1 = (round(gr * inv_scale + 1024.0 + off_y1) & 127) << 7
        r2 = (round(gr * inv_scale * 0.55 + 1024.0 + off_y2) & 127) << 7
        is_wm_row = show_wordmark and 0 <= gr < wm_h

        dy1 = cy - orb1_y
        dy2 = cy - orb2_y
        dy1_sq = dy1 * dy1
        dy2_sq = dy2 * dy2

        for col_idx in range(cols):
            gc = z + col_idx
            idx = row_idx * cols + col_idx
            if is_wm_row and 0 <= gc < wm_w and wm_rows[gr][gc] == "1":
                if n_stops == 5 and wm_h == WORDMARK_HEIGHT:
                    grid_out[idx] = WORDMARK_ROW_ROLES[gr]
                else:
                    r_norm = 1.0 - (gr / max(1, wm_h - 1))
                    c_norm = gc / max(1, wm_w - 1)
                    grad_u = min(1.0, max(0.0, r_norm * 0.65 + c_norm * 0.35))
                    grid_out[idx] = role_from_norm(grad_u, n_stops)
                continue

            cx = fx + (gc + 0.5) * cell_size
            nx = (cx / width) * 2.0 - 1.0
            radial = math.sqrt(nx * nx + ny * ny * 0.82)
            vig = min(1.0, max(0.0, (radial - 0.42) / 0.85))
            fade = vig * vig * 0.62

            h_idx = hash_row + (gc & 63)
            hv = h_noise[h_idx]
            thresh = 0.78 * ((BAYER_8X8[bayer_row + (gc & 7)] + 0.5) / 64.0) + 0.22 * hv
            role = 0

            if fade > 0.0012:
                c1 = round(gc * inv_scale + 1024.0 + off_x1) & 127
                c2 = round(gc * inv_scale * 0.55 + 1024.0 + off_x2) & 127
                n_val = 0.6 * v_noise[r1 + c1] + 0.4 * v_noise[r2 + c2]
                sparkle = 0.5 + 0.5 * math.sin(t_sec * 1.1 + h_noise[(gr * 37 + gc * 11) & 4095] * math.pi * 2.0)
                if fade * (0.3 + 0.52 * n_val * n_val + 0.18 * sparkle) > thresh:
                    if n_stops == 5:
                        role = 1
                    else:
                        role = role_from_norm(0.35 * n_val + 0.2 * hv, n_stops)

            dx1 = cx - orb1_x
            d1_sq = dx1 * dx1 + dy1_sq
            if d1_sq < reach1_sq:
                lf1 = 1.0 - d1_sq / reach1_sq
                lstr1 = lf1 * lf1 * 0.70
                if lstr1 * 0.6 > thresh or role > 0:
                    if n_stops == 5:
                        r_orb = 3 if lstr1 > 0.34 else (2 if lstr1 > 0.1 else 1)
                    else:
                        r_orb = role_from_norm(min(1.0, 0.2 + lstr1 * 1.15), n_stops)
                    if r_orb > role:
                        role = r_orb

            dx2 = cx - orb2_x
            d2_sq = dx2 * dx2 + dy2_sq
            if d2_sq < reach2_sq:
                lf2 = 1.0 - d2_sq / reach2_sq
                lstr2 = lf2 * lf2 * 0.45
                if lstr2 * 0.6 > thresh or role > 0:
                    if n_stops == 5:
                        r_orb2 = 3 if lstr2 > 0.34 else (2 if lstr2 > 0.1 else 1)
                    else:
                        r_orb2 = role_from_norm(min(1.0, 0.2 + lstr2 * 1.15), n_stops)
                    if r_orb2 > role:
                        role = r_orb2

            grid_out[idx] = role

    col_map = [
        max(0, min(cols - 1, math.floor((x - fx) / cell_size) - z))
        for x in range(width)
    ]

    use_8bit = (n_stops + 1) > 16
    bit_depth = 8 if use_8bit else 4
    stride = 1 + (width if use_8bit else (width + 1) // 2)
    raw = bytearray(stride * height)

    last_row = -1
    cached_row = bytearray(stride - 1)
    for y in range(height):
        gr_idx = max(0, min(rows - 1, math.floor((y - fy) / cell_size) - b))
        if gr_idx != last_row:
            last_row = gr_idx
            row_base = gr_idx * cols
            if use_8bit:
                for x in range(width):
                    cached_row[x] = grid_out[row_base + col_map[x]] & 0xFF
            else:
                packed_idx = 0
                for x in range(0, width, 2):
                    hi = grid_out[row_base + col_map[x]]
                    lo = grid_out[row_base + col_map[x + 1]] if (x + 1) < width else 0
                    cached_row[packed_idx] = ((hi & 0x0F) << 4) | (lo & 0x0F)
                    packed_idx += 1
        dst = y * stride
        raw[dst] = 0
        raw[dst + 1 : dst + stride] = cached_row

    return raw, bit_depth


def png_chunk(tag: bytes, data: bytes) -> bytes:
    crc = zlib.crc32(tag + data) & 0xFFFFFFFF
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", crc)


def write_indexed_png(
    out_path: str,
    width: int,
    height: int,
    bit_depth: int,
    palette: list[tuple[int, int, int]],
    raw_scanlines: bytearray,
) -> None:
    ihdr = struct.pack(">IIBBBBB", width, height, bit_depth, 3, 0, 0, 0)
    plte = b"".join(struct.pack(">BBB", r, g, b) for r, g, b in palette)
    idat = zlib.compress(bytes(raw_scanlines), level=9)

    png_bytes = (
        b"\x89PNG\r\n\x1a\n"
        + png_chunk(b"IHDR", ihdr)
        + png_chunk(b"PLTE", plte)
        + png_chunk(b"IDAT", idat)
        + png_chunk(b"IEND", b"")
    )

    out_dir = os.path.dirname(os.path.abspath(out_path))
    os.makedirs(out_dir, exist_ok=True)
    tmp_path = f"{out_path}.tmp.{os.getpid()}"
    with open(tmp_path, "wb") as f:
        f.write(png_bytes)
    os.replace(tmp_path, out_path)


def main() -> int:
    parser = argparse.ArgumentParser(description="Render an OMX-Base PixelField PNG wallpaper.")
    parser.add_argument("--bg", required=True)
    parser.add_argument("--stops", default="", help="Comma-separated 5..100 hex stop colors")
    parser.add_argument("--dim", default="")
    parser.add_argument("--mid", default="")
    parser.add_argument("--lit", default="")
    parser.add_argument("--hover", default="")
    parser.add_argument("--crest", default="")
    parser.add_argument("--wordmark", default="1", choices=("0", "1", "true", "false"))
    parser.add_argument("--text", default="OMARCHY")
    parser.add_argument("--width", type=int, default=1920)
    parser.add_argument("--height", type=int, default=1080)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()

    width = max(320, min(7680, args.width))
    height = max(200, min(4320, args.height))
    show_wm = args.wordmark in ("1", "true")

    if args.stops.strip():
        stop_hexes = [s.strip() for s in args.stops.split(",") if s.strip()][:100]
    else:
        stop_hexes = [args.dim, args.mid, args.lit, args.hover, args.crest]
    if len(stop_hexes) < 5:
        raise ValueError("Need at least 5 stop colors")

    palette = [parse_hex_rgb(args.bg)] + [parse_hex_rgb(h) for h in stop_hexes]
    raw, bit_depth = render_grid(width, height, show_wm, args.text, len(stop_hexes))
    write_indexed_png(args.out, width, height, bit_depth, palette, raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
