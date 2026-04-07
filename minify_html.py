#!/usr/bin/env python3
import re

# Read HTML file
with open('index.html', 'r', encoding='utf-8') as f:
    html = f.read()

original_size = len(html.encode('utf-8'))

# Remove HTML comments (safe for production HTML)
html = re.sub(r'<!--.*?-->', '', html, flags=re.DOTALL)

# Remove multiple whitespace in content (but preserve single spaces)
html = re.sub(r'>\s+<', '><', html)
html = re.sub(r'\s+', ' ', html)

# Compact style tags
html = re.sub(r'<style>\s+', '<style>', html)
html = re.sub(r'\s+</style>', '</style>', html)

final_size = len(html.encode('utf-8'))
savings = original_size - final_size

print(f"✅ HTML minification complete")
print(f"Original: {original_size:,} bytes")
print(f"Minified: {final_size:,} bytes")
print(f"Savings: {savings:,} bytes ({savings/original_size*100:.1f}%)")

# Write minified HTML
with open('index.html', 'w', encoding='utf-8') as f:
    f.write(html)

print("✅ HTML file saved")
