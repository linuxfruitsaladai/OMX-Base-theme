.pragma library

// Ported from OMX-LockScreen-LFS / https://omarchy.org/ (HeroPixelField + wordmark-bitmap),
// tuned for minimal RAM, CPU, and GPU usage as a desktop wallpaper and extended
// with the OMX-Base Color & Wallpaper Studio (400+ variations, 5-240 color sets,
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
  "complementary", "split", "triadic", "tetradic", "analogous", "spectrum"
];
var COLOR_COUNT_MIN = 5;
var COLOR_COUNT_MAX = 240;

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
  { file: "7-omx-base-amber-pixelfield.png",      name: "LED Amber",      presetId: "amber",      showWordmark: true },
  { file: "8-omx-base-crimson-pixelfield.png",    name: "Crimson Pulse",  presetId: "crimson",    showWordmark: true },
  { file: "9-omx-base-monochrome-pixelfield.png", name: "OLED Silver",    presetId: "monochrome", showWordmark: true }
];

var BASE_SWATCHES = [
  "#000000", "#05070d", "#0a0c12", "#0d0914", "#08100e", "#120c0c", "#121212", "#e8e8e8"
];

var ACCENT_SWATCHES = [
  "#7aa2f7", "#0db9d7", "#3ce7ff", "#bb9af7", "#f056f5", "#f7768e",
  "#ff4d6d", "#ff9e64", "#e0af68", "#9ece6a", "#2de2b8", "#dce4ff"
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

// Uniform strategy table for all 12 harmony modes (no per-mode copy-pasted branches)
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
  prism:         { dimT: 0.45, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: null,                sweepDeg: 240, chromaFloor: 0.15, multiHueMix: true  },
  spectrum:      { dimT: 0.45, midT: 0.50, hoverT: 0.25, crestT: 0.55, useSec: true,  hueOffsets: null,                sweepDeg: 360, chromaFloor: 0.16, multiHueMix: true  }
};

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
  var N = clampColorCount(count);
  var mode = HARMONY_STRATEGIES[harmony] ? harmony : "classic";
  var strategy = HARMONY_STRATEGIES[mode];

  if (Array.isArray(customAnchors) && customAnchors.length >= 3) {
    var customRgb = [];
    for (var ci = 0; ci < customAnchors.length; ci++) {
      customRgb.push(parseHexRgb(normalizeHex(customAnchors[ci], "#7aa2f7")));
    }
    return _interpolateWaypoints(customRgb, N, true);
  }

  if (strategy.sweepDeg > 0) {
    var accLch = rgbToOklch(accentRgb);
    var spanDeg = mode === "spectrum"
      ? 360
      : Math.max(240, Math.min(340, 240 + (N - 5) * 0.42));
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
    return _interpolateWaypoints(waypoints, N, true);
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
  var count = clampColorCount(colorCount || 5);
  var harmony = (opts.harmony && opts.harmony !== "random" && HARMONY_MODES.indexOf(opts.harmony) !== -1)
    ? opts.harmony
    : HARMONY_MODES[Math.floor(Math.random() * HARMONY_MODES.length)];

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

  var spec = generatePaletteFromColors(bgHex, accentHex, secondaryHex, harmony, count);
  spec.contrast = wcagContrastRatio(bgHex, spec.lit);
  spec.oklchLabel = perceptualColorName(accentHex);
  return spec;
}

function generateRandomMixtureSpec(colorCount, options) {
  var opts = options && typeof options === "object" ? options : {};
  return generateRandomSpectrumSpec(colorCount, {
    harmony: opts.harmony || "random",
    bgMode: opts.bgMode,
    lockBgHex: opts.lockBgHex,
    lockAccentHex: opts.lockAccentHex,
    lockSecondaryHex: opts.lockSecondaryHex
  });
}

function generateRandomChooserBatch(batchSize, colorCount, options) {
  var n = clamp(Math.round(Number(batchSize) || 12), 1, 48);
  var count = clampColorCount(colorCount || 5);
  var opts = options && typeof options === "object" ? options : {};
  var batch = [];
  var baseHue = Math.random() * 360;
  var usedNames = {};
  var stamp = Date.now().toString(36);

  for (var i = 0; i < n; i++) {
    var hueHint = (baseHue + i * (360 / n)) % 360;
    var spec = generateRandomSpectrumSpec(count, {
      harmony: opts.harmony || "random",
      bgMode: opts.bgMode || "any",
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

    var cat = (spec.harmony === "spectrum" || spec.harmony === "complementary" || spec.harmony === "split"
      || spec.harmony === "triadic" || spec.harmony === "tetradic" || spec.harmony === "analogous")
      ? "spectrum"
      : (spec.harmony === "prism" ? "prism" : (spec.harmony === "dualtone" || spec.harmony === "mixture" ? "dualtone" : "neon"));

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
  var count = clampColorCount(colorCount);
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
    customAnchors: Array.isArray(customAnchors) ? customAnchors.slice(0, 6) : null,
    stops: stops
  };
}

function buildPaletteObject(spec, errorColor) {
  var bg = parseHexRgb(spec.bg || spec.bgHex || "#000000");
  var bgHexNorm = rgbToHex(bg);
  var count = clampColorCount(spec.colorCount || (Array.isArray(spec.stops) ? spec.stops.length : 5));
  var stopsHex = null;

  if (Array.isArray(spec.stops) && spec.stops.length >= 5) {
    stopsHex = [];
    for (var si = 0; si < spec.stops.length && si < COLOR_COUNT_MAX; si++) {
      stopsHex.push(normalizeHex(spec.stops[si], "#7aa2f7"));
    }
    count = stopsHex.length;
  } else if (spec.bg && spec.dim && spec.mid && spec.lit && spec.hover && spec.crest && count === 5 && spec.harmony !== "prism" && spec.harmony !== "spectrum" && spec.harmony !== "triadic" && spec.harmony !== "tetradic" && spec.harmony !== "analogous" && spec.harmony !== "complementary" && spec.harmony !== "split") {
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
      spec.harmony || "classic",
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
      harmony: spec.harmony || "classic",
      colorCount: stopsHex.length,
      customAnchors: Array.isArray(spec.customAnchors) ? spec.customAnchors.slice(0, 6) : null,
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

function buildVariationEntry(id, name, category, bgHex, accentHex, secondaryHex, harmony, colorCount) {
  var spec = generatePaletteFromColors(bgHex, accentHex, secondaryHex || accentHex, harmony || "classic", colorCount || 5);
  spec.id = id;
  spec.name = name;
  spec.category = category;
  return spec;
}

var VARIATION_CATEGORIES = ["all", "neon", "dualtone", "prism", "spectrum", "atmospheric", "classics", "pastel"];

function buildAllVariations() {
  var list = [];
  var seen = {};
  function pushEntry(entry) {
    if (!entry || !entry.id || seen[entry.id]) return;
    seen[entry.id] = true;
    list.push(entry);
  }

  for (var i = 0; i < OMX_COLOR_PRESETS.length; i++) {
    var p = OMX_COLOR_PRESETS[i];
    pushEntry({
      id: p.id,
      name: p.name,
      category: p.harmony === "dualtone" ? "dualtone" : "neon",
      bg: p.bg, dim: p.dim, mid: p.mid, lit: p.lit, hover: p.hover, crest: p.crest,
      bgHex: p.bgHex, accentHex: p.accentHex, secondaryHex: p.secondaryHex, harmony: p.harmony,
      colorCount: 5
    });
  }

  var neons = [
    ["laser-lime", "Laser Lime", "#000000", "#a6ff00"],
    ["hyper-pink", "Hyper Pink", "#000000", "#ff2a85"],
    ["plasma-orange", "Plasma Orange", "#000000", "#ff6b1a"],
    ["ultraviolet", "Ultraviolet", "#000000", "#9d4edd"],
    ["deep-aqua", "Deep Aqua", "#000000", "#00e5ff"],
    ["acid-yellow", "Acid Yellow", "#000000", "#ffe600"],
    ["electric-indigo", "Electric Indigo", "#000000", "#5e60ce"],
    ["scarlet-spark", "Scarlet Spark", "#000000", "#ff334b"],
    ["ice-sapphire", "Ice Sapphire", "#000000", "#38b6ff"],
    ["glacier-teal", "Glacier Teal", "#000000", "#14f1d9"],
    ["toxic-chartreuse", "Toxic Chartreuse", "#000000", "#70ff00"],
    ["magenta-flare", "Magenta Flare", "#000000", "#ff3df0"],
    ["solar-gold", "Solar Gold", "#000000", "#ffb703"],
    ["ion-cobalt", "Ion Cobalt", "#000000", "#2979ff"],
    ["neon-coral", "Neon Coral", "#000000", "#ff5e6c"],
    ["mint-pulse", "Mint Pulse", "#000000", "#00f5a0"],
    ["orchid-glow", "Orchid Glow", "#000000", "#d946ef"],
    ["cerulean-ray", "Cerulean Ray", "#000000", "#0ea5e9"],
    ["ruby-laser", "Ruby Laser", "#000000", "#f43f5e"],
    ["amber-spark", "Amber Spark", "#000000", "#f59e0b"],
    ["lime-volt", "Lime Volt", "#000000", "#84cc16"],
    ["cyan-laser", "Cyan Laser", "#000000", "#06b6d4"]
  ];
  for (var n = 0; n < neons.length; n++) {
    pushEntry(buildVariationEntry(neons[n][0], neons[n][1], "neon", neons[n][2], neons[n][3], neons[n][3], "neon", 5));
  }

  var duals = [
    ["cyber-lagoon", "Cyber Lagoon", "#000000", "#00f5d4", "#7b2cbf"],
    ["vaporwave-dusk", "Vaporwave Dusk", "#07020c", "#ff70a6", "#00bbf9"],
    ["cotton-candy", "Cotton Candy", "#05040a", "#ff85a1", "#6ec6ff"],
    ["emerald-gold", "Emerald Gold", "#000000", "#38b000", "#ffb703"],
    ["berry-indigo", "Berry Indigo", "#04030c", "#f72585", "#4361ee"],
    ["miami-vice", "Miami Vice", "#000000", "#00f0ff", "#ff2a85"],
    ["midnight-rose", "Midnight Rose", "#080307", "#ff4d6d", "#7209b7"],
    ["bioluminescent", "Bioluminescent", "#01080c", "#00f5a0", "#00d9f5"],
    ["peach-berry", "Peach Berry", "#080406", "#ff9e64", "#c77dff"],
    ["ocean-amethyst", "Ocean Amethyst", "#02060d", "#4cc9f0", "#9d4edd"],
    ["copper-teal", "Copper Teal", "#050708", "#ff9f1c", "#2ec4b6"],
    ["lava-violet", "Lava Violet", "#070204", "#ff5400", "#9d4edd"],
    ["frost-flame", "Frost Flame", "#03050a", "#38bdf8", "#fb7185"],
    ["orchid-mint", "Orchid Mint", "#030706", "#e879f9", "#34d399"],
    ["amber-cobalt", "Amber Cobalt", "#02040a", "#fbbf24", "#3b82f6"],
    ["ruby-cyan", "Ruby Cyan", "#060205", "#fb7185", "#22d3ee"],
    ["jade-tangerine", "Jade Tangerine", "#020705", "#34d399", "#fb923c"],
    ["twilight-plum", "Twilight Plum", "#06030a", "#c084fc", "#f472b6"],
    ["prism-blue", "Prism Blue", "#000000", "#60a5fa", "#a78bfa"],
    ["neon-watermelon", "Neon Watermelon", "#040204", "#ff4d6d", "#4ade80"],
    ["astral-teal", "Astral Teal", "#02060a", "#2dd4bf", "#818cf8"],
    ["crimson-gold", "Crimson Gold", "#080203", "#ef4444", "#f59e0b"],
    ["sky-coral", "Sky Coral", "#02050a", "#38bdf8", "#f97316"],
    ["magenta-gold", "Magenta Gold", "#060208", "#e879f9", "#facc15"]
  ];
  for (var d = 0; d < duals.length; d++) {
    pushEntry(buildVariationEntry(duals[d][0], duals[d][1], "dualtone", duals[d][2], duals[d][3], duals[d][4], "dualtone", 5));
  }

  var atmos = [
    ["midnight-navy", "Midnight Navy", "#040814", "#6b93ff", "#1e3a8a"],
    ["abyssal-violet", "Abyssal Violet", "#0a0414", "#b794f4", "#553c9a"],
    ["deep-forest", "Deep Forest", "#040c08", "#68d391", "#276749"],
    ["obsidian-ember", "Obsidian Ember", "#0c0604", "#f6ad55", "#9c4221"],
    ["smoked-sapphire", "Smoked Sapphire", "#070b14", "#63b3ed", "#2b6cb0"],
    ["charcoal-rose", "Charcoal Rose", "#10080c", "#f687b3", "#97266d"],
    ["velvet-plum", "Velvet Plum", "#0d0610", "#d53f8c", "#702459"],
    ["pine-shadow", "Pine Shadow", "#06100d", "#4fd1c5", "#234e52"],
    ["bronze-dusk", "Bronze Dusk", "#0e0a06", "#d69e2e", "#744210"],
    ["slate-cyan", "Slate Cyan", "#080f14", "#76e4f7", "#0987a0"],
    ["graphite-mint", "Graphite Mint", "#0a0e0d", "#81e6d9", "#2c7a7b"],
    ["storm-indigo", "Storm Indigo", "#080914", "#a3bffa", "#4c51bf"],
    ["espresso-gold", "Espresso Gold", "#100b07", "#ecc94b", "#975a16"],
    ["blood-moon", "Blood Moon", "#0e0305", "#fc8181", "#9b2c2c"],
    ["deep-sea", "Deep Sea", "#030b12", "#38bdf8", "#0369a1"],
    ["nordic-dusk", "Nordic Dusk", "#0c1118", "#93c5fd", "#475569"],
    ["mossy-stone", "Mossy Stone", "#0b0e09", "#a3e635", "#4d7c0f"],
    ["wine-velvet", "Wine Velvet", "#12060b", "#fda4af", "#9f1239"],
    ["void-tungsten", "Void Tungsten", "#0b0a09", "#cbd5e1", "#64748b"],
    ["ink-cobalt", "Ink Cobalt", "#050914", "#7dd3fc", "#1d4ed8"],
    ["dark-olive", "Dark Olive", "#0b0d06", "#bef264", "#3f6212"],
    ["nocturne-teal", "Nocturne Teal", "#050d0e", "#5eead4", "#0f766e"],
    ["shadow-coral", "Shadow Coral", "#110808", "#fdba74", "#c2410c"],
    ["carbon-steel", "Carbon Steel", "#0c0e12", "#94a3b8", "#475569"]
  ];
  for (var a = 0; a < atmos.length; a++) {
    pushEntry(buildVariationEntry(atmos[a][0], atmos[a][1], "atmospheric", atmos[a][2], atmos[a][3], atmos[a][4], "classic", 5));
  }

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
      colorCount: 5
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

  var pastels = [
    ["soft-lavender", "Soft Lavender", "#0d0b14", "#d8b4fe", "#a78bfa", "subtle"],
    ["pastel-mint", "Pastel Mint", "#081210", "#a7f3d0", "#6ee7b7", "subtle"],
    ["warm-peach", "Warm Peach", "#120c09", "#fed7aa", "#fdba74", "subtle"],
    ["sky-mist", "Sky Mist", "#091016", "#bae6fd", "#7dd3fc", "subtle"],
    ["lilac-cream", "Lilac Cream", "#f4effa", "#7c3aed", "#a78bfa", "classic"],
    ["rose-quartz", "Rose Quartz", "#fbf0f3", "#db2777", "#f472b6", "classic"],
    ["sage-mist", "Sage Mist", "#eef5f0", "#15803d", "#4ade80", "classic"],
    ["buttercream", "Buttercream", "#faf6eb", "#b45309", "#f59e0b", "classic"],
    ["periwinkle-day", "Periwinkle Day", "#eef2ff", "#4338ca", "#818cf8", "classic"],
    ["coral-blush", "Coral Blush", "#fff1f2", "#e11d48", "#fb7185", "classic"],
    ["seafoam-day", "Seafoam Day", "#ecfdf5", "#047857", "#34d399", "classic"],
    ["arctic-paper", "Arctic Paper", "#f1f5f9", "#0284c7", "#38bdf8", "classic"],
    ["matcha-milk", "Matcha Milk", "#f2f6ec", "#3f6212", "#84cc16", "classic"],
    ["cherry-blossom", "Cherry Blossom", "#fdf2f8", "#be185d", "#f472b6", "classic"],
    ["honey-oat", "Honey Oat", "#fef9ee", "#c2410c", "#fb923c", "classic"],
    ["powder-blue", "Powder Blue", "#eff6ff", "#1d4ed8", "#60a5fa", "classic"],
    ["dusty-plum", "Dusty Plum", "#140e16", "#f0abfc", "#c084fc", "subtle"],
    ["sand-dune", "Sand Dune", "#14100b", "#fde68a", "#d97706", "subtle"],
    ["cloud-silver", "Cloud Silver", "#f3f4f6", "#374151", "#6b7280", "classic"],
    ["daylight-cobalt", "Daylight Cobalt", "#eef6ff", "#1e40af", "#3b82f6", "classic"],
    ["porcelain-teal", "Porcelain Teal", "#f0fdfa", "#0f766e", "#14b8a6", "classic"],
    ["cream-amber", "Cream Amber", "#fffbeb", "#b45309", "#d97706", "classic"],
    ["mint-paper", "Mint Paper", "#ecfeff", "#0e7490", "#06b6d4", "classic"],
    ["lavender-fog", "Lavender Fog", "#f5f3ff", "#6d28d9", "#8b5cf6", "classic"]
  ];
  for (var s = 0; s < pastels.length; s++) {
    pushEntry(buildVariationEntry(pastels[s][0], pastels[s][1], "pastel", pastels[s][2], pastels[s][3], pastels[s][4], pastels[s][5], 5));
  }

  // Prism & Multi-Color Spectrum presets (16 to 100 color sets)
  var prismSeeds = [
    ["prism-aurora", "Prism Aurora 32", "#000000", 175, 92, 60, 32],
    ["prism-rainbow", "Prism Spectrum 100", "#000000", 0, 94, 62, 100],
    ["prism-synth", "Prism Synthwave 48", "#05020a", 295, 95, 64, 48],
    ["prism-sunset", "Prism Sunset 24", "#080305", 12, 92, 62, 24],
    ["prism-oceanic", "Prism Oceanic 36", "#01070d", 195, 90, 58, 36],
    ["prism-nebula", "Prism Nebula 64", "#04020b", 258, 92, 64, 64],
    ["prism-botanical", "Prism Botanical 28", "#020804", 118, 86, 56, 28],
    ["prism-cyber", "Prism Cyber 80", "#000000", 160, 96, 60, 80],
    ["prism-solar", "Prism Solar 40", "#070400", 38, 94, 60, 40],
    ["prism-candy", "Prism Candy 50", "#06040a", 325, 90, 68, 50],
    ["prism-frost", "Prism Frost 20", "#02060c", 205, 88, 66, 20],
    ["prism-daylight", "Prism Daylight 32", "#f2f4f8", 215, 85, 50, 32]
  ];
  for (var pr = 0; pr < prismSeeds.length; pr++) {
    var ps = prismSeeds[pr];
    var pAcc = hslToHex(ps[3], ps[4], ps[5]);
    var pSec = hslToHex((ps[3] + 110) % 360, ps[4], ps[5]);
    pushEntry(buildVariationEntry(ps[0], ps[1], "prism", ps[2], pAcc, pSec, "prism", ps[6]));
  }

  // Systematic 36-Hue x 5-Finish Color Atlas (180 distinct named variations -> 328+ total)
  var hueNames = [
    [0, "Ruby"], [10, "Vermilion"], [20, "Tangerine"], [30, "Amber"], [40, "Marigold"], [50, "Gold"],
    [60, "Citrine"], [70, "Chartreuse"], [80, "Lime"], [95, "Pistachio"], [110, "Clover"], [125, "Emerald"],
    [140, "Jade"], [155, "Mint"], [170, "Seafoam"], [180, "Cyan"], [190, "Cerulean"], [200, "Sky"],
    [210, "Azure"], [220, "Cobalt"], [230, "Sapphire"], [242, "Indigo"], [255, "Iris"], [268, "Violet"],
    [280, "Amethyst"], [292, "Orchid"], [305, "Magenta"], [318, "Fuchsia"], [330, "Rose"], [342, "Crimson"],
    [350, "Carmine"], [15, "Copper"], [45, "Honey"], [165, "Turquoise"], [225, "Royal"], [275, "Plum"]
  ];
  var finishes = [
    { key: "oled",   label: "OLED",     cat: "neon",        bgMode: "black",  sat: 92, light: 64, harm: "neon" },
    { key: "glow",   label: "Glow",     cat: "neon",        bgMode: "tinted", sat: 88, light: 68, harm: "classic" },
    { key: "dual",   label: "Dual",     cat: "dualtone",    bgMode: "black",  sat: 90, light: 64, harm: "dualtone" },
    { key: "dusk",   label: "Dusk",     cat: "atmospheric", bgMode: "deep",   sat: 64, light: 62, harm: "subtle" },
    { key: "pastel", label: "Silk",     cat: "pastel",      bgMode: "light",  sat: 76, light: 48, harm: "classic" }
  ];
  for (var hi = 0; hi < hueNames.length; hi++) {
    var hDeg = hueNames[hi][0];
    var hLabel = hueNames[hi][1];
    for (var fi = 0; fi < finishes.length; fi++) {
      var fin = finishes[fi];
      var pid = "atlas-" + hLabel.toLowerCase() + "-" + fin.key;
      var pname = hLabel + " " + fin.label;
      var bgHex = "#000000";
      if (fin.bgMode === "tinted") bgHex = hslToHex(hDeg, 45, 3);
      else if (fin.bgMode === "deep") bgHex = hslToHex(hDeg, 38, 6);
      else if (fin.bgMode === "light") bgHex = hslToHex(hDeg, 35, 95);
      var accHex = hslToHex(hDeg, fin.sat, fin.light);
      var secHue = (hDeg + (fin.harm === "dualtone" ? 55 : 25)) % 360;
      var secHex = hslToHex(secHue, fin.sat, 58);
      pushEntry(buildVariationEntry(pid, pname, fin.cat, bgHex, accHex, secHex, fin.harm, 5));
    }
  }

  // Perceptual OKLCH Harmonies & High-Density Spectrum Presets (up to 240 stops -> 400+ total)
  var spectrumDensitySeeds = [
    ["spectrum-full-240",   "240-Stop Full Spectrum",   "#000000", 264, 0.72, 0.22, "spectrum", 240],
    ["spectrum-oled-200",   "200-Stop OLED Prism",      "#000000", 195, 0.74, 0.20, "spectrum", 200],
    ["spectrum-aurora-160", "160-Stop Northern Aurora", "#02060c", 168, 0.75, 0.21, "spectrum", 160],
    ["spectrum-synth-128",  "128-Stop Synth Continuum", "#06020b", 318, 0.70, 0.25, "spectrum", 128],
    ["spectrum-solar-96",   "96-Stop Solar Flare",      "#090402", 48,  0.74, 0.20, "spectrum", 96],
    ["spectrum-marine-80",  "80-Stop Abyssal Reef",     "#01080e", 215, 0.70, 0.20, "spectrum", 80],
    ["spectrum-floral-64",  "64-Stop Luminous Bloom",   "#070308", 344, 0.72, 0.21, "spectrum", 64],
    ["spectrum-day-240",    "240-Stop Daylight Prism",  "#f3f5f8", 240, 0.48, 0.18, "spectrum", 240],
    ["spectrum-cyber-180",  "180-Stop Cyber Continuum", "#000000", 142, 0.76, 0.23, "spectrum", 180],
    ["spectrum-amber-120",  "120-Stop Ember Arc",       "#080402", 62,  0.73, 0.20, "spectrum", 120],
    ["spectrum-cobalt-72",  "72-Stop Ion Cascade",      "#02040b", 256, 0.70, 0.22, "spectrum", 72],
    ["spectrum-pastel-48",  "48-Stop Silk Rainbow",     "#0b0910", 295, 0.80, 0.12, "spectrum", 48]
  ];
  for (var sp = 0; sp < spectrumDensitySeeds.length; sp++) {
    var sd = spectrumDensitySeeds[sp];
    var spAcc = oklchToHex(sd[4], Math.min(sd[5], _maxSrgbChroma(sd[4], sd[3]) * 0.94), sd[3]);
    var spSec = oklchToHex(sd[4], Math.min(sd[5], _maxSrgbChroma(sd[4], (sd[3] + 120) % 360) * 0.94), (sd[3] + 120) % 360);
    pushEntry(buildVariationEntry(sd[0], sd[1], "spectrum", sd[2], spAcc, spSec, sd[6], sd[7]));
  }

  var harmonyAtlas = [
    { key: "comp",  harm: "complementary", label: "Complement",  offset: 180, count: 16 },
    { key: "split", harm: "split",         label: "Split Triad", offset: 150, count: 24 },
    { key: "triad", harm: "triadic",       label: "Triad",       offset: 120, count: 24 },
    { key: "tetra", harm: "tetradic",      label: "Tetrad",      offset: 90,  count: 32 },
    { key: "analg", harm: "analogous",     label: "Analogous",   offset: 35,  count: 16 }
  ];
  var oklchBasis = [
    [15,  "Coral"],     [42,  "Vermilion"], [75,  "Amber"],     [110, "Citrine"],
    [136, "Chartreuse"],[165, "Jade"],      [196, "Cyan"],      [228, "Cerulean"],
    [262, "Cobalt"],    [292, "Violet"],    [322, "Magenta"],   [348, "Crimson"]
  ];
  for (var ha = 0; ha < harmonyAtlas.length; ha++) {
    var hm = harmonyAtlas[ha];
    for (var ob = 0; ob < oklchBasis.length; ob++) {
      var oHue = oklchBasis[ob][0];
      var oName = oklchBasis[ob][1];
      var oL = 0.72;
      var oMaxC = _maxSrgbChroma(oL, oHue);
      var oAcc = oklchToHex(oL, Math.min(0.22, oMaxC * 0.92), oHue);
      var sHue = (oHue + hm.offset) % 360;
      var sMaxC = _maxSrgbChroma(oL, sHue);
      var oSec = oklchToHex(oL, Math.min(0.22, sMaxC * 0.92), sHue);
      var oBg = (ob % 3 === 0) ? "#000000" : oklchToHex(0.04, 0.015, oHue);
      pushEntry(buildVariationEntry(
        "oklch-" + hm.key + "-" + oName.toLowerCase(),
        oName + " " + hm.label,
        "spectrum",
        oBg,
        oAcc,
        oSec,
        hm.harm,
        hm.count
      ));
    }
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
