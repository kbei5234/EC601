"""
Bit-exact software model of the Sobel, Prewitt, Scharr, LoG and Canny FPGA pipelines.

Use it to check the Verilog simulation output:

    python scripts/edge_reference.py                 # checks every output/<type>/ folder
    python scripts/edge_reference.py --low 60 --high 150 --log-thresh 80

It uses the same integer math as the Verilog, including how the hardware
window wraps around at the left/right image edges, so a correct simulation
should give 0 mismatches.
"""

import argparse

from mem_utils import INPUT_MEM, OUTPUT_DIR, ROOT, read_mem, read_params

WIDTH, HEIGHT = read_params()
N = WIDTH * HEIGHT


class Stream:
    """A pixel stream indexed like the hardware: value(i) for any integer i."""

    def __init__(self, lo, values):
        self.lo = lo
        self.values = values

    @property
    def hi(self):
        return self.lo + len(self.values)

    def __getitem__(self, i):
        if i < self.lo or i >= self.hi:
            return 0      # outside the computed range = registers still in reset
        return self.values[i - self.lo]


def input_stream(img, margin):
    # before the image: 0 (reset). after the image: read_image holds the last pixel.
    vals = [0 if i < 0 else img[min(i, N - 1)] for i in range(-margin, N + margin)]
    return Stream(-margin, vals)


def window_stage(src, func):
    """Apply a 3x3 window operation exactly like window3x3.v + one stage."""
    lo, hi = src.lo + WIDTH + 1, src.hi - WIDTH - 1
    out = []
    for i in range(lo, hi):
        w = [[src[i + dr * WIDTH + dc] for dc in (-1, 0, 1)] for dr in (-1, 0, 1)]
        out.append(func(w))
    return Stream(lo, out)


# ---------------------------------------------------------------- Sobel
def sobel(w):
    gx = (w[0][2] + 2 * w[1][2] + w[2][2]) - (w[0][0] + 2 * w[1][0] + w[2][0])
    gy = (w[2][0] + 2 * w[2][1] + w[2][2]) - (w[0][0] + 2 * w[0][1] + w[0][2])
    return min(abs(gx) + abs(gy), 255)


# ---------------------------------------------------------------- Prewitt
def prewitt(w):
    gx = (w[0][2] + w[1][2] + w[2][2]) - (w[0][0] + w[1][0] + w[2][0])
    gy = (w[2][0] + w[2][1] + w[2][2]) - (w[0][0] + w[0][1] + w[0][2])
    g = abs(gx) + abs(gy)
    return min(g + (g >> 2) + (g >> 4), 255)


# ---------------------------------------------------------------- Scharr
def scharr(w):
    gx = 3 * (w[0][2] - w[0][0]) + 10 * (w[1][2] - w[1][0]) + 3 * (w[2][2] - w[2][0])
    gy = 3 * (w[2][0] - w[0][0]) + 10 * (w[2][1] - w[0][1]) + 3 * (w[2][2] - w[0][2])
    return min((abs(gx) + abs(gy)) >> 2, 255)


# ---------------------------------------------------------------- Canny
def gaussian(w):
    s = (w[0][0] + 2 * w[0][1] + w[0][2] +
         2 * w[1][0] + 4 * w[1][1] + 2 * w[1][2] +
         w[2][0] + 2 * w[2][1] + w[2][2])
    return s >> 4


def gradient(w):
    gx = (w[0][2] + 2 * w[1][2] + w[2][2]) - (w[0][0] + 2 * w[1][0] + w[2][0])
    gy = (w[2][0] + 2 * w[2][1] + w[2][2]) - (w[0][0] + 2 * w[0][1] + w[0][2])
    ax, ay = abs(gx), abs(gy)
    if 32 * ay <= 13 * ax:
        d = 0
    elif 32 * ay >= 77 * ax:
        d = 2
    elif (gx < 0) == (gy < 0):
        d = 1
    else:
        d = 3
    return (d << 11) | (ax + ay)


# ---------------------------------------------------------------- LoG
def laplacian(w):
    neighbours = sum(w[r][c] for r in range(3) for c in range(3)) - w[1][1]
    return 8 * w[1][1] - neighbours


def make_zero_crossing(thresh):
    def zero_crossing(w):
        c = w[1][1]
        if c >= 0:
            return 0
        for n in (w[0][1], w[2][1], w[1][0], w[1][2]):   # up, down, left, right
            if n >= 0 and n - c >= thresh:
                return 255
        return 0
    return zero_crossing


def make_nms(low, high):
    def nms(w):
        d, m = w[1][1] >> 11, w[1][1] & 0x7FF
        a, b = {0: (w[1][0], w[1][2]), 1: (w[0][0], w[2][2]),
                2: (w[0][1], w[2][1]), 3: (w[0][2], w[2][0])}[d]
        a, b = a & 0x7FF, b & 0x7FF
        if m >= a and m > b:
            if m >= high:
                return 2
            if m >= low:
                return 1
        return 0
    return nms


def hysteresis(w):
    c = w[1][1]
    neighbours = [w[r][c2] for r in range(3) for c2 in range(3) if (r, c2) != (1, 1)]
    return 255 if c == 2 or (c == 1 and 2 in neighbours) else 0


def run_sobel(img):
    return window_stage(input_stream(img, 2 * WIDTH), sobel)


def run_prewitt(img):
    return window_stage(input_stream(img, 2 * WIDTH), prewitt)


def run_log(img, thresh):
    s = input_stream(img, 4 * WIDTH)
    s = window_stage(s, gaussian)
    s = window_stage(s, laplacian)
    return window_stage(s, make_zero_crossing(thresh))


def run_scharr(img):
    return window_stage(input_stream(img, 2 * WIDTH), scharr)


def run_canny(img, low, high):
    s = input_stream(img, 5 * WIDTH)
    s = window_stage(s, gaussian)
    s = window_stage(s, gradient)
    s = window_stage(s, make_nms(low, high))
    return window_stage(s, hysteresis)


def compare(name, expected, sim_path):
    if not sim_path.exists():
        print(f"{name}: {sim_path.relative_to(ROOT)} not found (run the simulation first)")
        return True
    sim = read_mem(sim_path)
    exp = [expected[i] for i in range(N)]
    bad = [i for i in range(N) if sim[i] != exp[i]]
    print(f"{name}: {len(bad)} / {N} pixels differ from the reference model"
          + ("  OK" if not bad else "  MISMATCH"))
    for i in bad[:10]:
        print(f"   pixel {i} (row {i // WIDTH}, col {i % WIDTH}): sim={sim[i]} expected={exp[i]}")
    return not bad


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--image", default=str(INPUT_MEM))
    p.add_argument("--low", type=int, default=60, help="Canny LOW_THRESH")
    p.add_argument("--high", type=int, default=150, help="Canny HIGH_THRESH")
    p.add_argument("--log-thresh", type=int, default=80, help="LoG THRESH")
    args = p.parse_args()

    img = read_mem(args.image)
    assert len(img) == N, f"expected {N} pixels, got {len(img)}"

    ok = compare("Sobel ", run_sobel(img), OUTPUT_DIR / "sobel" / "sobel_processed.mem")
    ok &= compare("Prewitt", run_prewitt(img), OUTPUT_DIR / "prewitt" / "prewitt_processed.mem")
    ok &= compare("Scharr", run_scharr(img), OUTPUT_DIR / "scharr" / "scharr_processed.mem")
    ok &= compare("LoG   ", run_log(img, args.log_thresh), OUTPUT_DIR / "log" / "log_processed.mem")
    ok &= compare("Canny ", run_canny(img, args.low, args.high), OUTPUT_DIR / "canny" / "canny_processed.mem")
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    main()
