#!/bin/bash
# Image Optimization Script - Convert images to WebP format
# Usage: ./convert-to-webp.sh [quality] [output-suffix]
# Example: ./convert-to-webp.sh 85 .webp

set -e

QUALITY="${1:-85}"
SUFFIX="${2:-.webp}"
MEDIA_DIR="./media/img"
PROCESSED=0
SKIPPED=0

echo "🎯 Starting image conversion to WebP format..."
echo "📊 Quality: $QUALITY | Suffix: $SUFFIX"
echo "📁 Processing: $MEDIA_DIR"
echo ""

# Check if cwebp is installed
if ! command -v cwebp &> /dev/null; then
    echo "❌ Error: cwebp is not installed"
    echo "Install with: brew install webp (macOS) or apt-get install webp (Ubuntu)"
    exit 1
fi

# Check if imagemagick convert is available for fallback
if ! command -v convert &> /dev/null; then
    echo "⚠️  Warning: ImageMagick 'convert' not found, will use cwebp only"
fi

# Find and convert JPEG images
echo "🔄 Converting JPEG images..."
find "$MEDIA_DIR" -type f \( -name "*.jpg" -o -name "*.jpeg" \) ! -name "*$SUFFIX" | while read -r img; do
    if [ -f "$img$SUFFIX" ]; then
        echo "⏭️  Skipped: $(basename "$img") (WebP exists)"
        ((SKIPPED++))
    else
        echo "⏳ Converting: $(basename "$img")..."
        if cwebp -q "$QUALITY" "$img" -o "$img$SUFFIX" 2>/dev/null; then
            original_size=$(stat -f%z "$img" 2>/dev/null || stat -c%s "$img" 2>/dev/null)
            webp_size=$(stat -f%z "$img$SUFFIX" 2>/dev/null || stat -c%s "$img$SUFFIX" 2>/dev/null)
            savings=$(( (original_size - webp_size) * 100 / original_size ))
            echo "✅ Done: $(basename "$img$SUFFIX") ($(( original_size / 1024 ))KB → $(( webp_size / 1024 ))KB, -${savings}%)"
            ((PROCESSED++))
        else
            echo "❌ Failed: $(basename "$img")"
        fi
    fi
done

# Find and convert PNG images
echo ""
echo "🔄 Converting PNG images..."
find "$MEDIA_DIR" -type f -name "*.png" ! -name "*$SUFFIX" | while read -r img; do
    if [ -f "$img$SUFFIX" ]; then
        echo "⏭️  Skipped: $(basename "$img") (WebP exists)"
        ((SKIPPED++))
    else
        echo "⏳ Converting: $(basename "$img")..."
        if cwebp -q "$QUALITY" "$img" -o "$img$SUFFIX" 2>/dev/null; then
            original_size=$(stat -f%z "$img" 2>/dev/null || stat -c%s "$img" 2>/dev/null)
            webp_size=$(stat -f%z "$img$SUFFIX" 2>/dev/null || stat -c%s "$img$SUFFIX" 2>/dev/null)
            savings=$(( (original_size - webp_size) * 100 / original_size ))
            echo "✅ Done: $(basename "$img$SUFFIX") ($(( original_size / 1024 ))KB → $(( webp_size / 1024 ))KB, -${savings}%)"
            ((PROCESSED++))
        else
            echo "❌ Failed: $(basename "$img")"
        fi
    fi
done

echo ""
echo "📈 Summary:"
echo "✅ Converted: $PROCESSED images"
echo "⏭️  Skipped: $SKIPPED images"
echo ""
echo "💡 Next steps:"
echo "1. Update img src attributes to use <picture> tags with WebP sources"
echo "2. Test in browser - WebP should serve automatically if .htaccess is configured"
echo "3. Verify with Chrome DevTools Network tab (check Content-Type header)"
echo ""
echo "🚀 Estimated total savings: ~676 KiB on image delivery"
exit 0
