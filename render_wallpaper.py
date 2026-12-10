#!/usr/bin/env python3
"""Render an ultra-compact indexed PixelField wallpaper PNG (1-5 colors + custom wordmark)."""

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


def _clamp(v: float, lo: float, hi: float) -> float:
    return lo if v < lo else (hi if v > hi else v)


def _cbrt_signed(x: float) -> float:
    return -((-x) ** (1.0 / 3.0)) if x < 0.0 else (x ** (1.0 / 3.0))


def srgb_to_linear(c: float) -> float:
    u = _clamp(c, 0.0, 1.0)
    return u / 12.92 if u <= 0.04045 else ((u + 0.055) / 1.055) ** 2.4


def linear_to_srgb(c: float) -> float:
    u = _clamp(c, 0.0, 1.0)
    return u * 12.92 if u <= 0.0031308 else 1.055 * (u ** (1.0 / 2.4)) - 0.055


def rgb_to_oklab(rgb: tuple[int, int, int]) -> tuple[float, float, float]:
    r = srgb_to_linear(rgb[0] / 255.0)
    g = srgb_to_linear(rgb[1] / 255.0)
    b = srgb_to_linear(rgb[2] / 255.0)
    l = _cbrt_signed(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    m = _cbrt_signed(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    s = _cbrt_signed(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return (
        0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
    )


def _oklab_to_linear_srgb(L: float, a: float, b: float) -> tuple[float, float, float]:
    l_ = L + 0.3963377774 * a + 0.2158037573 * b
    m_ = L - 0.1055613458 * a - 0.0638541728 * b
    s_ = L - 0.0894841775 * a - 1.2914855480 * b
    l = l_ * l_ * l_
    m = m_ * m_ * m_
    s = s_ * s_ * s_
    return (
        +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
    )


def _in_linear_gamut(lin: tuple[float, float, float]) -> bool:
    eps = 1e-5
    return (
        -eps <= lin[0] <= 1.0 + eps
        and -eps <= lin[1] <= 1.0 + eps
        and -eps <= lin[2] <= 1.0 + eps
    )


def oklab_to_rgb(lab: tuple[float, float, float]) -> tuple[int, int, int]:
    L, a, b = _clamp(lab[0], 0.0, 1.0), lab[1], lab[2]
    if L <= 0.0:
        return (0, 0, 0)
    if L >= 1.0:
        return (255, 255, 255)
    lin = _oklab_to_linear_srgb(L, a, b)
    if not _in_linear_gamut(lin):
        C = math.hypot(a, b)
        if C > 1e-6:
            lo, hi = 0.0, C
            ua, ub = a / C, b / C
            for _ in range(12):
                mid = (lo + hi) * 0.5
                if _in_linear_gamut(_oklab_to_linear_srgb(L, mid * ua, mid * ub)):
                    lo = mid
                else:
                    hi = mid
            lin = _oklab_to_linear_srgb(L, lo * ua, lo * ub)
    return (
        int(_clamp(round(linear_to_srgb(lin[0]) * 255.0), 0, 255)),
        int(_clamp(round(linear_to_srgb(lin[1]) * 255.0), 0, 255)),
        int(_clamp(round(linear_to_srgb(lin[2]) * 255.0), 0, 255)),
    )


def oklab_to_oklch(lab: tuple[float, float, float]) -> tuple[float, float, float]:
    L, a, b = _clamp(lab[0], 0.0, 1.0), lab[1], lab[2]
    C = math.hypot(a, b)
    h = 0.0 if C < 1e-7 else (math.degrees(math.atan2(b, a)) % 360.0)
    return L, C, h


def oklch_to_oklab(lch: tuple[float, float, float]) -> tuple[float, float, float]:
    L, C, h = _clamp(lch[0], 0.0, 1.0), max(0.0, lch[1]), math.radians(lch[2] % 360.0)
    return L, C * math.cos(h), C * math.sin(h)


def oklch_to_rgb(lch: tuple[float, float, float]) -> tuple[int, int, int]:
    return oklab_to_rgb(oklch_to_oklab(lch))


def _max_srgb_chroma(L: float, h_deg: float) -> float:
    lc = _clamp(L, 0.0, 1.0)
    if lc <= 1e-4 or lc >= 0.9999:
        return 0.0
    rad = math.radians(h_deg % 360.0)
    cos_h, sin_h = math.cos(rad), math.sin(rad)
    lo, hi = 0.0, 0.42
    for _ in range(12):
        mid = (lo + hi) * 0.5
        if _in_linear_gamut(_oklab_to_linear_srgb(lc, mid * cos_h, mid * sin_h)):
            lo = mid
        else:
            hi = mid
    return lo


def mix_oklab(a_rgb: tuple[int, int, int], b_rgb: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    u = _clamp(t, 0.0, 1.0)
    if u <= 0.0:
        return a_rgb
    if u >= 1.0:
        return b_rgb
    la = rgb_to_oklab(a_rgb)
    lb = rgb_to_oklab(b_rgb)
    return oklab_to_rgb((
        la[0] + (lb[0] - la[0]) * u,
        la[1] + (lb[1] - la[1]) * u,
        la[2] + (lb[2] - la[2]) * u,
    ))


def mix_oklch(a_rgb: tuple[int, int, int], b_rgb: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    u = _clamp(t, 0.0, 1.0)
    if u <= 0.0:
        return a_rgb
    if u >= 1.0:
        return b_rgb
    L1, C1, h1 = oklab_to_oklch(rgb_to_oklab(a_rgb))
    L2, C2, h2 = oklab_to_oklch(rgb_to_oklab(b_rgb))
    L = L1 + (L2 - L1) * u
    C = C1 + (C2 - C1) * u
    if C1 < 0.008 and C2 < 0.008:
        h = 0.0
    elif C1 < 0.008:
        h = h2
    elif C2 < 0.008:
        h = h1
    else:
        dh = ((h2 - h1 + 540.0) % 360.0) - 180.0
        h = (h1 + dh * u) % 360.0
    return oklch_to_rgb((L, C, h))


COLOR_COUNT_MIN = 1
COLOR_COUNT_MAX = 5

HARMONY_MODES = (
    "classic", "dualtone", "mixture", "prism", "neon", "subtle",
    "complementary", "split", "triadic", "tetradic", "analogous", "spectrum", "quirky",
)

HARMONY_STRATEGIES = {
    "classic":       {"dim_t": 0.28, "mid_t": 0.62, "hover_t": 0.32, "crest_t": 0.62, "use_sec": False, "offsets": None,               "sweep": 0.0,   "chroma": 0.08, "oklch_mix": False},
    "neon":          {"dim_t": 0.34, "mid_t": 0.72, "hover_t": 0.34, "crest_t": 0.68, "use_sec": False, "offsets": None,               "sweep": 0.0,   "chroma": 0.16, "oklch_mix": False},
    "subtle":        {"dim_t": 0.16, "mid_t": 0.42, "hover_t": 0.24, "crest_t": 0.50, "use_sec": False, "offsets": None,               "sweep": 0.0,   "chroma": 0.04, "oklch_mix": False},
    "dualtone":      {"dim_t": 0.48, "mid_t": 1.00, "hover_t": 0.28, "crest_t": 0.62, "use_sec": True,  "offsets": None,               "sweep": 0.0,   "chroma": 0.11, "oklch_mix": True},
    "complementary": {"dim_t": 0.45, "mid_t": 0.50, "hover_t": 0.26, "crest_t": 0.58, "use_sec": True,  "offsets": (180, 180, 0, 15),  "sweep": 0.0,   "chroma": 0.13, "oklch_mix": True},
    "split":         {"dim_t": 0.44, "mid_t": 0.50, "hover_t": 0.26, "crest_t": 0.56, "use_sec": True,  "offsets": (150, 210, 0, 24),  "sweep": 0.0,   "chroma": 0.13, "oklch_mix": True},
    "triadic":       {"dim_t": 0.46, "mid_t": 0.50, "hover_t": 0.25, "crest_t": 0.56, "use_sec": True,  "offsets": (120, 240, 0, 35),  "sweep": 0.0,   "chroma": 0.14, "oklch_mix": True},
    "tetradic":      {"dim_t": 0.46, "mid_t": 0.50, "hover_t": 0.25, "crest_t": 0.55, "use_sec": True,  "offsets": (90, 180, 270, 0),  "sweep": 0.0,   "chroma": 0.14, "oklch_mix": True},
    "analogous":     {"dim_t": 0.42, "mid_t": 0.55, "hover_t": 0.26, "crest_t": 0.58, "use_sec": True,  "offsets": (-35, 0, 35, 65),   "sweep": 0.0,   "chroma": 0.12, "oklch_mix": True},
    "mixture":       {"dim_t": 0.46, "mid_t": 0.50, "hover_t": 0.25, "crest_t": 0.55, "use_sec": True,  "offsets": (110, 210, 0, 45),  "sweep": 0.0,   "chroma": 0.14, "oklch_mix": True},
    "quirky":        {"dim_t": 0.44, "mid_t": 0.50, "hover_t": 0.26, "crest_t": 0.58, "use_sec": True,  "offsets": (137, 278, 0, 52),  "sweep": 0.0,   "chroma": 0.15, "oklch_mix": True},
    "prism":         {"dim_t": 0.45, "mid_t": 0.50, "hover_t": 0.25, "crest_t": 0.55, "use_sec": True,  "offsets": None,               "sweep": 240.0, "chroma": 0.15, "oklch_mix": True},
    "spectrum":      {"dim_t": 0.45, "mid_t": 0.50, "hover_t": 0.25, "crest_t": 0.55, "use_sec": True,  "offsets": None,               "sweep": 360.0, "chroma": 0.16, "oklch_mix": True},
}


def generate_oklab_stops(
    bg_rgb: tuple[int, int, int],
    accent_rgb: tuple[int, int, int],
    sec_rgb: tuple[int, int, int],
    harmony: str = "classic",
    count: int = 5,
) -> list[tuple[int, int, int]]:
    n = max(COLOR_COUNT_MIN, min(COLOR_COUNT_MAX, int(count)))
    if n == 1:
        return [accent_rgb]

    mode = harmony if harmony in HARMONY_STRATEGIES else "classic"
    strat = HARMONY_STRATEGIES[mode]
    light_bg = (bg_rgb[0] * 299 + bg_rgb[1] * 587 + bg_rgb[2] * 114) / 255000.0 > 0.5
    crest_target = (22, 24, 32) if light_bg else (255, 255, 255)

    acc_L, acc_C, acc_h = oklab_to_oklch(rgb_to_oklab(accent_rgb))
    sec_L, sec_C, sec_h = oklab_to_oklch(rgb_to_oklab(sec_rgb))

    if strat["sweep"] > 0.0:
        span_deg = (360.0 * (n - 1) / n) if mode == "spectrum" else 240.0
        stops: list[tuple[int, int, int]] = []
        for i in range(n):
            u = i / (n - 1) if n > 1 else 1.0
            hue = (acc_h + u * span_deg) % 360.0
            wave_l = 0.04 * math.sin(u * math.pi * 2.0)
            L = _clamp(0.64 - u * 0.30 + wave_l, 0.22, 0.72) if light_bg else _clamp(0.52 + u * 0.30 + wave_l, 0.42, 0.88)
            max_c = _max_srgb_chroma(L, hue)
            C = _clamp(max(strat["chroma"], acc_C), 0.06, max_c * 0.95)
            stops.append(oklch_to_rgb((L, C, hue)))
        return stops

    if strat["offsets"]:
        offsets = strat["offsets"]
        base_l = _clamp(acc_L, 0.36, 0.58) if light_bg else _clamp(acc_L, 0.56, 0.78)
        base_c = max(strat["chroma"], acc_C)
        use_custom_sec = abs(((sec_h - acc_h + 540.0) % 360.0) - 180.0) > 20.0 and sec_C > 0.04
        waypoints: list[tuple[int, int, int]] = []
        for idx, off in enumerate(offsets):
            if idx == 0 and use_custom_sec:
                waypoints.append(sec_rgb)
            elif off == 0:
                waypoints.append(accent_rgb)
            else:
                h = (acc_h + off) % 360.0
                l_shift = (0.08 - idx * 0.04) if light_bg else (-0.08 + idx * 0.055)
                l = _clamp(base_l + l_shift, 0.24 if light_bg else 0.44, 0.68 if light_bg else 0.86)
                c = min(base_c, _max_srgb_chroma(l, h) * 0.94)
                waypoints.append(oklch_to_rgb((l, c, h)))
        if n == 2:
            return [waypoints[0], accent_rgb]
        waypoints.append(mix_oklab(waypoints[-1], crest_target, 0.48))
        mix_fn = mix_oklch
    else:
        if strat["use_sec"]:
            dim_rgb = mix_oklab(bg_rgb, sec_rgb, strat["dim_t"]) if mode == "dualtone" else sec_rgb
            mid_rgb = sec_rgb if strat["mid_t"] >= 1.0 else mix_oklch(sec_rgb, accent_rgb, strat["mid_t"])
        else:
            dim_rgb = mix_oklab(bg_rgb, accent_rgb, strat["dim_t"])
            mid_rgb = mix_oklab(bg_rgb, accent_rgb, strat["mid_t"])
        if n == 2:
            return [sec_rgb if strat["use_sec"] else mid_rgb, accent_rgb]
        hover_rgb = mix_oklab(accent_rgb, crest_target, strat["hover_t"])
        crest_rgb = mix_oklab(accent_rgb, crest_target, strat["crest_t"])
        waypoints = [dim_rgb, mid_rgb, accent_rgb, hover_rgb, crest_rgb]
        if n == 5:
            return waypoints
        mix_fn = mix_oklch if strat["oklch_mix"] else mix_oklab

    seg_count = len(waypoints) - 1
    out: list[tuple[int, int, int]] = []
    for i in range(n):
        u = i / (n - 1) if n > 1 else 1.0
        scaled = u * seg_count
        seg = min(seg_count - 1, int(scaled))
        frac = scaled - seg
        out.append(mix_fn(waypoints[seg], waypoints[seg + 1], frac))
    return out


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
    if n_stops <= 1:
        return 1
    u_c = min(1.0, max(0.0, u))
    return 1 + min(n_stops - 1, int(u_c * (n_stops - 1) + 0.5))


def render_grid(width: int, height: int, show_wordmark: bool, wordmark_text: str, n_stops: int, harmony: str = "classic") -> tuple[bytearray, int]:
    v_noise = build_value_noise(VALUE_SEED)
    h_noise = build_hash_noise(HASH_SEED)

    wm_w, wm_h, wm_rows = build_wordmark_rows(wordmark_text)
    multi_color = n_stops != 5 or harmony in (
        "dualtone", "mixture", "prism", "spectrum", "triadic", "tetradic", "analogous", "complementary", "split", "quirky"
    )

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
                if not multi_color and wm_h == WORDMARK_HEIGHT:
                    grid_out[idx] = WORDMARK_ROW_ROLES[gr]
                else:
                    r_norm = 1.0 - (gr / max(1, wm_h - 1))
                    c_norm = gc / max(1, wm_w - 1)
                    grad_u = min(1.0, max(0.0, r_norm * 0.38 + c_norm * 0.62)) if multi_color else min(1.0, max(0.0, r_norm * 0.65 + c_norm * 0.35))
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
                    if not multi_color:
                        role = 1
                    else:
                        role = role_from_norm(0.55 * n_val + 0.45 * hv, n_stops)

            dx1 = cx - orb1_x
            d1_sq = dx1 * dx1 + dy1_sq
            if d1_sq < reach1_sq:
                lf1 = 1.0 - d1_sq / reach1_sq
                lstr1 = lf1 * lf1 * 0.70
                if lstr1 * 0.6 > thresh or role > 0:
                    if not multi_color:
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
                    if not multi_color:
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
    parser.add_argument("--stops", default="", help="Comma-separated 1..5 hex stop colors")
    parser.add_argument("--harmony", default="", help="Optional harmony mode (classic, dualtone, mixture, prism, neon, subtle, complementary, split, triadic, tetradic, analogous, spectrum, quirky)")
    parser.add_argument("--count", type=int, default=0, help="Optional stop count (1..5) when generating stops via OKLab/OKLCH")
    parser.add_argument("--accent", default="", help="Optional accent hex color for perceptual stop generation")
    parser.add_argument("--secondary", default="", help="Optional secondary hex color for perceptual stop generation")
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
    bg_rgb = parse_hex_rgb(args.bg)
    harmony = args.harmony.strip().lower() if args.harmony.strip() else "classic"
    if harmony not in HARMONY_STRATEGIES:
        harmony = "classic"

    if args.stops.strip():
        stop_hexes = [s.strip() for s in args.stops.split(",") if s.strip()][:COLOR_COUNT_MAX]
        if len(stop_hexes) < COLOR_COUNT_MIN:
            raise ValueError("Need at least 1 stop color")
        stop_rgbs = [parse_hex_rgb(h) for h in stop_hexes]
    else:
        role_hexes = [args.dim, args.mid, args.lit, args.hover, args.crest]
        has_all_roles = all(h.strip() for h in role_hexes)
        req_count = max(COLOR_COUNT_MIN, min(COLOR_COUNT_MAX, args.count)) if args.count > 0 else 5
        if has_all_roles and not args.harmony.strip() and req_count == 5:
            stop_rgbs = [parse_hex_rgb(h) for h in role_hexes]
        else:
            acc_hex = args.accent.strip() or args.lit.strip() or "#7aa2f7"
            sec_hex = args.secondary.strip() or args.mid.strip() or acc_hex
            stop_rgbs = generate_oklab_stops(
                bg_rgb,
                parse_hex_rgb(acc_hex),
                parse_hex_rgb(sec_hex),
                harmony=harmony,
                count=req_count,
            )

    palette = [bg_rgb] + stop_rgbs[:COLOR_COUNT_MAX]
    raw, bit_depth = render_grid(width, height, show_wm, args.text, len(palette) - 1, harmony=harmony)
    write_indexed_png(args.out, width, height, bit_depth, palette, raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
