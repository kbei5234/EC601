# EC601

Group Members: Karen Bei, Zach Nassar, Kevin Zhang

Project: FPGA Based Image Processing Pipeline

Brain MRI images are streamed through Verilog image-processing pipelines
(brightness threshold and Sobel, Prewitt, Scharr, Laplacian of Gaussian and Canny edge detection) so the
different methods can be compared.

## Quick start

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/) and Python 3.

```
python run.py              # build, simulate, check and draw everything
python run.py sobel canny  # or just some pipelines
```

Then open **`output/comparison.html`** in a browser to see all results side by side.

## Folder layout

```
run.py                  one command to run everything
input/                  the picture going in
  Tr-no_1.jpg             original MRI image
  image_hex.mem           same image as hex pixels (what the Verilog reads)
rtl/                    Verilog
  common/                 shared: image_params.v, read_image.v, image_writer.v, window3x3.v
  threshold/              pipeline.v - keep only bright pixels
  sobel/                  Sobel edge detection
  prewitt/                Prewitt edge detection
  scharr/                 Scharr edge detection
  log/                    Laplacian of Gaussian (blur, Laplacian, zero crossings)
  canny/                  Canny edge detection (blur, gradient, NMS, hysteresis)
scripts/                Python helpers
  load_image.py           jpg -> input/image_hex.mem + rtl/common/image_params.v
  display_image.py        output .mem -> .png + output/comparison.html
  edge_reference.py       software model; checks the Verilog output pixel-by-pixel
output/                 results, one folder per pipeline (.mem from the simulation, .png picture)
  comparison.html         all results + numbers on one page
  comparison.png          original | Sobel | Prewitt | Scharr | LoG | Canny strip for slides
docs/                   team contract, sprint notes, faculty list, AI review log, presentation
build/                  simulator scratch files and waveforms (not committed)
```

## Using a different MRI image

```
python scripts/load_image.py path/to/image.jpg   # needs: pip install opencv-python
python run.py
```

## Tuning

- **Canny thresholds**: `LOW_THRESH` / `HIGH_THRESH` in `rtl/canny/canny_pipeline.v`
- **LoG threshold**: `THRESH` in `rtl/log/log_pipeline.v`
- **Sobel / Prewitt / Scharr gain**: the scaling of `gradient` in `sobel_edge_detection.v` / `prewitt_edge_detection.v` / `scharr_edge_detection.v`
- **Brightness threshold**: `8'hCC` in `rtl/threshold/process_image.v`

## Running in another simulator (ModelSim, Vivado, ...)

Add the files `run.py` lists for that pipeline, add `rtl/common` as an include
directory (for `image_params.v`), and run the simulation **from the project root
folder** - the Verilog reads `input/image_hex.mem` and writes into `output/`
using paths relative to it.
