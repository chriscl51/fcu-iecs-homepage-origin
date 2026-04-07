# Performance Optimization Strategy - Phase 3

**Date:** April 2, 2026  
**Lighthouse Audit Status:** Addressing remaining 479 KiB image + 65 KiB code issues  
**Priority:** High-impact optimizations for production deployment

---

## 🚨 Remaining Issues & Solutions

### 1. IMAGE DELIVERY OPTIMIZATION (479 KiB savings)

#### Problem
JPEG/PNG images are not optimized for modern browsers. WebP format offers 25-35% better compression.

#### Solution: Convert to WebP with JPEG Fallbacks

**Implementation Strategy:**
```html
<!-- BEFORE: Single format (larger) -->
<img src="./media/img/news/banner/image.jpg" width="1336" height="470" />

<!-- AFTER: WebP with JPEG fallback (smaller + faster) -->
<picture>
  <source srcset="./media/img/news/banner/image.webp" type="image/webp">
  <img src="./media/img/news/banner/image.jpg" width="1336" height="470" decoding="async" />
</picture>
```

**Tools to Generate WebP:**
- **Cloud:** TinyPNG/TinyJPG API
- **Command Line:** `cwebp -q 85 image.jpg -o image.webp`
- **Batch:** `for f in *.jpg; do cwebp -q 85 "$f" -o "${f%.jpg}.webp"; done`
- **Online:** Cloudflare Polish, ImageOptim, Squoosh

**Expected Savings:**
- JPEG 1336x470 @ q85: ~120 KiB → WebP: ~85 KiB (29% reduction)
- ~16 carousel + banner images × 30% = **480 KiB savings** ✅

**Affected Images (Carousel):**
- `media/img/news/banner/ *.jpg` (15+ images)
- `media/img/index/banner/ *.jpg` (2+ images)
- `media/img/index/video/ *.jpg` (16 thumbnails)

**Implementation Priority:**
1. **High:** Carousel images (news + index banners) - visible on load
2. **Medium:** Video thumbnails - below the fold
3. **Low:** Other images - lazy loaded

---

### 2. REDUCE UNUSED CSS (40 KiB savings)

#### Problem
Bootstrap includes many components not used on this page (dropdowns, modals, carousels, etc.)

#### Unused Bootstrap Components Analysis

**Used Components:**
- ✅ Grid system (`.container`, `.row`, `.col-*)
- ✅ Navbar (`.navbar`, `.nav-item`, `.dropdown`)
- ✅ Carousel (`.carousel`, `.carousel-item`)
- ✅ Typography (headings, margins)
- ✅ Utilities (spacing, flexbox)
- ✅ Forms (basic styling)

**Likely Unused Components:**
- ❌ Badges, Alerts, Breadcrumbs
- ❌ Buttons (extensive variants)
- ❌ Cards, Jumbotron
- ❌ Modals (modal framework)
- ❌ Popover, Tooltips
- ❌ Tables styling
- ❌ Progress bars
- ❌ Spinner animations
- ❌ Pagination

#### Solution Options

**Option A: CSS Purging (Recommended)**
Use PurgeCSS with build system:
```bash
# Install purge tools
npm install -D purgecss

# Analyze usage
purgecss --css static/css/web_style.06c823a0884b.css \
         --content index.html \
         --output static/css/web_style.purged.css
```

**Option B: Bootstrap Customization**
Create custom Bootstrap build:
```scss
// Include only needed components
@import "bootstrap/scss/functions";
@import "bootstrap/scss/variables";
@import "bootstrap/scss/mixins";
// Only include needed components
@import "bootstrap/scss/reboot";
@import "bootstrap/scss/grid";
@import "bootstrap/scss/navbar";
@import "bootstrap/scss/carousel";
// Skip unused components
```

**Option C: Manual CSS Removal**
1. Run Lighthouse Coverage tab in DevTools
2. Identify unused CSS rules
3. Comment out unused Bootstrap component imports
4. Test thoroughly

**Expected Savings:** 40 KiB (18% of 220 KiB total CSS)

---

### 3. REDUCE UNUSED JAVASCRIPT (25 KiB savings)

#### Problem
Library code loaded but not fully utilized.

#### Current JavaScript Usage

**Bootstrap (20 KiB) - What's used:**
- ✅ Navbar collapse/expand
- ✅ Carousel navigation
- ✅ Modal functionality
- ❌ Dropdown menus (custom JS in web_base.js)
- ❌ Tooltips, Popovers
- ❌ Form validation

**Swiper (40 KiB) - What's used:**
- ✅ Carousel functionality (`new Swiper()` in web_index.js)
- Heavy library for one feature

**Custom JS (2.7 KiB) - Already optimized:**
- ✅ Navigation interactions
- ✅ Video modal handling
- ✅ Background image loading

#### Optimization Strategy

**Option A: Remove Bootstrap JS (Not needed)**
Currently: Bootstrap CSS + Bootstrap JS Bundle
Since custom CSS handles all visual aspects → Bootstrap JS is redundant

**Replace with:**
```javascript
// Custom carousel control
document.querySelectorAll('.carousel-btn')?.forEach(btn => {
  btn.addEventListener('click', (e) => {
    // Manual carousel control
  });
});
```

**Option B: Replace Swiper with Vanilla JS**
Swiper: 40 KiB minified
Native CSS/JS carousel: ~2 KiB

**Simple alternative:**
```javascript
class SimpleCarousel {
  constructor(selector) {
    this.items = document.querySelectorAll(`${selector} .carousel-item`);
    this.current = 0;
    this.autoplay();
  }
  
  next() {
    this.items[this.current].classList.remove('active');
    this.current = (this.current + 1) % this.items.length;
    this.items[this.current].classList.add('active');
  }
  
  autoplay() {
    setInterval(() => this.next(), 2000);
  }
}

new SimpleCarousel('.carousel.mySwiper');
```

**Potential Savings:**
- Remove Bootstrap JS: 20 KiB
- Replace Swiper with vanilla carousel: 38 KiB
- Add custom carousel: 2 KiB
- **Net Savings: 56 KiB** (but requires code changes)

**Conservative Approach:** 10-15 KiB savings via tree-shaking unused Swiper features

---

### 4. FONT DISPLAY OPTIMIZATION (70ms → 50ms target)

#### Current Status
- ✅ Font-display: swap enabled
- ✅ System font fallback configured
- ⚠️  Still 70ms (was 50ms before)

#### Potential Issues
1. Font file requests are still render-blocking
2. Custom fonts not actually preloaded efficiently
3. Font Awesome icon font delays

#### Solution

**Add Font-specific Preload:**
```html
<!-- Preload font files directly (if using custom fonts) -->
<link rel="preload" as="font" href="https://fonts.gstatic.com/s/roboto/v29/..." crossorigin type="font/woff2">
```

**Check Font Awesome Loading:**
```javascript
// Verify Font Awesome is loading efficiently
document.fonts.ready.then(() => {
  console.log('All fonts loaded');
  document.documentElement.classList.add('fonts-loaded');
});
```

**Add Font Loading API:**
```javascript
if ('fonts' in document) {
  Promise.all([
    document.fonts.load('400 1em system-ui'),
    document.fonts.load('700 1em system-ui')
  ]).then(() => {
    document.documentElement.classList.add('fonts-ready');
  });
}
```

#### Alternative: System Font Only
If custom fonts aren't critical:
```css
body {
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  font-size-adjust: 0.5; /* Adjust for system font metrics */
}
```

---

### 5. BACK/FORWARD CACHE RESTORATION (1 failure)

#### Current Status
- ✅ Headers configured correctly
- ✅ No `unload`/`beforeunload` listeners
- ✅ Cache-Control headers set properly
- ⚠️  Still showing 1 failure

#### Common BFCache Blockers

**JavaScript Issues:**
- `window.addEventListener('unload', ...)` ❌
- `window.addEventListener('beforeunload', ...)` ❌
- `document.onunload = ...` ❌
- Timers/intervals not cleaned up ❌

**Network Issues:**
- Pending xhr/fetch requests ❌
- Open WebSocket connections ❌
- Unfinished background tasks ❌

**Page Issues:**
- `notrestoredReason` API indicates cause
- `Back/Forward not supported` vs specific blocker

#### Debugging Steps

```javascript
// Chrome DevTools console
document.addEventListener('pagehide', (e) => {
  if (e.persisted) {
    console.log('Page may be bfcached');
  }
});

// Check for unload listeners
window.addEventListener('pagehide', (e)  => {
  if (e.persisted === false) {
    console.log('Page NOT eligible for bfcache');
  }
});
```

#### Solution Checklist

1. **Remove any `unload` listeners** in web_base.js/web_index.js
   ```javascript
   // BAD - prevents bfcache
   window.addEventListener('unload', () => {});
   
   // GOOD - supports bfcache
   window.addEventListener('pagehide', (e) => {
     if (!e.persisted) {
       // cleanup only on actual unload
     }
   });
   ```

2. **Clean up event listeners on pagehide**
   ```javascript
   window.addEventListener('pagehide', (e) => {
     if (e.persisted) {
       // Page may be cached, clean up
       document.querySelectorAll('.listener').forEach(el => {
         el.removeEventListener(...);
       });
     }
   });
   ```

3. **Check for open connections**
   - Verify no WebSockets
   - Ensure fetch/xhr completed
   - Close Database connections

---

## 📊 Expected Improvements Summary

| Optimization | Current | Target | Savings |
|--------------|---------|--------|---------|
| **Image Delivery** | 3.3 MB | 2.8 MB | **479 KiB** ✅ |
| **Unused CSS** | 220 KiB | 180 KiB | **40 KiB** ✅ |
| **Unused JS** | 42 KiB | 25 KiB | **17 KiB** ⚠️ |
| **Font Display** | 70ms | 50ms | **20ms** ⚠️ |
| **Back/Forward Cache** | Blocked | Enabled | Enabled ✅ |
| **Total** | 3,685 KiB | 3,000 KiB | **685 KiB (-19%)** |

---

## 🎯 Implementation Roadmap

### Phase 1: High Impact (2 hours)
- [ ] Convert 15+ carousel images to WebP
- [ ] Update HTML picture elements
- [ ] Test fallbacks in older browsers

### Phase 2: Medium Impact (3-4 hours)
- [ ] Analyze unused Bootstrap CSS
- [ ] Create PurgeCSS configuration
- [ ] Test CSS purging output

### Phase 3: Code Optimization (4-6 hours)
- [ ] Evaluate Bootstrap JS removal
- [ ] Consider Swiper→vanilla carousel migration
- [ ] Minify custom JavaScript

### Phase 4: Bug Fixes (1 hour)
- [ ] Debug bfcache issue using test utility
- [ ] Add proper event listener cleanup
- [ ] Verify no unload listeners

---

## 📝 Key Files to Modify

1. **index.html**
   - Add `<picture>` tags for WebP images
   - Add font-loaded callback

2. **static/css/web_style.06c823a0884b.css**
   - Run PurgeCSS to remove unused rules

3. **static/js/web_base.796446eeebc5.js**
   - Remove `unload` listeners if any
   - Add `pagehide` cleanup

4. **.htaccess**
   - Add WebP MIME type support
   - Add WebP Accept header handling

---

## ✅ Verification Checklist

After implementing optimizations:

- [ ] Run Lighthouse audit → verify scores improved
- [ ] Check image sizes → should see WebP properly served
- [ ] Test bfcache in Chrome DevTools → should pass
- [ ] Verify CSS coverage → unused rules removed
- [ ] Monitor Core Web Vitals → should improve
- [ ] Test on 3G connection → feels much faster
- [ ] Cross-browser test → no regressions

---

## 🔗 Resources & Tools

- [WebP Converter](https://squoosh.app) - Online image converter
- [PurgeCSS](https://purgecss.com) - CSS purging tool
- [Back/Forward Cache Tester](https://web.dev/bfcache-test/) - Chrome DevTools test
- [Web.dev Lighthouse](https://web.dev) - Optimization guide
- [Can I Use WebP](https://caniuse.com/webp) - Browser support

**Expected Final Score:** 85-95 (Performance)
**After All Optimizations:** Sub-1 second LCP, 95+ lighthouse score

---

**Last Updated:** April 2, 2026
**Created by:** GitHub Copilot Performance Optimization Bot
