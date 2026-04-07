from PIL import Image
import os

src = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage"
dst = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/assets"
os.makedirs(dst, exist_ok=True)

def crop_save(filename, outname, x, y, w, h):
    img = Image.open(os.path.join(src, filename))
    cropped = img.crop((x, y, x+w, y+h))
    cropped.save(os.path.join(dst, outname))
    print(f"Saved {outname}: ({cropped.size})")

# image.png (860x1864) - Splash
# Logo top starts around y=530, not y=680 (it was cut). Full logo: y=525, h=440
crop_save("image.png", "splash_logo.png", 215, 525, 430, 430)

# image copy.png (627x1354) - Login
# Wave emoji: correct at x=388, y=188 ✓ (keep)
crop_save("image copy.png", "ic_wave.png", 358, 172, 90, 90)

# Social icons: CORRECT at y=862/972/1082 ✓ (keep same coords)
crop_save("image copy.png", "ic_google.png", 44, 862, 70, 70)
crop_save("image copy.png", "ic_apple.png", 44, 972, 70, 70)
crop_save("image copy.png", "ic_facebook.png", 44, 1082, 70, 70)

# Email and lock icons - these are INSIDE the fields, not below them
# Email field is at roughly y=430-500, icon is at x=55, y=453, size ~35x35
crop_save("image copy.png", "ic_email.png", 50, 452, 50, 50)
# Lock field is at roughly y=570-640, icon at x=55, y=593
crop_save("image copy.png", "ic_lock.png", 50, 594, 50, 50)

# image copy 2.png (627x1354) - Home
# Robot and bell icons: the header row is at y≈80-145
# Robot at x≈445, y≈85; Bell at x≈540, y≈85
crop_save("image copy 2.png", "ic_ai_robot.png", 440, 82, 75, 75)
crop_save("image copy 2.png", "ic_bell.png", 530, 82, 78, 75)

# Weather cloud+sun: CORRECT ✓ (keep same coords)
crop_save("image copy 2.png", "weather_cloud_sun.png", 330, 150, 260, 210)

# Empty clipboard icon: CORRECT ✓ (keep same coords)
crop_save("image copy 2.png", "ic_empty_device.png", 195, 580, 220, 200)

# image copy 3.png (626x1353) - Add Device
# QR code and wifi/bluetooth circles: looked correct ✓
crop_save("image copy 3.png", "qr_code.png", 62, 348, 492, 492)
crop_save("image copy 3.png", "ic_wifi_circle.png", 58, 455, 45, 45)
crop_save("image copy 3.png", "ic_bt_circle.png", 118, 455, 45, 45)

# image copy 4.png (623x1350) - Scan background
crop_save("image copy 4.png", "scan_bg.png", 0, 0, 623, 1000)

print("\nAll done!")
