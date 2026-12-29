"""Generate Moviq launcher icons and splash artwork from assets/images/logo.png.

Usage: python tool/generate_brand_assets.py
Requires: Pillow (PIL).
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
LOGO = ROOT / "assets" / "images" / "logo.png"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS_ICONS = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
IOS_LAUNCH = ROOT / "ios" / "Runner" / "Assets.xcassets" / "LaunchImage.imageset"

# Canvas / brand ink used behind the adaptive icon and splash artwork.
INK = (10, 10, 11)
ADAPTIVE_BACKGROUND = "#0A0A0B"

ANDROID_DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}

# (filename, pixel size) for the iOS AppIcon set.
IOS_ICON_SIZES = {
    "Icon-App-20x20@1x.png": 20,
    "Icon-App-20x20@2x.png": 40,
    "Icon-App-20x20@3x.png": 60,
    "Icon-App-29x29@1x.png": 29,
    "Icon-App-29x29@2x.png": 58,
    "Icon-App-29x29@3x.png": 87,
    "Icon-App-40x40@1x.png": 40,
    "Icon-App-40x40@2x.png": 80,
    "Icon-App-40x40@3x.png": 120,
    "Icon-App-60x60@2x.png": 120,
    "Icon-App-60x60@3x.png": 180,
    "Icon-App-76x76@1x.png": 76,
    "Icon-App-76x76@2x.png": 152,
    "Icon-App-83.5x83.5@2x.png": 167,
    "Icon-App-1024x1024@1x.png": 1024,
}


def extract_tile(logo: Image.Image) -> Image.Image:
    """Crop the rounded dark tile out of the logo's pure-black canvas."""
    rgb = logo.convert("RGB")
    width, height = rgb.size
    pixels = rgb.load()
    min_x, min_y, max_x, max_y = width, height, 0, 0
    for y in range(height):
        for x in range(width):
            r, g, b = pixels[x, y]
            if r + g + b > 24:
                min_x = min(min_x, x)
                min_y = min(min_y, y)
                max_x = max(max_x, x)
                max_y = max(max_y, y)
    side = max(max_x - min_x, max_y - min_y) + 2
    center_x = (min_x + max_x) / 2
    center_y = (min_y + max_y) / 2
    left = int(round(center_x - side / 2))
    top = int(round(center_y - side / 2))
    left = max(0, min(left, width - side))
    top = max(0, min(top, height - side))
    return rgb.crop((left, top, left + side, top + side))


def resized(image: Image.Image, size: int) -> Image.Image:
    return image.resize((size, size), Image.Resampling.LANCZOS)


def write_android_legacy(tile: Image.Image) -> None:
    for density, scale in ANDROID_DENSITIES.items():
        size = int(round(48 * scale))
        folder = RES / f"mipmap-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        resized(tile, size).save(folder / "ic_launcher.png", optimize=True)
        print(f"android mipmap-{density}/ic_launcher.png ({size}x{size})")


def write_android_adaptive(tile: Image.Image) -> None:
    for density, scale in ANDROID_DENSITIES.items():
        canvas = int(round(108 * scale))
        tile_size = int(round(72 * scale))
        layer = Image.new("RGB", (canvas, canvas), INK)
        offset = (canvas - tile_size) // 2
        layer.paste(resized(tile, tile_size), (offset, offset))
        folder = RES / f"mipmap-{density}"
        layer.save(folder / "ic_launcher_foreground.png", optimize=True)
        print(f"android mipmap-{density}/ic_launcher_foreground.png ({canvas}x{canvas})")

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n",
        encoding="utf-8",
    )

    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        f'    <color name="ic_launcher_background">{ADAPTIVE_BACKGROUND}</color>\n'
        '    <color name="moviq_launch_background">#0A0A0B</color>\n'
        "</resources>\n",
        encoding="utf-8",
    )
    print("android adaptive icon xml + colors.xml")


def write_android_splash(tile: Image.Image) -> None:
    # 104dp logo centred on the dark launch background.
    for density, scale in ANDROID_DENSITIES.items():
        size = int(round(104 * scale))
        folder = RES / f"drawable-{density}"
        folder.mkdir(parents=True, exist_ok=True)
        resized(tile, size).save(folder / "launch_logo.png", optimize=True)
        print(f"android drawable-{density}/launch_logo.png ({size}x{size})")


def write_ios_icons(tile: Image.Image) -> None:
    IOS_ICONS.mkdir(parents=True, exist_ok=True)
    for filename, size in IOS_ICON_SIZES.items():
        resized(tile, size).save(IOS_ICONS / filename, optimize=True)
    print(f"ios AppIcon.appiconset ({len(IOS_ICON_SIZES)} icons)")


def write_ios_launch(tile: Image.Image) -> None:
    IOS_LAUNCH.mkdir(parents=True, exist_ok=True)
    for filename, size in {
        "LaunchImage.png": 96,
        "LaunchImage@2x.png": 192,
        "LaunchImage@3x.png": 288,
    }.items():
        resized(tile, size).save(IOS_LAUNCH / filename, optimize=True)
    print("ios LaunchImage.imageset (96pt @1x/2x/3x)")


def main() -> None:
    logo = Image.open(LOGO)
    tile = extract_tile(logo)
    print(f"source {logo.size} -> tile {tile.size}")
    write_android_legacy(tile)
    write_android_adaptive(tile)
    write_android_splash(tile)
    write_ios_icons(tile)
    write_ios_launch(tile)


if __name__ == "__main__":
    main()
