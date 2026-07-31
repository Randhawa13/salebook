#!/usr/bin/env python3
"""Generate launcher icon: BLUE background, WHITE receipt icon."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SIZE = 1024
BLUE = (37, 99, 235)   # #2563EB
WHITE = (255, 255, 255)
FONT_PATH = "/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
ICON_CODEPOINT = 0xe50d  # Icons.receipt_long

def main():
    font_size = 600
    font = ImageFont.truetype(FONT_PATH, font_size)

    icon_char = chr(ICON_CODEPOINT)
    bbox = font.getbbox(icon_char)
    iw, ih = bbox[2] - bbox[0], bbox[3] - bbox[1]

    ix = (SIZE - iw) // 2 - bbox[0]
    iy = (SIZE - ih) // 2 - bbox[1]

    # Blue background
    img = Image.new('RGBA', (SIZE, SIZE), (*BLUE, 255))
    draw = ImageDraw.Draw(img)

    # White receipt icon
    draw.text((ix, iy), icon_char, font=font, fill=WHITE)

    img.save('/Users/MAC/jagjot/salebook/salebook/assets/images/app_icon.png')

    # Foreground: white icon only (no bg)
    fg = Image.new('RGBA', (SIZE, SIZE), (0,0,0,0))
    fd = ImageDraw.Draw(fg)
    fd.text((ix, iy), icon_char, font=font, fill=WHITE)
    fg.save('/Users/MAC/jagjot/salebook/salebook/assets/images/app_icon_foreground.png')

    print("Done")

if __name__ == '__main__':
    main()
