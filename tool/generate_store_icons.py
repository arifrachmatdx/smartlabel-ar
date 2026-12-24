#!/usr/bin/env python3
"""Generate Play Store and Android launcher icons from the IWU logo."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
LOGO = ROOT / "assets/images/logos/logo_iwu.png"
RES = ROOT / "android/app/src/main/res"
STORE = ROOT / "store"
PRIMARY = (160, 16, 128, 255)
PRIMARY_DARK = (107, 13, 88, 255)


def knock_out_black(image: Image.Image, threshold: int = 28) -> Image.Image:
    image = image.convert("RGBA")
    pixels = image.load()
    width, height = image.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            if r <= threshold and g <= threshold and b <= threshold:
                pixels[x, y] = (0, 0, 0, 0)
    return image


def fit_on_canvas(source: Image.Image, size: int, padding_ratio: float) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    inner = int(size * (1 - padding_ratio * 2))
    fitted = source.copy()
    fitted.thumbnail((inner, inner), Image.Resampling.LANCZOS)
    x = (size - fitted.width) // 2
    y = (size - fitted.height) // 2
    canvas.paste(fitted, (x, y), fitted)
    return canvas


def solid(size: int, color: tuple[int, int, int, int]) -> Image.Image:
    return Image.new("RGBA", (size, size), color)


def save_png(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, format="PNG")


def write_adaptive_xml() -> None:
    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
"""
    (anydpi / "ic_launcher.xml").write_text(xml, encoding="utf-8")
    (anydpi / "ic_launcher_round.xml").write_text(xml, encoding="utf-8")


def generate_feature_graphic(logo: Image.Image) -> None:
    width, height = 1024, 500
    image = Image.new("RGB", (width, height), PRIMARY_DARK[:3])
    draw = ImageDraw.Draw(image)
    for y in range(height):
        t = y / max(height - 1, 1)
        color = (
            int(PRIMARY_DARK[0] + (PRIMARY[0] - PRIMARY_DARK[0]) * t),
            int(PRIMARY_DARK[1] + (PRIMARY[1] - PRIMARY_DARK[1]) * t),
            int(PRIMARY_DARK[2] + (PRIMARY[2] - PRIMARY_DARK[2]) * t),
        )
        draw.line([(0, y), (width, y)], fill=color)

    mark = fit_on_canvas(logo, 280, 0.08)
    image.paste(mark, (72, (height - mark.height) // 2), mark)

    font_path = Path("/System/Library/Fonts/Supplemental/Arial Bold.ttf")
    title_font = (
        ImageFont.truetype(str(font_path), 64)
        if font_path.exists()
        else ImageFont.load_default()
    )
    sub_font = (
        ImageFont.truetype(str(font_path), 28)
        if font_path.exists()
        else ImageFont.load_default()
    )
    draw = ImageDraw.Draw(image)
    draw.text((390, 168), "SmartLabel AR", font=title_font, fill=(255, 255, 255))
    draw.text(
        (390, 250),
        "Cek kelengkapan label kemasan UMKM",
        font=sub_font,
        fill=(255, 230, 246),
    )
    STORE.mkdir(parents=True, exist_ok=True)
    image.save(STORE / "feature_graphic.png", format="PNG")


def main() -> None:
    logo = knock_out_black(Image.open(LOGO))
    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    fg_densities = {
        "mipmap-mdpi": 108,
        "mipmap-hdpi": 162,
        "mipmap-xhdpi": 216,
        "mipmap-xxhdpi": 324,
        "mipmap-xxxhdpi": 432,
    }

    for folder, size in densities.items():
        legacy = Image.alpha_composite(
            solid(size, PRIMARY),
            fit_on_canvas(logo, size, 0.14),
        )
        save_png(legacy, RES / folder / "ic_launcher.png")
        save_png(legacy, RES / folder / "ic_launcher_round.png")

    for folder, size in fg_densities.items():
        foreground = fit_on_canvas(logo, size, 0.18)
        save_png(foreground, RES / folder / "ic_launcher_foreground.png")

    play_icon = Image.alpha_composite(
        solid(512, PRIMARY),
        fit_on_canvas(logo, 512, 0.12),
    )
    STORE.mkdir(parents=True, exist_ok=True)
    save_png(play_icon, STORE / "icon-512.png")
    write_adaptive_xml()
    generate_feature_graphic(logo)
    print(f"Wrote launcher icons and store assets to {STORE}")


if __name__ == "__main__":
    main()
