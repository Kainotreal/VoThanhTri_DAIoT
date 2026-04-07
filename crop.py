import os
from PIL import Image

src_dir = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage"
dst_dir = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/assets"
os.makedirs(dst_dir, exist_ok=True)

crops = [
    ("image.png", "splash_logo.png", 325, 750, 210, 210),
    ("image copy 2.png", "weather_cloud.png", 380, 170, 180, 150),
    ("image copy.png", "hand_wave.png", 390, 200, 60, 60),
    ("image copy 3.png", "qr_code.png", 73, 350, 480, 480),
]

for src, dst, x, y, w, h in crops:
    img_path = os.path.join(src_dir, src)
    if not os.path.exists(img_path):
        print(f"Not found: {img_path}")
        continue
    img = Image.open(img_path)
    cropped = img.crop((x, y, x + w, y + h))
    cropped.save(os.path.join(dst_dir, dst))
    print(f"Saved {dst}")
