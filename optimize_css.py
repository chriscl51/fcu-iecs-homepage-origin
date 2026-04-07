#!/usr/bin/env python3
import re

# Read CSS file
with open('static/css/web_style.06c823a0884b.css', 'r', encoding='utf-8') as f:
    css = f.read()

# Patterns for unused sections (homepage doesn't use these)
unused_patterns = [
    r'\.section-404-not-found[^}]*}(?:@media[^}]*}[^}]*})*',
    r'\.section-500-error[^}]*}(?:@media[^}]*}[^}]*})*',
    r'\.section-path_bar-path_bar[^}]*}(?:@media[^}]*})*\.section-path_bar[^}]*})*(?:@media[^}]*})*(?:\.section-path[^}]*})*)*',
    r'\.section-news_list-news_list[^}]*}',
    r'\.section-competition_list-competition_list[^}]*}',
    r'\.section-resource-resource[^}]*}',
]

original_size = len(css)
removed_count = 0

# Remove patterns one by one with looser matching
sections_to_remove = [
    '.section-404-not-found div.row',
    '.section-404-not-found .backbutton',
    '.section-404-not-found div.text-rwd p',
    '.section-500-error div.row',
    '.section-500-error .backbutton',
    '.section-500-error div.text-rwd p',
    '.section-path_bar-path_bar',
    '.section-path_bar-path_bar:after',
    '.section-path_bar-path_bar .page_bar-title',
    '.section-path_bar-path_bar .title-wrapper',
    '.section-path_bar-path_bar h1',
    '.section-path_bar-path_bar .breadcrumb',
    '.section-path_bar-path_bar .breadcrumb a',
    '.section-path_bar-path_bar .breadcrumb>li+li:before',
    '.section-path_bar-path_bar .breadcrumb li',
    '.section-news_list-news_list a',
    '.section-news_list-news_list .clickable:hover',
    '.section-competition_list-competition_list a',
    '.section-competition_list-competition_list .clickable:hover',
    '.section-resource-resource h4',
    '.section-resource-resource .font-style ul',
    '.section-resource-resource .font-style ul a',
    '.section-resource-resource .font-style ul a:hover',
]

# Use simple string replacement for minified CSS
# Find and remove complete rule blocks
new_css = css

# Remove each section - be more careful with minified CSS
for pattern in unused_patterns:
    matches = list(re.finditer(pattern, new_css))
    for match in reversed(matches):  # Process in reverse to maintain positions
        segment = new_css[match.start():match.end()]
        print(f"Removing: {segment[:60]}...")
        new_css = new_css[:match.start()] + new_css[match.end():]
        removed_count += 1

final_size = len(new_css)
savings = original_size - final_size

print(f"\n✅ Removed {removed_count} unused CSS sections")
print(f"Original: {original_size:,} bytes")
print(f"Optimized: {final_size:,} bytes")
print(f"Savings: {savings:,} bytes ({savings/original_size*100:.1f}%)")

# Write back
with open('static/css/web_style.06c823a0884b.css', 'w', encoding='utf-8') as f:
    f.write(new_css)

print("✅ CSS file optimized")
