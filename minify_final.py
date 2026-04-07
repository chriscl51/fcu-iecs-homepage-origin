#!/usr/bin/env python3
import re

with open('index.html', 'r', encoding='utf-8') as f:
    html = f.read()

original_size = len(html.encode('utf-8'))

# 1. Remove all HTML comments
html = re.sub(r'<!--[\s\S]*?-->', '', html)

# 2. Remove newlines and extra whitespace between tags
html = re.sub(r'>\s+<', '><', html)

# 3. Remove excessive whitespace in content (but keep single spaces)
html = re.sub(r'  +', ' ', html)

# 4. Collapse whitespace in CSS style tags
html = re.sub(r'<style[^>]*>\s*', '<style>', html)
html = re.sub(r'\s*</style>', '</style>', html)

# 5. Minify CSS inline (remove spaces around {}, :, ;, etc)
html = re.sub(r'{\s+', '{', html)
html = re.sub(r':\s+', ':', html) 
html = re.sub(r';\s*}', '}', html)
html = re.sub(r';\s+', ';', html)

# 6. Remove whitespace after <
html = re.sub(r'<\s+([a-z])', r'<\1', html)

final_size = len(html.encode('utf-8'))
savings = original_size - final_size
percent = (savings / original_size) * 100

print(f"✅ HTML Minification Complete")
print(f"Before: {original_size:,} bytes")  
print(f"After:  {final_size:,} bytes")
print(f"Savings: {savings:,} bytes ({percent:.1f}%)")

with open('index.html', 'w', encoding='utf-8') as f:
    f.write(html)

print("✅ index.html minified and saved")
