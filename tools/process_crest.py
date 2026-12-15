"""
Reusable Crest Background Removal & Centering Tool for Bol Gol Futbol.

Converts generated club crest images into 800x800 transparent RGBA PNGs with
100% solid interiors, smooth antialiased edges, and 760px max-dimension centering,
mirroring outputs to futbol_automation/assets/crests when present.
"""
import argparse
import os
from collections import deque

import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation

FUTBOL_DIR = r"c:\Users\egebatir\Documents\futbol"
AUTOMATION_CRESTS = r"c:\Users\egebatir\Documents\futbol_automation\assets\crests"


def process_crest(src_path: str, out_name: str, bg_threshold: float = 28.0) -> str:
    if not os.path.exists(src_path):
        raise FileNotFoundError(f"Source image not found: {src_path}")

    im = Image.open(src_path).convert("RGB")
    arr = np.array(im, dtype=np.float32)
    h, w, _ = arr.shape

    corners = np.vstack([
        arr[:15, :15].reshape(-1, 3),
        arr[:15, -15:].reshape(-1, 3),
        arr[-15:, :15].reshape(-1, 3),
        arr[-15:, -15:].reshape(-1, 3),
    ])
    bg_color = corners.mean(axis=0)

    dist = np.linalg.norm(arr - bg_color, axis=2)
    is_bg = dist < bg_threshold

    exterior_mask = np.zeros((h, w), dtype=bool)
    q = deque()

    for y in range(h):
        for x in (0, w - 1):
            if is_bg[y, x] and not exterior_mask[y, x]:
                exterior_mask[y, x] = True
                q.append((y, x))
    for x in range(w):
        for y in (0, h - 1):
            if is_bg[y, x] and not exterior_mask[y, x]:
                exterior_mask[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and is_bg[ny, nx] and not exterior_mask[ny, nx]:
                exterior_mask[ny, nx] = True
                q.append((ny, nx))

    dilated = binary_dilation(exterior_mask, iterations=2)
    alpha = np.full((h, w), 255, dtype=np.uint8)
    alpha[exterior_mask] = 0
    edge = dilated & is_bg & (~exterior_mask)
    alpha[edge] = (np.clip(dist[edge] / bg_threshold, 0.0, 1.0) * 255.0).astype(np.uint8)

    rgba = Image.fromarray(np.dstack([arr.astype(np.uint8), alpha]), mode="RGBA")
    bbox = rgba.getbbox()
    if not bbox:
        raise ValueError(f"Empty bounding box after background removal for {src_path}")

    cropped = rgba.crop(bbox)
    # Optical Visual-Weight Normalization (~52% canvas mass, clamped to [675, 740] on 800x800):
    # Dense circular crests scale to ~675-690px so they don't overpower shields; narrow shields reach 740px.
    opaque_px = int((np.array(cropped.split()[-1]) > 20).sum())
    target_area = 0.52 * (800.0 * 800.0)
    area_scale = float(np.sqrt(target_area / max(opaque_px, 1)))
    target_inner = int(round(max(675.0, min(740.0, max(cropped.width, cropped.height) * area_scale))))
    scale = target_inner / max(cropped.width, cropped.height)
    new_w = int(round(cropped.width * scale))
    new_h = int(round(cropped.height * scale))
    resized = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)

    final_canvas = Image.new("RGBA", (800, 800), (0, 0, 0, 0))
    paste_x = (800 - new_w) // 2
    paste_y = (800 - new_h) // 2
    final_canvas.paste(resized, (paste_x, paste_y), resized)

    if not out_name.lower().endswith(".png"):
        out_name = f"{out_name}.png"
    out_path = os.path.join(FUTBOL_DIR, out_name)

    # Compact alpha-safe PNG-8 palette compression (preserves 800x800 crisp edges at ~50-110KB)
    quantized = final_canvas.quantize(colors=128, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    quantized.save(out_path, "PNG", optimize=True, compress_level=9)

    if os.path.isdir(AUTOMATION_CRESTS):
        quantized.save(os.path.join(AUTOMATION_CRESTS, out_name), "PNG", optimize=True, compress_level=9)

    final_bbox = final_canvas.getbbox()
    cx = (final_bbox[0] + final_bbox[2]) / 2.0
    cy = (final_bbox[1] + final_bbox[3]) / 2.0
    size_kb = os.path.getsize(out_path) / 1024.0
    print(f"SUCCESS: {out_name} -> size=(800,800) {size_kb:.1f}KB bbox={final_bbox} center=({cx:.1f}, {cy:.1f})")
    return out_path


def main():
    parser = argparse.ArgumentParser(description="Process and center a club crest to 800x800 RGBA PNG")
    parser.add_argument("--input", required=True, help="Path to raw generated crest image")
    parser.add_argument("--output", required=True, help="Output filename (e.g. amd1.png)")
    parser.add_argument("--threshold", type=float, default=28.0, help="Corner background color distance threshold")
    args = parser.parse_args()
    process_crest(args.input, args.output, bg_threshold=args.threshold)


if __name__ == "__main__":
    main()
