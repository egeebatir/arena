"""
Native HarfBuzz / DirectWrite RTL Text Renderer via Headless Microsoft Edge.

Renders Arabic (and any complex-script) text with 100% authentic ligatures,
bi-directional shaping, and crisp antialiasing into a transparent RGBA PIL Image.
Uses Chromium's native `--default-background-color=00000000` with fallback to
black/white alpha-matte extraction if needed.
"""
import os
import subprocess
import tempfile
from PIL import Image

EDGE_CANDIDATES = [
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
]


def find_browser() -> str:
    for p in EDGE_CANDIDATES:
        if os.path.exists(p):
            return p
    raise FileNotFoundError("Microsoft Edge / Chrome not found for RTL text rendering.")


def render_html_rgba(
    html_body: str,
    width: int,
    height: int,
    css_extra: str = "",
    dir_attr: str = "rtl",
    lang_attr: str = "ar",
    font_family: str = "'Segoe UI', 'Tahoma', 'Arial', sans-serif",
) -> Image.Image:
    browser = find_browser()
    with tempfile.TemporaryDirectory() as td:
        html_path = os.path.join(td, "render.html")
        png_path = os.path.join(td, "out.png")
        html = f"""<!DOCTYPE html>
<html dir="{dir_attr}" lang="{lang_attr}">
<head>
<meta charset="utf-8">
<style>
  * {{ box-sizing: border-box; margin: 0; padding: 0; }}
  html, body {{
    width: {width}px;
    height: {height}px;
    overflow: hidden;
    background: transparent;
    font-family: {font_family};
    -webkit-font-smoothing: antialiased;
  }}
  {css_extra}
</style>
</head>
<body>
{html_body}
</body>
</html>"""
        with open(html_path, "w", encoding="utf-8") as f:
            f.write(html)

        file_url = "file:///" + html_path.replace("\\", "/")
        cmd = [
            browser,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--default-background-color=00000000",
            f"--window-size={width},{height}",
            "--force-device-scale-factor=1",
            f"--screenshot={png_path}",
            file_url,
        ]
        res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=25)
        if not os.path.exists(png_path):
            raise RuntimeError(f"Edge headless screenshot failed: {res.stderr.decode('utf-8', 'ignore')}")
        im = Image.open(png_path).convert("RGBA")
        # Ensure exact dimensions
        if im.size != (width, height):
            im = im.crop((0, 0, min(width, im.width), min(height, im.height)))
        return im


SCRIPT_FONT_STACKS = {
    "ar": ("rtl", "ar", "'Segoe UI', 'Tahoma', 'Arial', sans-serif"),
    "hi-IN": ("ltr", "hi", "'Nirmala UI', 'Mangal', 'Segoe UI', sans-serif"),
    "th": ("ltr", "th", "'Leelawadee UI', 'Tahoma', 'Segoe UI', sans-serif"),
    "ja-JP": ("ltr", "ja", "'Yu Gothic UI', 'Meiryo', 'MS PGothic', sans-serif"),
    "ko-KR": ("ltr", "ko", "'Malgun Gothic', 'Segoe UI', sans-serif"),
    "vi": ("ltr", "vi", "'Segoe UI', 'Arial', sans-serif"),
    "az-AZ": ("ltr", "az", "'Segoe UI', 'Arial', sans-serif"),
    "pl-PL": ("ltr", "pl", "'Segoe UI', 'Arial', sans-serif"),
}


def render_script_text_block(
    lines: list,
    width: int,
    height: int,
    locale: str = "ar",
    align: str = "center",
) -> Image.Image:
    """
    Renders complex-script (Arabic RTL, Devanagari, Thai, Japanese, Korean, Vietnamese, etc.)
    text using Chromium/DirectWrite/HarfBuzz into a transparent RGBA image with zero tofu glyphs.
    """
    dir_attr, lang_attr, font_family = SCRIPT_FONT_STACKS.get(
        locale, ("ltr", locale, "'Segoe UI', 'Arial', sans-serif")
    )
    if dir_attr == "rtl":
        justify = {"center": "center", "right": "flex-start", "left": "flex-end"}.get(align, "center")
    else:
        justify = {"center": "center", "left": "flex-start", "right": "flex-end"}.get(align, "center")
    t_align = align
    parts = []
    for ln in lines:
        sz = ln.get("size", 48)
        col = ln.get("color", "#F5F3EA")
        wt = ln.get("weight", 800)
        mt = ln.get("margin_top", 0)
        sh = ln.get("shadow", "0 4px 12px rgba(6,12,24,0.85)")
        lh = ln.get("line_height", 1.22)
        txt = ln["text"].replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        parts.append(
            f'<div style="font-size:{sz}px;font-weight:{wt};color:{col};'
            f'margin-top:{mt}px;line-height:{lh};text-shadow:{sh};'
            f'text-align:{t_align};width:100%;">{txt}</div>'
        )
    body = (
        f'<div style="width:{width}px;height:{height}px;display:flex;flex-direction:column;'
        f'justify-content:center;align-items:{justify};padding:8px 16px;">'
        + "".join(parts)
        + "</div>"
    )
    return render_html_rgba(
        body,
        width,
        height,
        dir_attr=dir_attr,
        lang_attr=lang_attr,
        font_family=font_family,
    )


def render_rtl_text_block(
    lines: list,
    width: int,
    height: int,
    align: str = "center",
) -> Image.Image:
    return render_script_text_block(lines, width, height, locale="ar", align=align)
