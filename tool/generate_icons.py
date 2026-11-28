from pathlib import Path
from PIL import Image

SIZES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    res_dir = repo_root / "android" / "app" / "src" / "main" / "res"
    icon_path = repo_root / "assets" / "icon" / "zenmath_icon.png"

    with Image.open(icon_path) as img:
        rgba = img.convert("RGBA")
        for mipmap, size in SIZES.items():
            out_dir = res_dir / mipmap
            out_dir.mkdir(parents=True, exist_ok=True)
            resized = rgba.resize((size, size), Image.Resampling.LANCZOS)
            out_path = out_dir / "ic_launcher.png"
            resized.save(out_path, "PNG")
            print(f"Generated {out_path}")


if __name__ == "__main__":
    main()
