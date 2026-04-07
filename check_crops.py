from PIL import Image, ImageDraw
import os

src = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage"

# Create annotated versions to check crop positions
CHECKS = [
    ("image.png",       "check_splash.png",  [(235, 680, 390, 360, "logo?")]),
    ("image copy.png",  "check_login.png",   [
        (44, 478, 55, 55, "email"),
        (44, 618, 55, 55, "lock"),
        (388, 188, 68, 68, "wave"),
        (44, 862, 70, 70, "google"),
        (44, 972, 70, 70, "apple"),
        (44, 1082, 70, 70, "fb"),
    ]),
    ("image copy 2.png","check_home.png",    [
        (455, 38, 80, 78, "robot?"),
        (552, 38, 72, 72, "bell?"),
        (330, 150, 260, 210, "cloud"),
        (195, 580, 220, 200, "clipboard"),
    ]),
]

out_dir = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend"

for fname, outname, crops in CHECKS:
    img = Image.open(os.path.join(src, fname)).convert("RGBA")
    draw = ImageDraw.Draw(img)
    for x, y, w, h, label in crops:
        draw.rectangle([x, y, x+w, y+h], outline=(255, 0, 0, 255), width=4)
        draw.text((x+4, y+4), label, fill=(255, 0, 0, 255))
    img.save(os.path.join(out_dir, outname))
    print(f"Saved {outname}")
