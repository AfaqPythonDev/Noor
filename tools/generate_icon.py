import os
import math
from PIL import Image, ImageDraw

ICON_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'assets', 'icon')
os.makedirs(ICON_DIR, exist_ok=True)

SIZE = 512

def create_background():
    img = Image.new("RGBA", (SIZE, SIZE))
    draw = ImageDraw.Draw(img)
    
    # Deep emerald radial/linear gradient
    for y in range(SIZE):
        r = int(0x0B + (0x14 - 0x0B) * (y / SIZE))
        g = int(0x3D + (0x5A - 0x3D) * (y / SIZE))
        b = int(0x2E + (0x43 - 0x2E) * (y / SIZE))
        draw.line([(0, y), (SIZE, y)], fill=(r, g, b, 255))
        
    img.save(os.path.join(ICON_DIR, 'icon_bg.png'))
    print("Generated icon_bg.png")
    return img

def create_foreground():
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    gold = (212, 175, 55, 255) # Gold #D4AF37
    
    # Draw glowing light rays in center
    cx, cy = SIZE // 2, SIZE // 2
    for angle in range(0, 360, 20):
        rad = math.radians(angle)
        x2 = cx + int(180 * math.cos(rad))
        y2 = cy + int(180 * math.sin(rad))
        draw.line([(cx, cy), (x2, y2)], fill=(212, 175, 55, 30), width=4)

    # Crescent Moon
    draw.arc([cx - 50, cy - 140, cx + 50, cy - 40], start=30, end=270, fill=gold, width=8)
    
    # Open Mushaf (Book) Silhouette
    # Left page
    draw.polygon([
        (cx - 100, cy + 40),
        (cx - 10, cy + 10),
        (cx - 10, cy - 30),
        (cx - 100, cy - 10)
    ], outline=gold, fill=(212, 175, 55, 60))
    
    # Right page
    draw.polygon([
        (cx + 10, cy + 10),
        (cx + 100, cy + 40),
        (cx + 100, cy - 10),
        (cx + 10, cy - 30)
    ], outline=gold, fill=(212, 175, 55, 60))
    
    # Book stand / Rehal legs
    draw.line([(cx - 80, cy + 35), (cx + 60, cy + 100)], fill=gold, width=8)
    draw.line([(cx + 80, cy + 35), (cx - 60, cy + 100)], fill=gold, width=8)

    img.save(os.path.join(ICON_DIR, 'icon_fg.png'))
    print("Generated icon_fg.png")
    return img

def main():
    bg = create_background()
    fg = create_foreground()
    
    # Full composited icon
    full = Image.alpha_composite(bg, fg)
    full.save(os.path.join(ICON_DIR, 'icon.png'))
    print("Generated icon.png")

if __name__ == '__main__':
    main()
