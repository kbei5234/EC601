"""
Build + simulate the image processing pipelines, check them, and make pictures.

    python run.py                    # run everything
    python run.py sobel canny        # run only some of them

Results end up in output/<type>/ and output/comparison.html.
Needs Icarus Verilog (iverilog + vvp). No extra Python packages.
"""

import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BUILD = ROOT / "build"
COMMON = ["rtl/common/read_image.v", "rtl/common/image_writer.v", "rtl/common/window3x3.v"]

# name -> files to compile (testbench first)
PIPELINES = {
    "threshold": ["rtl/threshold/pipeline_test.v", "rtl/threshold/pipeline.v",
                  "rtl/threshold/process_image.v", "rtl/common/read_image.v"],
    "sobel":     ["rtl/sobel/sobel_pipeline_tb.v", "rtl/sobel/sobel_pipeline.v",
                  "rtl/sobel/sobel_window.v", "rtl/sobel/line_buffer.v",
                  "rtl/sobel/sobel_edge_detection.v"] + COMMON,
    "prewitt":   ["rtl/prewitt/prewitt_pipeline_tb.v", "rtl/prewitt/prewitt_pipeline.v",
                  "rtl/prewitt/prewitt_edge_detection.v"] + COMMON,
    "scharr":    ["rtl/scharr/scharr_pipeline_tb.v", "rtl/scharr/scharr_pipeline.v",
                  "rtl/scharr/scharr_edge_detection.v"] + COMMON,
    "canny":     ["rtl/canny/canny_pipeline_tb.v", "rtl/canny/canny_pipeline.v",
                  "rtl/canny/canny_gaussian.v", "rtl/canny/canny_gradient.v",
                  "rtl/canny/canny_nms.v", "rtl/canny/canny_hysteresis.v"] + COMMON,
    "log":       ["rtl/log/log_pipeline_tb.v", "rtl/log/log_pipeline.v",
                  "rtl/canny/canny_gaussian.v", "rtl/log/log_laplacian.v",
                  "rtl/log/log_zero_crossing.v"] + COMMON,
}


def find_tool(name):
    path = shutil.which(name)
    if not path:
        # default MSYS2 install location on Windows
        candidate = Path("C:/msys64/ucrt64/bin") / (name + ".exe")
        if candidate.exists():
            path = str(candidate)
    if not path:
        sys.exit(f"Can't find '{name}'. Install Icarus Verilog "
                 "(Windows: pacman -S mingw-w64-ucrt-x86_64-iverilog, "
                 "Mac: brew install icarus-verilog, Linux: apt install iverilog).")
    return path


def read_param(verilog_file, name):
    """Read a parameter's default value so the checker uses the same thresholds."""
    text = (ROOT / verilog_file).read_text()
    return re.search(rf"parameter\s+{name}\s*=\s*(\d+)", text).group(1)


def main():
    sys.stdout.reconfigure(line_buffering=True)   # keep our prints in order with the tools' output
    names = sys.argv[1:] or list(PIPELINES)
    unknown = [n for n in names if n not in PIPELINES]
    if unknown:
        sys.exit(f"Unknown pipeline(s): {', '.join(unknown)}. Choose from: {', '.join(PIPELINES)}")

    iverilog, vvp = find_tool("iverilog"), find_tool("vvp")
    BUILD.mkdir(exist_ok=True)
    for sub in ["original"] + list(PIPELINES):
        (ROOT / "output" / sub).mkdir(parents=True, exist_ok=True)

    for name in names:
        print(f"\n=== {name} ===")
        exe = BUILD / f"{name}.vvp"
        subprocess.run([iverilog, "-g2005", "-I", "rtl/common", "-o", str(exe)] + PIPELINES[name],
                       cwd=ROOT, check=True)
        # simulations read input/ and write output/ relative to the project root
        subprocess.run([vvp, "-n", str(exe)], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
        print(f"simulated -> output/{name}/")

    print("\n=== checking against the Python model ===")
    check = subprocess.run([sys.executable, "scripts/edge_reference.py",
                            "--low", read_param("rtl/canny/canny_pipeline.v", "LOW_THRESH"),
                            "--high", read_param("rtl/canny/canny_pipeline.v", "HIGH_THRESH"),
                            "--log-thresh", read_param("rtl/log/log_pipeline.v", "THRESH")],
                           cwd=ROOT)

    print("\n=== making pictures ===")
    subprocess.run([sys.executable, "scripts/display_image.py"], cwd=ROOT, check=True)

    print(f"\nDone. Open {ROOT / 'output' / 'comparison.html'} to see the results.")
    if check.returncode != 0:
        print("WARNING: some outputs don't match the Python model (see above).")


if __name__ == "__main__":
    main()
