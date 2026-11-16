"""
Shared helpers for the project scripts (no extra packages needed).

- ROOT          : the project folder, so scripts work from any directory
- read_params() : image width/height from rtl/common/image_params.v
- read_mem()    : read a .mem file (one hex pixel per line)
- write_png()   : save a grayscale image as .png
"""

import re
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARAMS_FILE = ROOT / "rtl" / "common" / "image_params.v"
INPUT_MEM = ROOT / "input" / "image_hex.mem"
OUTPUT_DIR = ROOT / "output"


def read_params():
    """Return (width, height) from image_params.v."""
    text = PARAMS_FILE.read_text()
    width = int(re.search(r"`define\s+IMG_WIDTH\s+(\d+)", text).group(1))
    height = int(re.search(r"`define\s+IMG_HEIGHT\s+(\d+)", text).group(1))
    return width, height


def read_mem(path):
    """Read a .mem file into a list of ints. Undefined pixels ('xx') become 0."""
    pixels = []
    with open(path) as f:
        for line in f:
            line = line.strip()
            # skip blank lines and address comments some simulators add (// 0x...)
            if not line or line.startswith("//"):
                continue
            pixels.append(0 if "x" in line.lower() else int(line, 16))
    return pixels


def write_png(path, pixels, width, height):
    """Save a list of 0-255 values (row by row) as a grayscale PNG."""
    raw = b"".join(b"\x00" + bytes(pixels[y * width:(y + 1) * width]) for y in range(height))

    def chunk(kind, data):
        return (struct.pack(">I", len(data)) + kind + data +
                struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF))

    png = (b"\x89PNG\r\n\x1a\n" +
           chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0)) +
           chunk(b"IDAT", zlib.compress(raw, 9)) +
           chunk(b"IEND", b""))
    Path(path).write_bytes(png)
