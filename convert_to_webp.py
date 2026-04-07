#!/usr/bin/env python3
import re

# Read the HTML file
with open('index.html', 'r', encoding='utf-8') as f:
    html = f.read()

# Counter for replacements
count = 0

# Pattern to match img tags with jpg sources
# This pattern handles various img tag structures
pattern = r'(<img\s+src=")([^"]*\.jpg)(".*?(?:width|height)="[^"]*".*?(?:width|height)="[^"]*".*?\s*/?>)'

def replace_with_picture(match):
    global count
    img_start = match.group(1)
    jpg_src = match.group(2)
    img_rest = match.group(3)
    
    # Check if corresponding webp exists
    webp_src = jpg_src.replace('.jpg', '.webp', 1).replace('.jpg', '')
    
    # Build the picture tag - insert before img tag
    picture_start = f'<picture>\n                                            <source srcset="{webp_src}" type="image/webp">\n                                            '
    picture_end = '\n                                        </picture>'
    
    result = picture_start + img_start + jpg_src + img_rest + picture_end
    count += 1
    return result

# Replace all occurrences
new_html = re.sub(pattern, replace_with_picture, html, flags=re.DOTALL)

print(f"✅ Converted {count} img tags to use WebP format with JPG fallback")

# Write back
with open('index.html', 'w', encoding='utf-8') as f:
    f.write(new_html)

print("✅ HTML file updated successfully")
