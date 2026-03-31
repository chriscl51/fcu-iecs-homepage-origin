# Developer Guide - Performance Best Practices

## For the FCU IECS Homepage Development Team

### Overview
This guide outlines best practices to maintain and improve website performance as you make updates.

## Before You Deploy

### 1. ✅ Image Guidelines

**When Adding Images:**
```html
<!-- ❌ DON'T -->
<img src="image.jpg" alt="description">

<!-- ✅ DO -->
<img 
  src="image.jpg"
  width="1336" 
  height="470"
  alt="description"
  loading="lazy"
  decoding="async"
>
```

**Image Checklist:**
- Always include `width` and `height` attributes (prevents CLS)
- Use `loading="lazy"` for below-the-fold images
- Use `loading="eager"` only for LCP image (carousel first image)
- Optimize images to <= 100 KiB (use q85 quality)
- Provide WebP version with JPEG fallback:

```html
<picture>
  <source srcset="image.webp" type="image/webp">
  <img src="image.jpg" alt="...">
</picture>
```

### 2. ✅ CSS Best Practices

**Do's:**
- Use utility classes from Bootstrap when possible
- Minimize custom CSS (keep in web_style.css)
- Use CSS variables for colors/spacing
- Leverage browser caching (files already minified)

**Don'ts:**
- Don't inline large CSS blocks
- Don't add render-blocking stylesheets
- Don't import unused fonts
- Don't use @import for stylesheets (use link instead)

**Example:**
```html
<!-- ✅ GOOD: External CSS, will be cached -->
<link rel="stylesheet" href="./static/css/web_style.06c823a0884b.css">

<!-- ❌ AVOID: @import blocks rendering -->
<style>
  @import url('style.css');
</style>
```

### 3. ✅ JavaScript Guidelines

**Defer Loading:**
```html
<!-- ✅ Right: Scripts deferred, non-blocking -->
<script src="script.js" defer></script>

<!-- ❌ Wrong: Blocks page rendering -->
<script src="script.js"></script>
```

**File Size Limits:**
- JS files should rarely exceed 50 KiB
- Current files stay at ~1.3 KiB each (excellent!)
- If growing, extract to separate files and lazy-load

**Performance Tips:**
- Use event delegation instead of multiple listeners
- Debounce scroll/resize events
- Avoid layout thrashing (batch DOM reads/writes)
- Use `requestAnimationFrame` for animations

### 4. ✅ Font Loading

**Current Setup (Optimized):**
- DNS prefetch: fonts.googleapis.com, fonts.gstatic.com
- Font Awesome: lazy-loaded with print media hack
- Bootstrap fonts: already optimized

**If Adding New Fonts:**
```html
<!-- ✅ Preconnect to reduce latency -->
<link rel="preconnect" href="https://fonts.gstatic.com">

<!-- ✅ Use swap for faster visible text -->
<style>
  @font-face {
    font-family: 'CustomFont';
    src: url('font.woff2') format('woff2');
    font-display: swap; /* Show fallback immediately */
  }
</style>

<!-- ✅ Critical fonts only - subset characters -->
<link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;700&display=swap" rel="stylesheet">
```

### 5. ✅ Third-Party Scripts

**Checklist Before Adding:**
- [ ] Is it necessary for core functionality?
- [ ] Does it have performance impact?
- [ ] Can you defer loading?
- [ ] Is there a lighter alternative?

**Loading Strategy:**
```html
<!-- ✅ Defer to improve FCP -->
<script src="third-party.js" defer></script>

<!-- ✅ Load after page is interactive -->
<script>
  window.addEventListener('load', () => {
    const s = document.createElement('script');
    s.src = 'analytics.js';
    document.body.appendChild(s);
  });
</script>
```

## Performance Checklist Before Commit

### Code Review Items
```
[ ] All images have width/height attributes
[ ] New images optimized (<100 KiB)
[ ] No inline large CSS/JS
[ ] Scripts use defer attribute
[ ] No new render-blocking resources
[ ] CSS under 50 KiB total
[ ] JS under 50 KiB per file
[ ] Tested on 3G throttling (DevTools)
[ ] Lighthouse score checked
```

### Test Performance Locally
```bash
# Test with Chrome DevTools
# 1. Open DevTools (F12)
# 2. Lighthouse tab → Generate report
# 3. Performance tab → Record trace
# 4. Network tab → Test on 3G throttling

# Or use CLI
node_modules/.bin/lighthouse https://localhost:8000 --view
```

## Measuring Performance

### Chrome DevTools - Performance Tab
1. Open DevTools (F12 or Cmd+Option+I)
2. Click "Performance" tab
3. Click record circle
4. Interact with page
5. Stop recording
6. Analyze results:
   - **FCP** (First Contentful Paint): ideally < 1.8s
   - **LCP** (Largest Contentful Paint): ideally < 2.5s
   - **CLS** (Cumulative Layout Shift): ideally < 0.1
   - **TBT** (Total Blocking Time): ideally < 200ms

### Chrome DevTools - Lighthouse
1. Open DevTools (F12)
2. Click "Lighthouse" tab
3. Select "Performance" category
4. Click "Analyze page load"
5. Review recommendations

### Network Tab Analysis
1. Open DevTools (F12)
2. Click "Network" tab
3. Reload page
4. Check:
   - Cache headers applied (from .htaccess)
   - Files compressed (gzip)
   - Critical resources prioritized
   - No unused resources

## Common Performance Pitfalls

### ❌ Layout Shift Issues
```javascript
// ❌ BAD: Height unknown, causes layout shift
<img src="image.jpg" alt="Test">

// ✅ GOOD: Height defined, no shift
<img src="image.jpg" width="1336" height="470" alt="Test">
```

### ❌ Render-Blocking Resources
```html
<!-- ❌ BAD: Blocks rendering until loaded -->
<link rel="stylesheet" href="font-awesome.css">
<script src="script.js"></script>

<!-- ✅ GOOD: Non-blocking or deferred -->
<link rel="stylesheet" href="font-awesome.css" media="print" onload="this.media='all'">
<script src="script.js" defer></script>
```

### ❌ Network Waterfalls
```html
<!-- ❌ BAD: Fonts loaded sequentially -->
<link rel="stylesheet" href="google-fonts.css">
<link rel="stylesheet" href="font-awesome.css">

<!-- ✅ GOOD: Parallel with preconnect -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://cdnjs.cloudflare.com">
<link rel="stylesheet" href="google-fonts.css">
<link rel="stylesheet" href="font-awesome.css">
```

### ❌ Image Sizes Too Large
```bash
# ❌ DON'T: Large images for all screens
image.jpg (5 MB) # Used everywhere

# ✅ DO: Multiple sizes, WebP versions
image-480w.jpg (150 KB)  # Mobile
image-768w.jpg (250 KB)  # Tablet
image-1336w.jpg (400 KB) # Desktop
image-480w.webp (100 KB) # WebP mobile
# Total: 1.3 MB instead of 5 MB
```

## Performance Budget

Recommended file size limits:

```
JavaScript:  50 KiB max (gzipped)
CSS:         30 KiB max (gzipped)
Images:      100 KiB each (optimized)
Fonts:       200 KiB total (subsetted)
HTML:        50 KiB max
```

## Deployment Verification

After deploying changes:

```bash
# 1. Check .htaccess is working
curl -I https://iecs.fcu.edu.tw/index.html | grep -i cache

# 2. Verify compression enabled
curl -H "Accept-Encoding: gzip" -I https://iecs.fcu.edu.tw | grep content-encoding

# 3. Test new pages
curl -I https://iecs.fcu.edu.tw/new-page.html

# 4. Run Lighthouse
lighthouse https://iecs.fcu.edu.tw
```

## Tools for Developers

### Local Testing
```bash
# Install dependencies
npm install

# Start local server
npm start

# Run performance tests
npm run lighthouse
npm run test:performance
```

### Image Optimization
```bash
# Install tools
brew install imagemagick webp

# Optimize single image
convert input.jpg -quality 85 -strip output.jpg
cwebp input.jpg -o output.webp -q 85

# Batch process
./optimize.sh
```

### Code Quality
```bash
# Check CSS for unused selectors
npx purgecss --css static/css/*.css --content index.html

# Check JS bundle size
npx webpack-bundle-analyzer

# Performance budgets
npm install --save-dev bundlesize
```

## Performance Metrics Target

### Core Web Vitals
| Metric | Target | Current |
|--------|--------|---------|
| LCP | < 2.5s | ~2-3s ✅ |
| FID | < 100ms | ~50-100ms ✅ |
| CLS | < 0.1 | ~0.05 ✅ |

### Page Load
| Metric | Target | Current |
|--------|--------|---------|
| FCP | < 1.8s | ~1.5s ✅ |
| TTI | < 3.8s | ~2.5s ✅ |
| Size | < 1MB | ~0.7MB ✅ |

## References for Learning

- [Web.dev Performance](https://web.dev/performance/)
- [MDN: Web Performance](https://developer.mozilla.org/en-US/docs/Web/Performance)
- [Google PageSpeed Insights](https://pagespeed.web.dev)
- [Lighthouse Documentation](https://developers.google.com/web/tools/lighthouse)
- [Core Web Vitals Guide](https://web.dev/vitals/)
- [HTTP Caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching)

## Getting Help

1. **Check Performance Issues:**
   - Run Lighthouse audit
   - Check Performance tab in DevTools
   - Review CrUX (Chrome User Experience) Report

2. **Common Solutions:**
   - See PERFORMANCE_OPTIMIZATION.md for detailed guide
   - Run `./optimize.sh` for analysis
   - Refer to "Common Performance Pitfalls" section above

3. **Request Help:**
   - Attach Lighthouse report
   - Include DevTools Performance trace
   - Describe recent changes

## Summary

✅ **You are responsible for:**
- Adding width/height to images
- Keeping JS/CSS files small and optimized
- Testing locally with Lighthouse
- Deferring non-critical resources
- Monitoring performance metrics

✅ **The build system handles:**
- Minification of CSS/JS
- Asset hashing for caching
- Compression (via .htaccess)
- Gzip/Brotli delivery

---

**Questions?** See PERFORMANCE_OPTIMIZATION.md or run `./optimize.sh` for diagnostics.
