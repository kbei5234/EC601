"""
Turn the simulation outputs (.mem) into pictures and build a comparison page.

Usage (from anywhere):
    python scripts/display_image.py

For every output/<type>/<name>.mem it writes output/<type>/<name>.png, then:
  output/comparison.html   open in a browser: all results side by side + numbers
  output/comparison.png    original | Sobel | Prewitt | Scharr | LoG | Canny (for slides)

PNG instead of JPG on purpose: JPG compression blurs thin edges.
No extra packages needed.
"""

import html

from mem_utils import INPUT_MEM, OUTPUT_DIR, ROOT, read_mem, read_params, write_png

# (folder, .mem file, label, description) in the order they appear on the page
RESULTS = [
    ("original",  "result.mem",           "Original",
     "The input image after passing through read_image (should look unchanged)."),
    ("threshold", "result_processed.mem", "Brightness threshold",
     "pipeline.v: keeps only pixels brighter than 0xCC (204)."),
    ("sobel",     "sobel_processed.mem",  "Sobel",
     "3x3 Sobel gradient magnitude, |Gx| + |Gy|, clipped at 255."),
    ("prewitt",   "prewitt_processed.mem", "Prewitt",
     "3x3 Prewitt gradient magnitude (all weights 1), scaled to match Sobel."),
    ("scharr",    "scharr_processed.mem", "Scharr",
     "3x3 Scharr gradient magnitude (3-10-3 weights), scaled to match Sobel."),
    ("canny",     "canny_processed.mem",  "Canny",
     "Blur -> Sobel -> thin edges -> double threshold + hysteresis. 255 = edge."),
    ("log",       "log_processed.mem",    "Laplacian of Gaussian",
     "Blur -> Laplacian -> zero crossings stronger than THRESH. 255 = edge."),
]

STRIP_ORDER = ["original", "sobel", "prewitt", "scharr", "log", "canny"]   # for comparison.png


def stats(pixels):
    n = len(pixels)
    return {
        "mean": sum(pixels) / n,
        "strong": 100 * sum(p >= 128 for p in pixels) / n,
        "clipped": 100 * sum(p == 255 for p in pixels) / n,
    }


def main():
    width, height = read_params()
    found = {}

    for folder, mem_name, label, desc in RESULTS:
        mem_path = OUTPUT_DIR / folder / mem_name
        if not mem_path.exists():
            print(f"skipping {mem_path.relative_to(ROOT)} (not found - run that simulation first)")
            continue
        pixels = read_mem(mem_path)
        if len(pixels) != width * height:
            print(f"skipping {mem_path.relative_to(ROOT)}: {len(pixels)} pixels, expected {width * height}")
            continue
        png_path = mem_path.with_suffix(".png")
        write_png(png_path, pixels, width, height)
        found[folder] = (pixels, png_path, label, desc)
        print(f"wrote {png_path.relative_to(ROOT)}")

    if not found:
        return

    # ---- side-by-side strip for slides ----
    strip = [f for f in STRIP_ORDER if f in found]
    gap = 6
    strip_w = len(strip) * width + (len(strip) - 1) * gap
    rows = []
    for y in range(height):
        row = []
        for k, folder in enumerate(strip):
            row += found[folder][0][y * width:(y + 1) * width]
            if k < len(strip) - 1:
                row += [128] * gap
        rows += row
    write_png(OUTPUT_DIR / "comparison.png", rows, strip_w, height)
    print(f"wrote output/comparison.png  ({' | '.join(found[f][2] for f in strip)})")

    # ---- comparison web page ----
    cards, table = [], []
    for folder, (pixels, png_path, label, desc) in found.items():
        rel = png_path.relative_to(OUTPUT_DIR).as_posix()
        cards.append(f"""
      <figure>
        <img src="{rel}" alt="{html.escape(label)} result" width="{width}" height="{height}">
        <figcaption><strong>{html.escape(label)}</strong><span>{html.escape(desc)}</span></figcaption>
      </figure>""")
        if folder not in ("original", "threshold"):
            s = stats(pixels)
            table.append(f"<tr><td>{html.escape(label)}</td><td>{s['strong']:.1f}%</td>"
                         f"<td>{s['clipped']:.1f}%</td><td>{s['mean']:.1f}</td></tr>")

    page = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Edge Detection Comparison</title>
<style>
  :root {{ --bg:#f7f7f5; --fg:#1d1d1b; --muted:#666; --card:#fff; --line:#ddd; }}
  @media (prefers-color-scheme: dark) {{
    :root {{ --bg:#161616; --fg:#eee; --muted:#aaa; --card:#222; --line:#383838; }}
  }}
  body {{ margin:0; padding:24px 16px; background:var(--bg); color:var(--fg);
         font:15px/1.5 system-ui, sans-serif; }}
  main {{ max-width:1200px; margin:0 auto; }}
  h1 {{ margin:0 0 4px; font-size:22px; }}
  p.sub {{ margin:0 0 20px; color:var(--muted); }}
  .grid {{ display:grid; gap:16px; grid-template-columns:repeat(auto-fill, minmax(240px, 1fr)); }}
  figure {{ margin:0; background:var(--card); border:1px solid var(--line); border-radius:8px; padding:10px; }}
  img {{ width:100%; height:auto; image-rendering:pixelated; background:#000; display:block; border-radius:4px; }}
  figcaption {{ margin-top:8px; }}
  figcaption span {{ display:block; color:var(--muted); font-size:13px; }}
  table {{ border-collapse:collapse; margin-top:24px; background:var(--card); }}
  th, td {{ border:1px solid var(--line); padding:6px 12px; text-align:right; }}
  th:first-child, td:first-child {{ text-align:left; }}
  .note {{ color:var(--muted); font-size:13px; max-width:760px; }}
</style>
</head>
<body>
<main>
  <h1>Edge detection comparison</h1>
  <p class="sub">Input: {html.escape(INPUT_MEM.name)}, {width} &times; {height} pixels. Click an image to open it full size.</p>
  <div class="grid">{''.join(cards)}
  </div>
  <table>
    <tr><th>Method</th><th>Strong edge pixels (&ge;128)</th><th>Clipped at 255</th><th>Mean value</th></tr>
    {''.join(table)}
  </table>
  <p class="note">A high "clipped at 255" percentage means the gain is too high: many different
  edge strengths all become plain white, which hides the differences between Sobel and Scharr.
  These numbers describe the outputs; deciding which method is <em>better</em> needs a
  ground-truth tumor outline to score against.</p>
</main>
<script>
  document.querySelectorAll('img').forEach(i => i.addEventListener('click', () => window.open(i.src)));
</script>
</body>
</html>
"""
    (OUTPUT_DIR / "comparison.html").write_text(page, encoding="utf-8")
    print("wrote output/comparison.html  <- open this in a browser")


if __name__ == "__main__":
    main()
