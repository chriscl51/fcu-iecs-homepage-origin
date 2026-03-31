#!/bin/bash
# Performance Optimization Script for FCU IECS Homepage
# This script helps generate WebP images and optimize assets

##############################################
# Color Output
##############################################
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

##############################################
# Configuration
##############################################
MEDIA_DIR="./media/img"
OUTPUT_LOG="optimization.log"

##############################################
# Functions
##############################################

print_header() {
    echo -e "${GREEN}======================================${NC}"
    echo -e "${GREEN}$1${NC}"
    echo -e "${GREEN}======================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

##############################################
# Check Dependencies
##############################################
check_dependencies() {
    print_header "Checking Dependencies"
    
    local missing=0
    
    if ! command -v convert &> /dev/null; then
        print_error "ImageMagick (convert) not found. Install: brew install imagemagick"
        missing=1
    else
        print_success "ImageMagick found"
    fi
    
    if ! command -v cwebp &> /dev/null; then
        print_error "libwebp (cwebp) not found. Install: brew install webp"
        missing=1
    else
        print_success "libwebp found"
    fi
    
    if ! command -v gzip &> /dev/null; then
        print_error "gzip not found"
        missing=1
    else
        print_success "gzip found"
    fi
    
    if [ $missing -eq 1 ]; then
        print_warning "Install missing tools and run again"
        return 1
    fi
    
    return 0
}

##############################################
# Generate WebP Images
##############################################
generate_webp() {
    print_header "Converting Images to WebP Format"
    
    local count=0
    local size_before=0
    local size_after=0
    
    for img in $(find "$MEDIA_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \)); do
        if [ ! -f "${img%.*}.webp" ]; then
            cwebp "$img" -o "${img%.*}.webp" -q 85 2>/dev/null
            
            if [ $? -eq 0 ]; then
                count=$((count+1))
                before=$(du -b "$img" | cut -f1)
                after=$(du -b "${img%.*}.webp" | cut -f1)
                saving=$((before - after))
                percent=$((saving * 100 / before))
                
                size_before=$((size_before + before))
                size_after=$((size_after + after))
                
                print_success "Converted: $img → ${img%.*}.webp (saved ${percent}% - $(numfmt --to=iec $saving 2>/dev/null || echo $saving) bytes)"
            fi
        fi
    done
    
    echo ""
    print_success "WebP Conversion Complete: $count images converted"
    echo "Total before: $(numfmt --to=iec $size_before 2>/dev/null || echo $size_before) bytes"
    echo "Total after: $(numfmt --to=iec $size_after 2>/dev/null || echo $size_after) bytes"
    echo "Total savings: $(numfmt --to=iec $((size_before - size_after)) 2>/dev/null || echo $((size_before - size_after))) bytes"
}

##############################################
# Analyze CSS
##############################################
analyze_css() {
    print_header "Analyzing CSS"
    
    local css_file="./static/css/web_style.06c823a0884b.css"
    
    if [ ! -f "$css_file" ]; then
        print_error "CSS file not found: $css_file"
        return 1
    fi
    
    print_warning "CSS Analysis (requires PurgeCSS for accurate results)"
    echo "Current CSS size: $(du -h "$css_file" | cut -f1)"
    echo "Line count: $(wc -l < "$css_file")"
    
    echo ""
    echo "To identify unused CSS, install PurgeCSS:"
    echo "  npm install --save-dev purgecss"
    echo ""
    echo "Run: npx purgecss --css ./static/css/web_style.06c823a0884b.css --content ./index.html --output ./static/css/"
}

##############################################
# Analyze JavaScript
##############################################
analyze_javascript() {
    print_header "Analyzing JavaScript"
    
    echo "JavaScript files:"
    du -h ./static/js/*.js 2>/dev/null || echo "No JS files found"
    
    echo ""
    echo "Third-party scripts via CDN:"
    grep -o 'src="[^"]*cdn[^"]*"' index.html | sort -u
    
    echo ""
    echo "To optimize JS, consider using:"
    echo "  - Webpack or Rollup for bundling"
    echo "  - Terser for minification"
    echo "  - Tree-shaking to remove unused code"
}

##############################################
# Generate Image Statistics
##############################################
generate_image_stats() {
    print_header "Image Statistics"
    
    echo "Images in media/img:"
    find "$MEDIA_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | wc -l
    
    echo ""
    echo "Total size by type:"
    echo "JPEG/PNG:"
    du -sh "$MEDIA_DIR"/*.{jpg,jpeg,png} 2>/dev/null | tail -1 || echo "N/A"
    
    echo "WebP:"
    du -sh "$MEDIA_DIR"/*.webp 2>/dev/null | tail -1 || echo "None yet"
    
    echo ""
    echo "Largest images:"
    find "$MEDIA_DIR" -type f -exec ls -lh {} + 2>/dev/null | sort -k5 -hr | head -10 | awk '{print $9, "(" $5 ")"}'
}

##############################################
# Check Compression
##############################################
check_compression() {
    print_header "Checking Compression Status"
    
    if [ -f "./.htaccess" ]; then
        print_success ".htaccess file exists"
        
        if grep -q "mod_deflate" ./.htaccess; then
            print_success "gzip compression configured"
        else
            print_warning "gzip compression not configured in .htaccess"
        fi
        
        if grep -q "mod_expires" ./.htaccess; then
            print_success "Caching policy configured"
        else
            print_warning "Caching policy not configured in .htaccess"
        fi
    else
        print_error ".htaccess not found - see PERFORMANCE_OPTIMIZATION.md"
    fi
}

##############################################
# Generate Report
##############################################
generate_report() {
    print_header "Generating Optimization Report"
    
    {
        echo "FCU IECS Homepage - Performance Optimization Report"
        echo "Generated: $(date)"
        echo ""
        echo "=== Current Status ==="
        echo ""
        
        echo "## CSS Files:"
        ls -lh ./static/css/*.css 2>/dev/null || echo "No CSS files"
        
        echo ""
        echo "## JavaScript Files:"
        ls -lh ./static/js/*.js 2>/dev/null || echo "No JS files"
        
        echo ""
        echo "## Image Statistics:"
        find "$MEDIA_DIR" -type f | wc -l | xargs echo "Total images:"
        du -sh "$MEDIA_DIR" | xargs echo "Total size:"
        
        echo ""
        echo "## WebP Conversion Progress:"
        find "$MEDIA_DIR" -name "*.webp" | wc -l | xargs echo "WebP images:"
        
        echo ""
        echo "## Configuration:"
        [ -f "./.htaccess" ] && echo ".htaccess: present" || echo ".htaccess: missing"
        
    } | tee "$OUTPUT_LOG"
    
    print_success "Report saved to: $OUTPUT_LOG"
}

##############################################
# Main Menu
##############################################
show_menu() {
    echo ""
    echo "FCU IECS Performance Optimization Toolkit"
    echo "=========================================="
    echo "1. Check Dependencies"
    echo "2. Generate WebP Images"
    echo "3. Analyze CSS"
    echo "4. Analyze JavaScript"
    echo "5. Image Statistics"
    echo "6. Check Compression Setup"
    echo "7. Generate Report"
    echo "8. Run Full Optimization Suite"
    echo "9. Exit"
    echo ""
    read -p "Select option (1-9): " choice
}

##############################################
# Full Suite
##############################################
full_suite() {
    check_dependencies && \
    generate_image_stats && \
    generate_webp && \
    analyze_css && \
    analyze_javascript && \
    check_compression && \
    generate_report
}

##############################################
# Main Loop
##############################################
main() {
    while true; do
        show_menu
        
        case $choice in
            1) check_dependencies ;;
            2) check_dependencies && generate_webp ;;
            3) analyze_css ;;
            4) analyze_javascript ;;
            5) generate_image_stats ;;
            6) check_compression ;;
            7) generate_report ;;
            8) full_suite ;;
            9) print_success "Goodbye!"; exit 0 ;;
            *) print_error "Invalid option. Please select 1-9." ;;
        esac
    done
}

# Run main if script is executed directly
if [ "${BASH_SOURCE[0]}" == "${0}" ]; then
    main
fi
