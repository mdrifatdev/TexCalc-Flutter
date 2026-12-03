#!/usr/bin/env python3
"""Generate TexCalc launcher icons.

Why this exists: the launcher icon PNG/ICO files are binary, so they are
not stored in the git repo (they are generated here instead). The GitHub
Actions build runs this script before `flutter build`, so a fresh checkout
always has the icons it needs.

Design: amber (#f59e0b, the app accent) rounded square with a white "T"
drawn as simple rectangles, so it renders identically on every runner
without needing a font file.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
AMBER = (245, 158, 11, 255)
WHITE = (255, 255, 255, 255)


def make_icon(size: int) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    radius = max(2, size // 5)
    draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=AMBER)
    # White "T": top bar + stem, sized relative to the icon.
    bar_h = max(2, size * 16 // 100)
    bar_w = size * 62 // 100
    stem_w = max(2, size * 18 // 100)
    top = size * 22 // 100
    left = (size - bar_w) // 2
    draw.rectangle([left, top, left + bar_w, top + bar_h], fill=WHITE)
    stem_left = (size - stem_w) // 2
    draw.rectangle(
        [stem_left, top + bar_h, stem_left + stem_w, size * 78 // 100], fill=WHITE
    )
    return img


def save(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, format="PNG")
    print(f"wrote {path.relative_to(ROOT)} {img.size}")


def main() -> None:
    targets: list[tuple[int, Path]] = []

    # Android launcher icons.
    android = ROOT / "android/app/src/main/res"
    for folder, px in [
        ("mipmap-mdpi", 48),
        ("mipmap-hdpi", 72),
        ("mipmap-xhdpi", 96),
        ("mipmap-xxhdpi", 144),
        ("mipmap-xxxhdpi", 192),
    ]:
        targets.append((px, android / folder / "ic_launcher.png"))

    # iOS AppIcon (sizes from Contents.json: size x scale).
    ios_icon = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for name, px in [
        ("Icon-App-20x20@1x.png", 20),
        ("Icon-App-20x20@2x.png", 40),
        ("Icon-App-20x20@3x.png", 60),
        ("Icon-App-29x29@1x.png", 29),
        ("Icon-App-29x29@2x.png", 58),
        ("Icon-App-29x29@3x.png", 87),
        ("Icon-App-40x40@2x.png", 80),
        ("Icon-App-40x40@3x.png", 120),
        ("Icon-App-60x60@2x.png", 120),
        ("Icon-App-60x60@3x.png", 180),
        ("Icon-App-76x76@1x.png", 76),
        ("Icon-App-76x76@2x.png", 152),
        ("Icon-App-83.5x83.5@2x.png", 167),
        ("Icon-App-1024x1024@1x.png", 1024),
    ]:
        targets.append((px, ios_icon / name))

    # macOS AppIcon.
    mac_icon = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    for px in [16, 32, 64, 128, 256, 512, 1024]:
        targets.append((px, mac_icon / f"app_icon_{px}.png"))

    # Web icons + favicon.
    web = ROOT / "web"
    for name, px in [
        ("favicon.png", 32),
        ("icons/Icon-192.png", 192),
        ("icons/Icon-512.png", 512),
        ("icons/Icon-maskable-192.png", 192),
        ("icons/Icon-maskable-512.png", 512),
    ]:
        targets.append((px, web / name))

    for px, path in targets:
        save(make_icon(px), path)

    # Windows icon (.ico with several sizes in one file).
    ico_path = ROOT / "windows/runner/resources/app_icon.ico"
    ico_path.parent.mkdir(parents=True, exist_ok=True)
    base = make_icon(256)
    base.save(ico_path, format="ICO", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])
    print(f"wrote {ico_path.relative_to(ROOT)}")

    # iOS launch images are 1x1 placeholders in this project; recreate them
    # if they are missing so Xcode has the referenced files.
    launch = ROOT / "ios/Runner/Assets.xcassets/LaunchImage.imageset"
    for name in ["LaunchImage.png", "LaunchImage@2x.png", "LaunchImage@3x.png"]:
        path = launch / name
        if not path.exists():
            path.parent.mkdir(parents=True, exist_ok=True)
            Image.new("RGBA", (1, 1), (0, 0, 0, 0)).save(path, format="PNG")
            print(f"wrote {path.relative_to(ROOT)} (1, 1)")

    print(f"Done: generated {len(targets) + 1} icon files.")


if __name__ == "__main__":
    main()
