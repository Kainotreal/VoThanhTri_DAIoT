import os
from PIL import Image

dir_path = r'C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage'

def identify_images():
    for f in os.listdir(dir_path):
        if not f.endswith('.png'): continue
        
        filepath = os.path.join(dir_path, f)
        try:
            img = Image.open(filepath).convert('RGB')
            w, h = img.size
            if w < 100 or h < 100: continue
            
            # Sample center pixel, top-left, top-right
            center = img.getpixel((w//2, h//2))
            top_left = img.getpixel((20, 40))
            
            print(f"{f} - Size: {w}x{h} - Center: {center} - TopLeft: {top_left}")
        except Exception as e:
            print(f"Error {f}: {e}")

if __name__ == '__main__':
    identify_images()
