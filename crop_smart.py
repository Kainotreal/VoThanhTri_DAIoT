from PIL import Image
import numpy as np
import os

src = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage"
dst = r"C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/assets"
os.makedirs(dst, exist_ok=True)

def crop_and_save(filename, outname, x, y, w, h):
    img = Image.open(os.path.join(src, filename))
    cropped = img.crop((x, y, x+w, y+h))
    cropped.save(os.path.join(dst, outname))
    print(f"  {outname}: {cropped.size}")

def auto_trim_save(filename, outname, x, y, w, h, bg_color, tolerance=30):
    """Crop region then auto-trim background color, convert non-bg to transparent PNG."""
    img = Image.open(os.path.join(src, filename)).convert("RGBA")
    region = img.crop((x, y, x+w, y+h))
    data = np.array(region)
    r, g, b, a = bg_color[0], bg_color[1], bg_color[2], 255
    mask = (
        (np.abs(data[:,:,0].astype(int) - r) < tolerance) &
        (np.abs(data[:,:,1].astype(int) - g) < tolerance) &
        (np.abs(data[:,:,2].astype(int) - b) < tolerance)
    )
    data[mask, 3] = 0  # make background transparent
    result = Image.fromarray(data)
    # auto-crop transparent border
    bbox = result.getbbox()
    if bbox:
        result = result.crop(bbox)
    result.save(os.path.join(dst, outname))
    print(f"  {outname} (auto-trim): {result.size}")

print("=== Existing screens (fixed) ===")
# SPLASH - extract logo with blue background removed → transparent PNG
# Blue bg = approximately #3B5BFF (59,91,255)
auto_trim_save("image.png", "splash_logo.png", 200, 510, 460, 460, (59, 91, 255), tolerance=40)

# LOGIN icons
# Wave emoji on white bg - keep as is (it's a color image)
crop_and_save("image copy.png", "ic_wave.png", 358, 172, 90, 90)
# Social icons (good crops)
crop_and_save("image copy.png", "ic_google.png", 44, 862, 70, 70)
crop_and_save("image copy.png", "ic_apple.png", 44, 972, 70, 70)
crop_and_save("image copy.png", "ic_facebook.png", 44, 1082, 70, 70)

# HOME
# Weather cloud+sun                
crop_and_save("image copy 2.png", "weather_cloud_sun.png", 330, 150, 260, 210)
# Empty clipboard
crop_and_save("image copy 2.png", "ic_empty_device.png", 195, 580, 220, 200)
# AI Robot - auto-trim gray bg
auto_trim_save("image copy 2.png", "ic_ai_robot.png", 438, 80, 80, 82, (240, 240, 240), tolerance=25)
# Bell icon - auto-trim gray bg  
auto_trim_save("image copy 2.png", "ic_bell.png", 528, 80, 80, 80, (240, 240, 240), tolerance=25)

# ADD DEVICE
crop_and_save("image copy 3.png", "qr_code.png", 62, 348, 492, 492)
crop_and_save("image copy 3.png", "ic_wifi_circle.png", 56, 453, 46, 46)
crop_and_save("image copy 3.png", "ic_bt_circle.png", 116, 453, 46, 46)

# SCAN BG
crop_and_save("image copy 4.png", "scan_bg.png", 0, 0, 623, 1000)

print("\n=== New screen assets ===")
# image copy 5.png (627x1354) - PIN Entry screen (all text, no new icon assets needed)

# image copy 6.png (627x1354) - Connecting screen
# Smart Lamp + loading arc (center image ~ x=90, y=290, w=440, h=440)
crop_and_save("image copy 6.png", "ic_smart_lamp.png", 185, 305, 245, 370)

# image copy 7.png (627x1354) - Connected! screen
# Same lamp image from center but smaller
crop_and_save("image copy 7.png", "ic_smart_lamp_success.png", 130, 395, 355, 450)
# Green check circle at top ~ x=215, y=148, w=192, h=192
crop_and_save("image copy 7.png", "ic_check_success.png", 215, 145, 192, 195)

# image copy 8.png - Home with Devices
# Category card icons
crop_and_save("image copy 8.png", "ic_lightbulb.png", 22, 265, 65, 65)
crop_and_save("image copy 8.png", "ic_camera.png", 175, 265, 65, 65)
crop_and_save("image copy 8.png", "ic_electrical.png", 328, 265, 65, 65)

# image copy 9.png - Device list (Lightning)
# Small lamp images for list items - crop first one
crop_and_save("image copy 9.png", "ic_lamp_round.png", 48, 100, 95, 120)
crop_and_save("image copy 9.png", "ic_lamp_tube.png", 330, 100, 95, 120)

# image copy 10.png - Control Device
# Full lamp for control page
crop_and_save("image copy 10.png", "ic_control_lamp.png", 175, 340, 260, 300)

# image copy 11.png - Smart/Automation (using emoji icons - no asset needed)

print("\nAll done!")
