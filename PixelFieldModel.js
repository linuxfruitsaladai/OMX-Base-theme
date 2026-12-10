.pragma library

// Ported from OMX-LockScreen-LFS / https://omarchy.org/ (HeroPixelField + wordmark-bitmap),
// tuned for minimal RAM, CPU, and GPU usage as a desktop wallpaper and extended
// with the OMX-Base Color & Wallpaper Studio (500 curated variations, 1-5 color sets,
// true 24-bit RGB + perceptual OKLab/OKLCH engine, and live custom pixel wordmark text).

var BAYER_8X8 = [
  0, 32, 8, 40, 2, 34, 10, 42,
  48, 16, 56, 24, 50, 18, 58, 26,
  12, 44, 4, 36, 14, 46, 6, 38,
  60, 28, 52, 20, 62, 30, 54, 22,
  3, 35, 11, 43, 1, 33, 9, 41,
  51, 19, 59, 27, 49, 17, 57, 25,
  15, 47, 7, 39, 13, 45, 5, 37,
  63, 31, 55, 23, 61, 29, 53, 21
];

var VALUE_SIZE = 128;
var VALUE_SEED = 10407530;
var HASH_SEED = 663316;

var NOISE_SCALE = 9;
var ORB_REACH_CELLS = 12;
var ORB_BASE_STRENGTH = 0.7;
var ORB_SECOND_STRENGTH = 0.45;
var ORB_RIPPLE_STRENGTH = 0.4;
var ORB_WAIT_MIN = 1.4;
var ORB_WAIT_MAX = 2.8;
var ORB_COOLDOWN_MIN = 2.4;
var ORB_COOLDOWN_MAX = 3.6;
var ORB_CHARGE_MIN = 0.0;
var ORB_CHARGE_MAX = 0.2;

var RIPPLE_SIZE = 15;
var RIPPLE_RING = [
  "111111111111111",
  "100000010000001",
  "101111110001101",
  "101000000000101",
  "101000000000101",
  "101000000000101",
  "101000000000101",
  "111000000000101",
  "101000000000101",
  "101000000000101",
  "101000000000101",
  "101000000000101",
  "101111111111101",
  "100000010000001",
  "111111110111111"
];

var RIPPLE_CHARGE_DURATION = 1.1;
var RIPPLE_FROM_BASE = 0.45;
var RIPPLE_FROM_CHARGE = 1.6;

var WORDMARK_WIDTH = 81;
var WORDMARK_HEIGHT = 19;
var WORDMARK_ROWS = [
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
  "000000000000000000000000000000000000000111000100000000000000000000000000000000000"
];

var WORDMARK_PALETTE_ROWS = [
  "crest", "crest", "crest", "crest", "crest",
  "hover", "hover",
  "lit", "lit", "lit", "lit",
  "mid", "mid", "mid",
  "dim", "dim", "dim", "dim", "dim"
];

// Bold 7x11 geometric pixel font matching the OMARCHY wordmark aesthetic
var PIXEL_FONT_H = 11;
var PIXEL_FONT = {
  "A": [
    "0111110",
    "1111111",
    "1100011",
    "1100011",
    "1111111",
    "1111111",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011"
  ],
  "B": [
    "1111110",
    "1111111",
    "1100011",
    "1100011",
    "1111110",
    "1111110",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "1111110"
  ],
  "C": [
    "0111110",
    "1111111",
    "1100011",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100011",
    "1111111",
    "0111110"
  ],
  "D": [
    "1111100",
    "1111110",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1111110",
    "1111100"
  ],
  "E": [
    "1111111",
    "1111111",
    "1100000",
    "1100000",
    "1111110",
    "1111110",
    "1100000",
    "1100000",
    "1100000",
    "1111111",
    "1111111"
  ],
  "F": [
    "1111111",
    "1111111",
    "1100000",
    "1100000",
    "1111110",
    "1111110",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000"
  ],
  "G": [
    "0111110",
    "1111111",
    "1100011",
    "1100000",
    "1100000",
    "1101111",
    "1101111",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "H": [
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "1111111",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011"
  ],
  "I": [
    "0111110",
    "0111110",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0111110",
    "0111110"
  ],
  "J": [
    "0011111",
    "0011111",
    "0000011",
    "0000011",
    "0000011",
    "0000011",
    "0000011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "K": [
    "1100011",
    "1100011",
    "1100110",
    "1101100",
    "1111000",
    "1111000",
    "1101100",
    "1100110",
    "1100011",
    "1100011",
    "1100011"
  ],
  "L": [
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1111111",
    "1111111"
  ],
  "M": [
    "1100011",
    "1110111",
    "1111111",
    "1111111",
    "1101011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011"
  ],
  "N": [
    "1100011",
    "1110011",
    "1111011",
    "1111111",
    "1101111",
    "1100111",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011"
  ],
  "O": [
    "0111110",
    "1111111",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "P": [
    "1111110",
    "1111111",
    "1100011",
    "1100011",
    "1111111",
    "1111110",
    "1100000",
    "1100000",
    "1100000",
    "1100000",
    "1100000"
  ],
  "Q": [
    "0111110",
    "1111111",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1101011",
    "1100111",
    "1111111",
    "0111101"
  ],
  "R": [
    "1111110",
    "1111111",
    "1100011",
    "1100011",
    "1111110",
    "1111110",
    "1100110",
    "1100011",
    "1100011",
    "1100011",
    "1100011"
  ],
  "S": [
    "0111110",
    "1111111",
    "1100011",
    "1100000",
    "1111110",
    "0111111",
    "0000011",
    "0000011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "T": [
    "1111111",
    "1111111",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100"
  ],
  "U": [
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "V": [
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "0110110",
    "0111110",
    "0011100",
    "0011100"
  ],
  "W": [
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1101011",
    "1111111",
    "1111111",
    "1110111",
    "1100011",
    "1100011"
  ],
  "X": [
    "1100011",
    "1100011",
    "0110110",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0110110",
    "1100011",
    "1100011",
    "1100011"
  ],
  "Y": [
    "1100011",
    "1100011",
    "1100011",
    "0110110",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100"
  ],
  "Z": [
    "1111111",
    "1111111",
    "0000111",
    "0001110",
    "0011100",
    "0011100",
    "0111000",
    "1110000",
    "1100000",
    "1111111",
    "1111111"
  ],
  "0": [
    "0111110",
    "1111111",
    "1100011",
    "1100111",
    "1101011",
    "1110011",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "1": [
    "0011100",
    "0111100",
    "1111100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "1111111",
    "1111111"
  ],
  "2": [
    "0111110",
    "1111111",
    "1100011",
    "0000011",
    "0001110",
    "0111100",
    "1110000",
    "1100000",
    "1100000",
    "1111111",
    "1111111"
  ],
  "3": [
    "0111110",
    "1111111",
    "1100011",
    "0000011",
    "0011110",
    "0011110",
    "0000011",
    "0000011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "4": [
    "1100011",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "1111111",
    "0000011",
    "0000011",
    "0000011",
    "0000011",
    "0000011"
  ],
  "5": [
    "1111111",
    "1111111",
    "1100000",
    "1100000",
    "1111110",
    "0111111",
    "0000011",
    "0000011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "6": [
    "0111110",
    "1111111",
    "1100011",
    "1100000",
    "1111110",
    "1111111",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "7": [
    "1111111",
    "1111111",
    "0000011",
    "0000110",
    "0001100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100",
    "0011100"
  ],
  "8": [
    "0111110",
    "1111111",
    "1100011",
    "1100011",
    "0111110",
    "0111110",
    "1100011",
    "1100011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "9": [
    "0111110",
    "1111111",
    "1100011",
    "1100011",
    "1111111",
    "0111111",
    "0000011",
    "0000011",
    "1100011",
    "1111111",
    "0111110"
  ],
  "-": [
    "00000",
    "00000",
    "00000",
    "00000",
    "11111",
    "11111",
    "00000",
    "00000",
    "00000",
    "00000",
    "00000"
  ],
  "_": [
    "000000",
    "000000",
    "000000",
    "000000",
    "000000",
    "000000",
    "000000",
    "000000",
    "000000",
    "111111",
    "111111"
  ],
  ".": [
    "00",
    "00",
    "00",
    "00",
    "00",
    "00",
    "00",
    "00",
    "00",
    "11",
    "11"
  ],
  ":": [
    "00",
    "00",
    "11",
    "11",
    "00",
    "00",
    "00",
    "11",
    "11",
    "00",
    "00"
  ],
  "/": [
    "000011",
    "000011",
    "000110",
    "000110",
    "001100",
    "001100",
    "011000",
    "011000",
    "110000",
    "110000",
    "110000"
  ],
  "+": [
    "00000",
    "00000",
    "00100",
    "00100",
    "11111",
    "00100",
    "00100",
    "00000",
    "00000",
    "00000",
    "00000"
  ],
  "!": [
    "11",
    "11",
    "11",
    "11",
    "11",
    "11",
    "11",
    "00",
    "00",
    "11",
    "11"
  ],
  "?": [
    "011110",
    "111111",
    "110011",
    "000110",
    "001100",
    "001100",
    "001100",
    "000000",
    "000000",
    "001100",
    "001100"
  ],
  "*": [
    "00100",
    "10101",
    "01110",
    "11111",
    "01110",
    "10101",
    "00100",
    "00000",
    "00000",
    "00000",
    "00000"
  ],
  "#": [
    "01010",
    "01010",
    "11111",
    "01010",
    "01010",
    "11111",
    "01010",
    "01010",
    "00000",
    "00000",
    "00000"
  ],
  " ": [
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000",
    "000"
  ]
};

var WORDMARK_WIDTH_RATIO = 0.88;
var WORDMARK_WIDTH_MARGIN = 48;
var WORDMARK_MAX_WIDTH = 896;
var WORDMARK_SUBCELL = 3; // 243x57 px (~55 KB) scaled by GPU instead of 896x210 (~750 KB)

var INTRO_DURATION_SEC = 0.65;
var ETCH_DURATION_SEC = 1.25;
var ETCH_SETTLE_SEC = 0.22;
var ETCH_MODES = ["laseretch", "beams", "decrypt", "middleout", "sweep"];
var SHIMMER_PERIOD_SEC = 5.5;
var FRAME_INTERVAL_IDLE_MS = 66;   // 15 FPS smooth ambient desktop drift (low CPU/GPU)
var FRAME_INTERVAL_ACTIVE_MS = 33; // ~30 FPS during etch or click ripple

var SIN_LUT_SIZE = 256;

var HARMONY_MODES = [
  "classic", "dualtone", "mixture", "prism", "neon", "subtle",
  "complementary", "split", "triadic", "tetradic", "analogous", "spectrum", "quirky"
];
var COLOR_COUNT_MIN = 1;
var COLOR_COUNT_MAX = 5;

var THEME_PALETTES = {
  "omx-base":         { bg: "#000000", dim: "#222e52", mid: "#4963a5", lit: "#7aa2f7", hover: "#a2bdfc", crest: "#d6e2ff" },
  "tokyo-night":      { bg: "#0e0e14", dim: "#39482e", mid: "#678549", lit: "#9ece6a", hover: "#bbdd97", crest: "#daecc6" },
  "white":            { bg: "#e8e8e8", dim: "#c3c3c3", mid: "#9c9c9c", lit: "#6e6e6e", hover: "#565656", crest: "#3c3c3c" },
  "catppuccin":       { bg: "#101019", dim: "#34415c", mid: "#5b76a4", lit: "#89b4fa", hover: "#accafc", crest: "#d2e2fd" },
  "gruvbox":          { bg: "#161616", dim: "#354440", mid: "#56746d", lit: "#7daea3", hover: "#a4c6bf", crest: "#cee0dc" },
  "matte-black":      { bg: "#090909", dim: "#4b310a", mid: "#925b0b", lit: "#e68e0d", hover: "#eeb056", crest: "#f6d4a3" },
  "rose-pine":        { bg: "#e1dbd5", dim: "#b7c6c5", mid: "#8bafb4", lit: "#56949f", hover: "#43737c", crest: "#2f5157" },
  "catppuccin-latte": { bg: "#d7d8dc", dim: "#a0b6e4", mid: "#6491ec", lit: "#1e66f5", hover: "#1750bf", crest: "#103887" },
  "ethereal":         { bg: "#030610", dim: "#282b4c", mid: "#4f538d", lit: "#7d82d9", hover: "#a4a8e4", crest: "#ced0f1" },
  "everforest":       { bg: "#181d20", dim: "#374c4c", mid: "#587f7b", lit: "#7fbbb3", hover: "#a5cfca", crest: "#cee5e2" },
  "flexoki-light":    { bg: "#e5e2d8", dim: "#aabac9", mid: "#6b90b9", lit: "#205ea6", hover: "#194981", crest: "#12345b" },
  "hackerman":        { bg: "#06060c", dim: "#2b5037", mid: "#539e65", lit: "#82fb9c", hover: "#a8fcba", crest: "#d0fdd9" },
  "kanagawa":         { bg: "#111116", dim: "#4e4c47", mid: "#8f8c7c", lit: "#dcd7ba", hover: "#e6e3cf", crest: "#f2f0e5" },
  "last-horizon":     { bg: "#060606", dim: "#3a322f", mid: "#72605c", lit: "#b59790", hover: "#cbb6b1", crest: "#e3d7d5" },
  "lumon":            { bg: "#0b1216", dim: "#314956", mid: "#5a839a", lit: "#8bc9eb", hover: "#aed9f1", crest: "#d3eaf7" },
  "lupine":           { bg: "#dedede", dim: "#aab9e2", mid: "#7392e6", lit: "#3264eb", hover: "#274eb7", crest: "#1c3781" },
  "miasma":           { bg: "#121212", dim: "#313423", mid: "#515735", lit: "#78824b", hover: "#a0a881", crest: "#ccd0bb" },
  "nord":             { bg: "#191c23", dim: "#384452", mid: "#596e85", lit: "#81a1c1", hover: "#a7bdd4", crest: "#cfdbe7" },
  "osaka-jade":       { bg: "#090f0d", dim: "#1e372c", mid: "#35614d", lit: "#509475", hover: "#84b49e", crest: "#bcd6cb" },
  "retro-82":         { bg: "#020c17", dim: "#4c3b2f", mid: "#9c6d49", lit: "#faa968", hover: "#fcc395", crest: "#fddec6" },
  "ristretto":        { bg: "#181414", dim: "#5a3830", mid: "#a05f4d", lit: "#f38d70", hover: "#f7af9b", crest: "#fad4c9" },
  "solitude":         { bg: "#080a0b", dim: "#2a2e30", mid: "#4e5457", lit: "#798186", hover: "#a1a7aa", crest: "#cccfd1" },
  "vantablack":       { bg: "#070707", dim: "#2f2f2f", mid: "#5a5a5a", lit: "#8d8d8d", hover: "#afafaf", crest: "#d4d4d4" }
};

var OMX_COLOR_PRESETS = [
  { id: "omx-blue",       name: "TokyoLED Blue",   bg: "#000000", dim: "#222e52", mid: "#4963a5", lit: "#7aa2f7", hover: "#a2bdfc", crest: "#d6e2ff", bgHex: "#000000", accentHex: "#7aa2f7", secondaryHex: "#0db9d7", harmony: "classic" },
  { id: "cyan",           name: "Electric Cyan",   bg: "#000000", dim: "#07343f", mid: "#0a748c", lit: "#0db9d7", hover: "#3ce7ff", crest: "#c6f9ff", bgHex: "#000000", accentHex: "#0db9d7", secondaryHex: "#7aa2f7", harmony: "classic" },
  { id: "violet",         name: "Neon Violet",     bg: "#000000", dim: "#322354", mid: "#6c4db0", lit: "#bb9af7", hover: "#cfaeff", crest: "#ede2ff", bgHex: "#000000", accentHex: "#bb9af7", secondaryHex: "#7aa2f7", harmony: "classic" },
  { id: "rose",           name: "Neon Rose",       bg: "#000000", dim: "#4a1b28", mid: "#9e3b53", lit: "#f7768e", hover: "#ff99ac", crest: "#ffd9e0", bgHex: "#000000", accentHex: "#f7768e", secondaryHex: "#ff9e64", harmony: "classic" },
  { id: "emerald",        name: "Tokyo Emerald",   bg: "#000000", dim: "#253b1b", mid: "#54823a", lit: "#9ece6a", hover: "#b9f27c", crest: "#e2facc", bgHex: "#000000", accentHex: "#9ece6a", secondaryHex: "#0db9d7", harmony: "classic" },
  { id: "amber",          name: "LED Amber",       bg: "#000000", dim: "#463116", mid: "#966b32", lit: "#e0af68", hover: "#ffcb6b", crest: "#ffebbf", bgHex: "#000000", accentHex: "#e0af68", secondaryHex: "#ff9e64", harmony: "classic" },
  { id: "crimson",        name: "Crimson Pulse",   bg: "#000000", dim: "#4c0f1d", mid: "#a62441", lit: "#ff4d6d", hover: "#ff7a93", crest: "#ffd0d9", bgHex: "#000000", accentHex: "#ff4d6d", secondaryHex: "#bb9af7", harmony: "classic" },
  { id: "monochrome",     name: "OLED Silver",     bg: "#000000", dim: "#24283b", mid: "#565f89", lit: "#9aa5ce", hover: "#c0caf5", crest: "#dce4ff", bgHex: "#000000", accentHex: "#9aa5ce", secondaryHex: "#dce4ff", harmony: "classic" },
  { id: "cyber-mint",     name: "Cyber Mint",      bg: "#020807", dim: "#103d35", mid: "#1b8572", lit: "#2de2b8", hover: "#73f5d4", crest: "#cffcf0", bgHex: "#020807", accentHex: "#2de2b8", secondaryHex: "#3ce7ff", harmony: "neon" },
  { id: "aurora-dual",    name: "Aurora Dual",     bg: "#000000", dim: "#0f3644", mid: "#574999", lit: "#bb9af7", hover: "#6be5ff", crest: "#e4f7ff", bgHex: "#000000", accentHex: "#bb9af7", secondaryHex: "#0db9d7", harmony: "dualtone" },
  { id: "sunset-coral",   name: "Sunset Coral",    bg: "#09040a", dim: "#451c3c", mid: "#993d54", lit: "#ff7e5f", hover: "#feb47b", crest: "#ffe2c7", bgHex: "#09040a", accentHex: "#ff7e5f", secondaryHex: "#bb377d", harmony: "dualtone" },
  { id: "phosphor-green", name: "Phosphor Matrix", bg: "#000401", dim: "#0d3817", mid: "#1b8036", lit: "#39e663", hover: "#7ff59c", crest: "#d4ffe0", bgHex: "#000401", accentHex: "#39e663", secondaryHex: "#0db9d7", harmony: "neon" },
  { id: "cobalt-deep",    name: "Cobalt Void",     bg: "#030510", dim: "#142254", mid: "#294ab8", lit: "#4d7cff", hover: "#82a6ff", crest: "#d1e0ff", bgHex: "#030510", accentHex: "#4d7cff", secondaryHex: "#0db9d7", harmony: "classic" },
  { id: "synth-magenta",  name: "Synth Magenta",   bg: "#07020c", dim: "#3b104a", mid: "#85229c", lit: "#f056f5", hover: "#f794fa", crest: "#fcdbff", bgHex: "#07020c", accentHex: "#f056f5", secondaryHex: "#3ce7ff", harmony: "dualtone" }
];

var BUNDLED_WALLPAPERS = [
  { file: "1-omx-base-pixelfield.png",            name: "TokyoLED Blue",  presetId: "omx-blue",   showWordmark: true },
  { file: "2-omx-base-clean.png",                 name: "TokyoLED Clean", presetId: "omx-blue",   showWordmark: false },
  { file: "3-omx-base-cyan-pixelfield.png",       name: "Electric Cyan",  presetId: "cyan",       showWordmark: true },
  { file: "4-omx-base-violet-pixelfield.png",     name: "Neon Violet",    presetId: "violet",     showWordmark: true },
  { file: "5-omx-base-rose-pixelfield.png",       name: "Neon Rose",      presetId: "rose",       showWordmark: true },
  { file: "6-omx-base-emerald-pixelfield.png",    name: "Tokyo Emerald",  presetId: "emerald",    showWordmark: true },
  { file: "9-omx-base-monochrome-pixelfield.png", name: "OLED Silver",    presetId: "monochrome", showWordmark: true }
];

var BASE_SWATCHES = [
  "#000000", "#05070d", "#0b0814", "#06100d", "#120a09", "#141414", "#efefef"
];

var ACCENT_SWATCHES = [
  "#7aa2f7", "#0db9d7", "#bb9af7", "#f7768e", "#9ece6a", "#ffb703", "#dce4ff"
];

function clamp(v, lo, hi) {
  return Math.max(lo, Math.min(hi, v));
}

function clampColorCount(count) {
  var n = Math.round(Number(count));
  if (!isFinite(n) || n < COLOR_COUNT_MIN) return COLOR_COUNT_MIN;
  if (n > COLOR_COUNT_MAX) return COLOR_COUNT_MAX;
  return n;
}

function parseHexRgb(hex) {
  var s = String(hex || "").trim();
  if (s.charAt(0) === "#") s = s.slice(1);
  if (s.length === 3) {
    s = s.charAt(0) + s.charAt(0) + s.charAt(1) + s.charAt(1) + s.charAt(2) + s.charAt(2);
  }
  if (!/^[0-9a-fA-F]{6}$/.test(s)) return [0, 0, 0];
  var v = parseInt(s, 16);
  return [(v >> 16) & 255, (v >> 8) & 255, v & 255];
}

function isValidHex(hex) {
  var s = String(hex || "").trim();
  return /^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/.test(s);
}

function rgbToHex(rgb) {
  function hex2(n) {
    var v = clamp(Math.round(n), 0, 255).toString(16);
    return v.length < 2 ? "0" + v : v;
  }
  return "#" + hex2(rgb[0]) + hex2(rgb[1]) + hex2(rgb[2]);
}

function normalizeHex(hex, fallback) {
  if (!isValidHex(hex)) return fallback || "#000000";
  return rgbToHex(parseHexRgb(hex));
}

function colorObjToRgb(c) {
  if (!c) return [0, 0, 0];
  if (typeof c === "string") return parseHexRgb(c);
  return [
    clamp(Math.round(c.r * 255), 0, 255),
    clamp(Math.round(c.g * 255), 0, 255),
    clamp(Math.round(c.b * 255), 0, 255)
  ];
}

function mixRgb(a, b, t) {
  return [
    Math.round(a[0] + (b[0] - a[0]) * t),
    Math.round(a[1] + (b[1] - a[1]) * t),
    Math.round(a[2] + (b[2] - a[2]) * t)
  ];
}

function rgbCss(rgb) {
  return "rgb(" + rgb[0] + "," + rgb[1] + "," + rgb[2] + ")";
}

function relativeLuminance(rgb) {
  return (rgb[0] * 299 + rgb[1] * 587 + rgb[2] * 114) / 255000;
}

function rgbToHsl(rgb) {
  var r = rgb[0] / 255;
  var g = rgb[1] / 255;
  var b = rgb[2] / 255;
  var max = Math.max(r, g, b);
  var min = Math.min(r, g, b);
  var h = 0;
  var s = 0;
  var l = (max + min) / 2;
  if (max !== min) {
    var d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    if (max === r) h = (g - b) / d + (g < b ? 6 : 0);
    else if (max === g) h = (b - r) / d + 2;
    else h = (r - g) / d + 4;
    h /= 6;
  }
  return {
    h: Math.round(h * 360) % 360,
    s: Math.round(s * 100),
    l: Math.round(l * 100)
  };
}

function hslToRgb(h, s, l) {
  var hn = (((Number(h) || 0) % 360) + 360) % 360 / 360;
  var sn = clamp(Number(s) || 0, 0, 100) / 100;
  var ln = clamp(Number(l) || 0, 0, 100) / 100;
  if (sn === 0) {
    var v = Math.round(ln * 255);
    return [v, v, v];
  }
  function hue2rgb(p, q, t) {
    if (t < 0) t += 1;
    if (t > 1) t -= 1;
    if (t < 1 / 6) return p + (q - p) * 6 * t;
    if (t < 1 / 2) return q;
    if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
    return p;
  }
  var q = ln < 0.5 ? ln * (1 + sn) : ln + sn - ln * sn;
  var p = 2 * ln - q;
  return [
    Math.round(hue2rgb(p, q, hn + 1 / 3) * 255),
    Math.round(hue2rgb(p, q, hn) * 255),
    Math.round(hue2rgb(p, q, hn - 1 / 3) * 255)
  ];
}

function hslToHex(h, s, l) {
  return rgbToHex(hslToRgb(h, s, l));
}

// --- 24-Bit Perceptual OKLab / OKLCH Color Engine ---

function srgbToLinear(c) {
  var u = clamp(Number(c) || 0, 0, 1);
  return u <= 0.04045 ? u / 12.92 : Math.pow((u + 0.055) / 1.055, 2.4);
}

function linearToSrgb(c) {
  var u = clamp(Number(c) || 0, 0, 1);
  return u <= 0.0031308 ? u * 12.92 : 1.055 * Math.pow(u, 1 / 2.4) - 0.055;
}

function _cbrtSigned(x) {
  return x < 0 ? -Math.pow(-x, 1 / 3) : Math.pow(x, 1 / 3);
}

function _asRgbArray(hexOrRgb) {
  if (typeof hexOrRgb === "string") return parseHexRgb(hexOrRgb);
  if (Array.isArray(hexOrRgb) && hexOrRgb.length >= 3) {
    return [
      clamp(Number(hexOrRgb[0]) || 0, 0, 255),
      clamp(Number(hexOrRgb[1]) || 0, 0, 255),
      clamp(Number(hexOrRgb[2]) || 0, 0, 255)
    ];
  }
  return colorObjToRgb(hexOrRgb);
}

function rgbToOklab(rgb) {
  var c = _asRgbArray(rgb);
  var r = srgbToLinear(c[0] / 255);
  var g = srgbToLinear(c[1] / 255);
  var b = srgbToLinear(c[2] / 255);
  var l = _cbrtSigned(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  var m = _cbrtSigned(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  var s = _cbrtSigned(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return {
    L: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
  };
}

function _oklabToLinearSrgb(L, a, b) {
  var l_ = L + 0.3963377774 * a + 0.2158037573 * b;
  var m_ = L - 0.1055613458 * a - 0.0638541728 * b;
  var s_ = L - 0.0894841775 * a - 1.2914855480 * b;
  var l = l_ * l_ * l_;
  var m = m_ * m_ * m_;
  var s = s_ * s_ * s_;
  return [
    +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
  ];
}

function _inLinearGamut(lin) {
  var eps = 0.00001;
  return lin[0] >= -eps && lin[0] <= 1 + eps
    && lin[1] >= -eps && lin[1] <= 1 + eps
    && lin[2] >= -eps && lin[2] <= 1 + eps;
}

function oklabToOklch(lab) {
  var L = clamp(Number(lab && lab.L) || 0, 0, 1);
  var a = Number(lab && lab.a) || 0;
  var b = Number(lab && lab.b) || 0;
  var C = Math.sqrt(a * a + b * b);
  var h = C < 1e-7 ? 0 : ((Math.atan2(b, a) * 180 / Math.PI) % 360 + 360) % 360;
  return { L: L, C: C, h: h };
}

function oklchToOklab(lchOrL, CArg, hArg) {
  var L, C, h;
  if (lchOrL && typeof lchOrL === "object") {
    L = clamp(Number(lchOrL.L) || 0, 0, 1);
    C = Math.max(0, Number(lchOrL.C) || 0);
    h = Number(lchOrL.h) || 0;
  } else {
    L = clamp(Number(lchOrL) || 0, 0, 1);
    C = Math.max(0, Number(CArg) || 0);
    h = Number(hArg) || 0;
  }
  var rad = (((h % 360) + 360) % 360) * Math.PI / 180;
  return { L: L, a: C * Math.cos(rad), b: C * Math.sin(rad) };
}

function _maxSrgbChroma(L, h) {
  var lc = clamp(L, 0, 1);
  if (lc <= 0.0001 || lc >= 0.9999) return 0;
  var rad = (((h % 360) + 360) % 360) * Math.PI / 180;
  var cosH = Math.cos(rad);
  var sinH = Math.sin(rad);
  var lo = 0;
  var hi = 0.42;
  for (var i = 0; i < 12; i++) {
    var mid = (lo + hi) * 0.5;
    if (_inLinearGamut(_oklabToLinearSrgb(lc, mid * cosH, mid * sinH))) lo = mid;
    else hi = mid;
  }
  return lo;
}

function oklabToRgb(lab) {
  var L = clamp(Number(lab && lab.L) || 0, 0, 1);
  var a = Number(lab && lab.a) || 0;
  var b = Number(lab && lab.b) || 0;
  if (L <= 0) return [0, 0, 0];
  if (L >= 1) return [255, 255, 255];
  var lin = _oklabToLinearSrgb(L, a, b);
  if (!_inLinearGamut(lin)) {
    var C = Math.sqrt(a * a + b * b);
    if (C > 1e-6) {
      var lo = 0;
      var hi = C;
      var invC = 1 / C;
      var ua = a * invC;
      var ub = b * invC;
      for (var i = 0; i < 12; i++) {
        var mid = (lo + hi) * 0.5;
        if (_inLinearGamut(_oklabToLinearSrgb(L, mid * ua, mid * ub))) lo = mid;
        else hi = mid;
      }
      lin = _oklabToLinearSrgb(L, lo * ua, lo * ub);
    }
  }
  return [
    clamp(Math.round(linearToSrgb(lin[0]) * 255), 0, 255),
    clamp(Math.round(linearToSrgb(lin[1]) * 255), 0, 255),
    clamp(Math.round(linearToSrgb(lin[2]) * 255), 0, 255)
  ];
}

function oklchToRgb(lchOrL, CArg, hArg) {
  return oklabToRgb(oklchToOklab(lchOrL, CArg, hArg));
}

function oklchToHex(lchOrL, CArg, hArg) {
  return rgbToHex(oklchToRgb(lchOrL, CArg, hArg));
}

function rgbToOklch(rgb) {
  return oklabToOklch(rgbToOklab(rgb));
}

function hexToOklch(hex) {
  return rgbToOklch(parseHexRgb(normalizeHex(hex, "#000000")));
}

function mixOklab(rgbA, rgbB, t) {
  var u = clamp(Number(t) || 0, 0, 1);
  if (u <= 0) return _asRgbArray(rgbA);
  if (u >= 1) return _asRgbArray(rgbB);
  var la = rgbToOklab(rgbA);
  var lb = rgbToOklab(rgbB);
  return oklabToRgb({
    L: la.L + (lb.L - la.L) * u,
    a: la.a + (lb.a - la.a) * u,
    b: la.b + (lb.b - la.b) * u
  });
}

function mixOklch(rgbA, rgbB, t) {
  var u = clamp(Number(t) || 0, 0, 1);
  if (u <= 0) return _asRgbArray(rgbA);
  if (u >= 1) return _asRgbArray(rgbB);
  var ca = rgbToOklch(rgbA);
  var cb = rgbToOklch(rgbB);
  var L = ca.L + (cb.L - ca.L) * u;
  var C = ca.C + (cb.C - ca.C) * u;
  var h;
  if (ca.C < 0.008 && cb.C < 0.008) {
    h = 0;
  } else if (ca.C < 0.008) {
    h = cb.h;
  } else if (cb.C < 0.008) {
    h = ca.h;
  } else {
    var dh = ((cb.h - ca.h + 540) % 360) - 180;
    h = ((ca.h + dh * u) % 360 + 360) % 360;
  }
  return oklchToRgb(L, C, h);
}

function sampleSpectrumHex(u, v, lightnessNorm) {
  var h = clamp(Number(u) || 0, 0, 1) * 360;
  var ln = lightnessNorm === undefined ? 0.65 : clamp(Number(lightnessNorm) || 0, 0, 1);
  var L = 0.12 + ln * 0.84;
  var maxC = _maxSrgbChroma(L, h);
  var C = clamp(Number(v) || 0, 0, 1) * maxC;
  return oklchToHex(L, C, h);
}

function _srgbLuminance(hexOrRgb) {
  var c = _asRgbArray(hexOrRgb);
  return 0.2126 * srgbToLinear(c[0] / 255)
    + 0.7152 * srgbToLinear(c[1] / 255)
    + 0.0722 * srgbToLinear(c[2] / 255);
}

function wcagContrastRatio(hexOrRgbA, hexOrRgbB) {
  var y1 = _srgbLuminance(hexOrRgbA);
  var y2 = _srgbLuminance(hexOrRgbB);
  var ratio = (Math.max(y1, y2) + 0.05) / (Math.min(y1, y2) + 0.05);
  return Math.round(ratio * 100) / 100;
}

var _OKLCH_HUE_NAMES = [
  [12, "Rose"], [24, "Crimson"], [38, "Scarlet"], [54, "Vermilion"],
  [70, "Tangerine"], [88, "Amber"], [106, "Gold"], [122, "Citrine"],
  [136, "Chartreuse"], [152, "Emerald"], [168, "Jade"], [184, "Mint"],
  [202, "Cyan"], [224, "Cerulean"], [248, "Azure"], [270, "Cobalt"],
  [288, "Indigo"], [308, "Violet"], [326, "Orchid"], [346, "Magenta"],
  [361, "Rose"]
];

function perceptualColorName(hexOrRgb) {
  var lch = rgbToOklch(hexOrRgb);
  if (lch.C < 0.018) {
    if (lch.L < 0.05) return "Void Black";
    if (lch.L < 0.16) return "Deep Obsidian";
    if (lch.L < 0.34) return "Charcoal Slate";
    if (lch.L < 0.56) return "Tungsten Gray";
    if (lch.L < 0.74) return "Silver Mist";
    if (lch.L < 0.90) return "Cloud Silver";
    return "Porcelain White";
  }
  var prefix;
  if (lch.C >= 0.17) {
    prefix = lch.L >= 0.72 ? "Neon" : (lch.L >= 0.50 ? "Electric" : "Hyper");
  } else if (lch.C >= 0.08) {
    prefix = lch.L >= 0.74 ? "Luminous" : (lch.L >= 0.50 ? "Vivid" : "Deep");
  } else {
    prefix = lch.L >= 0.76 ? "Pastel" : (lch.L >= 0.45 ? "Muted" : "Smoked");
  }
  var hueWord = "Rose";
  for (var i = 0; i < _OKLCH_HUE_NAMES.length; i++) {
    if (lch.h < _OKLCH_HUE_NAMES[i][0]) {
      hueWord = _OKLCH_HUE_NAMES[i][1];
      break;
    }
  }
  return prefix + " " + hueWord;
}

// Uniform strategy table for all 13 harmony modes (no per-mode copy-pasted branches)
var HARMONY_STRATEGIES = {
  classic:       { dimT: 0.28, midT: 0.62, hoverT: 0.32, crestT: 0.62, useSec: false, hueOffsets: null,                sweepDeg: 0,   chromaFloor: 0.08, multiHueMix: false },
  neon:          { dimT: 0.34, midT: 0.72, hoverT: 0.34, crestT: 0.68, useSec: false, hueOffsets: null,                sweepDeg: 0,   chromaFloor: 0.16, multiHueMix: false },
  subtle:        { dimT: 0.16, midT: 0.42, hoverT: 0.24, crestT: 0.50, useSec: false, hueOffsets: null,                sweepDeg: 0,   chromaFloor: 0.04, multiHueMix: false },
  dualtone:      { dimT: 0.48, midT: 1.00, hoverT: 0.28, crestT: 0.62, useSec: true,  hueOffsets: null,                sweepDeg: 0,   chromaFloor: 0.11, multiHueMix: true  },
  complementary: { dimT: 0.45, midT: 0.50, hoverT: 0.26, crestT: 0.58, useSec: true,  hueOffsets: [180, 180, 0, 15],   sweepDeg: 0,   chromaFloor: 0.13, multiHueMix: true  },
  split:         { dimT: 0.44, midT: 0.50, hoverT: 0.26, crestT: 0.56, useSec: true,  hueOffsets: [150, 210, 0, 24],   sweepDeg: 0,   chromaFloor: 0.13, multiHueMix: true  },
  triadic:       { dimT: 0.46, midT: 0.50, hoverT: 0.25, crestT: 0.56, useSec: true,  hueOffsets: [120, 240, 0, 35],   sweepDeg: 0,   chromaFloor: 0.14, multiHueMix: true  },
  tetradic:      { dimT: 0.46, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: [90, 180, 270, 0],   sweepDeg: 0,   chromaFloor: 0.14, multiHueMix: true  },
  analogous:     { dimT: 0.42, midT: 0.55, hoverT: 0.26, crestT: 0.58, useSec: true,  hueOffsets: [-35, 0, 35, 65],    sweepDeg: 0,   chromaFloor: 0.12, multiHueMix: true  },
  mixture:       { dimT: 0.46, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: [110, 210, 0, 45],   sweepDeg: 0,   chromaFloor: 0.14, multiHueMix: true  },
  quirky:        { dimT: 0.44, midT: 0.50, hoverT: 0.26, crestT: 0.58, useSec: true,  hueOffsets: [137, 278, 0, 52],   sweepDeg: 0,   chromaFloor: 0.15, multiHueMix: true  },
  prism:         { dimT: 0.45, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: null,                sweepDeg: 240, chromaFloor: 0.15, multiHueMix: true  },
  spectrum:      { dimT: 0.45, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: null,                sweepDeg: 360, chromaFloor: 0.16, multiHueMix: true  }
};

var MULTI_STOP_HARMONIES = {
  dualtone: true, mixture: true, prism: true, spectrum: true,
  triadic: true, tetradic: true, analogous: true, complementary: true,
  split: true, quirky: true
};

function isMultiStopHarmony(harmony) {
  return !!MULTI_STOP_HARMONIES[String(harmony || "").toLowerCase()];
}

function _interpolateWaypoints(waypoints, count, useOklch) {
  var stops = [];
  var segCount = waypoints.length - 1;
  var mixFn = useOklch ? mixOklch : mixOklab;
  for (var i = 0; i < count; i++) {
    var u = count > 1 ? i / (count - 1) : 1;
    var scaled = u * segCount;
    var seg = Math.min(segCount - 1, Math.floor(scaled));
    var frac = scaled - seg;
    stops.push(rgbToHex(mixFn(waypoints[seg], waypoints[seg + 1], frac)));
  }
  return stops;
}

function _buildStrategyWaypoints(anchors, accentRgb, secRgb, strategy, lightBg) {
  var accLch = rgbToOklch(accentRgb);
  var secLch = rgbToOklch(secRgb);
  var offsets = strategy.hueOffsets;
  var crestTarget = lightBg ? [22, 24, 32] : [255, 255, 255];
  var baseL = lightBg ? clamp(accLch.L, 0.36, 0.58) : clamp(accLch.L, 0.56, 0.78);
  var baseC = Math.max(strategy.chromaFloor, accLch.C);
  var waypoints = [];
  var useCustomSec = Math.abs(((secLch.h - accLch.h + 540) % 360) - 180) > 20 && secLch.C > 0.04;

  for (var i = 0; i < offsets.length; i++) {
    var off = offsets[i];
    if (i === 0 && useCustomSec) {
      waypoints.push(secRgb);
    } else if (off === 0) {
      waypoints.push(accentRgb);
    } else {
      var h = ((accLch.h + off) % 360 + 360) % 360;
      var lShift = lightBg ? (0.08 - i * 0.04) : (-0.08 + i * 0.055);
      var l = clamp(baseL + lShift, lightBg ? 0.24 : 0.44, lightBg ? 0.68 : 0.86);
      var c = Math.min(baseC, _maxSrgbChroma(l, h) * 0.94);
      waypoints.push(oklchToRgb(l, c, h));
    }
  }
  waypoints.push(mixOklab(waypoints[waypoints.length - 1], crestTarget, 0.48));
  return waypoints;
}

function buildMultiStops(anchors, bgRgb, accentRgb, secRgb, harmony, count, lightBg, customAnchors) {
  var N = clampColorCount(count === undefined || count === null ? 5 : count);
  var mode = HARMONY_STRATEGIES[harmony] ? harmony : "classic";
  var strategy = HARMONY_STRATEGIES[mode];

  if (Array.isArray(customAnchors) && customAnchors.length >= 1) {
    var customRgb = [];
    for (var ci = 0; ci < customAnchors.length && ci < COLOR_COUNT_MAX; ci++) {
      customRgb.push(parseHexRgb(normalizeHex(customAnchors[ci], "#7aa2f7")));
    }
    if (N === 1) {
      return [rgbToHex(customRgb[0])];
    }
    if (customRgb.length === 1) {
      var soloOut = [];
      for (var k = 0; k < N; k++) soloOut.push(rgbToHex(customRgb[0]));
      return soloOut;
    }
    return _interpolateWaypoints(customRgb, N, true);
  }

  if (N === 1) {
    return [rgbToHex(accentRgb)];
  }

  if (strategy.sweepDeg > 0) {
    var accLch = rgbToOklch(accentRgb);
    var spanDeg = mode === "spectrum" ? (360 * (N - 1) / N) : 240;
    var sweepStops = [];
    for (var i = 0; i < N; i++) {
      var u = N > 1 ? i / (N - 1) : 1;
      var hue = (accLch.h + u * spanDeg) % 360;
      var waveL = 0.04 * Math.sin(u * Math.PI * 2);
      var L = lightBg
        ? clamp(0.64 - u * 0.30 + waveL, 0.22, 0.72)
        : clamp(0.52 + u * 0.30 + waveL, 0.42, 0.88);
      var maxC = _maxSrgbChroma(L, hue);
      var C = clamp(Math.max(strategy.chromaFloor, accLch.C), 0.06, maxC * 0.95);
      sweepStops.push(oklchToHex(L, C, hue));
    }
    return sweepStops;
  }

  if (strategy.hueOffsets) {
    var waypoints = _buildStrategyWaypoints(anchors, accentRgb, secRgb, strategy, lightBg);
    if (N === 2) {
      return [rgbToHex(waypoints[0]), rgbToHex(accentRgb)];
    }
    return _interpolateWaypoints(waypoints, N, true);
  }

  if (N === 2) {
    return [rgbToHex(strategy.useSec ? secRgb : anchors[1]), rgbToHex(accentRgb)];
  }

  if (N === 5) {
    return [
      rgbToHex(anchors[0]),
      rgbToHex(anchors[1]),
      rgbToHex(anchors[2]),
      rgbToHex(anchors[3]),
      rgbToHex(anchors[4])
    ];
  }

  return _interpolateWaypoints(anchors, N, strategy.multiHueMix);
}

var _BG_MODE_RANGES = {
  oled:     { minL: 0.00, maxL: 0.035, minC: 0.000, maxC: 0.025 },
  tinted:   { minL: 0.03, maxL: 0.130, minC: 0.010, maxC: 0.055 },
  twilight: { minL: 0.12, maxL: 0.260, minC: 0.020, maxC: 0.085 },
  daylight: { minL: 0.89, maxL: 0.965, minC: 0.005, maxC: 0.042 }
};

function generateRandom10MHex(options) {
  var opts = options && typeof options === "object" ? options : {};
  var h = Math.random() * 360;
  if (opts.bgMode) {
    var modeKey = opts.bgMode;
    if (modeKey === "any") {
      var roll = Math.random();
      modeKey = roll < 0.38 ? "oled" : (roll < 0.70 ? "tinted" : (roll < 0.87 ? "twilight" : "daylight"));
    }
    var range = _BG_MODE_RANGES[modeKey] || _BG_MODE_RANGES.oled;
    if (modeKey === "oled" && Math.random() < 0.45) return "#000000";
    var bgL = range.minL + Math.random() * (range.maxL - range.minL);
    var bgMaxC = _maxSrgbChroma(bgL, h);
    var bgC = clamp(range.minC + Math.random() * (range.maxC - range.minC), 0, bgMaxC);
    return oklchToHex(bgL, bgC, h);
  }
  var minL = opts.minLightness !== undefined ? clamp(Number(opts.minLightness), 0.12, 0.96) : 0.44;
  var maxL = opts.maxLightness !== undefined ? clamp(Number(opts.maxLightness), minL, 0.96) : 0.88;
  var L = minL + Math.random() * (maxL - minL);
  var maxGamut = _maxSrgbChroma(L, h);
  var minC = clamp(opts.minChroma !== undefined ? Number(opts.minChroma) : 0.06, 0, maxGamut);
  var maxC = clamp(opts.maxChroma !== undefined ? Number(opts.maxChroma) : maxGamut, minC, maxGamut);
  var C = minC + Math.random() * (maxC - minC);
  return oklchToHex(L, C, h);
}

function generateRandomSpectrumSpec(colorCount, options) {
  var opts = options && typeof options === "object" ? options : {};
  var count = (opts.randomColorCount === true || colorCount === 0)
    ? (1 + Math.floor(Math.random() * COLOR_COUNT_MAX))
    : clampColorCount(colorCount === undefined || colorCount === null ? 5 : colorCount);

  var harmony;
  if (opts.harmony && opts.harmony !== "random" && HARMONY_MODES.indexOf(opts.harmony) !== -1) {
    harmony = opts.harmony;
  } else if (count === 1) {
    var monoPool = ["classic", "neon", "subtle"];
    harmony = monoPool[Math.floor(Math.random() * monoPool.length)];
  } else if (count === 2) {
    var dualPool = ["dualtone", "complementary", "quirky"];
    harmony = dualPool[Math.floor(Math.random() * dualPool.length)];
  } else {
    var multiPool = ["mixture", "quirky", "triadic", "tetradic", "split", "analogous", "spectrum", "prism"];
    harmony = multiPool[Math.floor(Math.random() * multiPool.length)];
  }

  var bgHex;
  if (opts.lockBgHex && isValidHex(opts.lockBgHex)) {
    bgHex = normalizeHex(opts.lockBgHex, "#000000");
  } else {
    var defaultBgRoll = Math.random();
    var chosenBgMode = opts.bgMode || (defaultBgRoll < 0.52 ? "oled" : (defaultBgRoll < 0.84 ? "tinted" : "twilight"));
    bgHex = generateRandom10MHex({ bgMode: chosenBgMode });
  }
  var lightBg = _srgbLuminance(bgHex) > 0.35;

  var accentHex;
  if (opts.lockAccentHex && isValidHex(opts.lockAccentHex)) {
    accentHex = normalizeHex(opts.lockAccentHex, "#7aa2f7");
  } else {
    var bestHex = "#7aa2f7";
    var bestContrast = 0;
    for (var attempt = 0; attempt < 6; attempt++) {
      var candH = opts.hueHint !== undefined
        ? ((opts.hueHint + (Math.random() - 0.5) * 28) % 360 + 360) % 360
        : Math.random() * 360;
      var candL = lightBg ? (0.34 + Math.random() * 0.22) : (0.58 + Math.random() * 0.28);
      var candMaxC = _maxSrgbChroma(candL, candH);
      var candC = clamp(0.11 + Math.random() * Math.max(0.05, candMaxC - 0.11), 0.04, candMaxC * 0.96);
      var cand = oklchToHex(candL, candC, candH);
      var cr = wcagContrastRatio(bgHex, cand);
      if (cr >= 4.5) {
        bestHex = cand;
        bestContrast = cr;
        break;
      }
      if (cr > bestContrast) {
        bestContrast = cr;
        bestHex = cand;
      }
    }
    accentHex = bestHex;
  }

  var secondaryHex;
  if (opts.lockSecondaryHex && isValidHex(opts.lockSecondaryHex)) {
    secondaryHex = normalizeHex(opts.lockSecondaryHex, accentHex);
  } else {
    var accLch = hexToOklch(accentHex);
    var strat = HARMONY_STRATEGIES[harmony] || HARMONY_STRATEGIES.classic;
    var baseOffset = strat.hueOffsets ? strat.hueOffsets[0] : (45 + Math.random() * 140);
    var secH = ((accLch.h + baseOffset + (Math.random() - 0.5) * 20) % 360 + 360) % 360;
    var secL = lightBg ? clamp(accLch.L + 0.04, 0.30, 0.60) : clamp(accLch.L - 0.04, 0.50, 0.84);
    var secMaxC = _maxSrgbChroma(secL, secH);
    var secC = clamp(Math.max(0.10, accLch.C * 0.9), 0.04, secMaxC * 0.95);
    secondaryHex = oklchToHex(secL, secC, secH);
  }

  var customAnchors = null;
  if ((harmony === "quirky" || harmony === "mixture") && count >= 2 && !opts.lockSecondaryHex) {
    var baseAccLch = hexToOklch(accentHex);
    var jumpTable = harmony === "quirky" ? [137, 278, 52, 219] : [110, 210, 45, 305];
    customAnchors = [secondaryHex, accentHex];
    for (var ai = 2; ai < count; ai++) {
      var jump = jumpTable[(ai - 1) % jumpTable.length] + (Math.random() - 0.5) * 34;
      var ah = ((baseAccLch.h + jump) % 360 + 360) % 360;
      var al = lightBg
        ? clamp(0.32 + Math.random() * 0.24, 0.24, 0.64)
        : clamp(0.56 + Math.random() * 0.28, 0.48, 0.86);
      var aMaxC = _maxSrgbChroma(al, ah);
      var ac = clamp(0.12 + Math.random() * Math.max(0.04, aMaxC - 0.12), 0.05, aMaxC * 0.94);
      customAnchors.push(oklchToHex(al, ac, ah));
    }
    customAnchors = customAnchors.slice(0, count);
  }

  var spec = generatePaletteFromColors(bgHex, accentHex, secondaryHex, harmony, count, customAnchors);
  spec.contrast = wcagContrastRatio(bgHex, spec.lit);
  spec.oklchLabel = perceptualColorName(accentHex);
  return spec;
}

function generateRandomMixtureSpec(colorCount, options) {
  var opts = options && typeof options === "object" ? options : {};
  return generateRandomSpectrumSpec(colorCount, {
    harmony: opts.harmony || "random",
    bgMode: opts.bgMode,
    randomColorCount: opts.randomColorCount,
    lockBgHex: opts.lockBgHex,
    lockAccentHex: opts.lockAccentHex,
    lockSecondaryHex: opts.lockSecondaryHex
  });
}

function generateRandomChooserBatch(batchSize, colorCount, options) {
  var n = clamp(Math.round(Number(batchSize) || 12), 1, 48);
  var opts = options && typeof options === "object" ? options : {};
  var useRandomCount = opts.randomColorCount === true || colorCount === 0;
  var fixedCount = clampColorCount(colorCount === undefined || colorCount === null ? 5 : colorCount);
  var batch = [];
  var baseHue = Math.random() * 360;
  var usedNames = {};
  var stamp = Date.now().toString(36);

  for (var i = 0; i < n; i++) {
    var hueHint = (baseHue + i * (360 / n)) % 360;
    var spec = generateRandomSpectrumSpec(useRandomCount ? 0 : fixedCount, {
      harmony: opts.harmony || "random",
      bgMode: opts.bgMode || "any",
      randomColorCount: useRandomCount,
      lockBgHex: opts.lockBgHex,
      lockAccentHex: opts.lockAccentHex,
      lockSecondaryHex: opts.lockSecondaryHex,
      hueHint: hueHint
    });
    var baseName = spec.oklchLabel || perceptualColorName(spec.accentHex);
    var harmonyTag = spec.harmony.charAt(0).toUpperCase() + spec.harmony.slice(1);
    var title = usedNames[baseName] ? (baseName + " " + harmonyTag) : baseName;
    if (usedNames[title]) title = title + " #" + (i + 1);
    usedNames[title] = true;

    var cat;
    if (spec.colorCount === 1) {
      cat = "mono";
    } else if (spec.harmony === "quirky") {
      cat = "quirky";
    } else if (spec.harmony === "dualtone" || spec.colorCount === 2) {
      cat = "dualtone";
    } else if (spec.harmony === "subtle") {
      cat = "pastel";
    } else if (spec.harmony === "neon" || spec.harmony === "classic") {
      cat = "neon";
    } else {
      cat = "mixed";
    }

    batch.push({
      id: "rnd-" + stamp + "-" + i,
      name: title,
      category: cat,
      bg: spec.bg,
      dim: spec.dim,
      mid: spec.mid,
      lit: spec.lit,
      hover: spec.hover,
      crest: spec.crest,
      bgHex: spec.bgHex,
      accentHex: spec.accentHex,
      secondaryHex: spec.secondaryHex,
      harmony: spec.harmony,
      colorCount: spec.colorCount,
      customAnchors: spec.customAnchors || null,
      stops: spec.stops,
      contrast: spec.contrast,
      oklchLabel: spec.oklchLabel
    });
  }
  return batch;
}

function generatePaletteFromColors(bgHex, accentHex, secondaryHex, harmonyMode, colorCount, customAnchors) {
  var mode = HARMONY_MODES.indexOf(harmonyMode) !== -1 ? harmonyMode : "classic";
  var strategy = HARMONY_STRATEGIES[mode];
  var count = clampColorCount(colorCount === undefined || colorCount === null ? 5 : colorCount);
  var bgRgb = parseHexRgb(normalizeHex(bgHex, "#000000"));
  var litRgb = parseHexRgb(normalizeHex(accentHex, "#7aa2f7"));
  var secRgb = parseHexRgb(normalizeHex(secondaryHex, accentHex || "#0db9d7"));
  var lightBg = relativeLuminance(bgRgb) > 0.5;
  var crestTarget = lightBg ? [22, 24, 32] : [255, 255, 255];

  var dimRgb, midRgb, hoverRgb, crestRgb;
  if (strategy.useSec) {
    dimRgb = mode === "dualtone" ? mixOklab(bgRgb, secRgb, strategy.dimT) : secRgb;
    midRgb = strategy.midT >= 1 ? secRgb : mixOklch(secRgb, litRgb, strategy.midT);
  } else {
    dimRgb = mixOklab(bgRgb, litRgb, strategy.dimT);
    midRgb = mixOklab(bgRgb, litRgb, strategy.midT);
  }
  hoverRgb = mixOklab(litRgb, crestTarget, strategy.hoverT);
  crestRgb = mixOklab(litRgb, crestTarget, strategy.crestT);

  var anchors = [dimRgb, midRgb, litRgb, hoverRgb, crestRgb];
  var stops = buildMultiStops(anchors, bgRgb, litRgb, secRgb, mode, count, lightBg, customAnchors);
  var sLast = stops.length - 1;

  return {
    bg: rgbToHex(bgRgb),
    dim: stops[0],
    mid: stops[Math.floor(sLast * 0.25)],
    lit: stops[Math.floor(sLast * 0.5)],
    hover: stops[Math.floor(sLast * 0.75)],
    crest: stops[sLast],
    bgHex: rgbToHex(bgRgb),
    accentHex: rgbToHex(litRgb),
    secondaryHex: rgbToHex(secRgb),
    harmony: mode,
    colorCount: count,
    customAnchors: Array.isArray(customAnchors) ? customAnchors.slice(0, COLOR_COUNT_MAX) : null,
    stops: stops
  };
}

function buildPaletteObject(spec, errorColor) {
  var bg = parseHexRgb(spec.bg || spec.bgHex || "#000000");
  var bgHexNorm = rgbToHex(bg);
  var rawCount = spec.colorCount || (Array.isArray(spec.stops) && spec.stops.length > 0 ? spec.stops.length : 5);
  var count = clampColorCount(rawCount);
  var harm = HARMONY_MODES.indexOf(spec.harmony) !== -1 ? spec.harmony : "classic";
  var stopsHex = null;

  if (Array.isArray(spec.stops) && spec.stops.length >= 1) {
    stopsHex = [];
    for (var si = 0; si < spec.stops.length && si < COLOR_COUNT_MAX; si++) {
      stopsHex.push(normalizeHex(spec.stops[si], "#7aa2f7"));
    }
    count = stopsHex.length;
  } else if (spec.bg && spec.dim && spec.mid && spec.lit && spec.hover && spec.crest && count === 5 && !isMultiStopHarmony(harm)) {
    stopsHex = [
      normalizeHex(spec.dim, "#222e52"),
      normalizeHex(spec.mid, "#4963a5"),
      normalizeHex(spec.lit, "#7aa2f7"),
      normalizeHex(spec.hover, "#a2bdfc"),
      normalizeHex(spec.crest, "#d6e2ff")
    ];
  } else {
    var gen = generatePaletteFromColors(
      spec.bgHex || bgHexNorm,
      spec.accentHex || spec.lit || "#7aa2f7",
      spec.secondaryHex || spec.mid || spec.accentHex || "#0db9d7",
      harm,
      count,
      spec.customAnchors || null
    );
    stopsHex = gen.stops;
  }

  var err = colorObjToRgb(errorColor || "#f7768e");
  var cssList = [rgbCss(bg)];
  for (var i = 0; i < stopsHex.length; i++) {
    cssList.push(rgbCss(parseHexRgb(stopsHex[i])));
  }
  cssList.push(rgbCss(err));

  var last = stopsHex.length - 1;
  var summaryHexes = [
    bgHexNorm,
    stopsHex[0],
    stopsHex[Math.floor(last * 0.25)],
    stopsHex[Math.floor(last * 0.5)],
    stopsHex[Math.floor(last * 0.75)],
    stopsHex[last]
  ];

  return {
    bg: bg,
    bgCss: rgbCss(bg),
    css: cssList,
    hexes: summaryHexes,
    stops: stopsHex,
    colorCount: stopsHex.length,
    errorRole: stopsHex.length + 1,
    spec: {
      bg: summaryHexes[0],
      dim: summaryHexes[1],
      mid: summaryHexes[2],
      lit: summaryHexes[3],
      hover: summaryHexes[4],
      crest: summaryHexes[5],
      bgHex: normalizeHex(spec.bgHex || summaryHexes[0], summaryHexes[0]),
      accentHex: normalizeHex(spec.accentHex || summaryHexes[3], summaryHexes[3]),
      secondaryHex: normalizeHex(spec.secondaryHex || summaryHexes[2], summaryHexes[2]),
      harmony: harm,
      colorCount: stopsHex.length,
      customAnchors: Array.isArray(spec.customAnchors) ? spec.customAnchors.slice(0, COLOR_COUNT_MAX) : null,
      stops: stopsHex
    }
  };
}

function bundledMetaForPath(path) {
  var p = String(path || "");
  var slash = p.lastIndexOf("/");
  var base = slash >= 0 ? p.slice(slash + 1) : p;
  for (var i = 0; i < BUNDLED_WALLPAPERS.length; i++) {
    if (BUNDLED_WALLPAPERS[i].file.toLowerCase() === base.toLowerCase()) {
      return BUNDLED_WALLPAPERS[i];
    }
  }
  return null;
}

function paletteSpecFromThemePreset(themeSlug, bgColor, accentColor, fgColor) {
  var slug = String(themeSlug || "").trim().toLowerCase().replace(/\s+/g, "-");
  var preset = THEME_PALETTES[slug];
  if (preset) {
    return {
      bg: preset.bg,
      dim: preset.dim,
      mid: preset.mid,
      lit: preset.lit,
      hover: preset.hover,
      crest: preset.crest,
      bgHex: preset.bg,
      accentHex: preset.lit,
      secondaryHex: preset.mid,
      harmony: "classic",
      colorCount: 5
    };
  }
  var baseBg = colorObjToRgb(bgColor);
  var lit = colorObjToRgb(accentColor);
  var fg = colorObjToRgb(fgColor);
  var bgLum = relativeLuminance(baseBg);
  var deepTarget = bgLum > 0.5 ? [215, 215, 215] : [0, 0, 0];
  var bg = mixRgb(baseBg, deepTarget, 0.35);
  var crestTarget = bgLum > 0.5 ? [24, 24, 30] : [255, 255, 255];
  var crestBase = mixRgb(lit, fg, 0.35);
  var dim = mixRgb(bg, lit, 0.28);
  var mid = mixRgb(bg, lit, 0.62);
  var hover = mixRgb(lit, crestTarget, 0.32);
  var crest = mixRgb(crestBase, crestTarget, 0.58);
  return {
    bg: rgbToHex(bg),
    dim: rgbToHex(dim),
    mid: rgbToHex(mid),
    lit: rgbToHex(lit),
    hover: rgbToHex(hover),
    crest: rgbToHex(crest),
    bgHex: rgbToHex(bg),
    accentHex: rgbToHex(lit),
    secondaryHex: rgbToHex(mid),
    harmony: "classic",
    colorCount: 5
  };
}

function resolvePalette(themeName, bgColor, accentColor, fgColor, errorColor, overrideSpec) {
  if (overrideSpec && typeof overrideSpec === "object" && (overrideSpec.lit || overrideSpec.accentHex || Array.isArray(overrideSpec.stops))) {
    return buildPaletteObject(overrideSpec, errorColor);
  }
  var spec = paletteSpecFromThemePreset(themeName, bgColor, accentColor, fgColor);
  return buildPaletteObject(spec, errorColor);
}

function buildVariationEntry(id, name, category, bgHex, accentHex, secondaryHex, harmony, colorCount, customAnchors) {
  var spec = generatePaletteFromColors(bgHex, accentHex, secondaryHex || accentHex, harmony || "classic", colorCount || 5, customAnchors || null);
  spec.id = id;
  spec.name = name;
  spec.category = category;
  return spec;
}

var VARIATION_CATEGORIES = ["all", "mixed", "mono", "dualtone", "quirky", "neon", "pastel", "classics"];

function buildAllVariations() {
  var list = [];
  var seen = {};
  function pushEntry(entry) {
    if (!entry || !entry.id || seen[entry.id]) return;
    seen[entry.id] = true;
    list.push(entry);
  }

  // 1. Core OMX Presets (1 mono + 3 dualtone + 10 neon = 14)
  for (var i = 0; i < OMX_COLOR_PRESETS.length; i++) {
    var p = OMX_COLOR_PRESETS[i];
    var pCat = p.id === "monochrome" ? "mono" : (p.harmony === "dualtone" ? "dualtone" : "neon");
    pushEntry({
      id: p.id,
      name: p.name,
      category: pCat,
      bg: p.bg, dim: p.dim, mid: p.mid, lit: p.lit, hover: p.hover, crest: p.crest,
      bgHex: p.bgHex, accentHex: p.accentHex, secondaryHex: p.secondaryHex, harmony: p.harmony,
      colorCount: 5,
      stops: [p.dim, p.mid, p.lit, p.hover, p.crest]
    });
  }

  // 2. Neon (20 more + 10 above = 30 total)
  var neons = [
    ["laser-lime", "Laser Lime", "#000000", "#a6ff00", 5],
    ["hyper-pink", "Hyper Pink", "#000000", "#ff2a85", 5],
    ["plasma-orange", "Plasma Orange", "#000000", "#ff6b1a", 5],
    ["ultraviolet", "Ultraviolet", "#000000", "#9d4edd", 5],
    ["deep-aqua", "Deep Aqua", "#000000", "#00e5ff", 5],
    ["acid-yellow", "Acid Yellow", "#000000", "#ffe600", 4],
    ["electric-indigo", "Electric Indigo", "#000000", "#5e60ce", 4],
    ["scarlet-spark", "Scarlet Spark", "#000000", "#ff334b", 4],
    ["ice-sapphire", "Ice Sapphire", "#000000", "#38b6ff", 4],
    ["glacier-teal", "Glacier Teal", "#000000", "#14f1d9", 4],
    ["toxic-chartreuse", "Toxic Chartreuse", "#000000", "#70ff00", 3],
    ["magenta-flare", "Magenta Flare", "#000000", "#ff3df0", 3],
    ["solar-gold", "Solar Gold", "#000000", "#ffb703", 3],
    ["ion-cobalt", "Ion Cobalt", "#000000", "#2979ff", 3],
    ["neon-coral", "Neon Coral", "#000000", "#ff5e6c", 3],
    ["mint-pulse", "Mint Pulse", "#000000", "#00f5a0", 5],
    ["orchid-glow", "Orchid Glow", "#000000", "#d946ef", 5],
    ["cerulean-ray", "Cerulean Ray", "#000000", "#0ea5e9", 4],
    ["ruby-laser", "Ruby Laser", "#000000", "#f43f5e", 4],
    ["amber-spark", "Amber Spark", "#000000", "#f59e0b", 3]
  ];
  for (var n = 0; n < neons.length; n++) {
    pushEntry(buildVariationEntry(neons[n][0], neons[n][1], "neon", neons[n][2], neons[n][3], neons[n][3], "neon", neons[n][4]));
  }

  // 3. Mono (17 crafted + 72 systematic + 1 above = 90 total)
  var craftedMonos = [
    ["mono-phosphor-crt-1c", "Phosphor CRT 1c", "#000000", "#39ff14", "#39ff14", "neon", 1],
    ["mono-amber-terminal-1c", "Amber Terminal 1c", "#070400", "#ffb000", "#ffb000", "classic", 1],
    ["mono-obsidian-chalk-1c", "Obsidian Chalk 1c", "#000000", "#f5f5f5", "#f5f5f5", "classic", 1],
    ["mono-paper-ink-1c", "Paper Ink 1c", "#f4f1ea", "#18181b", "#18181b", "classic", 1],
    ["mono-green-screen-1c", "Green Screen 1c", "#000802", "#00e676", "#00e676", "neon", 1],
    ["mono-red-darkroom-1c", "Red Darkroom 1c", "#090000", "#ff2a3c", "#ff2a3c", "neon", 1],
    ["mono-cobalt-scope-1c", "Cobalt Scope 1c", "#00040c", "#4d88ff", "#4d88ff", "neon", 1],
    ["mono-laser-cyan-1c", "Laser Cyan 1c", "#000000", "#00f0ff", "#00f0ff", "neon", 1],
    ["mono-pure-magenta-1c", "Pure Magenta 1c", "#000000", "#ff2ed1", "#ff2ed1", "neon", 1],
    ["mono-blueprint-2c", "Blueprint 2c", "#071738", "#e6f1ff", "#4da3ff", "classic", 2],
    ["mono-eink-warm-2c", "E-Ink Warm 2c", "#efe9dc", "#23201b", "#6b6356", "subtle", 2],
    ["mono-graphite-wire-2c", "Graphite Wire 2c", "#0c0d10", "#cbd5e1", "#64748b", "classic", 2],
    ["mono-vanta-ivory-2c", "Vanta Ivory 2c", "#000000", "#fafaf9", "#78716c", "subtle", 2],
    ["mono-ultraviolet-ink-3c", "Ultraviolet Ink 3c", "#05020c", "#c084fc", "#7e22ce", "classic", 3],
    ["mono-ice-monolith-3c", "Ice Monolith 3c", "#02080d", "#a5f3fc", "#0891b2", "classic", 3],
    ["mono-sepia-microfilm-3c", "Sepia Microfilm 3c", "#120d08", "#e7cba9", "#8d6e4e", "subtle", 3],
    ["mono-studio-slate-4c", "Studio Slate 4c", "#090b0f", "#94a3b8", "#475569", "classic", 4]
  ];
  for (var cm = 0; cm < craftedMonos.length; cm++) {
    var m = craftedMonos[cm];
    pushEntry(buildVariationEntry(m[0], m[1], "mono", m[2], m[3], m[4], m[5], m[6]));
  }

  var monoHues = [
    [0, "Ruby"], [15, "Vermilion"], [30, "Amber"], [45, "Gold"],
    [60, "Citrine"], [75, "Chartreuse"], [95, "Lime"], [115, "Clover"],
    [135, "Emerald"], [155, "Mint"], [175, "Aqua"], [190, "Cyan"],
    [205, "Cerulean"], [220, "Azure"], [235, "Cobalt"], [250, "Indigo"],
    [268, "Violet"], [285, "Amethyst"], [302, "Orchid"], [318, "Magenta"],
    [332, "Rose"], [348, "Crimson"], [210, "Steel"], [42, "Ochre"]
  ];
  var monoFinishes = [
    { key: "1c", label: "1c OLED",  bgMode: "black",  harm: "neon",    count: 1, l: 0.74, c: 0.21 },
    { key: "2c", label: "2c Wire",  bgMode: "tinted", harm: "classic", count: 2, l: 0.70, c: 0.16 },
    { key: "3c", label: "3c Stack", bgMode: "deep",   harm: "subtle",  count: 3, l: 0.68, c: 0.13 }
  ];
  for (var mh = 0; mh < monoHues.length; mh++) {
    var mDeg = monoHues[mh][0];
    var mName = monoHues[mh][1];
    for (var mf = 0; mf < monoFinishes.length; mf++) {
      var mFin = monoFinishes[mf];
      var mBg = mFin.bgMode === "black"
        ? "#000000"
        : (mFin.bgMode === "tinted" ? oklchToHex(0.03, 0.015, mDeg) : oklchToHex(0.06, 0.025, mDeg));
      var mC = Math.min(mFin.c, _maxSrgbChroma(mFin.l, mDeg) * 0.94);
      var mAcc = oklchToHex(mFin.l, mC, mDeg);
      pushEntry(buildVariationEntry(
        "mono-" + mName.toLowerCase() + "-" + mFin.key,
        mName + " " + mFin.label,
        "mono",
        mBg,
        mAcc,
        mAcc,
        mFin.harm,
        mFin.count
      ));
    }
  }

  // 4. Dualtone (33 crafted + 69 systematic + 3 above = 105 total)
  var duals = [
    ["wasabi-berry-2c", "Wasabi & Berry 2c", "#050804", "#9be564", "#ff4d8d", 2],
    ["cobalt-marigold-2c", "Cobalt & Marigold 2c", "#020510", "#3b82f6", "#ffb703", 2],
    ["infrared-ice-2c", "Infrared & Ice 2c", "#080205", "#ff2a5f", "#72efdd", 2],
    ["cactus-bubblegum-2c", "Cactus & Bubblegum 2c", "#040805", "#4ade80", "#ff77b7", 2],
    ["tangerine-navy-2c", "Tangerine & Navy 2c", "#030712", "#fb923c", "#60a5fa", 2],
    ["mint-espresso-2c", "Mint & Espresso 2c", "#100a07", "#5eead4", "#d97706", 2],
    ["lime-plum-2c", "Lime & Plum 2c", "#08030d", "#a3e635", "#c084fc", 2],
    ["coral-slate-2c", "Coral & Slate 2c", "#090c10", "#fb7185", "#94a3b8", 2],
    ["gold-aubergine-2c", "Gold & Aubergine 2c", "#0c0410", "#facc15", "#a855f7", 2],
    ["cyber-lagoon", "Cyber Lagoon", "#000000", "#00f5d4", "#7b2cbf", 3],
    ["vaporwave-dusk", "Vaporwave Dusk", "#07020c", "#ff70a6", "#00bbf9", 4],
    ["cotton-candy", "Cotton Candy", "#05040a", "#ff85a1", "#6ec6ff", 3],
    ["emerald-gold", "Emerald Gold", "#000000", "#38b000", "#ffb703", 2],
    ["berry-indigo", "Berry Indigo", "#04030c", "#f72585", "#4361ee", 4],
    ["miami-vice", "Miami Vice", "#000000", "#00f0ff", "#ff2a85", 2],
    ["midnight-rose", "Midnight Rose", "#080307", "#ff4d6d", "#7209b7", 5],
    ["bioluminescent", "Bioluminescent", "#01080c", "#00f5a0", "#00d9f5", 3],
    ["peach-berry", "Peach Berry", "#080406", "#ff9e64", "#c77dff", 4],
    ["ocean-amethyst", "Ocean Amethyst", "#02060d", "#4cc9f0", "#9d4edd", 5],
    ["copper-teal", "Copper Teal", "#050708", "#ff9f1c", "#2ec4b6", 2],
    ["lava-violet", "Lava Violet", "#070204", "#ff5400", "#9d4edd", 3],
    ["frost-flame", "Frost Flame", "#03050a", "#38bdf8", "#fb7185", 2],
    ["orchid-mint", "Orchid Mint", "#030706", "#e879f9", "#34d399", 3],
    ["amber-cobalt", "Amber Cobalt", "#02040a", "#fbbf24", "#3b82f6", 4],
    ["ruby-cyan", "Ruby Cyan", "#060205", "#fb7185", "#22d3ee", 2],
    ["jade-tangerine", "Jade Tangerine", "#020705", "#34d399", "#fb923c", 3],
    ["twilight-plum", "Twilight Plum", "#06030a", "#c084fc", "#f472b6", 5],
    ["prism-blue", "Prism Blue", "#000000", "#60a5fa", "#a78bfa", 4],
    ["neon-watermelon", "Neon Watermelon", "#040204", "#ff4d6d", "#4ade80", 2],
    ["astral-teal", "Astral Teal", "#02060a", "#2dd4bf", "#818cf8", 3],
    ["crimson-gold", "Crimson Gold", "#080203", "#ef4444", "#f59e0b", 4],
    ["sky-coral", "Sky Coral", "#02050a", "#38bdf8", "#f97316", 2],
    ["magenta-gold", "Magenta Gold", "#060208", "#e879f9", "#facc15", 5]
  ];
  for (var d = 0; d < duals.length; d++) {
    pushEntry(buildVariationEntry(duals[d][0], duals[d][1], "dualtone", duals[d][2], duals[d][3], duals[d][4], "dualtone", duals[d][5]));
  }

  var dualAtlasHues = [
    [5, "Scarlet"], [25, "Flame"], [42, "Honey"], [58, "Gold"], [76, "Lemon"],
    [98, "Pistachio"], [120, "Lime"], [142, "Emerald"], [162, "Jade"], [178, "Mint"],
    [194, "Cyan"], [210, "Sky"], [226, "Azure"], [242, "Cobalt"], [260, "Indigo"],
    [276, "Violet"], [292, "Amethyst"], [308, "Orchid"], [322, "Magenta"], [336, "Fuchsia"],
    [350, "Rose"], [14, "Terracotta"], [185, "Glacier"]
  ];
  var dualPairings = [
    { key: "2c", label: "2c Split", offset: 150, count: 2, harm: "dualtone", bgBlack: true },
    { key: "3c", label: "3c Dual",  offset: 115, count: 3, harm: "dualtone", bgBlack: false },
    { key: "4c", label: "4c Clash", offset: 185, count: 4, harm: "complementary", bgBlack: true }
  ];
  for (var da = 0; da < dualAtlasHues.length; da++) {
    var dHue = dualAtlasHues[da][0];
    var dLabel = dualAtlasHues[da][1];
    for (var dp = 0; dp < dualPairings.length; dp++) {
      var dPair = dualPairings[dp];
      var dBg = dPair.bgBlack ? "#000000" : oklchToHex(0.04, 0.018, dHue);
      var dAcc = oklchToHex(0.73, Math.min(0.21, _maxSrgbChroma(0.73, dHue) * 0.92), dHue);
      var dSecHue = (dHue + dPair.offset) % 360;
      var dSec = oklchToHex(0.70, Math.min(0.20, _maxSrgbChroma(0.70, dSecHue) * 0.92), dSecHue);
      pushEntry(buildVariationEntry(
        "dual-" + dLabel.toLowerCase() + "-" + dPair.key,
        dLabel + " " + dPair.label,
        "dualtone",
        dBg,
        dAcc,
        dSec,
        dPair.harm,
        dPair.count
      ));
    }
  }

  // 5. Mixed (25 crafted + 90 systematic = 115 total)
  var craftedMixed = [
    ["bauhaus-primary-4c", "Bauhaus Primary 4c", "#0a0b0e", "#e63946", "#ffb703", "tetradic", 4, ["#e63946", "#ffb703", "#3a86ff", "#f1faee"]],
    ["riso-print-4c", "Riso Print 4c", "#110f14", "#ff48b0", "#0078bf", "tetradic", 4, ["#ff48b0", "#00a95c", "#0078bf", "#ffe800"]],
    ["cyber-bazaar-5c", "Cyber Bazaar 5c", "#030208", "#9b5de5", "#00f5d4", "spectrum", 5, ["#00f5d4", "#00bbf9", "#9b5de5", "#f15bb5", "#fee440"]],
    ["citrus-soda-3c", "Citrus Soda 3c", "#080602", "#ffbd00", "#ff5400", "triadic", 3, ["#ff5400", "#ffbd00", "#8ac926"]],
    ["thermal-cam-5c", "Thermal Cam 5c", "#05010a", "#f72585", "#7209b7", "mixture", 5, ["#3a0ca3", "#7209b7", "#f72585", "#ff9e00", "#fff3b0"]],
    ["memphis-88-4c", "Memphis 88 4c", "#090810", "#ff6b6b", "#4ecdc4", "tetradic", 4, ["#ff6b6b", "#4ecdc4", "#ffe66d", "#c77dff"]],
    ["nordic-fjord-4c", "Nordic Fjord 4c", "#040910", "#60a5fa", "#2dd4bf", "analogous", 4, ["#1d4ed8", "#38bdf8", "#2dd4bf", "#e0f2fe"]],
    ["terracotta-coast-4c", "Terracotta Coast 4c", "#100805", "#fb923c", "#22d3ee", "split", 4, ["#ea580c", "#fbbf24", "#22d3ee", "#fef3c7"]],
    ["kyoto-autumn-5c", "Kyoto Autumn 5c", "#0e0605", "#f97316", "#dc2626", "analogous", 5, ["#991b1b", "#ea580c", "#f59e0b", "#84cc16", "#fef08a"]],
    ["synth-arcade-5c", "Synth Arcade 5c", "#04010c", "#ff2a85", "#00f0ff", "prism", 5, ["#7b2cbf", "#ff2a85", "#00f0ff", "#ffe600", "#ffffff"]],
    ["botanical-print-3c", "Botanical Print 3c", "#040a05", "#4ade80", "#facc15", "analogous", 3, ["#15803d", "#4ade80", "#fde047"]],
    ["oceanic-reef-4c", "Oceanic Reef 4c", "#01080d", "#06b6d4", "#fb7185", "split", 4, ["#0284c7", "#2dd4bf", "#fb7185", "#fde047"]],
    ["espresso-tonic-3c", "Espresso Tonic 3c", "#100a06", "#f59e0b", "#22d3ee", "split", 3, ["#d97706", "#fef08a", "#38bdf8"]],
    ["desert-mirage-4c", "Desert Mirage 4c", "#120906", "#fb7185", "#f59e0b", "analogous", 4, ["#be123c", "#f97316", "#fbbf24", "#a78bfa"]],
    ["prism-glass-5c", "Prism Glass 5c", "#000000", "#38bdf8", "#c084fc", "prism", 5, ["#38bdf8", "#818cf8", "#e879f9", "#fb7185", "#fde047"]],
    ["candy-pop-4c", "Candy Pop 4c", "#0a040c", "#f472b6", "#38bdf8", "tetradic", 4, ["#f472b6", "#a78bfa", "#38bdf8", "#4ade80"]],
    ["tokyo-alley-5c", "Tokyo Alley 5c", "#03040a", "#ff3b6b", "#00e5ff", "mixture", 5, ["#3b82f6", "#00e5ff", "#ff3b6b", "#ffb703", "#e2e8f0"]],
    ["alpine-dawn-3c", "Alpine Dawn 3c", "#050812", "#93c5fd", "#fda4af", "analogous", 3, ["#60a5fa", "#c4b5fd", "#fda4af"]],
    ["retro-hifi-4c", "Retro Hi-Fi 4c", "#0b0907", "#f59e0b", "#10b981", "triadic", 4, ["#ef4444", "#f59e0b", "#10b981", "#fef3c7"]],
    ["mineral-lab-5c", "Mineral Lab 5c", "#04080a", "#2dd4bf", "#a78bfa", "spectrum", 5, ["#0ea5e9", "#2dd4bf", "#a3e635", "#a78bfa", "#f472b6"]],
    ["tropical-fizz-3c", "Tropical Fizz 3c", "#040a08", "#00f5d4", "#ff9e00", "triadic", 3, ["#00f5d4", "#ff9e00", "#ff4d8d"]],
    ["subway-tile-4c", "Subway Tile 4c", "#080a0e", "#3b82f6", "#facc15", "tetradic", 4, ["#ef4444", "#facc15", "#22c55e", "#3b82f6"]],
    ["solar-flare-5c", "Solar Flare 5c", "#0a0302", "#ff6b1a", "#ffd166", "analogous", 5, ["#d90429", "#ff5400", "#ff9e00", "#ffd166", "#fff8d6"]],
    ["jazz-club-3c", "Jazz Club 3c", "#0a060e", "#c084fc", "#f59e0b", "triadic", 3, ["#9333ea", "#f59e0b", "#38bdf8"]],
    ["arcade-cabinet-4c", "Arcade Cabinet 4c", "#030208", "#00f0ff", "#ff2a85", "tetradic", 4, ["#00f0ff", "#39ff14", "#ffe600", "#ff2a85"]]
  ];
  for (var mx = 0; mx < craftedMixed.length; mx++) {
    var mxe = craftedMixed[mx];
    pushEntry(buildVariationEntry(mxe[0], mxe[1], "mixed", mxe[2], mxe[3], mxe[4], mxe[5], mxe[6], mxe[7]));
  }

  var mixedHues = [
    [10,  "Coral"],     [32,  "Apricot"],   [54,  "Amber"],     [78,  "Citrine"],
    [102, "Kiwi"],      [126, "Lime"],      [148, "Emerald"],   [168, "Jade"],
    [186, "Mint"],      [204, "Cyan"],      [222, "Cerulean"],  [240, "Azure"],
    [258, "Cobalt"],    [276, "Indigo"],    [294, "Violet"],    [312, "Orchid"],
    [330, "Magenta"],   [348, "Crimson"]
  ];
  var mixedHarmonies = [
    { key: "tri3",  label: "Triad 3c",     harm: "triadic",   offset: 120, count: 3 },
    { key: "tet4",  label: "Tetrad 4c",    harm: "tetradic",  offset: 90,  count: 4 },
    { key: "ana3",  label: "Analogous 3c", harm: "analogous", offset: 35,  count: 3 },
    { key: "spl4",  label: "Split 4c",     harm: "split",     offset: 150, count: 4 },
    { key: "spec5", label: "Spectrum 5c",  harm: "spectrum",  offset: 72,  count: 5 }
  ];
  for (var mhIdx = 0; mhIdx < mixedHues.length; mhIdx++) {
    var mxHue = mixedHues[mhIdx][0];
    var mxName = mixedHues[mhIdx][1];
    for (var mhmIdx = 0; mhmIdx < mixedHarmonies.length; mhmIdx++) {
      var mhm = mixedHarmonies[mhmIdx];
      var mxBg = (mhIdx % 3 === 0) ? "#000000" : oklchToHex(0.04, 0.016, mxHue);
      var mxAcc = oklchToHex(0.73, Math.min(0.22, _maxSrgbChroma(0.73, mxHue) * 0.92), mxHue);
      var mxSecHue = (mxHue + mhm.offset) % 360;
      var mxSec = oklchToHex(0.71, Math.min(0.21, _maxSrgbChroma(0.71, mxSecHue) * 0.92), mxSecHue);
      pushEntry(buildVariationEntry(
        "mix-" + mhm.key + "-" + mxName.toLowerCase(),
        mxName + " " + mhm.label,
        "mixed",
        mxBg,
        mxAcc,
        mxSec,
        mhm.harm,
        mhm.count
      ));
    }
  }

  // 6. Quirky (33 crafted + 72 systematic = 105 total)
  var craftedQuirky = [
    ["pickle-neon-lilac", "Pickle & Neon Lilac", "#060904", "#70b73b", "#d98cff", "quirky", 2, ["#70b73b", "#d98cff"]],
    ["gas-station-slushie", "Gas Station Slushie", "#04020a", "#00d4ff", "#ff2a85", "quirky", 3, ["#00d4ff", "#ff2a85", "#d9ff3b"]],
    ["radioactive-avocado", "Radioactive Avocado", "#060802", "#a3ff12", "#4b6b19", "quirky", 3, ["#4b6b19", "#a3ff12", "#f6e58d"]],
    ["vhs-tracking-glitch", "VHS Tracking Glitch", "#05030a", "#ff2e93", "#00f5ff", "quirky", 4, ["#00f5ff", "#ff2e93", "#ffe600", "#e2e8f0"]],
    ["disco-mustard", "Disco Mustard", "#0a0702", "#d4a017", "#ff4fd8", "quirky", 3, ["#d4a017", "#ff4fd8", "#6ef3ff"]],
    ["sour-gummy-worm", "Sour Gummy Worm", "#060208", "#39ff14", "#ff3399", "quirky", 4, ["#39ff14", "#ff3399", "#00e1ff", "#ff9900"]],
    ["brutalist-concrete-lime", "Brutalist Concrete & Lime", "#121315", "#b8ff1a", "#8c9299", "quirky", 2, ["#8c9299", "#b8ff1a"]],
    ["cursed-flamingo", "Cursed Flamingo", "#0c0409", "#ff6f91", "#845ec2", "quirky", 3, ["#ff6f91", "#845ec2", "#c4fcef"]],
    ["matcha-espresso-soda", "Matcha Espresso Soda", "#0e0a06", "#88b04b", "#c68b59", "quirky", 3, ["#88b04b", "#c68b59", "#f4ecd8"]],
    ["90s-bowling-carpet", "90s Bowling Carpet", "#070312", "#ec4899", "#06b6d4", "quirky", 5, ["#5b21b6", "#06b6d4", "#ec4899", "#facc15", "#22c55e"]],
    ["alien-swamp-fizz", "Alien Swamp Fizz", "#030a06", "#a3e635", "#c026d3", "quirky", 4, ["#10b981", "#a3e635", "#c026d3", "#e9d5ff"]],
    ["bubblegum-rust", "Bubblegum Rust", "#100605", "#ff77b7", "#c85a32", "quirky", 2, ["#ff77b7", "#c85a32"]],
    ["cyberpunk-banana", "Cyberpunk Banana", "#060602", "#ffe135", "#00f0ff", "quirky", 3, ["#ffe135", "#00f0ff", "#ff2a6d"]],
    ["laser-eggplant", "Laser Eggplant", "#080210", "#d946ef", "#5eead4", "quirky", 3, ["#6d28d9", "#d946ef", "#5eead4"]],
    ["opal-beetroot", "Opal Beetroot", "#0d0308", "#f472b6", "#67e8f9", "quirky", 4, ["#9d174d", "#f472b6", "#67e8f9", "#fef3c7"]],
    ["wasabi-watermelon", "Wasabi Watermelon", "#050904", "#fb7185", "#84cc16", "quirky", 3, ["#84cc16", "#fb7185", "#fde047"]],
    ["nuclear-tangerine", "Nuclear Tangerine", "#0b0400", "#ff5500", "#bfff00", "quirky", 2, ["#ff5500", "#bfff00"]],
    ["y2k-chrome-fizz", "Y2K Chrome Fizz", "#080b12", "#38bdf8", "#f472b6", "quirky", 4, ["#cbd5e1", "#38bdf8", "#f472b6", "#fef08a"]],
    ["electric-pickle", "Electric Pickle", "#040802", "#65a30d", "#22d3ee", "quirky", 2, ["#65a30d", "#22d3ee"]],
    ["spicy-yuzu", "Spicy Yuzu", "#0c0702", "#facc15", "#ef4444", "quirky", 3, ["#facc15", "#ef4444", "#fb923c"]],
    ["glitch-peony", "Glitch Peony", "#0a0308", "#f43f5e", "#2dd4bf", "quirky", 4, ["#f43f5e", "#fda4af", "#2dd4bf", "#a78bfa"]],
    ["disco-pickle-juice", "Disco Pickle Juice", "#050903", "#84cc16", "#f0abfc", "quirky", 3, ["#65a30d", "#bef264", "#f0abfc"]],
    ["haunted-laundromat", "Haunted Laundromat", "#04080c", "#67e8f9", "#a78bfa", "quirky", 4, ["#38bdf8", "#67e8f9", "#a78bfa", "#fdf4ff"]],
    ["vending-machine-glow", "Vending Machine Glow", "#03070a", "#00f5a0", "#ff5e6c", "quirky", 4, ["#00f5a0", "#38bdf8", "#ff5e6c", "#fde047"]],
    ["tangerine-taxicab", "Tangerine Taxicab", "#090602", "#f59e0b", "#38bdf8", "quirky", 2, ["#ff7b00", "#fde047"]],
    ["fizzy-beet-soda", "Fizzy Beet Soda", "#0e0207", "#fb7185", "#bef264", "quirky", 3, ["#be123c", "#fb7185", "#bef264"]],
    ["mossy-arcade-carpet", "Mossy Arcade Carpet", "#040905", "#4ade80", "#f472b6", "quirky", 5, ["#16a34a", "#a3e635", "#22d3ee", "#f472b6", "#facc15"]],
    ["neon-pickleball", "Neon Pickleball", "#050902", "#d9ff00", "#00e5ff", "quirky", 3, ["#d9ff00", "#00e5ff", "#ff4da6"]],
    ["retro-motel-pool", "Retro Motel Pool", "#020b0d", "#22d3ee", "#fb923c", "quirky", 4, ["#06b6d4", "#67e8f9", "#fb923c", "#fef08a"]],
    ["astro-nacho-cheese", "Astro Nacho Cheese", "#0b0601", "#ffb703", "#8b5cf6", "quirky", 3, ["#ff9500", "#ffe066", "#8b5cf6"]],
    ["seltzer-sriracha", "Seltzer & Sriracha", "#0a0404", "#ef4444", "#bae6fd", "quirky", 2, ["#ef4444", "#bae6fd"]],
    ["cosmic-tofu", "Cosmic Tofu", "#08070d", "#fef3c7", "#a855f7", "quirky", 4, ["#a855f7", "#38bdf8", "#86efac", "#fef3c7"]],
    ["pigeon-hologram", "Pigeon Hologram", "#07080c", "#94a3b8", "#34d399", "quirky", 5, ["#94a3b8", "#34d399", "#e879f9", "#38bdf8", "#f1f5f9"]]
  ];
  for (var q = 0; q < craftedQuirky.length; q++) {
    var qe = craftedQuirky[q];
    pushEntry(buildVariationEntry(qe[0], qe[1], "quirky", qe[2], qe[3], qe[4], qe[5], qe[6], qe[7]));
  }

  var quirkySeeds = [
    [8,   "Radish"],   [22,  "Papaya"],   [36,  "Cheddar"],  [50,  "Mustard"],
    [66,  "Yuzu"],     [82,  "Wasabi"],   [98,  "Pickle"],   [114, "Celery"],
    [130, "Frog"],     [148, "Algae"],    [164, "Slushie"],  [180, "Baja"],
    [196, "Fizz"],     [212, "Seltzer"],  [228, "Denim"],    [244, "Taffy"],
    [260, "Grape"],    [276, "Eggplant"], [292, "Beet"],     [308, "Bubblegum"],
    [324, "Flamingo"], [338, "Hibiscus"], [350, "Guava"],    [172, "Uranium"]
  ];
  var quirkyVariants = [
    { key: "2c", label: "Zing 2c",  jumps: [137],           count: 2 },
    { key: "3c", label: "Clash 3c", jumps: [137, 278],      count: 3 },
    { key: "4c", label: "Chaos 4c", jumps: [137, 278, 52],  count: 4 }
  ];
  for (var qs = 0; qs < quirkySeeds.length; qs++) {
    var qHue = quirkySeeds[qs][0];
    var qName = quirkySeeds[qs][1];
    for (var qv = 0; qv < quirkyVariants.length; qv++) {
      var qVar = quirkyVariants[qv];
      var qBg = (qs % 2 === 0) ? "#000000" : oklchToHex(0.05, 0.022, (qHue + 180) % 360);
      var qAcc = oklchToHex(0.75, Math.min(0.22, _maxSrgbChroma(0.75, qHue) * 0.92), qHue);
      var qAnchors = [qAcc];
      for (var qj = 0; qj < qVar.jumps.length; qj++) {
        var jHue = (qHue + qVar.jumps[qj]) % 360;
        var jL = 0.66 + (qj % 2) * 0.12;
        qAnchors.push(oklchToHex(jL, Math.min(0.21, _maxSrgbChroma(jL, jHue) * 0.92), jHue));
      }
      pushEntry(buildVariationEntry(
        "quirky-" + qName.toLowerCase() + "-" + qVar.key,
        qName + " " + qVar.label,
        "quirky",
        qBg,
        qAcc,
        qAnchors[1] || qAcc,
        "quirky",
        qVar.count,
        qAnchors
      ));
    }
  }

  // 7. Classics (23 THEME_PALETTES + 5 extra = 28 total)
  var themeKeys = Object.keys(THEME_PALETTES);
  for (var t = 0; t < themeKeys.length; t++) {
    var k = themeKeys[t];
    var tp = THEME_PALETTES[k];
    var title = k.replace(/-/g, " ").replace(/\b\w/g, function(ch) { return ch.toUpperCase(); });
    pushEntry({
      id: "theme:" + k,
      name: title,
      category: "classics",
      bg: tp.bg, dim: tp.dim, mid: tp.mid, lit: tp.lit, hover: tp.hover, crest: tp.crest,
      bgHex: tp.bg, accentHex: tp.lit, secondaryHex: tp.mid, harmony: "classic",
      colorCount: 5,
      stops: [tp.dim, tp.mid, tp.lit, tp.hover, tp.crest]
    });
  }
  var extraClassics = [
    ["solarized-dark", "Solarized Dark", "#002b36", "#2aa198", "#268bd2"],
    ["dracula-oled", "Dracula OLED", "#09080e", "#bd93f9", "#ff79c6"],
    ["monokai-pro", "Monokai Pro", "#12110e", "#ffd866", "#ff6188"],
    ["ayu-mirage", "Ayu Mirage", "#0e131a", "#ffcc66", "#5ccfe6"],
    ["onedark-pro", "One Dark Pro", "#0c0f14", "#61afef", "#c678dd"]
  ];
  for (var ec = 0; ec < extraClassics.length; ec++) {
    pushEntry(buildVariationEntry(extraClassics[ec][0], extraClassics[ec][1], "classics", extraClassics[ec][2], extraClassics[ec][3], extraClassics[ec][4], "dualtone", 5));
  }

  // 8. Pastel (27 total)
  var pastels = [
    ["soft-lavender", "Soft Lavender", "#0d0b14", "#d8b4fe", "#a78bfa", "subtle", 5],
    ["pastel-mint", "Pastel Mint", "#081210", "#a7f3d0", "#6ee7b7", "subtle", 5],
    ["warm-peach", "Warm Peach", "#120c09", "#fed7aa", "#fdba74", "subtle", 5],
    ["sky-mist", "Sky Mist", "#091016", "#bae6fd", "#7dd3fc", "subtle", 5],
    ["lilac-cream", "Lilac Cream", "#f4effa", "#7c3aed", "#a78bfa", "classic", 5],
    ["rose-quartz", "Rose Quartz", "#fbf0f3", "#db2777", "#f472b6", "classic", 5],
    ["sage-mist", "Sage Mist", "#eef5f0", "#15803d", "#4ade80", "classic", 5],
    ["buttercream", "Buttercream", "#faf6eb", "#b45309", "#f59e0b", "classic", 5],
    ["periwinkle-day", "Periwinkle Day", "#eef2ff", "#4338ca", "#818cf8", "classic", 4],
    ["coral-blush", "Coral Blush", "#fff1f2", "#e11d48", "#fb7185", "classic", 4],
    ["seafoam-day", "Seafoam Day", "#ecfdf5", "#047857", "#34d399", "classic", 4],
    ["arctic-paper", "Arctic Paper", "#f1f5f9", "#0284c7", "#38bdf8", "classic", 4],
    ["matcha-milk", "Matcha Milk", "#f2f6ec", "#3f6212", "#84cc16", "classic", 3],
    ["cherry-blossom", "Cherry Blossom", "#fdf2f8", "#be185d", "#f472b6", "classic", 3],
    ["honey-oat", "Honey Oat", "#fef9ee", "#c2410c", "#fb923c", "classic", 3],
    ["powder-blue", "Powder Blue", "#eff6ff", "#1d4ed8", "#60a5fa", "classic", 3],
    ["dusty-plum", "Dusty Plum", "#140e16", "#f0abfc", "#c084fc", "subtle", 4],
    ["sand-dune", "Sand Dune", "#14100b", "#fde68a", "#d97706", "subtle", 4],
    ["cloud-silver", "Cloud Silver", "#f3f4f6", "#374151", "#6b7280", "classic", 3],
    ["daylight-cobalt", "Daylight Cobalt", "#eef6ff", "#1e40af", "#3b82f6", "classic", 5],
    ["porcelain-teal", "Porcelain Teal", "#f0fdfa", "#0f766e", "#14b8a6", "classic", 5],
    ["cream-amber", "Cream Amber", "#fffbeb", "#b45309", "#d97706", "classic", 4],
    ["mint-paper", "Mint Paper", "#ecfeff", "#0e7490", "#06b6d4", "classic", 4],
    ["lavender-fog", "Lavender Fog", "#f5f3ff", "#6d28d9", "#8b5cf6", "classic", 5],
    ["matcha-cream", "Matcha Cream", "#f1f7ed", "#4d7c0f", "#a3e635", "classic", 3],
    ["peach-milkshake", "Peach Milkshake", "#fff4ec", "#ea580c", "#fdba74", "classic", 4],
    ["blueberry-yogurt", "Blueberry Yogurt", "#f2f0ff", "#5b21b6", "#c4b5fd", "classic", 5]
  ];
  for (var s = 0; s < pastels.length; s++) {
    pushEntry(buildVariationEntry(pastels[s][0], pastels[s][1], "pastel", pastels[s][2], pastels[s][3], pastels[s][4], pastels[s][5], pastels[s][6]));
  }

  return list;
}

var ALL_COLOR_VARIATIONS = buildAllVariations();

function presetById(id) {
  var needle = String(id || "").trim().toLowerCase();
  for (var i = 0; i < ALL_COLOR_VARIATIONS.length; i++) {
    if (ALL_COLOR_VARIATIONS[i].id.toLowerCase() === needle) return ALL_COLOR_VARIATIONS[i];
  }
  return null;
}

function sanitizeVariantSlug(name) {
  var raw = String(name || "").trim().toLowerCase();
  var cleaned = raw.replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
  if (!cleaned) cleaned = "variant";
  return cleaned.slice(0, 40);
}

function safeWordmarkText(text) {
  var s = String(text || "").toUpperCase().replace(/[^A-Z0-9\-_.:/+!?*# ]+/g, "").replace(/\s+/g, " ").trim();
  if (s.length > 24) s = s.slice(0, 24).trim();
  return s || "OMARCHY";
}

function safePlainText(text, maxLen) {
  var limit = maxLen || 64;
  var s = String(text || "")
    .replace(/[\r\n\t]+/g, " ")
    .replace(/[<>]/g, "")
    .trim();
  if (s.length > limit) s = s.slice(0, limit);
  return s;
}

function buildSinLut() {
  var lut = new Float32Array(SIN_LUT_SIZE);
  for (var i = 0; i < SIN_LUT_SIZE; i++) {
    lut[i] = 0.5 + 0.5 * Math.sin((i / SIN_LUT_SIZE) * Math.PI * 2);
  }
  return lut;
}

function buildValueNoise(seed) {
  var size = VALUE_SIZE;
  var n = seed >>> 0;
  function rand() {
    n = (n * 1664525 + 1013904223) >>> 0;
    return n / 4294967296;
  }

  var arr = new Float32Array(size * size);
  for (var i = 0; i < arr.length; i++) arr[i] = rand();

  for (var pass = 0; pass < 2; pass++) {
    var next = new Float32Array(size * size);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        var sum = 0;
        for (var dy = -1; dy <= 1; dy++) {
          var ny = (y + dy + size) % size;
          var rowOffset = ny * size;
          for (var dx = -1; dx <= 1; dx++) {
            var nx = (x + dx + size) % size;
            sum += arr[rowOffset + nx];
          }
        }
        next[y * size + x] = sum / 9;
      }
    }
    arr = next;
  }

  var minVal = Infinity;
  var maxVal = -Infinity;
  for (var k = 0; k < arr.length; k++) {
    if (arr[k] < minVal) minVal = arr[k];
    if (arr[k] > maxVal) maxVal = arr[k];
  }
  var span = maxVal - minVal || 1;
  for (var m = 0; m < arr.length; m++) {
    arr[m] = (arr[m] - minVal) / span;
  }
  return arr;
}

function buildHashNoise(seed) {
  var n = seed >>> 0;
  var arr = new Float32Array(4096);
  for (var i = 0; i < arr.length; i++) {
    n = (n * 1664525 + 1013904223) >>> 0;
    arr[i] = n / 4294967296;
  }
  return arr;
}

function sampleValueNoise(grid, x, y) {
  var ix = Math.floor(x);
  var iy = Math.floor(y);
  var fx = x - ix;
  var fy = y - iy;
  var cx0 = ix & 127;
  var cy0 = iy & 127;
  var cx1 = (cx0 + 1) & 127;
  var cy1 = (cy0 + 1) & 127;
  var sx = fx * fx * (3 - 2 * fx);
  var sy = fy * fy * (3 - 2 * fy);
  var r0 = cy0 << 7;
  var r1 = cy1 << 7;
  var v00 = grid[r0 + cx0];
  var v10 = grid[r0 + cx1];
  var v01 = grid[r1 + cx0];
  var v11 = grid[r1 + cx1];
  return (v00 + (v10 - v00) * sx) * (1 - sy) + (v01 + (v11 - v01) * sx) * sy;
}

function buildWordmarkMask() {
  var mask = new Uint8Array(WORDMARK_WIDTH * WORDMARK_HEIGHT);
  for (var r = 0; r < WORDMARK_HEIGHT; r++) {
    var row = WORDMARK_ROWS[r];
    for (var c = 0; c < WORDMARK_WIDTH; c++) {
      mask[r * WORDMARK_WIDTH + c] = row.charAt(c) === "1" ? 1 : 0;
    }
  }
  return mask;
}

function buildWordmarkRowRoles() {
  var map = { bg: 0, dim: 1, mid: 2, lit: 3, hover: 4, crest: 5 };
  var roles = new Uint8Array(WORDMARK_HEIGHT);
  for (var r = 0; r < WORDMARK_HEIGHT; r++) {
    var idx = Math.floor((r / WORDMARK_HEIGHT) * WORDMARK_PALETTE_ROWS.length);
    roles[r] = map[WORDMARK_PALETTE_ROWS[idx]] || 3;
  }
  return roles;
}

function buildWordmarkPixels(hashNoise) {
  return buildWordmarkData("OMARCHY", hashNoise).pixels;
}

function buildWordmarkData(rawText, hashNoise) {
  var text = safeWordmarkText(rawText);
  if (text === "OMARCHY") {
    var defMask = buildWordmarkMask();
    var defRoles = buildWordmarkRowRoles();
    var defPixels = [];
    for (var r = 0; r < WORDMARK_HEIGHT; r++) {
      var rowStr = WORDMARK_ROWS[r];
      var role = defRoles[r];
      for (var c = 0; c < WORDMARK_WIDTH; c++) {
        if (rowStr.charAt(c) === "1") {
          var hv = hashNoise ? hashNoise[(r * 97 + c * 31) & 4095] : 0.5;
          defPixels.push({ col: c, row: r, role: role, rowNorm: 1 - r / Math.max(1, WORDMARK_HEIGHT - 1), colNorm: c / Math.max(1, WORDMARK_WIDTH - 1), hash: hv });
        }
      }
    }
    return {
      text: "OMARCHY",
      width: WORDMARK_WIDTH,
      height: WORDMARK_HEIGHT,
      mask: defMask,
      pixels: defPixels
    };
  }

  var glyphs = [];
  var totalW = 0;
  for (var i = 0; i < text.length; i++) {
    var ch = text.charAt(i);
    var g = PIXEL_FONT[ch] || PIXEL_FONT[" "];
    if (i > 0) totalW += 2;
    glyphs.push({ glyph: g, x: totalW, w: g[0].length });
    totalW += g[0].length;
  }
  var wmW = Math.max(1, totalW);
  var wmH = PIXEL_FONT_H;
  var mask = new Uint8Array(wmW * wmH);
  var pixels = [];

  for (var gi = 0; gi < glyphs.length; gi++) {
    var item = glyphs[gi];
    var gRows = item.glyph;
    var gx = item.x;
    for (var gr = 0; gr < wmH; gr++) {
      var gRow = gRows[gr];
      var rNorm = 1 - gr / Math.max(1, wmH - 1);
      // Map vertical position to 5-level baseline role (5 at top crest -> 1 at bottom dim)
      var baseRole = gr < 2 ? 5 : (gr < 4 ? 4 : (gr < 7 ? 3 : (gr < 9 ? 2 : 1)));
      for (var gc = 0; gc < item.w; gc++) {
        if (gRow.charAt(gc) === "1") {
          var col = gx + gc;
          mask[gr * wmW + col] = 1;
          var hVal = hashNoise ? hashNoise[(gr * 97 + col * 31) & 4095] : 0.5;
          pixels.push({
            col: col,
            row: gr,
            role: baseRole,
            rowNorm: rNorm,
            colNorm: col / Math.max(1, wmW - 1),
            hash: hVal
          });
        }
      }
    }
  }

  return {
    text: text,
    width: wmW,
    height: wmH,
    mask: mask,
    pixels: pixels
  };
}

function buildRippleBitmap() {
  var mask = new Uint8Array(RIPPLE_SIZE * RIPPLE_SIZE);
  for (var r = 0; r < RIPPLE_SIZE; r++) {
    var row = RIPPLE_RING[r];
    for (var c = 0; c < RIPPLE_SIZE; c++) {
      mask[r * RIPPLE_SIZE + c] = row.charAt(c) === "1" ? 1 : 0;
    }
  }
  return mask;
}

function randInRange(minVal, maxVal) {
  return minVal + Math.random() * (maxVal - minVal);
}
