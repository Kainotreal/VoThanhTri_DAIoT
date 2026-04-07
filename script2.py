import os, json
from PIL import Image

dir_path = r'C:/Users/lequo/Things/ChuyenNganh/IoT/Final/finalfrontend/lib/iconimage'
res = {}

for f in os.listdir(dir_path):
    if not f.endswith('.png'): continue
    filepath = os.path.join(dir_path, f)
    try:
        img = Image.open(filepath).convert('RGB')
        w, h = img.size
        if w < 100 or h < 100: continue
        res[f] = {
            "size": [w, h],
            "center": img.getpixel((w//2, h//2)),
            "top_left": img.getpixel((20, 50))
        }
    except: pass

with open('out.json', 'w') as f:
    json.dump(res, f, indent=2)
