#!/usr/bin/env python3
"""Convert PACKAGING OBJ+MTL+PNG folders into readable, non-blown-out GLB assets."""

from __future__ import annotations

import tempfile
from pathlib import Path

from PIL import Image, ImageFilter
from trimesh.visual.material import PBRMaterial
import trimesh

SRC_ROOT = Path("/Users/rachmatdx/Downloads/PACKAGING")
OUT_DIR = Path(
    "/Users/rachmatdx/ARIF/Resources/AR UMKM/apk/SmartLabelAR/assets/models"
)

FOLDER_TO_SLUG = {
    "Bawang Goreng": "bawang_goreng",
    "Bolen Unyil": "bolen_unyil",
    "Cheese Stick": "cheese_stick",
    "Coklat Kacang": "coklat_kacang",
    "Kacang Bawang": "kacang_bawang",
    "Keremes Ubi (Kreezbi)": "keremes_ubi",
    "Keripik Pare": "keripik_pare",
    "Keripik Tempe Sagu (Citrik)": "keripik_tempe_sagu",
    "Pie Fruit Crispy": "pie_fruit_crispy",
    "Rujak Ambu": "rujak_ambu",
    "Sale Pisang": "sale_pisang",
    "Sumpia Udang": "sumpia_udang",
    "Tarigu Ipis (Tarpis)": "tarigu_ipis",
    "Telur Gabus Keju": "telur_gabus_keju",
}

MAX_TEXTURE = 1536
JPEG_QUALITY = 92


def find_one(folder: Path, pattern: str) -> Path:
    matches = sorted(folder.glob(pattern))
    if not matches:
        raise FileNotFoundError(f"No {pattern} in {folder}")
    return matches[0]


def prepare_texture(src: Path, dest: Path) -> Image.Image:
    with Image.open(src) as image:
        image = image.convert("RGB")
        image.thumbnail((MAX_TEXTURE, MAX_TEXTURE), Image.Resampling.LANCZOS)
        # Sharpen label text without lifting whites into clipping.
        image = image.filter(
            ImageFilter.UnsharpMask(radius=1.2, percent=90, threshold=2),
        )
        dest.parent.mkdir(parents=True, exist_ok=True)
        image.save(dest, format="JPEG", quality=JPEG_QUALITY, optimize=True)
    with Image.open(dest) as saved:
        saved.load()
        copied = saved.copy()
        copied.format = "JPEG"
        return copied


def rewrite_mtl(src: Path, dest: Path, texture_name: str) -> None:
    lines = []
    for line in src.read_text(encoding="utf-8", errors="ignore").splitlines():
        stripped = line.strip()
        lower = stripped.lower()
        if lower.startswith("map_kd"):
            lines.append(f"map_Kd {texture_name}")
        elif lower.startswith("ks "):
            lines.append("Ks 0.080000 0.080000 0.080000")
        elif lower.startswith("ns "):
            lines.append("Ns 32.000000")
        else:
            lines.append(line)
    dest.write_text("\n".join(lines) + "\n", encoding="utf-8")


def rewrite_obj(src: Path, dest: Path, mtl_name: str) -> None:
    lines = []
    wrote_mtllib = False
    for line in src.read_text(encoding="utf-8", errors="ignore").splitlines():
        stripped = line.strip()
        if stripped.lower().startswith("mtllib"):
            if not wrote_mtllib:
                lines.append(f"mtllib {mtl_name}")
                wrote_mtllib = True
        else:
            lines.append(line)
    if not wrote_mtllib:
        lines.insert(0, f"mtllib {mtl_name}")
    dest.write_text("\n".join(lines) + "\n", encoding="utf-8")


def apply_packaging_material(scene: trimesh.Scene, texture: Image.Image) -> None:
    texture = texture.copy()
    texture.format = "JPEG"
    for geom in scene.geometry.values():
        visual = getattr(geom, "visual", None)
        if visual is None:
            continue
        visual.material = PBRMaterial(
            name="packaging",
            baseColorTexture=texture,
            metallicFactor=0.0,
            roughnessFactor=0.72,
            doubleSided=True,
        )


def convert_folder(folder: Path, slug: str, out_dir: Path) -> Path:
    obj_src = find_one(folder, "*.obj")
    mtl_src = find_one(folder, "*.mtl")
    try:
        png_src = find_one(folder, "*.png")
    except FileNotFoundError:
        png_src = find_one(folder, "*.jpg")

    with tempfile.TemporaryDirectory(prefix=f"{slug}_") as tmp:
        work = Path(tmp)
        texture_path = work / "texture.jpg"
        mtl = work / "model.mtl"
        obj = work / "model.obj"
        texture = prepare_texture(png_src, texture_path)
        rewrite_mtl(mtl_src, mtl, texture_path.name)
        rewrite_obj(obj_src, obj, mtl.name)

        loaded = trimesh.load(str(obj), force="scene", process=False)
        scene = loaded if isinstance(loaded, trimesh.Scene) else trimesh.Scene(loaded)
        apply_packaging_material(scene, texture)

        out_path = out_dir / f"{slug}.glb"
        out_path.parent.mkdir(parents=True, exist_ok=True)
        scene.export(str(out_path))
        return out_path


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for folder_name, slug in FOLDER_TO_SLUG.items():
        folder = SRC_ROOT / folder_name
        if not folder.is_dir():
            raise SystemExit(f"Missing source folder: {folder}")
        out = convert_folder(folder, slug, OUT_DIR)
        size_kb = out.stat().st_size / 1024
        print(f"{slug}: {size_kb:.0f} KB -> {out}")


if __name__ == "__main__":
    main()
