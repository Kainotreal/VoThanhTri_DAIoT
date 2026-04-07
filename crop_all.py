from PIL import Image
import os

src = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage"
dst = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/assets"
os.makedirs(dst, exist_ok=True)

def crop_save(filename, outname, x, y, w, h):
    img = Image.open(os.path.join(src, filename))
    cropped = img.crop((x, y, x+w, y+h))
    cropped.save(os.path.join(dst, outname))
    print(f"Saved {outname} ({cropped.size})")

# image.png (860x1864) = Splash screen
# Logo (pentagon with wifi) is in center, roughly x=230, y=680, 400x360
crop_save("image.png", "splash_logo.png", 235, 680, 390, 360)

# image copy.png (627x1354) = Login screen  
# Google icon circle  ~x=44, y=858, 70x70
crop_save("image copy.png", "ic_google.png", 44, 858, 70, 70)
# Apple icon  ~x=44, y=968, 70x70
crop_save("image copy.png", "ic_apple.png", 44, 968, 70, 70)
# Facebook icon  ~x=44, y=1078, 70x70
crop_save("image copy.png", "ic_facebook.png", 44, 1078, 70, 70)
# Wave hand emoji ~x=390, y=190, 65x65
crop_save("image copy.png", "ic_wave.png", 388, 185, 68, 68)
# Email icon (envelope) ~x=44, y=480, 50x50
crop_save("image copy.png", "ic_email.png", 44, 480, 55, 55)
# Lock icon ~x=44, y=620, 50x50
crop_save("image copy.png", "ic_lock.png", 44, 620, 55, 55)

# image copy 2.png (627x1354) = Home Empty State
# Weather cloud+sun (right side of weather card) ~x=340, y=155, 250x200
crop_save("image copy 2.png", "weather_cloud_sun.png", 330, 150, 260, 210)
# AI robot icon (top-right header) ~x=460, y=40, 80x80
crop_save("image copy 2.png", "ic_ai_robot.png", 455, 38, 80, 78)
# Bell icon (notification) ~x=555, y=40, 70x70
crop_save("image copy 2.png", "ic_bell.png", 552, 38, 72, 72)
# Mic icon (floating) ~x=390, y=1100, 70x70
crop_save("image copy 2.png", "ic_mic.png", 388, 1100, 70, 70)
# Empty clipboard state image
crop_save("image copy 2.png", "ic_empty_device.png", 195, 580, 220, 200)

# image copy 3.png (626x1353) = Add Device with QR
# QR code crop (full QR, ~x=62, y=350, 490x490)
crop_save("image copy 3.png", "qr_code.png", 62, 348, 492, 492)
# Wifi circle icon (small blue) ~x=58, y=458, 45x45
crop_save("image copy 3.png", "ic_wifi_circle.png", 58, 455, 45, 45)
# Bluetooth circle icon ~x=118, y=458, 45x45
crop_save("image copy 3.png", "ic_bt_circle.png", 118, 455, 45, 45)

# image copy 4.png (623x1350) = Scan Device (camera background)
# Full background image for scanner
crop_save("image copy 4.png", "scan_bg.png", 0, 0, 623, 1000)

print("All done!")
